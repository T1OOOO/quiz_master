"""Build the lightweight teaching meshes from the official BodyParts3D PART-OF download.

BodyParts3D, © The Database Center for Life Science licensed under CC Attribution
4.0 International. https://dbarchive.biosciencedbc.jp/en/bodyparts3d/lic.html
Meshes from the PART-OF and IS-A downloads are grouped and reduced to separate
overview and close-up budgets. Install numpy, scipy and fast-simplification to
regenerate both files.
"""
import argparse
import csv
import json
import re
from collections import defaultdict
from pathlib import Path
from zipfile import ZipFile

# Organ atlas card ID, system, source terms.
PARTS = [
    ('skeleton-skull', 'bones', ';'.join([
        'frontal bone', 'occipital bone', 'sphenoid bone', 'ethmoid', 'vomer', 'mandible',
        *(f'{side} {bone}' for side in ('left', 'right') for bone in (
            'parietal bone', 'temporal bone', 'maxilla', 'zygomatic bone',
            'nasal bone', 'lacrimal bone', 'palatine bone', 'inferior nasal concha',
        )),
    ])),
    ('skeleton-vertebral-column', 'bones', 'vertebral column'),
    ('skeleton-thoracic-cage', 'bones', 'left side of rib cage;right side of rib cage;sternum'),
    ('skeleton-pelvic-girdle', 'bones', 'left hip bone;right hip bone'),
    ('skeleton-pectoral-girdle', 'bones', 'left clavicle;right clavicle;left scapula;right scapula'),
    ('skeleton-upper-limbs', 'bones', 'left humerus;right humerus;left radius;right radius;left ulna;right ulna;skeleton of left hand proper;skeleton of right hand proper'),
    ('skeleton-lower-limbs', 'bones', 'left femur;right femur;left tibia;right tibia;left fibula;right fibula;left patella;right patella'),
    ('brain', 'nerves', 'brain'), ('spinal_cord', 'nerves', 'spinal cord'),
    ('heart', 'circulation', 'heart'), ('blood_vessels', 'circulation', 'aorta;inferior vena cava;superior vena cava'),
    ('lungs', 'breathing', 'left lung;right lung'), ('trachea', 'breathing', 'trachea'),
    ('esophagus', 'digestion', 'esophagus'), ('stomach', 'digestion', 'stomach'),
    ('liver', 'digestion', 'liver'), ('gallbladder', 'digestion', 'gallbladder'),
    ('pancreas', 'digestion', 'pancreas'), ('small_intestine', 'digestion', 'small intestine'),
    ('large_intestine', 'digestion', 'large intestine'),
    ('kidneys', 'urinary', 'left kidney;right kidney'), ('ureters', 'urinary', 'left ureter;right ureter'),
    ('bladder', 'urinary', 'urinary bladder'), ('urethra', 'urinary', 'urethra'),
    ('adrenals', 'glands', 'left adrenal gland;right adrenal gland'),
    ('pituitary', 'glands', 'pituitary gland'), ('hypothalamus', 'glands', 'hypothalamus'),
    ('thymus', 'lymphatic', 'thymus'),
    ('eyes', 'nerves', 'left eyeball;right eyeball'),
    ('prostate', 'reproductive', 'prostate'),
    ('skin', 'surface', 'skin'),
]

ADDITIONAL_PARTS = [
    ('larynx', 'breathing', 'laryngeal cartilage'),
    ('spleen', 'lymphatic', 'spleen'),
    ('testes', 'reproductive', 'left testis;right testis'),
    ('seminal_vesicles', 'reproductive', 'seminal vesicle'),
]


def geometry(archive, files, identifiers):
    vertices, triangles = [], []
    for key in identifiers:
        base = len(vertices)
        for line in archive.read(files[key]).splitlines():
            if line.startswith(b'v '):
                vertices.append(tuple(map(float, line.split()[1:4])))
            elif line.startswith(b'f '):
                face = [base + int(v.split(b'/')[0]) - 1 for v in line.split()[1:]]
                triangles.extend((face[0], a, b) for a, b in zip(face[1:], face[2:]))
    return vertices, triangles


def simplify(vertices, triangles, budget, detailed):
    import numpy as np
    from fast_simplification import simplify as reduce_mesh

    points = np.asarray(vertices, dtype=np.float64)
    faces = np.asarray(triangles, dtype=np.int32)
    if len(faces) > budget:
        points, faces = reduce_mesh(points, faces, target_count=budget)
    # Some source meshes have open boundaries the reducer preserves. Limit
    # the whole-body view's cost while keeping that geometry in close-up.
    if not detailed and len(faces) > budget * 1.2:
        step = 2.0
        original_points, original_faces = points, faces
        while len(faces) > budget:
            _, inverse = np.unique(np.rint(original_points / step), axis=0, return_inverse=True)
            counts = np.bincount(inverse)
            points = np.column_stack([np.bincount(inverse, weights=axis) / counts for axis in original_points.T])
            faces = inverse[original_faces]
            a, b, c = faces.T
            faces = faces[(a != b) & (a != c) & (b != c)]
            _, unique = np.unique(np.sort(faces, axis=1), axis=0, return_index=True)
            faces = faces[np.sort(unique)]
            step *= 1.3
    return np.rint(points).astype(np.int32).ravel().tolist(), faces.ravel().tolist()


