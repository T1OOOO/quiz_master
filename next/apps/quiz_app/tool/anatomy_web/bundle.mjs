// Bundles viewer.js for the web page. `npm run bundle` rebuilds only this
// script; `npm run build` also regenerates the models and calls it.
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { build } from 'esbuild';

const here = dirname(fileURLToPath(import.meta.url));

export const bundleViewer = () => build({
  entryPoints: [join(here, 'viewer.js')],
  outfile: join(here, '..', '..', 'web', 'assets', 'anatomy', 'viewer.bundle.js'),
  bundle: true,
  minify: true,
  legalComments: 'none',
  format: 'esm',
  // Module scripts are always decoded as UTF-8; escaping the Russian
  // descriptions would triple their size.
  charset: 'utf8',
  target: ['chrome110', 'safari16'],
});

if (process.argv[1] === fileURLToPath(import.meta.url)) await bundleViewer();
