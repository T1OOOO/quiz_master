import { components } from './bone-parts.js';
import {
  AmbientLight, Box3, Color, DirectionalLight, Group, HemisphereLight,
  MeshStandardMaterial, PerspectiveCamera, Raycaster, Scene, Vector2, Vector3,
  WebGLRenderer, ACESFilmicToneMapping,
} from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { MeshoptDecoder } from 'meshoptimizer/decoder';
import { labels, cardIds } from './structures.js';
import { decks, drawRound, matches } from './practice.js';

const $ = (id) => document.getElementById(id);
const params = new URLSearchParams(location.search);
const ru = params.get('lang') !== 'en';
const embedded = window.parent !== window;
const t = (russian, english) => ru ? russian : english;
const layers = {
  skeleton: [t('Скелет', 'Skeleton'), '#ead7b0'],
  brain: [t('Мозг','Brain'), '#d89794'],
  face: [t('Лицо','Face'), '#c88778'],
  organs: [t('Органы', 'Organs'), '#c65d70'],
  muscles: [t('Мышцы', 'Muscles'), '#a94b43'],
  arteries: [t('Артерии', 'Arteries'), '#d3303b'],
  veins: [t('Вены', 'Veins'), '#3b78b3'],
  peripheral: [t('Нервы · схема','Nerves · diagram'), '#e6a540'],
  nerves: [t('Нервы глаз', 'Orbital nerves'), '#d69b3b'],
  skin: [t('Кожа', 'Skin'), '#c78d72'],
};
const organColors = {
  brain: '#c58b83', cerebellum: '#b0776a', brainstem: '#bd8475',
  heart: '#9f4047', liver: '#88414e', stomach: '#cc8181', gallbladder: '#767548',
  spleen: '#724565', pancreas: '#d8a07a', colon: '#b18172', small_intestine: '#c28078',
  trachea: '#bb9388', bronchi: '#bb9388', bladder: '#d5a08b', larynx: '#bb9388',
  lung: '#be797e', kidney: '#985350', ureter: '#c8997f', adrenal: '#e6af76',
};
if (!ru) {
  document.documentElement.lang = 'en';
  for (const [id, name] of Object.entries({
    'model-label': 'Body model', 'structure-label': 'Structure',
    'structure-name': '', 'focus': 'Close-up', 'isolate': 'Isolate',
    'details': 'Details', 'credits': 'Sources and licenses',
    'combine-label':'Combine', 'opacity-label': 'Skin opacity',
    'contents-button': 'Contents', 'contents-label': 'Contents',
    'contents-note': 'Choose a part to zoom to it',
  })) $(id).textContent = name;
  for (const [i, label] of ['Explore', 'Find an organ', 'Find a bone'].entries()) {
    $('practice-mode').options[i].text = label;
  }
  $('practice-mode').ariaLabel = '3D atlas mode';
  $('practice').ariaLabel = 'Practice';
  $('practice-show').textContent = 'Show layer';
  $('body-model').options[0].text = 'Detailed';
  $('body-model').options[1].text = 'Male';
  $('body-model').options[2].text = 'Female';
  for (const [id, name] of Object.entries({
    'stage': 'Anatomical model', 'zoom-in': 'Zoom in', 'zoom-out': 'Zoom out',
    'reset': 'Return to full body', 'clear': 'Clear selection',
  })) $(id).setAttribute('aria-label', name);
}

const active = new Set(['skeleton']);
const scene = new Scene();
const body = new Group();
scene.add(body);
scene.add(new HemisphereLight('#faf8eb', '#9a8474', 2.05));
scene.add(new AmbientLight('#fff3dd', .36));
for (const [color, intensity, position] of [
  ['#fff2d7', 2.75, [-2.8, 4.2, 4.4]],
  ['#e5f8ff', 1.40, [3.5, 1.7, -2.8]],
  ['#edf6ff', .58, [2.9, .5, 3.0]],
]) {
  const light = new DirectionalLight(color, intensity);
  light.position.set(...position);
  scene.add(light);
}

let renderer;
try {
  renderer = new WebGLRenderer({ alpha: true, antialias: true, powerPreference: 'default' });
} catch {
  $('status').textContent = t('Для 3D нужен WebGL. Откройте атлас в современном браузере.', 'This view needs WebGL. Open the atlas in a modern browser.');
}
if (renderer) initialize();

