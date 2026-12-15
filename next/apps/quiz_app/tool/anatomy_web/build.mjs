import { readFile, mkdir, writeFile } from 'node:fs/promises';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { NodeIO } from '@gltf-transform/core';
import { ALL_EXTENSIONS } from '@gltf-transform/extensions';
import { prune, unpartition } from '@gltf-transform/functions';
import { MeshoptDecoder, MeshoptEncoder, MeshoptSimplifier } from 'meshoptimizer';
import { build } from 'esbuild';
import { lungCredit, replaceLungModels } from './lungs.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const app = join(here, '..', '..');
const output = join(app, 'web', 'assets', 'anatomy');
const source = dirname(fileURLToPath(import.meta.resolve('open-anatomy-3d/package.json')));
const io = new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({
  'meshopt.decoder': MeshoptDecoder,
  'meshopt.encoder': MeshoptEncoder,
});
await Promise.all([MeshoptDecoder.ready, MeshoptEncoder.ready, MeshoptSimplifier.ready]);
await mkdir(output, { recursive: true });

const catalog = JSON.parse(await readFile(join(source, 'catalog.json'), 'utf8'));
const layers = ['skin', 'skeleton', 'muscles', 'organs', 'arteries', 'veins', 'nerves'];
const splitVessel = (name) => name.startsWith('veins_') || name.startsWith('vena_cava')
  ? 'veins' : 'arteries';
const inventory = {};
for (const sex of ['male', 'female']) {
  const original = await readFile(join(source, 'models', `anatomy-${sex}.glb`));
  inventory[sex] = {};
  for (const layer of layers) {
    const doc = await io.readBinary(original);
    const root = doc.getRoot();
    const scene = root.listScenes()[0];
    for (const group of scene.listChildren()) {
      if (['arteries', 'veins'].includes(layer) && group.getName() === 'vessels') {
        for (const mesh of group.listChildren()) {
          if (splitVessel(mesh.getName()) !== layer) mesh.dispose();
        }
      } else if (group.getName() !== layer) {
        group.dispose();
      }
    }
    if (layer === 'organs') await replaceLungModels(io, doc, sex);
    await doc.transform(prune({ keepAttributes: true }));
    if (layer === 'organs') await doc.transform(unpartition());
    const nodes = root.listNodes().filter((node) => node.getMesh()).map((node) => node.getName());
    if (!nodes.length) throw new Error(`No meshes in ${sex} ${layer}`);
    await io.write(join(output, `${sex}-${layer}.glb`), doc);
    inventory[sex][layer] = nodes;
  }
}

await writeFile(join(output, 'catalog.json'), JSON.stringify({ catalog, inventory }) + '\n');
const licenses = await Promise.all(['ATTRIBUTION.md', 'LICENSE-MODELS.md'].map((name) =>
  readFile(join(source, name), 'utf8')));
const threeLicense = await readFile(join(here, 'node_modules', 'three', 'LICENSE'), 'utf8');
const meshoptLicense = await readFile(join(here, 'node_modules', 'meshoptimizer', 'LICENSE.md'), 'utf8');
await writeFile(join(output, 'licenses.txt'), [
  `BodyParts3D, © The Database Center for Life Science licensed under CC Attribution 4.0 International
https://dbarchive.biosciencedbc.jp/en/bodyparts3d/download.html
https://creativecommons.org/licenses/by/4.0/
Quizipedia modifications: selected IS-A 4.0 OBJ structures, converted coordinates, regrouped, compressed, translated labels and added colors and fitted nasal cartilage under the skin. HRA lung surfaces fitted separately. Educational rendering, not for clinical use.`,
  ...licenses,
  'Quizipedia modifications: split the original models into independently loaded layers. Geometry and source normals are retained.',
  lungCredit,
  'Three.js\n' + threeLicense,
  'meshoptimizer\n' + meshoptLicense,
].join('\n\n'));
await build({
  entryPoints: [join(here, 'viewer.js')],
  outfile: join(output, 'viewer.bundle.js'),
  bundle: true,
  minify: true,
  legalComments: 'none',
  format: 'esm',
  target: ['chrome110', 'safari16'],
});
