// The contents tree of the 3D atlas, kept free of DOM and WebGL so that
// tree.test.mjs can check it against the shipped detail.json.
//
// A node is {key, title, layer, ids, children, size, parent}. A leaf is one
// anatomical structure (`ids` are its meshes, usually one); every other node
// is a selectable group whose `ids` are all the meshes below it, so choosing
// «Бедренная кость» highlights both femurs. `size` counts structures.
import { describe, layerText } from './descriptions.js';

// Organs assembled from several meshes. `re` is tested against the English
// mesh name; `parts` nest further sections; `vessels` picks the arteries and
// veins that the standard nomenclature names after the organ. The model has
// no explicit organ-to-vessel table, so that naming is the only link.
export const organs = [
  { la: 'Cor', ru: 'Сердце', re: /ventricle|atrium|atrial|papillary muscle|valve|heart|chorda[e]? tendine/i,
    desc: 'Сердце — полый мышечный орган в грудной клетке между лёгкими. Четыре камеры и клапаны обеспечивают ток крови в одном направлении: через лёгкие и по всему телу.',
    vessels: /coronary|cardiac vein|interventricular|conus|coronary sinus|vein of ventricle|ventricular branch/i,
    parts: [
      { la: 'Valvae cordis', ru: 'Клапаны сердца', re: /valve/i,
        desc: 'Клапаны сердца — митральный и трёхстворчатый между предсердиями и желудочками, аортальный и лёгочный на выходе из желудочков. Пропускают кровь только в одном направлении.' },
      { la: 'Musculi papillares', ru: 'Сосочковые мышцы', re: /papillary/i,
        desc: 'Сосочковые мышцы — выступы миокарда желудочков. Через сухожильные хорды удерживают створки предсердно-желудочковых клапанов, не давая им вывернуться в предсердие.' },
    ] },
  { la: 'Hepar', ru: 'Печень', re: /hepatovenous|hepatic biliary|liver|hepatic duct/i,
    desc: 'Печень — самая крупная железа тела, лежит под диафрагмой справа. Перерабатывает питательные вещества, обезвреживает токсины и образует жёлчь.',
    vessels: /hepatic|portal vein/i,
    parts: [
      { la: 'Segmenta hepatis', ru: 'Сегменты печени', re: /hepatovenous/i,
        desc: 'Сегменты печени — участки с собственным притоком крови и оттоком жёлчи. Деление на сегменты используют в хирургии печени.' },
      { la: 'Ductus biliferi', ru: 'Жёлчные протоки', re: /biliary|duct/i,
        desc: 'Жёлчные протоки печени — собирают жёлчь от участков печени и выводят её в общий печёночный проток.' },
    ] },
  { la: 'Pancreas', ru: 'Поджелудочная железа', re: /pancrea/i,
    desc: 'Поджелудочная железа — лежит позади желудка. Вырабатывает пищеварительные ферменты и гормоны инсулин и глюкагон.',
    vessels: /pancrea/i },
  { la: 'Pulmones et bronchi', ru: 'Лёгкие и бронхи', re: /lung|bronch/i,
    desc: 'Лёгкие — парные органы дыхания в грудной полости. Бронхи проводят воздух к альвеолам, где кровь получает кислород и отдаёт углекислый газ.',
    vessels: /pulmonary|bronchial|lingular|lobar|segmental/i, notVessels: /hepatic|portal|renal/i,
    parts: [
      { la: 'Arbor bronchialis', ru: 'Бронхиальное дерево', re: /bronch/i,
        desc: 'Бронхиальное дерево — главные бронхи и их ветви до сегментарных. Проводит воздух от трахеи к сегментам лёгких.' },
    ] },
  { la: 'Renes', ru: 'Почки', re: /kidney|renal/i,
    desc: 'Почки — парные органы в забрюшинном пространстве по сторонам от позвоночника. Фильтруют кровь, образуют мочу и регулируют баланс воды и солей.',
    vessels: /\brenal/i },
  { la: 'Gaster', ru: 'Желудок', re: /stomach/i,
    desc: 'Желудок — мешковидный отдел пищеварительного тракта между пищеводом и двенадцатиперстной кишкой. Перемешивает пищу и начинает переваривание белков.',
    vessels: /gastric|gastro-?epiploic/i },
  { la: 'Intestinum', ru: 'Кишечник',
    re: /ileum|jejunum|duodenum|colon|caecum|rectum|appendix|taenia|ileocecal|mesentery of small intestine/i,
    desc: 'Кишечник — отдел пищеварительного тракта от желудка до заднего прохода. В тонкой кишке завершается переваривание и всасываются питательные вещества, в толстой всасывается вода и формируется кал.',
    vessels: /mesenteric|colic|ileal|cecal|appendicular|sigmoid|rectal|pancreaticoduodenal|artery of colon/i,
    parts: [
      { la: 'Intestinum tenue', ru: 'Тонкая кишка', re: /ileum|jejunum|duodenum|mesentery of small intestine/i,
        desc: 'Тонкая кишка — самый длинный отдел пищеварительного тракта: двенадцатиперстная, тощая и подвздошная кишка. Здесь завершается переваривание и всасывается основная часть питательных веществ.',
        parts: [
          { la: 'Jejunum', ru: 'Тощая кишка', re: /jejunum/i,
            desc: 'Тощая кишка — средний отдел тонкой кишки. Здесь всасывается основная часть питательных веществ.' },
          { la: 'Ileum', ru: 'Подвздошная кишка', re: /ileum/i,
            desc: 'Подвздошная кишка — конечный отдел тонкой кишки. Всасывает витамин B12 и жёлчные кислоты и впадает в слепую кишку.' },
        ] },
      { la: 'Intestinum crassum', ru: 'Толстая кишка', re: /./,
        desc: 'Толстая кишка — конечный отдел пищеварительного тракта: слепая кишка с аппендиксом, ободочная и прямая кишка. Всасывает воду и соли и формирует каловые массы.',
        parts: [
          { la: 'Colon', ru: 'Ободочная кишка', re: /colon|taenia/i,
            desc: 'Ободочная кишка — основная часть толстой кишки: восходящая, поперечная, нисходящая и сигмовидная. Всасывает воду и соли.' },
        ] },
    ] },
  { la: 'Trachea', ru: 'Трахея', re: /trachea/i,
    desc: 'Трахея — трубка из хрящевых полуколец от гортани до главных бронхов. Проводит воздух к лёгким.' },
  { la: 'Lien', ru: 'Селезёнка', re: /spleen/i,
    desc: 'Селезёнка — орган в левом подреберье. Фильтрует кровь, разрушает старые эритроциты и участвует в иммунной защите.',
    vessels: /splenic/i },
  { la: 'Oesophagus', ru: 'Пищевод', re: /esophagus/i,
    desc: 'Пищевод — мышечная трубка от глотки до желудка. Волны сокращений продвигают по ней пищу.',
    vessels: /o?esophageal/i },
  { la: 'Vesica urinaria', ru: 'Мочевой пузырь', re: /bladder(?!.*gall)/i,
    desc: 'Мочевой пузырь — полый мышечный орган в малом тазу. Накапливает мочу и выводит её через мочеиспускательный канал.' },
];
const brain = { la: 'Encephalon', ru: 'Головной мозг',
  desc: 'Головной мозг — центральный орган нервной системы в полости черепа. Обрабатывает сигналы органов чувств, управляет движениями и обеспечивает память, речь и мышление.',
  vessels: /cerebral|cerebellar|basilar|communicating artery|choroidal|callos|pontine|thalamo|sulcus|frontobasal|prefrontal|parietal artery|temporal artery|occipital artery|splenial|internal carotid|vertebral artery/i };