def lung_surfaces(archive, files, terms):
    # The PART-OF archive distributes internal pieces. Fit a simplified external
    # envelope to each side separately (SciPy is needed only to regenerate data).
    import numpy as np
    from scipy.spatial import ConvexHull

    vertices, triangles = [], []
    for name in ('left lung', 'right lung'):
        side, _ = geometry(archive, files, [key for key in dict.fromkeys(terms[name]) if key in files])
        samples = np.asarray(side)
        low, high = np.percentile(samples, [1.5, 98.5], axis=0)
        samples = samples[((samples >= low) & (samples <= high)).all(axis=1)]
        hull = ConvexHull(samples)
        indices = {int(i): len(vertices) + n for n, i in enumerate(hull.vertices)}
        vertices.extend(tuple(map(float, samples[i])) for i in hull.vertices)
        for (a, b, c), equation in zip(hull.simplices, hull.equations):
            if np.dot(np.cross(samples[b] - samples[a], samples[c] - samples[a]), equation[:3]) < 0:
                b, c = c, b
            triangles.append((indices[a], indices[b], indices[c]))
    return subdivide(subdivide((vertices, triangles)))


def subdivide(mesh):
    # Loop subdivision rounds the envelope while retaining the original outline.
    import numpy as np

    vertices, faces = mesh
    vertices = np.asarray(vertices)
    neighbors = defaultdict(set)
    edges = defaultdict(list)
    for a, b, c in faces:
        for left, right, opposite in ((a, b, c), (b, c, a), (c, a, b)):
            edges[tuple(sorted((left, right)))].append(opposite)
            neighbors[left].add(right)
            neighbors[right].add(left)
    points = []
    for i, vertex in enumerate(vertices):
        nearby = sorted(neighbors[i])
        weight = 3 / 16 if len(nearby) == 3 else 3 / (8 * len(nearby))
        points.append((1 - weight * len(nearby)) * vertex + weight * vertices[nearby].sum(axis=0))
    midpoints = {}
    for (a, b), (c, d) in edges.items():
        midpoints[a, b] = len(points)
        points.append((3 * (vertices[a] + vertices[b]) + vertices[c] + vertices[d]) / 8)
    result = []
    for a, b, c in faces:
        ab, bc, ca = (midpoints[tuple(sorted(edge))] for edge in ((a, b), (b, c), (c, a)))
        result.extend(((a, ab, ca), (b, bc, ab), (c, ca, bc), (ab, bc, ca)))
    return points, result


def build(archive_path, elements_path, parts):
    terms = defaultdict(list)
    with elements_path.open(encoding='utf-8') as file:
        for row in csv.DictReader(file, delimiter='\t'):
            terms[row['name']].append(row['element file id'])
    result, detail = [], []
    with ZipFile(archive_path) as archive:
        files = {Path(n).stem: n for n in archive.namelist() if n.endswith('.obj')}
        for id, group, names in parts:
            source_terms = names.split(';')
            if id == 'skeleton-lower-limbs':
                foot = re.compile(
                    r'(left|right) (calcaneus|talus|(first|second|third|fourth|fifth) metatarsal bone|cuboid bone|(medial|intermediate|lateral) cuneiform bone)'
                    r'|navicular bone of (left|right) foot'
                    r'|(proximal|middle|distal) phalanx of (left|right) (big|second|third|fourth|little) toe'
                )
                source_terms.extend(name for name in terms if foot.fullmatch(name))
            candidates = dict.fromkeys(key for name in source_terms for key in terms[name] if key in files)
            if not candidates:
                raise ValueError(f'No source meshes for {id}: {names}')
            vertices, triangles = lung_surfaces(archive, files, terms) if id == 'lungs' else geometry(archive, files, candidates)
            overview_budget = 4600 if id == 'skeleton-thoracic-cage' else 3600 if id in ('skeleton-lower-limbs', 'skeleton-skull') else 2400 if group == 'bones' else 1350
            closeup_budget = 14000 if id == 'skeleton-skull' else 10000 if group == 'bones' or id == 'skin' else 5000
            for output, budget, detailed in ((result, overview_budget, False), (detail, closeup_budget, True)):
                points, faces = simplify(vertices, triangles, budget, detailed)
                if not faces:
                    raise ValueError(f'No visible faces for {id}')
                print(id, 'close-up' if detailed else 'overview', len(faces) // 3)
                output.append({'id': id, 'system': group, 'sourceTerms': source_terms, 'points': points, 'faces': faces})
    return result, detail


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive', type=Path)
    parser.add_argument('elements', type=Path)
    parser.add_argument('isa_archive', type=Path)
    parser.add_argument('isa_elements', type=Path)
    parser.add_argument('output', type=Path)
    parser.add_argument('--detail-output', type=Path, required=True)
    args = parser.parse_args()
    overview, detail = build(args.archive, args.elements, PARTS)
    extra_overview, extra_detail = build(args.isa_archive, args.isa_elements, ADDITIONAL_PARTS)
    for path, data in ((args.output, overview + extra_overview), (args.detail_output, detail + extra_detail)):
        path.write_text(json.dumps(data, separators=(',', ':')) + '\n', encoding='utf-8', newline='\n')


if __name__ == '__main__':
    main()
