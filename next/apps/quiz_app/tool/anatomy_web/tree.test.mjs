// Checks the contents tree and the descriptions against the shipped model
// metadata. Run with `npm test` (or `node tree.test.mjs`).
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { baseOf, buildTree, describeNode, filterTree, organs, sideOf, vesselsOf, walk } from './tree.js';

const assets = new URL('../../web/assets/anatomy/', import.meta.url);
const detail = JSON.parse(await readFile(new URL('detail.json', assets)));
const { inventory } = JSON.parse(await readFile(new URL('catalog.json', assets)));
const items = Object.entries(detail).map(([id, row]) => ({ id, layer: row.layer, en: row.en, label: row.ru, fine: true }));
const tree = buildTree(items);
const all = [...walk(tree)];
const find = (title, layer) => all.find((node) => node.title === title && (!layer || node.layer === layer));
const titles = (node) => node.children.map((child) => child.title);

// Selecting a section selects every mesh below it; a side selects only its own.
const femur = find('Бедренная кость');
assert.deepEqual(titles(femur), ['Слева', 'Справа']);
assert.deepEqual(femur.ids.map((id) => detail[id].en).sort(), ['Left femur', 'Right femur']);
assert.deepEqual(femur.children.map((side) => side.ids.length), [1, 1]);
for (const node of all) {
  if (node.children.length) assert.deepEqual(node.ids, node.children.flatMap((child) => child.ids), node.key);
}
// Every mesh belongs to exactly one structure, and node keys are unique.
const leaves = all.filter((node) => !node.children.length);
assert.deepEqual(leaves.flatMap((leaf) => leaf.ids).sort(), Object.keys(detail).sort());
assert.equal(new Set(all.map((node) => node.key)).size, all.length);
// Fragments of one structure share a row instead of repeating its name.
assert.equal(find('Дистальная часть тощей кишки').ids.length, 10);

// The intestine is sectioned like the other organs, from the meshes that exist.
const gut = find('Кишечник');
assert.ok(gut.organ);
assert.deepEqual(titles(gut), ['Тонкая кишка', 'Толстая кишка']);
assert.deepEqual(titles(gut.children[0]),
  ['Тощая кишка', 'Подвздошная кишка', 'Брыжейка тонкой кишки', 'Двенадцатиперстная кишка']);
assert.deepEqual(titles(find('Тощая кишка')),
  ['Дистальная часть тощей кишки', 'Проксимальная часть тощей кишки', 'Средняя часть тощей кишки']);
assert.deepEqual(titles(gut.children[1]),
  ['Ободочная кишка', 'Брыжейка аппендикса', 'Илеоцекальный переход', 'Прямая кишка', 'Червеобразный отросток']);
assert.ok(titles(find('Ободочная кишка')).includes('Поперечная ободочная кишка'));
// The model has no caecum or sigmoid colon mesh, so the tree lists neither.
assert.ok(!all.some((node) => /^(слепая|сигмовидная) кишка/i.test(node.title)));

// A muscle comes first, then its parts, then the sides.
const deltoid = find('Дельтовидная мышца');
assert.deepEqual(titles(deltoid), ['Акромиальная часть', 'Ключичная часть', 'Остистая часть']);
assert.deepEqual(titles(deltoid.children[0]), ['Слева', 'Справа']);
assert.equal(deltoid.ids.length, 6);

// Vessels come from anatomical names only.
const organ = (ru) => organs.find((spec) => spec.ru === ru);
assert.ok(vesselsOf(organ('Сердце'), detail).length > 50);
assert.ok(vesselsOf(organ('Почки'), detail).every(([, row]) => /renal/i.test(row.en) && !/suprarenal/i.test(row.en)));
assert.ok(vesselsOf(organ('Лёгкие и бронхи'), detail).every(([, row]) => !/hepatic|portal|renal/i.test(row.en)));
assert.deepEqual(vesselsOf(organ('Трахея'), detail), []);

// Every node has a description. These are the exact numbers for the detailed
// model; a rule or label change that moves them should be a conscious one.
const coverage = (nodes) => {
  const count = { specific: 0, general: 0, names: new Set() };
  for (const node of nodes) {
    const { text, specific } = describeNode(node);
    assert.ok(text.length > 20, node.key);
    count[specific ? 'specific' : 'general']++;
    if (!specific) count.names.add(node.en ? node.en.replace(/\b(left|right) /i, '').toLowerCase() : node.key);
  }
  return count;
};
const structures = coverage(leaves);
const sections = coverage(all.filter((node) => node.children.length));
assert.deepEqual([structures.specific, structures.general], [1694, 6]);
assert.deepEqual([sections.specific, sections.general], [707, 21]);
assert.deepEqual([...structures.names].sort(),
  ['arcuate artery', 'distal perforating artery', 'marginal vein', 'set of perforating arteries']);

// The simpler male and female models use the same tree and descriptions.
const simple = {};
for (const sex of ['male', 'female']) {
  const nodes = [...walk(buildTree(Object.entries(inventory[sex]).flatMap(([layer, ids]) => ids.map((id) => ({
    id, layer, en: id, fine: false, label: id.replace(/_l$/, ' · слева').replace(/_r$/, ' · справа'),
  })))))];
  for (const node of nodes) assert.ok(describeNode(node).text.length > 20, `${sex} ${node.key}`);
  simple[sex] = nodes.filter((node) => !describeNode(node).specific).map((node) => node.key);
}

assert.equal(sideOf('Бедренная кость · слева'), 'left');
assert.equal(sideOf('Правая плечевая кость'), 'right');
assert.equal(sideOf('Грудина'), null);
assert.equal(baseOf('Бедренная кость · справа'), 'Бедренная кость');
assert.equal(baseOf('Левая дистальная фаланга II пальца стопы'), 'дистальная фаланга II пальца стопы');

// Search keeps a matching section whole and drops the rest.
const found = [...walk(filterTree(tree, 'бедренная кость'))].map((node) => node.title);
assert.deepEqual(found, ['Таз и нога', 'Бедренная кость', 'Слева', 'Справа']);
assert.equal(filterTree(tree, '  '), tree);

console.log(`tree ok: ${all.length} rows, ${leaves.length} structures; descriptions: ` +
  `structures ${structures.specific} specific + ${structures.general} general, ` +
  `sections ${sections.specific} specific + ${sections.general} general`);
if (process.argv.includes('--simple')) console.log(simple);