/// The organ a detailed-model mesh belongs to, if any.
export function organOf(item) {
  if (!item.fine) return null;
  if (item.layer === 'brain') return brain;
  if (item.layer !== 'organs' || /gallbladder/i.test(item.en)) return null;
  return organs.find((organ) => organ.re.test(item.en)) ?? null;
}

/// Arteries and veins named after the organ: [[id, row], ...] from detail.json.
export function vesselsOf(spec, detail) {
  if (!spec?.vessels) return [];
  return Object.entries(detail).filter(([, row]) =>
    (row.layer === 'arteries' || row.layer === 'veins') &&
    spec.vessels.test(row.en) && !spec.notVessels?.test(row.en));
}

// Regional sections: [ru, en, description]. Without a description the
// section gets the general sentence of its layer.
const R = {
  teeth: ['Зубы', 'Teeth', 'Зубы — у взрослого их 32: резцы откусывают пищу, клыки удерживают и разрывают, премоляры и моляры перетирают.'],
  spine: ['Позвоночник', 'Spine', 'Позвоночник — осевая опора тела: 7 шейных, 12 грудных и 5 поясничных позвонков, крестец и копчик. Защищает спинной мозг; межпозвоночные диски делают его гибким.'],
  ribs: ['Грудная клетка', 'Rib cage', 'Грудная клетка — двенадцать пар рёбер, грудина и грудные позвонки. Защищает сердце и лёгкие и участвует в дыхании.'],
  hand: ['Кисть', 'Hand', 'Кисть — 27 костей: восемь костей запястья, пять пястных и четырнадцать фаланг пальцев.'],
  arm: ['Плечевой пояс и рука', 'Shoulder girdle and arm', 'Плечевой пояс (ключица и лопатка) соединяет руку с туловищем. Свободная часть руки — плечевая, лучевая и локтевая кости.'],
  foot: ['Стопа', 'Foot', 'Стопа — 26 костей: семь костей предплюсны, пять плюсневых и четырнадцать фаланг пальцев. Образуют своды, смягчающие толчки при ходьбе.'],
  leg: ['Таз и нога', 'Pelvis and leg', 'Тазовые кости соединяют ноги с позвоночником. Свободная часть ноги — бедренная кость, надколенник, большеберцовая и малоберцовая кости.'],
  larynx: ['Гортань', 'Larynx', 'Гортань — отдел дыхательных путей между глоткой и трахеей. Её остов образуют хрящи: щитовидный, перстневидный и парные черпаловидные; здесь образуется голос.'],
  neck: ['Шея', 'Neck', 'Подъязычная кость и другие опорные структуры шеи.'],
  skull: ['Череп и лицо', 'Skull and face', 'Череп — костный остов головы. Мозговой отдел защищает головной мозг, лицевой образует глазницы, полость носа и челюсти.'],
  otherBones: ['Другие структуры', 'Other structures'],
  otherOrgans: ['Другие органы и их части', 'Other organs and parts'],
  orbit: ['Глазница', 'Orbit', 'Нервы глазницы: зрительный нерв и ветви глазного, глазодвигательного и блокового нервов. Обеспечивают зрение, движения глаза и чувствительность.'],
  head: ['Голова и шея', 'Head and neck'],
  upper: ['Верхняя конечность', 'Upper limb'],
  lower: ['Нижняя конечность', 'Lower limb'],
  trunk: ['Туловище', 'Trunk'],
  other: ['Остальные структуры', 'Other structures'],
  skin: [null, null, layerText.skin],
  face: [null, null, 'Наружные структуры лица: глаз со слёзным аппаратом, хрящи носа, губы, язык и слюнные железы.'],
};

