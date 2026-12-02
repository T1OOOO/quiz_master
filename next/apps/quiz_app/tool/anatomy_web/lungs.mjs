import { readFile } from 'node:fs/promises';
import { createHash } from 'node:crypto';
import { join as pathJoin } from 'node:path';
import { Document } from '@gltf-transform/core';
import { copyToDocument, join, simplify, weld } from '@gltf-transform/functions';
import { MeshoptSimplifier } from 'meshoptimizer';

const source = {
  male: {
    url: 'https://cdn.humanatlas.io/digital-objects/ref-organ/lung-male/v1.3/assets/3d-vh-m-lung.glb',
    sha256: '97fcec4753c60d5a968b9d92cdc68fe66a44ab19d85dec843cda3a66d3ab43ab',
    scale: [.93, 1.08, .84],
    translation: [0, .765, -.006],
  },
  female: {
    url: 'https://cdn.humanatlas.io/digital-objects/ref-organ/lung-female/v1.4/assets/3d-vh-f-lung.glb',
    sha256: '101f48ec64f2ed762fde03fc1193eaae583a0d35c47b72a9ca007d72eefb5f71',
    scale: [.94, 1.07, .78],
    translation: [0, .696, .057],
  },
};

export const lungCredit = [
  'Lung surfaces: Human Reference Atlas, HuBMAP / CNS at Indiana University, CC BY 4.0.',
  'Derived from the Visible Human Project of the U.S. National Library of Medicine.',
  source.male.url, source.female.url,
  'Read the license at https://creativecommons.org/licenses/by/4.0/',
  'Quizipedia modifications: join bronchopulmonary segments by lung, simplify, fit into the two teaching bodies and recolor.',
].join('\n');

export async function replaceLungModels(io, target, sex) {
  const item = source[sex];
  const local = process.env.ANATOMY_LUNGS_DIR;
  const original = local
    ? await readFile(pathJoin(local, `lung-hra-${sex}.glb`))
    : await download(item.url);
  if (createHash('sha256').update(original).digest('hex') !== item.sha256) {
    throw new Error(`HRA ${sex} lung model checksum mismatch`);
  }
  const anatomy = await io.readBinary(original);
  const root = target.getRoot();
  const organs = root.listNodes().find((node) => node.getName() === 'organs');
  for (const side of ['left', 'right']) {
    const id = `lung_${side[0]}`;
    organs.listChildren().find((node) => node.getName() === id).dispose();
    const segments = anatomy.getRoot().listNodes().filter((node) => {
      const name = node.getName();
      return node.getMesh() && name.includes('bronchopulmonary_seg') &&
        (name.includes(`_${side}_`) || (side === 'left' && name.includes('_lingula_')));
    });
    if (segments.length < 9) throw new Error(`Incomplete ${sex} ${side} lung`);
    const lung = new Document();
    const scene = lung.createScene();
    const mapped = copyToDocument(lung, anatomy, segments);
    for (const originalNode of segments) {
      const meshNode = mapped.get(originalNode).setMatrix(originalNode.getWorldMatrix());
      for (const primitive of meshNode.getMesh().listPrimitives()) {
        primitive.setMaterial(null);
        for (const attribute of primitive.listSemantics()) {
          if (!['POSITION', 'NORMAL'].includes(attribute)) primitive.setAttribute(attribute, null);
        }
      }
      scene.addChild(meshNode);
    }
    await lung.transform(join(), weld(), simplify({
      simplifier: MeshoptSimplifier, ratio: .25, error: .0012, lockBorder: true,
    }));
    const [mesh] = lung.getRoot().listMeshes();
    if (!mesh || lung.getRoot().listMeshes().length !== 1) {
      throw new Error(`Unexpected HRA ${sex} ${side} lung geometry`);
    }
    const imported = copyToDocument(target, lung, [mesh]).get(mesh);
    organs.addChild(target.createNode(id)
      .setMesh(imported)
      .setScale(item.scale)
      .setTranslation(item.translation));
  }
}

async function download(url) {
  const response = await fetch(url, { signal: AbortSignal.timeout(90000) });
  if (!response.ok) throw new Error(`HRA download returned ${response.status}`);
  return new Uint8Array(await response.arrayBuffer());
}
