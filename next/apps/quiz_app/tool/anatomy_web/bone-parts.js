// Connected triangles identify the two bones inside each fused limb mesh.
// Assign tiny detached triangles to the nearest main component.
export function components(indices, position) {
  const parent = new Map();
  function root(i) {
    while (parent.has(i)) i = parent.get(i);
    return i;
  }
  for (let i=0;i<indices.length;i+=3) {
    for(let j=1;j<3;j++){
      const a=root(indices[i+j]), b=root(indices[i]);
      if(a!==b)parent.set(a,b);
    }
  }
  const chunks = new Map();
  for (const i of indices) {
    const id=root(i);
    if(!chunks.has(id))chunks.set(id,[]);
    chunks.get(id).push(i);
  }
  const parts=[...chunks.values()].sort((a,b)=>b.length-a.length);
  if(parts.length<2 || parts[1].length<100 || parts[2]?.length>30) return null;
  const [one,two,...rest]=parts;
  for(const small of rest){
    let best=Infinity, target;
    for(const part of [one,two])for(const v of part) {
      const d=position(v).reduce((d,x,i)=>d+(x-position(small[0])[i])**2,0);
      if(d<best){best=d;target=part;}
    }
    target.push(...small);
  }
  return [one,two];
}

