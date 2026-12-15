// Original teaching diagram. Coordinates in millimetres on the detailed
// body. The paths and exaggerated diameters are schematic, not segmentations.
// Reference for branching: OpenStax A&P 2e, 13.4, The Peripheral Nervous System.
import {CatmullRomCurve3, TubeGeometry, Vector3} from 'three';
import {Document,NodeIO} from '@gltf-transform/core';
import {readFile,writeFile} from 'node:fs/promises';

const root=new URL('../../web/assets/anatomy/',import.meta.url);
const file=new URL('detail.json',root);
const data=JSON.parse(await readFile(file));
const doc=new Document(),scene=doc.createScene(),buffer=doc.createBuffer();
function path(id,en,ru,points,width,side=0){
  const name='diagram_'+id+(side===1?'_l':side===-1?'_r':'');
  const curve=new CatmullRomCurve3(points.map(([x,y,z])=>new Vector3(x*(side||1),y,z).multiplyScalar(.001)));
  const geo=new TubeGeometry(curve,points.length*6,width*.001,10,false);
  const acc=(type,array)=>doc.createAccessor().setType(type).setArray(array).setBuffer(buffer);
  const p=doc.createPrimitive().setIndices(acc('SCALAR',geo.index.array));
  for(const attr of ['position','normal'])p.setAttribute(attr.toUpperCase(),acc('VEC3',geo.attributes[attr].array));
  scene.addChild(doc.createNode(name).setMesh(doc.createMesh(name).addPrimitive(p)));
  data[name]={layer:'peripheral',en:(side===1?'Left ':side===-1?'Right ':'')+en,
    ru:ru+(side===1?' · слева':side===-1?' · справа':'')};
}
path('cord','Spinal cord','Спинной мозг',[[0,1460,-49],[0,1375,-48],[0,1230,-71],[0,1110,-65],[0,1035,-43]],5);
for(const s of [1,-1]){
  const branch=(id,en,ru,pts,w=2.6)=>path(id,en,ru,pts,w,s);
  for(let i=0;i<5;i++)branch('brachial'+i,'Brachial plexus '+['C5','C6','C7','C8','T1'][i],'Плечевое сплетение · '+['C5','C6','C7','C8','T1'][i],
    [[0,1410-i*18,-48],[32,1400-i*17,-30],[85,1348-i*9,3],[133,1300,-4]],1.8);
  const arm=[133,1300,-4],leg=[72,403,-68];
  branch('median','Median nerve','Срединный нерв',[arm,[165,1180,7],[210,1040,12],[240,925,21],[255,811,27],[261,750,31]]);
  branch('ulnar','Ulnar nerve','Локтевой нерв',[arm,[163,1170,-16],[194,1042,-49],[212,978,-8],[235,805,20],[243,740,26]]);
  branch('radial','Radial nerve','Лучевой нерв',[arm,[171,1220,-43],[207,1130,-45],[235,1040,-12],[256,937,2],[277,821,2]]);
  branch('axillary','Axillary nerve','Подмышечный нерв',[arm,[147,1290,-37],[178,1285,-52],[194,1279,-25]]);
  branch('musculocutaneous','Musculocutaneous nerve','Мышечно-кожный нерв',[arm,[184,1212,13],[221,1105,16],[235,1039,10]]);
  for(let i=0;i<3;i++)branch('lumbar'+i,'Lumbar plexus L'+(i+2),'Поясничное сплетение · L'+(i+2),
    [[0,1015-i*34,-43],[30,1008-i*34,-25],[55,921,-12]],2);
  branch('femoral','Femoral nerve','Бедренный нерв',[[55,921,-12],[81,840,26],[88,755,48],[85,665,49]],3.7);
  branch('saphenous','Saphenous nerve','Подкожный нерв ноги',[[85,665,49],[63,565,34],[39,394,-6],[43,234,6],[50,15,-13]],2);
  branch('obturator','Obturator nerve','Запирательный нерв',[[55,921,-12],[39,862,-6],[42,765,16],[54,671,14]],2.5);
  for(let i=0;i<4;i++)branch('sacral'+i,'Sacral plexus '+['L5','S1','S2','S3'][i],'Крестцовое сплетение · '+['L5','S1','S2','S3'][i],
    [[0,918-i*26,-60],[32,905-i*25,-46],[67,809,-66]],2);
  branch('sciatic','Sciatic nerve','Седалищный нерв',[[67,809,-66],[87,761,-77],[90,626,-70],[80,484,-64],leg],4.5);
  branch('tibial','Tibial nerve','Большеберцовый нерв',[leg,[70,317,-60],[74,162,-51],[62,7,-45],[62,-35,3],[72,-54,63]],3);
  branch('fibular','Common fibular nerve','Общий малоберцовый нерв',[leg,[103,371,-60],[116,329,-38],[110,302,-17]],3);
  branch('deep','Deep fibular nerve','Глубокий малоберцовый нерв',[[110,302,-17],[94,227,-9],[82,2,3],[96,-30,65]],2);
  branch('superficial','Superficial fibular nerve','Поверхностный малоберцовый нерв',[[110,302,-17],[115,230,-18],[111,86,-11],[100,-3,1],[115,-37,57]],2);
}
await writeFile(new URL('detail-peripheral.glb',root),await new NodeIO().writeBinary(doc));
await writeFile(file,JSON.stringify(data)+'\n');
