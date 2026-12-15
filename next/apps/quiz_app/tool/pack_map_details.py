"""Build view-dependent map bundles. Run from quiz_app. Preserve full features
(including holes) across grid edges. Cell indices are solely download hints.
"""
from collections import defaultdict
from pathlib import Path
import json
from shapely.geometry import mapping, shape
from shapely import get_parts

base = Path('assets/quizipedia/map_v2')
out = base / 'detail'
out.mkdir(exist_ok=True)
def save(path,data):
    path.write_text(json.dumps(data,ensure_ascii=False,separators=(',',':')),encoding='utf8')
def rounded(c):
    return [rounded(q) for q in c] if isinstance(c,(list,tuple)) else round(c,4)

index={}
for kind in ('countries','rivers_detail','lakes_detail','waterways'):
    raw=json.loads((base/(kind+'.geojson')).read_bytes())
    groups=defaultdict(list)
    for feature in raw['features']:
        obj=shape(feature['geometry'])
        p=max(get_parts(obj),key=lambda g:g.length).representative_point()
        # Large objects get a separate bundle. Smaller ones share nearby cells.
        x=int((p.x+180)//20)
        y=int((p.y+90)//15)
        key=f'{x}-{y}' if len(str(feature))<110000 else str(feature['properties']['id']).replace('/','-')
        groups[key].append(feature)
    for i,(key,features) in enumerate(sorted(groups.items())):
        name=f'{kind}-{i}'
        boxes=set()
        for f in features:
            g=shape(f['geometry'])
            for p in get_parts(g):
                a,b,c,d=p.bounds
                boxes.add((int(a//1),int(b//1),int(c//1)+1,int(d//1)+1))
        index[name]=[kind,sorted(boxes)]
        save(out/(name+'.json'),features)
    print(kind,len(groups))
    if kind=='waterways':
        for f in raw['features']:
            simplified=shape(f['geometry']).simplify(.035,preserve_topology=True)
            f['geometry']=dict(type=simplified.geom_type,coordinates=rounded(mapping(simplified)['coordinates']))
        save(base/'waterways_overview.geojson',raw)
save(out/'index.json',index)
# Split per-country boundary, marker and reading data. No duplicated geometry.
region_dir=base/'regions'
region_dir.mkdir(exist_ok=True)
codes=[]
for path in sorted(base.parent.glob('admin1-??.json')):
    code=path.stem.split('-')[1]
    codes.append(code)
    rows=json.loads(path.read_bytes())
    if 'geometry' not in rows[0]:
        assert (region_dir/f'outlines-{code}.json').is_file()
        assert (region_dir/f'labels-{code}.json').is_file()
        continue
    save(region_dir/f'outlines-{code}.json', {r['id']:r.pop('geometry') for r in rows})
    save(region_dir/f'labels-{code}.json', [{key:r[key] for key in ('id','name_ru','name_en','center','area','flag') if key in r} for r in rows])
    for r in rows:r.pop('flag',None)
    save(path,rows)
save(region_dir/'index.json',codes)
# Overview at zoom < 4. Only split countries whose fine layer exceeds 80 KB.
levels=[]
for path in sorted(region_dir.glob('outlines-??.json')):
    if path.stat().st_size<80000:continue
    code=path.stem.split('-')[1]
    levels.append(code)
    compact={}
    for key,geometry in json.loads(path.read_bytes()).items():
        g=shape(geometry).simplify(.016,preserve_topology=True)
        compact[key]=dict(type=g.geom_type,coordinates=rounded(mapping(g)['coordinates']))
    save(region_dir/f'general-{code}.json',compact)
save(region_dir/'index.json',{'countries':codes,'general':levels})
