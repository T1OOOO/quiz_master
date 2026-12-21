# Human atlas web assets

Run `npm ci` followed by `npm run build` from this directory to regenerate the viewer and models in `../../web/assets/anatomy/`. Flutter Web packages these files as static assets. The Light bundle downloads them when the atlas requests each layer.

After editing `viewer.js`, `tree.js` (the contents tree) or `descriptions.js` (the Russian descriptions), run `npm run bundle` to rebuild only `viewer.bundle.js`, and `npm test` to check the tree and the description coverage against `detail.json`. `index.html`, `viewer.css` and `practice-toolbar.js` in the output directory are edited in place.

The model package is pinned in the lockfile. The build fetches and verifies two additional HuBMAP lung models. Set `ANATOMY_LUNGS_DIR` to use local copies named `lung-hra-male.glb` and `lung-hra-female.glb`. The published files include `licenses.txt` with provenance, licenses, and a description of our modifications.


## Detailed body

BodyParts3D, © The Database Center for Life Science licensed under CC Attribution 4.0 International
https://dbarchive.biosciencedbc.jp/en/bodyparts3d/download.html
https://creativecommons.org/licenses/by/4.0/
Quizipedia modifications: selected IS-A 4.0 OBJ structures, converted coordinates, regrouped, compressed, translated labels and added colors. HRA lung surfaces fitted separately. Educational rendering, not for clinical use.

From this directory, after generating the two teaching bodies, run
`node --max-old-space-size=5100 bodyparts.mjs <directory>`. Extract the OBJ
files of isa_BP3D_4.0_obj_99.zip into this writable scratch directory alongside
isa_element_parts.txt and partof_element_parts.txt. Coordinates in millimetres
become (x,z,-y-100) in metres. The build emits table.json in scratch, plus
detail.json and nine lazy-loaded GLBs under web/assets/anatomy.
The geometry is partial. Multiple meshes can represent a single structure.
The nerve layer focuses on orbital branches. The head guide uses translucent
skin and does not intercept picks. Run `node peripheral.mjs` after that command to build the tenth layer and
append its metadata. This original educational schematic uses stylized
paths for the spinal cord and selected major limb nerves. It does not show
individual spinal roots or complete plexus anatomy. See OpenStax Anatomy
and Physiology 2e, section 13.4 for the branching overview.
The five nasal cartilage meshes are fitted under the anterior skin and
belong to the face layer. Both practice decks use the selected model.
Run `node bodyparts.test.mjs` and `node practice.test.mjs` to verify.
