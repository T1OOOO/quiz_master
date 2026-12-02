"""Build the lightweight teaching meshes from the official BodyParts3D PART-OF download.

BodyParts3D, © The Database Center for Life Science licensed under CC Attribution
4.0 International. https://dbarchive.biosciencedbc.jp/en/bodyparts3d/lic.html
Meshes are grouped, reduced by vertex clustering and rounded to millimetres.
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
    ('skeleton-skull', 'bones', 'skull'),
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
    ('bladder', 'urinary', 'urinary bladder'),
    ('adrenals', 'glands', 'left adrenal gland;right adrenal gland'),
    ('pituitary', 'glands', 'pituitary gland'), ('thymus', 'glands', 'thymus'),
    ('eyes', 'nerves', 'left eyeball;right eyeball'),
    ('prostate', 'reproductive', 'prostate'),
    ('skin', 'surface', 'skin'),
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


def simplify(vertices, triangles, budget):
    step = 2.0
    while True:
        cells, sums, remap = {}, [], []
        for v in vertices:
            key = tuple(round(x / step) for x in v)
            if key not in cells:
                cells[key] = len(sums)
                sums.append([0., 0., 0., 0])
            i = cells[key]
            remap.append(i)
            for axis in range(3):
                sums[i][axis] += v[axis]
            sums[i][3] += 1
        faces = {}
        for a, b, c in triangles:
            face = (remap[a], remap[b], remap[c])
            unique = tuple(sorted(face))
            if unique[0] != unique[1] and unique[1] != unique[2]:
                faces.setdefault(unique, face)
        if len(faces) <= budget:
            break
        step *= 1.3
    compact = {i: j for j, i in enumerate(sorted({i for f in faces.values() for i in f}))}
    return ([round(x/n) for i in compact for *v,n in [sums[i]] for x in v],
            [compact[i] for f in faces.values() for i in f])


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
        triangles.extend(tuple(indices[int(i)] for i in face) for face in hull.simplices)
    return vertices, triangles


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive', type=Path)
    parser.add_argument('elements', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    terms = defaultdict(list)
    with args.elements.open(encoding='utf-8') as file:
        for row in csv.DictReader(file, delimiter='\t'):
            terms[row['name']].append(row['element file id'])
    result = []
    with ZipFile(args.archive) as archive:
        files = {Path(n).stem: n for n in archive.namelist() if n.endswith('.obj')}
        for id, group, names in PARTS:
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
            points, faces = simplify(vertices, triangles, 3800 if id in ('skeleton-lower-limbs', 'skeleton-skull') else 2500 if group == 'bones' else 1400)
            if not faces:
                raise ValueError(f'No visible faces for {id}')
            print(id, len(faces)//3)
            result.append({'id': id, 'system': group, 'sourceTerms': source_terms, 'points': points, 'faces': faces})
    args.output.write_text(json.dumps(result, separators=(',', ':')) + '\n', encoding='utf-8', newline='\n')


if __name__ == '__main__':
    main()