function initialize() {
  renderer.setPixelRatio(Math.min(devicePixelRatio || 1, 2));
  renderer.toneMapping = ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.12;
  const stage = $('stage');
  stage.append(renderer.domElement);
  const camera = new PerspectiveCamera(33, 1, .003, 20);
  const controls = new OrbitControls(camera, renderer.domElement);
  controls.minDistance = .055;
  controls.maxDistance = 8;
  controls.zoomSpeed = .8;
  controls.rotateSpeed = .7;
  controls.enableDamping = false;

  const sorter = new Intl.Collator(ru?'ru':'en',{numeric:true});
  let scheduled = false;
  function render() {
    if (scheduled) return;
    scheduled = true;
    requestAnimationFrame(() => { scheduled = false; renderer.render(scene, camera); showLabel(); });
  }
  controls.addEventListener('change', render);
  const resize = () => {
    const { clientWidth: width, clientHeight: height } = stage;
    if (!width || !height) return;
    // Keep the subject in frame when the phone rotates without losing the viewing angle.
    if (stage.dataset.sized) {
      const fit = aspect => Math.max(1, .8 / Math.max(.22,aspect));
      const ratio=fit(width/height)/fit(camera.aspect);
      camera.position.sub(controls.target).multiplyScalar(ratio).add(controls.target);
    }
    stage.dataset.sized='true';
    renderer.setSize(width, height, false);
    camera.aspect = width / height;
    camera.updateProjectionMatrix();
    render();
  };
  new ResizeObserver(resize).observe(stage);
  resize();

  const loader = new GLTFLoader().setMeshoptDecoder(MeshoptDecoder);
  let sex = $('body-model').value;
  let generation = 0;
  let layerRevision = 0;
  let selected = null;
  let hovered = null;
  let isolated = false;
  let catalog = new Map();
  let detail = {};
  let info;
  const loadNames = () => info ??= fetch('./detail.json').then(r => {
    if (!r.ok) throw Error('Structure names unavailable');
    return r.json();
  }).then(data => {
    detail = data;
    for (const [id,row] of Object.entries(data)) if(row.card)cardIds[id]=row.card;
  }).catch(error=>{ info=null;throw error; });
  $('practice-help').textContent=t('Поверните модель и нажмите на указанную часть тела.','Rotate the model and tap the requested structure.');
  const mode = $('practice-mode');
  let practiceLayer = '';
  let round = [];
  let index = 0;
  let score = 0;
  let result = '';
  let browseLayers = [...active];
  let framePracticeLayer = false;
  const requests = new Map();
  const groups = new Map();
  const key = (mesh) => mesh.name;
  const baseKey = (name) => name.replace(/_[lr]$/, '');
  function displayName(name) {
    if(detail[name])return ru?detail[name].ru:detail[name].en;
    if (!ru) return catalog.get(name)?.label ?? (name.endsWith('_l')?'Left ':'Right ') + baseKey(name);
    const label = labels[name] ?? labels[baseKey(name)];
    if (!label) return catalog.get(name)?.label ?? name;
    if (labels[name] || name === baseKey(name)) return label;
    return label + (name.endsWith('_l') ? ' · слева' : ' · справа');
  }

  function headGuide() {
    return sex==='detail' && active.size===1 && (active.has('face') || active.has('nerves'));
  }
  function skinOpacity() {
    const opacity = headGuide() ? .32 : Number($('skin-opacity').value) / 100;
    groups.get('skin')?.traverse((mesh) => {
      if (!mesh.isMesh) return;
      mesh.material.opacity = opacity;
      mesh.material.transparent = opacity < 1;
      mesh.material.depthWrite = opacity === 1;
      mesh.material.needsUpdate = true;
      mesh.renderOrder = opacity < 1 ? 2 : 0;
    });
    render();
  }
  function separateMaterial(mesh, layer) {
    if (!mesh.geometry.getAttribute('normal')) mesh.geometry.computeVertexNormals();
    const name=detail[key(mesh)]?.en.toLowerCase();
    const organ=name && (['organs','brain'].includes(layer) ? Object.keys(organColors).find(k=>name.includes(k)) : null);
    const accent = name && (/alar cartilage|nasal cartilage/.test(name) ? '#c09d84' : /sclera|cornea/.test(name) ? '#dfded1' : /iris|lens/.test(name) ? '#488681' :
      /hepatovenous/.test(name) ? '#8c4040' : /atrium|ventricle|mitral|tricuspid/.test(name) && layer==='organs' ? '#aa3942' : null);
    const color = accent ?? organColors[organ] ?? organColors[key(mesh)] ?? organColors[baseKey(key(mesh))] ?? layers[layer][1];
    mesh.material = new MeshStandardMaterial({
      color: name && ['brain','muscles','organs','face'].includes(layer)
        ? new Color(color).offsetHSL((parseInt(mesh.name.slice(2))%7-3)*.009,0,(parseInt(mesh.name.slice(2))%5-2)*.025) : color,
      metalness: 0,
      roughness: layer === 'skeleton' ? .68 : layer === 'skin' ? .76 : .58,
      envMapIntensity: layer === 'skin' ? .72 : .9,
    });
  }
  function dispose(group) {
    group.traverse((item) => {
      if (item.isMesh) { item.geometry.dispose(); item.material.dispose(); }
    });
    group.removeFromParent();
  }
  function splitLimbs(group) {
    const limbs = [];
    group.traverse(m => { if (m.isMesh && /^(forearm|lower_leg)_[lr]$/.test(m.name)) limbs.push(m); });
    for (const original of limbs) {
      const geometry = original.geometry;
      const positions = geometry.getAttribute('position');
      const point = i => new Vector3().fromBufferAttribute(positions, i);
      const parts = components(geometry.index.array, i => point(i).toArray());
      if (!parts) continue;
      // In both shipped GLBs the larger, medial component comes first.
      const names = original.name.startsWith('forearm') ? ['ulna','radius'] : ['tibia','fibula'];
      for (const [i, indices] of parts.entries()) {
        const bone = original.clone(false);
        bone.name = names[i] + original.name.slice(-2);
        bone.userData.groupKey = original.name;
        bone.geometry = geometry.clone().setIndex(indices);
        bone.geometry.boundingBox = new Box3().setFromPoints(indices.map(point));
        original.parent.add(bone);
      }
      original.removeFromParent();
      geometry.dispose();
    }
  }

  const progress = new Map();
  function showProgress() {
    const pending=[...active].filter(k=>!groups.has(k));
    $('loading-panel').hidden=!pending.length;
    if (!pending.length) return;
    const loaded=pending.reduce((v,k)=>v+(progress.get(k)?.loaded||0),0);
    const total=pending.reduce((v,k)=>v+(progress.get(k)?.total||0),0);
    const known=total>0&&pending.every(k=>progress.get(k)?.total);
    const mb=n=>(n/1048576).toFixed(1);
    const percent=known?Math.floor(100*Math.min(1,loaded/total)):0;
    if(known)$('loading-progress').value=percent;
    else $('loading-progress').removeAttribute('value');
    $('loading-percent').parentElement.hidden=!known;
    $('loading-percent').textContent=String(percent);
    $('loading-detail').textContent=known?t(`${mb(loaded)} из ${mb(total)} МБ · осталось ${mb(Math.max(0,total-loaded))} МБ`,`${mb(loaded)} of ${mb(total)} MB`):t(`Получено ${mb(loaded)} МБ`,`${mb(loaded)} MB received`);
  }
  function load(layer) {
    if (requests.has(layer)) return requests.get(layer);
    const token = generation;
    const model = new Promise((resolve, reject) => loader.load(
      `./${sex}-${layer}.glb`, resolve,
      event=>{if(token===generation){progress.set(layer,event);showProgress();}},
      reject,
    ));
    const request = Promise.all([sex==='detail'?loadNames():null,model]).then(([, { scene: group }]) => {
      if (token !== generation) { dispose(group); return; }
      if (sex!=='detail' && layer === 'skeleton') splitLimbs(group);
      group.traverse((mesh) => {
        if (mesh.isMesh) separateMaterial(mesh, layer);
      });
      group.visible = false;
      body.add(group);
      groups.set(layer, group);
      progress.delete(layer);showProgress();
      if (layer === 'skin') skinOpacity();
    }).catch((error) => {
      if (token === generation) requests.delete(layer);
      throw error;
    });
    requests.set(layer, request);
    return request;
  }

  const fullCenter = new Vector3(0, .87, 0);
  function placeCamera(target, radius) {
    const offset = new Vector3(.20, .02, 1).normalize().multiplyScalar(radius);
    controls.target.copy(target);
    camera.position.copy(target).add(offset);
    controls.update();
  }
  function setView(view) {
    const target = controls.target.clone();
    const distance = Math.max(controls.minDistance, camera.position.distanceTo(target));
    const vectors = { front: [0, 0, 1], side: [1, 0, 0], back: [0, 0, -1] };
    const [x, y, z] = vectors[view] ?? vectors.front;
    camera.position.copy(target).add(new Vector3(x, y, z).multiplyScalar(distance));
    controls.update();
    render();
  }
  for (const button of document.querySelectorAll('[data-view]')) {
    button.addEventListener('click', () => setView(button.dataset.view));
  }
  function reset() {
    const group = groups.get(practiceLayer || (active.size===1 ? [...active][0] : ''));
    if (group) {
      const box = new Box3().setFromObject(group);
      const size = box.getSize(new Vector3());
      const span = Math.max(size.y, size.x / Math.max(camera.aspect, .22));
      const distance = .67 * span / Math.tan(camera.fov * Math.PI / 360) + size.z * .5;
      placeCamera(box.getCenter(new Vector3()), distance);
    } else {
      const distance = 3.55 * Math.max(1, .54 / Math.max(camera.aspect, .22));
      placeCamera(sex==='detail' ? new Vector3(0,.78,0) : fullCenter, distance);
    }
    render();
  }
  reset();

  function updateChoices() {
    if (practiceLayer) return;
    const field = $('structures');
    const options = [];
    for (const [layer, group] of groups) {
      if (!group.visible || !active.has(layer)) continue;
      const base = document.createElement('optgroup');
      base.label = layers[layer][0];
      const objects = [];
      group.traverse((mesh) => { if (mesh.isMesh) objects.push(mesh); });
      objects.sort((a, b) => sorter.compare(displayName(key(a)),displayName(key(b))));
      for (const mesh of objects) base.append(new Option(displayName(key(mesh)), key(mesh)));
      options.push(base);
    }
    field.replaceChildren(new Option(t('Структура', 'Structure'), ''), ...options);
    field.disabled = options.length === 0;
    if (selected) field.value = key(selected);
    updateContents();
  }

  // The old <select> is kept for keyboard compatibility, but browsing the
  // anatomy now happens in a proper, always-visible contents panel. A row is
  // deliberately a camera action as well as a selection action: it makes the
  // entry and the highlighted mesh unmistakably belong together.
  function updateContents() {
    const list = $('contents-list');
    for (const button of document.querySelectorAll('[data-layer]')) {
      button.setAttribute('aria-pressed',String(active.has(button.dataset.layer)));
    }
    const query = $('part-search').value.trim().toLowerCase().replaceAll('ё','е');
    if (practiceLayer) {
      list.replaceChildren();
      return;
    }
    const fragment = document.createDocumentFragment();
    let count = 0;
    // Keep the layer as the top-level section, then cluster related meshes.
    function subgroup(layer, mesh) {
      const id = key(mesh);
      // BodyParts3D meshes are keyed by FJ numbers. Group their English
      // anatomical names, independently of the display language.
      const raw = (detail[id]?.en || id).toLowerCase();
      const known = organ(mesh);
      if (known) return t(known[1],known[2]);
      if (layer === 'skeleton') {
        if (/tooth|incisor|canine|molar/.test(raw)) return t('Зубы','Teeth');
        if (/vertebra|atlas|axis|sacrum|coccyx|spine/.test(raw)) return t('Позвоночник','Spine');
        if (/rib|sternum|manubrium|costal|xiphoid/.test(raw)) return t('Грудная клетка','Rib cage');
        if (/thumb|finger|hand|carpal|capitate|trapez|hamate|pisiform|lunate|scaphoid|triquetr/.test(raw)) return t('Кисть','Hand');
        if (/clavicle|scapula|forearm|humerus|radius|ulna/.test(raw)) return t('Плечевой пояс и рука','Shoulder girdle and arm');
        if (/foot|tars|toe|talus|cuboid|calcaneus|cuneiform bone/.test(raw)) return t('Стопа', 'Foot');
        if (/femur|tibia|fibula|patella|hip bone|leg/.test(raw)) return t('Таз и нога', 'Pelvis and leg');
        // These are separate navigational branches.  The old combined label
        // made it hard to start from “neck” and then find the larynx.
        if (/larynx|thyroid cartilage|cricoid|arytenoid|epiglott/.test(raw)) return t('Гортань','Larynx');
        if (/cartilage|hyoid|cervic/.test(raw)) return t('Шея','Neck');
        if (/skull|cranium|mandible|face|orbit|nasal|ethmoid|frontal|lacrimal|maxilla|occipital|palatine|parietal|sphenoid|temporal|vomer|zygomatic/.test(raw)) return t('Череп и лицо', 'Skull and face');
        return t('Другие структуры','Other structures');
      }
      if (layer==='organs') return t('Другие органы и их части','Other organs and parts');
      if (layer === 'nerves') return t('Глазница','Orbit');
      if (['muscles','arteries','veins','peripheral'].includes(layer)) {
        if (/head of|caput/.test(raw) && /biceps|triceps/.test(raw)) return t('Верхняя конечность','Upper limb');
        if (/brain|cerebr|carotid|jugular|face|facial|neck|cervic|masseter|temporalis|eye|tongue|lingual|labial|occipital|hyoid|nasal|auricular|ophthalm|orbital|retinal|mandibul|maxillar|mental |thyroid|scalene|crani|pterygoid/.test(raw)) return t('Голова и шея', 'Head and neck');
        if (/arm|hand|wrist|finger|thumb|radial|ulnar|palmar|brachi|axill|carpi|pollicis|deltoid|cubital|cephalic vein|scapular/.test(raw)) return t('Верхняя конечность', 'Upper limb');
        if (/leg|thigh|calf|foot|glute|femor|patell|tibi|fibul|popliteal|saphen|plantar|pedis|toe|halluc|vastus|soleus|gastrocnem|genicular|sciatic/.test(raw)) return t('Нижняя конечность', 'Lower limb');
        if (/thorac|abdomin|costal|pectoral|hepatic|gastric|renal|pulmon|bronch|coronar|aorta|intercostal/.test(raw)) return t('Туловище','Trunk');
        return t('Остальные структуры','Other structures');
      }
      return layers[layer][0];
    }
    for (const [layer, group] of groups) {
      if (!group.visible || !active.has(layer)) continue;
      const meshes = [];
      group.traverse((mesh) => { if (mesh.isMesh && (subgroup(layer,mesh)+' '+displayName(key(mesh))+' '+(organ(mesh)?.slice(1,3).join(' ')||'')).toLowerCase().replaceAll('ё','е').includes(query)) meshes.push(mesh); });
      if (!meshes.length) continue;
      const heading = document.createElement('div');
      heading.className = 'contents-group';
      heading.textContent = layers[layer][0];
      fragment.append(heading);
      const clusters = new Map();
      for (const mesh of meshes) {
        const name = subgroup(layer, mesh);
        if (!clusters.has(name)) clusters.set(name, []);
        clusters.get(name).push(mesh);
      }
      for (const [cluster, entries] of clusters) {
        const branch = document.createElement('details');
        branch.className = 'contents-branch';
        branch.open = !!query || clusters.size === 1 || entries.includes(selected);
        const heading = document.createElement('summary');
        heading.textContent = cluster + ' · ' + entries.length;
        branch.append(heading);
        fragment.append(branch);
        entries.sort((a, b) => sorter.compare(displayName(key(a)),displayName(key(b))));
        // A left/right mesh pair is a real tree node, rather than two
        // shortened duplicate buttons.  For example, «Плечевая кость» opens
        // to «Левая» and «Правая»; screen readers keep the full name.
        const sideOf = (label) => /(^|\s)(левая|левый|left)(\s|$)/i.test(label)
          ? t('Левая','Left')
          : /(^|\s)(правая|правый|right)(\s|$)/i.test(label)
          ? t('Правая','Right') : null;
        const baseOf = (label) => label
          .replace(/^(левая|левый|правая|правый|left|right)\s+/i,'')
          .replace(/\s+(левая|левый|правая|правый|left|right)$/i,'');
        const pairs = new Map();
        for (const mesh of entries) {
          const label = displayName(key(mesh));
          const base = sideOf(label) ? baseOf(label) : label;
          if (!pairs.has(base)) pairs.set(base, []);
          pairs.get(base).push(mesh);
        }
        for (const [base, pairedMeshes] of pairs) {
          const isPair = pairedMeshes.length > 1 && pairedMeshes.some((mesh) => sideOf(displayName(key(mesh))));
          let destination = branch;
          if (isPair) {
            const pair = document.createElement('details');
            pair.className = 'contents-pair';
            pair.open = pairedMeshes.includes(selected);
            const pairHeading = document.createElement('summary');
            pairHeading.textContent = `${base} · ${pairedMeshes.length}`;
            pair.append(pairHeading);
            branch.append(pair);
            destination = pair;
          }
          for (const mesh of pairedMeshes) {
            const item = document.createElement('button');
            item.type = 'button';
            item.className = 'contents-item';
            const label = displayName(key(mesh));
            item.setAttribute('aria-label',label);
            item.textContent = isPair ? sideOf(label) : label
              .replace(/грудной позвонок\s*№?\s*[TCL]?(\d+)/i,'T$1')
              .replace(/шейный позвонок\s*№?\s*[TCL]?(\d+)/i,'C$1')
              .replace(/поясничный позвонок\s*№?\s*[TCL]?(\d+)/i,'L$1');
            item.dataset.structure = key(mesh);
            item.setAttribute('aria-current', String(mesh === selected));
            item.addEventListener('click', () => {
              select(mesh);
              focus();
              if (matchMedia('(max-width: 760px), (max-height: 460px)').matches) {
                setContentsOpen(false);
              }
            });
            destination.append(item);
            count++;
          }
        }
      }
    }
    if (!count) {
      const empty = document.createElement('p');
      empty.className = 'contents-empty';
      empty.textContent = query ? t('В этом слое совпадений нет', 'No matches in this layer') : t('Выберите слой тела, чтобы открыть оглавление.', 'Choose a body layer to browse its contents.');
      fragment.append(empty);
    }
    list.replaceChildren(fragment);
  }

  function syncContentsSelection() {
    const picked = new Set(Array.from(whole,key));
    for (const item of $('contents-list').querySelectorAll('.contents-item')) {
      item.setAttribute('aria-current', String(picked.has(item.dataset.structure) || item.dataset.structure === (selected ? key(selected) : '')));
    }
  }

  function setContentsOpen(open) {
    $('contents').dataset.open = String(open);
    $('contents-button').setAttribute('aria-expanded', String(open));
  }

  // Group only structures in the corresponding model layer.
  const organSets=[
    [/ventricle|atrium|atrial|papillary muscle|valve|heart|chorda[e]? tendine/i,'Сердце','Cor','Перекачивает кровь через лёгкие и остальные органы.'],
    [/hepatovenous|hepatic biliary|liver|hepatic duct/i,'Печень','Hepar','Перерабатывает питательные вещества и образует желчь.'],
    [/pancrea/i,'Поджелудочная железа','Pancreas','Вырабатывает пищеварительные ферменты и гормоны.'],
    [/lung|bronch/i,'Лёгкие и бронхи','Pulmones et bronchi','Бронхи проводят воздух к лёгким, где происходит газообмен.'],
    [/kidney|renal/i,'Почки','Renes','Фильтруют кровь и регулируют баланс воды и солей.'],
    [/stomach/i,'Желудок','Gaster','Перемешивает пищу и начинает переваривание белков.'],
    [/ileum|jejunum|duodenum/i,'Тонкая кишка','Intestinum tenue','Здесь всасывается основная часть питательных веществ.'],
    [/colon|caecum|rectum|appendix|taenia/i,'Толстая кишка','Intestinum crassum','Всасывает воду и участвует в формировании стула.'],
    [/trachea/i,'Трахея','Trachea','Проводит воздух от гортани к бронхам.'],
    [/spleen/i,'Селезёнка','Lien','Участвует в иммунном ответе и удалении старых эритроцитов.'],
    [/esophagus/i,'Пищевод','Oesophagus','Волны мышечных сокращений продвигают пищу в желудок.'],
    [/bladder(?!.*gall)/i,'Мочевой пузырь','Vesica urinaria','Накапливает мочу, поступающую из почек.'],
  ];
  const brainGroup=[null,'Головной мозг','Encephalon','Объединяет сенсорные сигналы и координирует движения.'];
  function organ(mesh) {
    const row=detail[key(mesh)];
    if(row?.layer==='brain')return brainGroup;
    if(row?.layer!=='organs'||/gallbladder/i.test(row.en))return null;
    return organSets.find(g=>g[0].test(row.en));
  }
  const whole=new Set();
  function clearWhole(){
    const prior=[...whole];whole.clear();
    for(const m of prior)paintHighlight(m);
  }
  $('whole').onclick=()=>{
    if(!selected||practiceLayer)return;
    if(whole.size){select(selected);return;}
    const g=organ(selected);
    if(!g)return;
    if(isolated)isolate(false);
    groups.get(detail[key(selected)].layer).traverse(m=>{
      if(m.isMesh&&organ(m)===g){whole.add(m);paintHighlight(m);}
    });
    $('structure-name').textContent=ru?g[1]:g[2];
    $('whole').textContent=t('К выбранной части','Selected part');
    $('details').hidden=true;
    focus();
  };
  function select(mesh) {
    clearWhole();
    const previous = selected;
    if (isolated) isolate(false);
    selected = mesh;
    paintHighlight(previous);
    paintHighlight(selected);
    $('selection').hidden = !selected || Boolean(practiceLayer);
    if (selected) {
      listSelection();
      $('structure-name').textContent = displayName(key(selected));
      const g=organ(selected);
      $('structure-latin').textContent=g?(ru?g[1]+' · ':'')+g[2]:'';
      $('structure-description').textContent=g&&ru?g[3]:'';
      $('whole').hidden=!g||!['brain','organs'].includes(detail[key(selected)]?.layer)||['Gaster','Trachea','Lien','Oesophagus','Vesica urinaria'].includes(g[2]);
      $('whole').textContent=t('Целиком','Whole');
      $('details').hidden = !embedded || (!detail[key(selected)] && !cardIds[key(selected)]);
    }
    $('structures').value = selected ? key(selected) : '';
    syncContentsSelection();
    render();
  }
  // Meshes receive separate materials on load, so a transient hover colour
  // cannot change a sibling structure or the source GLB. Keep the selected
  // answer stronger than hover feedback; click/drag state remains separate.
  function listSelection() {
    const row = Array.from($('contents-list').querySelectorAll('.contents-item')).find(el=>el.dataset.structure===key(selected));
    if(row) row.closest('details').open=true;
    row?.scrollIntoView({block:'nearest'});
  }
  function paintHighlight(mesh) {
    if (!mesh) return;
    // Draw the chosen structure after its neighbours, keeping its own depth
    // so a hidden organ remains legible even behind the ribs or lungs.
    if (mesh.name !== 'skin') {
      mesh.renderOrder = mesh === selected ? 1 : 0;
      mesh.onBeforeRender = mesh === selected ? renderer => renderer.clearDepth() : () => {};
    }
    const material = mesh.material;
    material.userData.originalColor ??= material.color.clone();
    material.color.copy(material.userData.originalColor);
    if (mesh === selected || whole.has(mesh)) {
      material.color.set('#009c99');
      material.emissive.set('#00cec2');
      material.emissiveIntensity = .42;
    } else if (mesh === hovered) {
      material.color.set('#f5a040');
      mesh.material.emissive.set(new Color('#ff932e'));
      mesh.material.emissiveIntensity = .24;
    } else {
      mesh.material.emissive.setRGB(0, 0, 0);
      mesh.material.emissiveIntensity = 1;
    }
  }
  function showLabel() {
    const label=$('part-name');
    const mesh=selected || hovered;
    label.hidden=!mesh || Boolean(practiceLayer);
    if(label.hidden)return;
    const center=new Box3().setFromObject(mesh).getCenter(new Vector3()).project(camera);
    if(Math.abs(center.x)>1||Math.abs(center.y)>1||Math.abs(center.z)>1){label.hidden=true;return;}
    label.textContent=displayName(key(mesh));
    label.style.left=Math.max(6,Math.min(stage.clientWidth-label.offsetWidth-6,(center.x+1)*stage.clientWidth/2+18))+'px';
    label.style.top=Math.max(stage.offsetTop+6,Math.min(innerHeight-label.offsetHeight-10,stage.offsetTop+(1-center.y)*stage.clientHeight/2-40))+'px';
  }
  function setHovered(mesh) {
    if (practiceLayer) mesh=null;
    if (mesh === hovered) return;
    const previous = hovered;
    hovered = mesh;
    paintHighlight(previous);
    paintHighlight(hovered);
    canvas.style.cursor = hovered ? 'pointer' : 'grab';
    render();
  }
  function focus() {
    if (!selected) return;
    const box = new Box3().setFromObject(selected);
    for(const part of whole)box.expandByObject(part);
    const dimensions = box.getSize(new Vector3());
    const radius = Math.max(dimensions.y, dimensions.x / Math.max(camera.aspect, .35), dimensions.z, .04);
    placeCamera(box.getCenter(new Vector3()), radius * 2.40);
    render();
  }
  function isolate(enabled) {
    isolated = enabled;
    for (const group of groups.values()) group.traverse((mesh) => {
      if (mesh.isMesh) mesh.visible = !isolated || mesh === selected || whole.has(mesh);
    });
    $('isolate').setAttribute('aria-pressed', String(isolated));
    $('isolate').textContent = isolated
      ? t('Показать слои', 'Show layers') : t('Изолировать', 'Isolate');
    render();
  }
  async function refresh() {
    const revision = ++layerRevision;
    const checked = [...active];
    if(headGuide())checked.push('skin');
    setHovered(null);
    const needsDownload = checked.some((layer) => !groups.has(layer));
    showProgress();
    if (needsDownload) {
      $('status').textContent = t('Загружаем модели…', 'Loading models…');
      $('status').hidden = false;
    }
    const results = await Promise.allSettled(checked.map(load));
    if (revision !== layerRevision) return;
    $('loading-panel').hidden=true;
    if (selected && [...groups].some(([layer, group]) =>
      !active.has(layer) && group.getObjectByName(key(selected)) === selected)) select(null);
    for (const [layer, group] of groups) group.visible = active.has(layer) || (layer==='skin' && headGuide());
    skinOpacity();
    if (!selected && result && round[index] && active.has(practiceLayer)) {
      select(answerModel(round[index][0]));
    }
    if (isolated) isolate(true);
    $('skin-opacity').disabled = !active.has('skin');
    $('status').hidden = checked.length > 0 && results.every((result) => result.status === 'fulfilled');
    if (!$('status').hidden) {
      $('status').textContent = checked.length
        ? t('Слой не загрузился. Повторите выбор в меню слоёв.', 'A layer could not load. Select it again from Layers.')
        : t('Выберите слои тела', 'Select body layers');
    }
    if (framePracticeLayer && (!practiceLayer || (active.has(practiceLayer) && groups.has(practiceLayer)))) {
      framePracticeLayer = false;
      reset();
    }
    updateChoices();
    updatePractice();
    render();
  }

  function setLayers(visible) {
    active.clear();
    for (const layer of visible) active.add(layer);
    for(const button of document.querySelectorAll('[data-layer]')){
      button.setAttribute('aria-pressed',String(active.has(button.dataset.layer)));
    }
    $('skin-control').hidden=!active.has('skin');
    refresh();
  }

  function startPractice(layer) {
    if (!practiceLayer) browseLayers = [...active];
    select(null);
    const next = Object.hasOwn(decks, layer) ? layer : '';
    const modeChanged = next !== practiceLayer;
    practiceLayer = next;
    setHovered(null);
    $('model-actions').hidden=Boolean(practiceLayer);
    if (modeChanged) framePracticeLayer = true;
    if(modeChanged && !practiceLayer)search.value='';
    mode.value = practiceLayer;
    $('practice').hidden = !practiceLayer;
    $('structures').closest('label').hidden = Boolean(practiceLayer);
    $('contents').hidden = Boolean(practiceLayer);
    $('contents-button').hidden = Boolean(practiceLayer);
    if (practiceLayer) {
      round = drawRound(practiceLayer,sex==='detail');
      index = score = 0;
      result = '';
    }
    if (modeChanged) setLayers(practiceLayer ? [practiceLayer] : browseLayers);
    updatePractice();
  }

  function updatePractice() {
    if (!practiceLayer) return;
    const question = round[index];
    const visible = active.has(practiceLayer);
    $('practice-progress').textContent = question
      ? t(`Вопрос ${index + 1} из ${round.length} · Верно: ${score}`, `Question ${index + 1} of ${round.length} · Correct: ${score}`)
      : t('Раунд завершён', 'Round complete');
    $('practice-prompt').textContent = question
      ? t(`Найди на модели: ${question[1]}`, `Find on the model: ${question[2]}`)
      : t(`Результат: ${score} из ${round.length}`, `Score: ${score} of ${round.length}`);
    $('practice-feedback').textContent = result || (question && !visible
      ? t('Открой нужный слой, чтобы ответить.', 'Show the question layer to answer.') : '');
    $('practice-show').hidden = !question || visible;
    $('practice-next').hidden = Boolean(question) && !result;
    $('practice-next').textContent = question ? t('Далее', 'Next') : t('Ещё раунд', 'Play again');
  }

  function answerModel(name) {
    const group = groups.get(practiceLayer);
    if(sex==='detail')return group?.getObjectByName(name.split(' ')[0]) ?? null;
    const target = name.replace('forearm','radius').replace('lower_leg','tibia');
    return [target, target + '_l', target + '_r']
      .map((id) => group?.getObjectByName(id)).find(Boolean) ?? null;
  }

  function answer(mesh) {
    const question = round[index];
    if (!question || result || !mesh) return;
    const group = groups.get(practiceLayer);
    if (!group || group.getObjectByName(key(mesh)) !== mesh) {
      $('practice-feedback').textContent = t('Нажми на орган или кость в нужном слое.', 'Tap an organ or bone in the question layer.');
      return;
    }
    if (sex==='detail' ? question[0].split(' ').includes(key(mesh)) : matches(question[0], mesh.userData.groupKey ?? key(mesh))) {
      score++;
      result = t('Верно!', 'Correct!');
      select(mesh);
    } else {
      result = t(`Ты выбрал: ${displayName(key(mesh))}. Ответ подсвечен.`, `You picked: ${displayName(key(mesh))}. The answer is highlighted.`);
      select(answerModel(question[0]));
    }
    updatePractice();
  }

  mode.disabled = false;
  mode.addEventListener('change', () => startPractice(mode.value));
  $('practice-show').addEventListener('click', () => setLayers([...active, practiceLayer]));
  $('practice-next').addEventListener('click', () => {
    if (index === round.length) { startPractice(practiceLayer); return; }
    select(null);
    index++;
    if (embedded && index === round.length) {
      window.parent.postMessage(`quiz-score:${practiceLayer}:${score}:${round.length}`, location.origin);
    }
    result = '';
    updatePractice();
  });

  function switchSource(next) {
    sex = next;
    setHovered(null);
    for (const layer of ['brain','face','peripheral']) {
      document.querySelector('[data-layer="'+layer+'"]').hidden = sex!=='detail';
      if(layer==='peripheral')document.querySelector('[data-layer="nerves"]').textContent=sex==='detail'?layers.nerves[0]:t('Нервы','Nerves');
    }
    search.value='';
    generation++;
    select(null);
    requests.clear();
    for (const group of groups.values()) dispose(group);
    groups.clear();progress.clear();
    updateChoices();
    reset();
  }
  $('body-model').addEventListener('change', () => {
    switchSource($('body-model').value);
    const keep=[...active].filter(l=>!['brain','face','peripheral'].includes(l));
    setLayers(keep.length?keep:['skeleton']);
  });
  const search = $('part-search');
  if (!ru) { search.placeholder = 'Search this layer'; search.ariaLabel = 'Search contents'; }
  search.addEventListener('input', updateContents);
  for (const button of document.querySelectorAll('[data-layer]')) {
    if (!ru) button.textContent = layers[button.dataset.layer][0];
    button.setAttribute('aria-pressed',String(active.has(button.dataset.layer)));
    button.addEventListener('click', () => {
      search.value = '';
      select(null);
      const layer=button.dataset.layer;
      const combine=$('combine').checked;
      const next=new Set(combine ? active : []);
      if(next.has(layer)) next.delete(layer); else next.add(layer);
      const frame=!combine || !active.size;
      setLayers([...next]);
      if(!frame)return;
      reset();
      if(sex==='detail') {
        load(layer).then(()=>{
          if(active.size!==1||!active.has(layer)||!groups.has(layer))return;
          reset();
        }).catch(()=>{});
      }
    });
  }
  $('combine').addEventListener('change',()=>{
    if(!$('combine').checked && active.size>1)setLayers([Array.from(active).at(-1)]);
  });
  $('contents-button').addEventListener('click', () => {
    setContentsOpen($('contents').dataset.open !== 'true');
  });
  $('contents-close').addEventListener('click', () => setContentsOpen(false));
  const narrow = matchMedia('(max-width: 760px), (max-height: 460px)');
  narrow.addEventListener('change', () => setContentsOpen(!narrow.matches));
  setContentsOpen(!narrow.matches);
  $('skin-opacity').addEventListener('input', skinOpacity);
  $('reset').addEventListener('click', reset);
  $('zoom-in').addEventListener('click', () => zoom(.8));
  $('zoom-out').addEventListener('click', () => zoom(1.25));
  function zoom(multiplier) {
    const relative = camera.position.clone().sub(controls.target);
    relative.setLength(Math.max(controls.minDistance, Math.min(controls.maxDistance, relative.length() * multiplier)));
    camera.position.copy(controls.target).add(relative);
    controls.update();
  }
  $('focus').addEventListener('click', focus);
  $('isolate').addEventListener('click', () => {
    if (selected) {
      isolate(!isolated);
      if (isolated) focus();
    }
  });
  $('clear').addEventListener('click', () => select(null));
  $('structures').addEventListener('change', () => {
    const name = $('structures').value;
    select(name ? body.getObjectByName(name) : null);
    if (selected) focus();
  });
  function preview(mesh) {
    // Draw one frame using the existing WebGL context, then restore the atlas.
    const group=new Scene();
    for (const light of scene.children) if(light.isLight) group.add(light.clone());
    const part=mesh.clone();
    mesh.updateWorldMatrix(true,false);
    mesh.matrixWorld.decompose(part.position,part.quaternion,part.scale);
    part.visible=true;
    part.material=mesh.material.clone();
    part.material.color.copy(mesh.material.userData.originalColor ?? mesh.material.color);
    part.material.emissive.set(0);
    part.material.opacity=1;
    part.material.transparent=false;
    part.material.depthTest=true;
    group.add(part);
    const box=new Box3().setFromObject(part);
    const size=box.getSize(new Vector3());
    const center=box.getCenter(new Vector3());
    const lens=camera.clone();
    const distance=Math.max(.004,size.length())*.6/Math.sin(lens.fov*Math.PI/360)/Math.min(1,lens.aspect);
    lens.near=distance/100;
    lens.far=distance*4;
    lens.position.copy(camera.position).sub(controls.target).normalize().multiplyScalar(distance).add(center);
    lens.lookAt(center);
    lens.updateProjectionMatrix();
    const pic=document.createElement('canvas');
    pic.width=pic.height=384;
    try{
      renderer.render(group,lens);
      const edge=Math.min(canvas.width,canvas.height);
      pic.getContext('2d').drawImage(canvas,(canvas.width-edge)/2,(canvas.height-edge)/2,edge,edge,0,0,384,384);
      return pic.toDataURL('image/png').split(',')[1];
    } finally {
      part.material.dispose();
      renderer.render(scene,camera);
    }
  }
  $('details').addEventListener('click', () => {
    if (!selected || !embedded || practiceLayer) return;
    const id=key(selected);
    const info=detail[id];
    const data={card:cardIds[id]??'',title:displayName(id),en:info?.en??'',layer:info?.layer??'',image:preview(selected)};
    window.parent.postMessage('quiz-anatomy:'+JSON.stringify(data),location.origin);
  });

  const ray = new Raycaster();
  const pointers = new Set();
  let press = null;
  const canvas = renderer.domElement;
  function pick(event) {
    const rect = canvas.getBoundingClientRect();
    ray.setFromCamera(new Vector2(
      (event.clientX - rect.left) / rect.width * 2 - 1,
      -(event.clientY - rect.top) / rect.height * 2 + 1,
    ), camera);
    const targets = [];
    for (const [layer, group] of groups) {
      if (!active.has(layer) || !group.visible || (layer === 'skin' && Number($('skin-opacity').value) < 75 &&
          active.size > 1 && !isolated)) continue;
      group.traverse((mesh) => {
        if (mesh.isMesh && mesh.visible) targets.push(mesh);
      });
    }
    return ray.intersectObjects(targets, false)[0]?.object ?? null;
  }
  canvas.addEventListener('pointerdown', (event) => {
    pointers.add(event.pointerId);
    press = pointers.size === 1 && event.button === 0 ? new Vector2(event.clientX, event.clientY) : null;
  });
  canvas.addEventListener('pointermove', (event) => {
    if (press?.distanceTo(new Vector2(event.clientX, event.clientY)) > 7) press = null;
    // Hover is mouse-only, and never runs during a drag/pinch gesture.
    if (event.pointerType === 'mouse' && pointers.size === 0) setHovered(pick(event));
  });
  canvas.addEventListener('pointerup', (event) => {
    pointers.delete(event.pointerId);
    if (!press || pointers.size || press.distanceTo(new Vector2(event.clientX, event.clientY)) > 7) {
      press = null;
      return;
    }
    press = null;
    const hit = pick(event);
    if (practiceLayer) answer(hit);
    else select(hit);
  });
  canvas.addEventListener('pointercancel', (event) => { pointers.delete(event.pointerId); press = null; });
  canvas.addEventListener('pointerleave', () => setHovered(null));

  fetch('./catalog.json').then((response) => {
    if (!response.ok) throw Error('Catalog unavailable');
    return response.json();
  }).then((data) => {
    catalog = new Map(data.catalog.map((item) => [item.key, item]));
    updateChoices();
  }).catch((error) => console.warn(error));
  const initialMode = params.get('practice');
  if (Object.hasOwn(decks, initialMode)) startPractice(initialMode);
  else refresh();
}
