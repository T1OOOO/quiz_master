// Generate CC BY 4.0 BodyParts3D layers from the LSDB Archive 4.0 IS-A OBJ
// files. The source directory also contains isa_element_parts.txt and
// partof_element_parts.txt. See README.md for sources and coordinates.
import {readFile, readdir, writeFile} from 'node:fs/promises';
import {join} from 'node:path';
import {Document, NodeIO, getBounds} from '@gltf-transform/core';
import {copyToDocument, meshopt, unpartition} from '@gltf-transform/functions';
import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
import {MeshoptDecoder, MeshoptEncoder} from 'meshoptimizer';
import {translate} from './body-labels.mjs';

const source=process.argv[2];
const output='../../web/assets/anatomy';
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({'meshopt.decoder':MeshoptDecoder,'meshopt.encoder':MeshoptEncoder});
await Promise.all([MeshoptEncoder.ready,MeshoptDecoder.ready]);
const ids={};
for(const filename of ['isa_element_parts','partof_element_parts']){
  for(const row of (await readFile(join(source, filename+'.txt'),'utf8')).split(/\r?\n/).slice(1)){
    const [,name,id]=row.split('\t');
    if(id)(ids[name]??=new Set()).add(id);
  }
}
const layers=new Map();
const set=(name, ...parts)=>{for(const key of parts)for(const id of ids[key]??[])layers.set(id,name);};
set('organs','heart','liver','pancreas','spleen','thyroid gland','urinary bladder','left kidney','right kidney','left adrenal gland','right adrenal gland','left ureter','right ureter','trachea','esophagus','gallbladder','duodenum','small intestine','large intestine','stomach','left lung','right lung','appendix','larynx','pharynx','tongue');
set('face','left eyeball','right eyeball','nose','mouth','tooth','gingiva of upper jaw','gingiva of lower jaw');
set('arteries','artery','segment of arterial tree organ');
set('veins','vein','segment of venous tree organ');
set('brain','brain');
set('nerves','nerve','cranial nerve','spinal cord');
set('muscles','muscle organ','tendon','zone of muscle organ','head of muscle organ','diaphragm');
set('skeleton','bone organ','cartilage organ','tooth');
set('skin','skin');
const files=(await readdir(source)).filter(f=>/^FJ\d+M?\.obj$/.test(f)).sort();
// Sample the front surface of the nose at quarter-millimetre intervals.
// The source cartilage pierces the skin near the tip. Taper only the
// anterior part, keeping the posterior attachments and bony bridge intact.
async function nasalSurface(){
  const grid=new Map(), vertices=[];
  const code=(x,z)=>x*10000+z;
  for(const line of (await readFile(join(source,'FJ2810.obj'),'utf8')).split('\n')){
    if(line.startsWith('v ')){
      const [x,y,z]=line.trim().split(/\s+/).slice(1).map(Number);
      vertices.push([x*4,z*4,-y]);
    }
    if(!line.startsWith('f '))continue;
    const [a,b,c]=line.trim().split(/\s+/).slice(1).map(v=>vertices[parseInt(v,10)-1]);
    if(!a||!b||!c||a[1]<5750||a[1]>6270||Math.abs(a[0])>160||a[2]<145)continue;
    const det=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1]);
    if(!det)continue;
    for(let x=Math.ceil(Math.min(a[0],b[0],c[0]));x<=Math.max(a[0],b[0],c[0]);x++){
      for(let z=Math.ceil(Math.min(a[1],b[1],c[1]));z<=Math.max(a[1],b[1],c[1]);z++){
        const u=((b[1]-c[1])*(x-c[0])+(c[0]-b[0])*(z-c[1]))/det;
        const v=((c[1]-a[1])*(x-c[0])+(a[0]-c[0])*(z-c[1]))/det;
        if(u<0||v<0||u+v>1)continue;
        const k=code(x,z);
        grid.set(k,Math.max(grid.get(k)||0,u*a[2]+v*b[2]+(1-u-v)*c[2]));
      }
    }
  }
  if(grid.size<1000)throw Error('Missing nasal surface');
  return (x,z,depth)=>{
    const front=grid.get(code(Math.round(x*4),Math.round(z*4)));
    if(!front)return depth;
    const limit=front-2;
    const d=limit-depth;
    return limit-(d+Math.hypot(d,4))/2;
  };
}
const fitNose=await nasalSurface();
const metadata={};
const atlas=JSON.parse(await readFile('../../assets/quizipedia/organ_atlas.json','utf8'));
const translations=Object.fromEntries(atlas.organs.map(x=>[x.name_en.toLowerCase(),x]));
const table={};
for(const file of files){
  const text=await readFile(join(source,file),'utf8');
  const id=file.split('.')[0];
  const name=text.match(/# English name : ([^\r\n]*)/)?.[1]?.trim();
  if(!name)continue;
  const n=name.toLowerCase();
  let layer=layers.get(id);
  if(!layer && /muscle|tendon|biceps|triceps|pectoralis|deltoid|trapezius|gastrocnemius|masseter|orbicularis/.test(n))layer='muscles';
  if(!layer && /nerve|spinal cord/.test(n))layer='nerves';
  if(!layer && /lung|lobe of .*lung|bronch|thyroid|spleen|intestinal|intestine|colon|gallbladder|liver|pancreas|larynx|kidney|thymus|esophagus|ventricle of heart|stomach|diaphragm|rectum|pharynx|trachea|atrium|myocardium|ureter|duodenum|jejunum|ileum/.test(n))layer='organs';
  if(!layer && /eyelid|eyeball|lacrimal|pupil|iris of|optic|nasal|lip of mouth|cornea|ear|cheek|gingiva/.test(n) && !/heart|arter|vein/.test(n))layer='face';
  if(!layer && /sacrum|coccyx|vertebra|mandible|rib |sternum/.test(n))layer='skeleton';
  const fileNo=parseInt(id.slice(2),10);
  if(!layer && fileNo<1360)layer='face';
  if(!layer && fileNo>=1360 && fileNo<=1553)layer='muscles';
  if(!layer && fileNo>=1734 && fileNo<=1838)layer='brain';
  if(/forearm|costal cartilage|manubrium|xiphoid process/.test(n))layer='skeleton';
  if(/ganglion|optic tract|optic chiasm/.test(n))layer='nerves';
  if(n==='central canal of spinal cord')continue;
  if(!layer && /artery|arteries|arterial|aorta|deep palmar arch/.test(n))layer='arteries';
  if(!layer && /vein|venous/.test(n))layer='veins';
  if(n.startsWith('hepatovenous segment'))layer='organs';
  if(/nasal cartilage|alar cartilage|eyebrow|^lip$|^external ear$|^tongue$|sublingual gland/.test(n))layer='face';
  if(!layer && /hepatovenous|wall of ventricle|epiglottis|ligament|membrane|elasticus|raphe|duct|prostate|urethra|mesoappendix|epididymis|testis|seminal vesicle|corpus cavernosum|corpus spongiosum|glans penis/.test(n))layer='organs';
  if(!layer || /cavity of|lumen of|space of|airway of|wall of thorax|contents of/.test(n))continue;
  table[id]=[name,layer];
}
await writeFile(join(source,'table.json'),JSON.stringify(table,null,1));
if(process.argv.includes('--list'))process.exit(0);
for(const layer of new Set(Object.values(table).map(r=>r[1]))){
  const doc=new Document(),scene=doc.createScene(),buffer=doc.createBuffer();
  let count=0;
  for(const [id,[name,system]] of Object.entries(table)){
    if(layer!==system)continue;
    const text=await readFile(join(source,id+'.obj'),'utf8');
    const cartilage=/nasal cartilage|alar cartilage/i.test(name);
    const pos=[],norm=[],indices=[];
    for(const line of text.split('\n')){
      if(line.startsWith('v ')||line.startsWith('vn ')){
        const [x,y,z]=line.slice(line.indexOf(' ')+1).trim().split(/\s+/).map(Number);
        if(line[1]==='n')norm.push(x,z,-y);
        else pos.push(x*.001,z*.001,((cartilage?fitNose(x,z,-y):-y)-100)*.001);
      }else if(line.startsWith('f ')){
        const v=line.slice(2).trim().split(/\s+/).map(i=>parseInt(i,10)-1);
        for(let i=1;i<v.length-1;i++)indices.push(v[0],v[i],v[i+1]);
      }
    }
    if(!indices.length||!pos.length)continue;
    const acc=(type,data)=>doc.createAccessor().setType(type).setArray(data).setBuffer(buffer);
    const primitive=doc.createPrimitive().setAttribute('POSITION',acc('VEC3',new Float32Array(pos))).setIndices(acc('SCALAR',new Uint32Array(indices)));
    if(!cartilage && norm.length===pos.length)primitive.setAttribute('NORMAL',acc('VEC3',new Float32Array(norm)));
    const info=translate(name,translations);
    metadata[id]={en:name,...info,layer};
    const mesh=doc.createMesh(id).addPrimitive(primitive);
    scene.addChild(doc.createNode(id).setMesh(mesh));
    count+=indices.length/3;
  }
  if(layer==='organs'){
    // Fit the credited HRA lung surfaces to the thoracic cavity, in metres.
    const body=await io.read(join(output,'male-organs.glb'));
    for(const [id,side,min,max] of [
      ['FJ90001','Left',[.007,1.087,-.09],[.116,1.354,.084]],
      ['FJ90002','Right',[-.116,1.099,-.09],[-.007,1.354,.084]],
    ]){
      const node=body.getRoot().listNodes().find(x=>x.getName()==='lung_'+side[0].toLowerCase());
      const mesh=copyToDocument(doc,body,[node.getMesh()]).get(node.getMesh());
      const lung=doc.createNode(id).setMesh(mesh.setName(id));
      const bounds=getBounds(lung);
      const scale=min.map((v,i)=>(max[i]-v)/(bounds.max[i]-bounds.min[i]));
      scene.addChild(lung.setScale(scale).setTranslation(min.map((v,i)=>v-bounds.min[i]*scale[i])));
      const name=side+' lung';
      metadata[id]={en:name,...translate(name,translations),layer};
    }
    await doc.transform(unpartition());
  }
  await doc.transform(meshopt({encoder:MeshoptEncoder,level:'medium',quantizePosition:15,quantizeNormal:10}));
  await io.write(join(output,'detail-'+layer+'.glb'),doc);
  console.log(layer,scene.listChildren().length,count);
}
await writeFile(join(output,'detail.json'),JSON.stringify(metadata)+'\n');
