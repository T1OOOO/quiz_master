# Human atlas web assets

Run `npm ci` followed by `npm run build` from this directory to regenerate the viewer and models in `../../web/assets/anatomy/`. Flutter Web packages these files as static assets. The Light bundle downloads them when the atlas requests each layer.

The model package is pinned in the lockfile. The build fetches and verifies two additional HuBMAP lung models. Set `ANATOMY_LUNGS_DIR` to use local copies named `lung-hra-male.glb` and `lung-hra-female.glb`. The published files include `licenses.txt` with provenance, licenses, and a description of our modifications.