function region(layer, raw) {
  if (layer === 'skeleton') {
    if (/tooth|teeth|incisor|canine|molar/.test(raw)) return R.teeth;
    if (/vertebra|atlas|axis|sacrum|coccyx|spine/.test(raw)) return R.spine;
    if (/rib|sternum|manubrium|costal|xiphoid/.test(raw)) return R.ribs;
    if (/thumb|finger|hand|carpal|capitate|trapez|hamate|pisiform|lunate|scaphoid|triquetr/.test(raw)) return R.hand;
    if (/clavicle|scapula|forearm|humerus|radius|ulna/.test(raw)) return R.arm;
    if (/foot|tars|toe|talus|cuboid|calcaneus|cuneiform bone/.test(raw)) return R.foot;
    if (/femur|tibia|fibula|patella|hip bone|pelvis|leg/.test(raw)) return R.leg;
    // «Шея» and «Гортань» stay separate branches: the larynx is easier to
    // find on its own than inside a combined neck section.
    if (/larynx|thyroid cartilage|cricoid|arytenoid|epiglott/.test(raw)) return R.larynx;
    if (/cartilage|hyoid|cervic/.test(raw)) return R.neck;
    if (/skull|cranium|mandible|face|orbit|nasal|ethmoid|frontal|lacrimal|maxilla|occipital|palatine|parietal|sphenoid|temporal|vomer|zygomatic/.test(raw)) return R.skull;
    return R.otherBones;
  }
  if (layer === 'organs') return R.otherOrgans;
  if (layer === 'nerves') return R.orbit;
  if (['muscles', 'arteries', 'veins', 'peripheral'].includes(layer)) {
    if (/head of|caput/.test(raw) && /biceps brachii|triceps|pronator/.test(raw)) return R.upper;
    if (/brain|cerebr|carotid|jugular|face|facial|neck|cervic|masseter|temporalis|eye|tongue|lingual|labial|occipital|hyoid|nasal|auricular|ophthalm|orbital|retinal|mandibul|maxillar|mental |thyroid|scalene|crani|pterygoid/.test(raw)) return R.head;
    if (/arm|hand|wrist|finger|thumb|radial|ulnar|palmar|brachi|axill|carpi|pollicis|deltoid|cubital|cephalic vein|scapular/.test(raw)) return R.upper;
    if (/leg|thigh|calf|foot|glute|femor|patell|tibi|fibul|popliteal|saphen|plantar|pedis|toe|halluc|vastus|soleus|gastrocnem|genicular|sciatic/.test(raw)) return R.lower;
    if (/thorac|abdomin|costal|pectoral|hepatic|gastric|renal|pulmon|bronch|coronar|aorta|intercostal/.test(raw)) return R.trunk;
    return R.other;
  }
  return R[layer] ?? null;
}

