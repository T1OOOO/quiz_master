import assert from 'node:assert/strict';
import {readFile} from 'node:fs/promises';
import {NodeIO} from '@gltf-transform/core';
import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
import {MeshoptDecoder} from 'meshoptimizer';
import {translate} from './body-labels.mjs';

const directory=new URL('../../web/assets/anatomy/', import.meta.url);
const read=name=>readFile(new URL(name,directory));
const names=JSON.parse(await read('detail.json'));
const cards=JSON.parse(await readFile(new URL('../../assets/quizipedia/organ_atlas.json',import.meta.url))).organs;
const translations=Object.fromEntries(cards.map(row=>[row.name_en.toLowerCase(),row]));
const layers=['peripheral','skeleton','muscles','organs','face','brain','nerves','skin','arteries','veins'];
const seen=new Set();
await MeshoptDecoder.ready;
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({'meshopt.decoder':MeshoptDecoder});
for(const layer of layers){
  const doc=await io.readBinary(await read('detail-'+layer+'.glb'));
  const nodes=doc.getRoot().listNodes().filter(n=>n.getMesh());
  assert.ok(nodes.length);
  for(const node of nodes){
    const id=node.getName();
    assert.ok(!seen.has(id),id);
    seen.add(id);
    const row=names[id];
    assert.equal(row.layer,layer,id);
    if(layer!=='peripheral')assert.equal(translate(row.en,translations).ru,row.ru,id);
    assert.match(row.ru,/[а-яё]/iu);
    for(const prim of node.getMesh().listPrimitives()){
      const position=prim.getAttribute('POSITION');
      assert.ok(position.getCount()>2);
      assert.ok(position.getArray().every(Number.isFinite));
      assert.ok(prim.getIndices().getArray().every(index=>index<position.getCount()));
    }
  }
}
assert.equal(seen.size,Object.keys(names).length);
const spine=Object.values(names).filter(row=>/^(Atlas|Axis|.* (cervical|thoracic|lumbar) vertebra)$/.test(row.en) && !row.en.includes('disk'));
assert.equal(spine.length,24);
for(const [part,count] of [['C',7],['T',12],['L',5]]){
  for(let i=1;i<=count;i++)assert.equal(spine.filter(row=>row.ru.endsWith(part+i)).length,1);
}
for(const [name,layer] of Object.entries({'Left lung':'organs','Right lung':'organs','Corpus callosum':'brain','Left optic nerve':'nerves','External ear':'face','Skin':'skin'})){
  assert.ok(Object.values(names).some(r=>r.en===name && r.layer===layer),name);
}
console.log('Verified layers, meshes, labels and vertebrae',seen.size);
import {detailedDecks,drawRound} from './practice.js';
for(const [layer,questions] of Object.entries(detailedDecks)){
  for(const [answer] of questions)for(const id of answer.split(' '))assert.equal(names[id].layer,layer);
  assert.equal(new Set(drawRound(layer,true).map(q=>q[0])).size,6);
}
assert.equal(names.FJ2554.layer,'face');