const left = /(^|[\s·])(левая|левый|левое|левые|слева|left)(?=\s|$)/i;
const right = /(^|[\s·])(правая|правый|правое|правые|справа|right)(?=\s|$)/i;
/// 'left', 'right' or null for a display label in either language.
export const sideOf = (label) => left.test(label) ? 'left' : right.test(label) ? 'right' : null;
/// The label shared by both sides: «Бедренная кость · слева» → «Бедренная кость».
export const baseOf = (label) => label
  .replace(/^(левая|левый|левое|левые|правая|правый|правое|правые)\s+/i, '')
  .replace(/\s*·?\s*(слева|справа|левая|левый|левое|левые|правая|правый|правое|правые)\s*$/i, '')
  .replace(/\b(left|right)\b/gi, '').replace(/\s{2,}/g, ' ').trim();
export const sentence = (text) => text && text[0].toUpperCase() + text.slice(1);
const vertebra = (label) => label
  .replace(/грудной позвонок\s*№?\s*[TCL]?(\d+)/i, 'T$1')
  .replace(/шейный позвонок\s*№?\s*[TCL]?(\d+)/i, 'C$1')
  .replace(/поясничный позвонок\s*№?\s*[TCL]?(\d+)/i, 'L$1');

/// Builds the tree for `items` = [{id, layer, en, label, fine}], where `label`
/// is the name shown to the reader, `en` the English anatomical name and
/// `fine` marks meshes of the detailed model. Layers keep their given order.
export function buildTree(items, { ru = true, compare = (a, b) => a.localeCompare(b), layerTitle = (layer) => layer } = {}) {
  const t = (russian, english) => ru ? russian : english;
  const side = { left: t('Слева', 'Left'), right: t('Справа', 'Right') };
  const group = (key, title, layer, children, extra) => {
    const node = { key, title, layer, children, ids: children.flatMap((child) => child.ids),
      size: children.reduce((sum, child) => sum + child.size, 0), ...extra };
    for (const child of children) child.parent = node;
    return node;
  };
  // One anatomical structure: meshes that share a label are fragments of it.
  const leaf = (members, title) => ({
    key: members[0].id, title, label: members[0].label, layer: members[0].layer, en: members[0].en,
    ids: members.map((item) => item.id), children: [], size: 1,
  });
  const bucket = (list, keyOf) => {
    const map = new Map();
    for (const entry of list) {
      const key = keyOf(entry);
      if (!map.has(key)) map.set(key, []);
      map.get(key).push(entry);
    }
    return [...map];
  };

  // Structures of one section. A left/right pair becomes one node with the
  // two sides below it, and «Дельтовидная мышца · …» parts gather under the
  // muscle. `skip` is a heading already shown above, such as «Сердце».
  function pairs(list, prefix, skip) {
    const sorted = [...list].sort((a, b) => compare(a.label, b.label));
    const bases = bucket(bucket(sorted, (item) => item.label), ([label]) => {
      const base = sideOf(label) ? sentence(baseOf(label)) : label;
      return skip && base.startsWith(skip + ' · ') ? base.slice(skip.length + 3) : base;
    }).map(([base, structures]) => {
      const sides = structures.map(([label]) => sideOf(label));
      const paired = structures.length > 1 && sides.includes('left') && sides.includes('right');
      return { base, paired, structures };
    });
    const cut = (label, head) => head && label.startsWith(head + ' · ') ? sentence(label.slice(head.length + 3)) : label;
    const node = ({ base, paired, structures }, title, head) => paired
      ? group(`${prefix}/${base}`, title, structures[0][1][0].layer,
        structures.map(([label, members]) => leaf(members, side[sideOf(label)] ?? label)),
        { en: structures[0][1][0].en })
      : structures.map(([label, members]) => leaf(members, vertebra(
        structures.length > 1 || sideOf(label) ? cut(cut(label, skip), head) : title)));
    return bucket(bases, ({ base }) => base.includes(' · ') ? base.split(' · ')[0] : '').flatMap(([head, entries]) => {
      if (!head || entries.length < 2) return entries.flatMap((entry) => node(entry, entry.base));
      return group(`${prefix}/${head}`, head, entries[0].structures[0][1][0].layer,
        entries.flatMap((entry) => node(entry, cut(entry.base, head), head)),
        { en: entries[0].structures[0][1][0].en });
    }).sort((a, b) => compare(a.title, b.title));
  }
  function sections(list, parts, prefix, skip) {
    const rest = [...list];
    const nodes = [];
    for (const part of parts ?? []) {
      const own = rest.filter((item) => part.re.test(item.en));
      if (!own.length) continue;
      for (const item of own) rest.splice(rest.indexOf(item), 1);
      const key = `${prefix}/${part.la}`;
      nodes.push(group(key, t(part.ru, part.la), own[0].layer, sections(own, part.parts, key, skip), { spec: part }));
    }
    return [...nodes, ...pairs(rest, prefix, skip)];
  }

  const byLayer = new Map();
  for (const item of items) {
    if (!byLayer.has(item.layer)) byLayer.set(item.layer, new Map());
    const clusters = byLayer.get(item.layer);
    const organ = organOf(item);
    const place = organ ?? region(item.layer, (item.fine ? item.en : item.id).toLowerCase()) ?? [];
    const name = organ ? organ.la : place[1] ?? item.layer;
    if (!clusters.has(name)) clusters.set(name, { organ, place, list: [] });
    clusters.get(name).list.push(item);
  }
  return [...byLayer].map(([layer, clusters]) => ({
    layer,
    nodes: [...clusters].map(([name, { organ, place, list }]) => {
      const key = `${layer}/${name}`;
      return group(key, organ ? t(organ.ru, organ.la) : place[0] ? t(place[0], place[1]) : layerTitle(layer),
        layer, sections(list, organ?.parts, key, organ?.ru), organ ? { spec: organ, organ: true } : { text: place[2] });
    }),
  }));
}

/// The description shown for a node: {text, specific}. `specific` is false
/// when only the general sentence of the layer applies.
export function describeNode(node) {
  if (node.spec) return { text: node.spec.desc, specific: true };
  if (node.en) return describe(node.en, node.layer);
  if (node.text) return { text: node.text, specific: true };
  return { text: `Раздел «${node.title}». ${layerText[node.layer] ?? ''}`.trim(), specific: false };
}

/// Every node of a tree, parents before children.
export function* walk(tree) {
  const visit = function* (node) { yield node; for (const child of node.children) yield* visit(child); };
  for (const layer of tree) for (const node of layer.nodes) yield* visit(node);
}

const norm = (text) => text.toLowerCase().replaceAll('ё', 'е');
/// Keeps the nodes whose own name, or a name above or below them, has `query`.
export function filterTree(tree, query) {
  const q = norm(query.trim());
  if (!q) return tree;
  const keep = (node) => {
    if (norm(`${node.title} ${node.label ?? ''} ${node.spec ? node.spec.ru + ' ' + node.spec.la : ''}`).includes(q)) return node;
    const children = node.children.map(keep).filter(Boolean);
    return children.length ? { ...node, children } : null;
  };
  return tree.map(({ layer, nodes }) => ({ layer, nodes: nodes.map(keep).filter(Boolean) }))
    .filter(({ nodes }) => nodes.length);
}

