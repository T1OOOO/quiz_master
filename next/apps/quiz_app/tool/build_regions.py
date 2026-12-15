"""Regenerate atlas regions from Natural Earth 10m states and populated places
and amckenna41/iso3166-flags. Run from quiz_app with the three ZIPs as arguments.
Requires pyshp, shapely, pyproj, Pillow and resvg-py.
"""
import re, base64, io, json, sys, zipfile
from collections import defaultdict, Counter
from pathlib import Path
import shapefile, shapely, resvg_py
from PIL import Image
from pyproj import Geod
from shapely.geometry import shape, Point, mapping
from shapely.ops import polylabel

root = Path('assets/quizipedia')
regions, towns, flags = sys.argv[1:]
z = zipfile.ZipFile(flags)
icons = {Path(n).stem:n for n in z.namelist() if '/iso3166-2-flags/' in n and Path(n).suffix.lower() in ('.svg','.png','.jpg','.jpeg')}
license_file = next(n for n in z.namelist() if n.endswith('/LICENSE'))
(root/'regional-flags-license.txt').write_bytes(z.read(license_file))
def flag(code):
    name = icons[code]
    data = z.read(name)
    if name.endswith('.svg'):
        svg=data.decode('utf-8-sig')
        # resvg-py wants pixel dimensions. Convert physical units on the root.
        def px(m):
            scale={'in':96,'cm':96/2.54,'mm':96/25.4,'pt':96/72,'pc':16}[m[3]]
            return m[1]+str(float(m[2])*scale)
        svg=re.sub(r'<svg\b[^>]*>',lambda h:re.sub(r"""((?:height|width)=["'])([\d.]+)(in|cm|mm|pt|pc)""",px,h[0]),svg,count=1)
        data = resvg_py.svg_to_bytes(svg_string=svg,width=144)
    img = Image.open(io.BytesIO(data)).convert('RGBA')
    img.thumbnail((144,96),Image.Resampling.LANCZOS)
    buf = io.BytesIO()
    img.save(buf,'WEBP',quality=87)
    return base64.b64encode(buf.getvalue()).decode()

def read(name):
    return json.loads((root/'map_v2'/name).read_bytes())
def save(name,data):
    (root/name).write_text(json.dumps(data,ensure_ascii=False,separators=(',',':')),encoding='utf8')
rows = json.loads((root/'admin1.json').read_bytes())['features']
for r in rows:
    if r['country']=='RU' and r['name_ru'] in ('Москва','Московская область'):
        r['iso']='RU-MOW' if r['name_ru']=='Москва' else 'RU-MOS'
by_id = {r['id']:r for r in rows}
corrections=json.loads(Path('tool/region_flag_codes.json').read_bytes())
counts = Counter(r['iso'] for r in rows)
data = defaultdict(list)
geod = Geod(ellps='WGS84')
for record in shapefile.Reader(regions).iterShapeRecords():
    meta = record.record.as_dict()
    key = meta['adm1_code']
    if key not in by_id: continue
    item = by_id[key]
    item.pop('geometry',None)
    country = item['country']
    if country == '-1' or item['iso'] in ('UA-43','UA-40'): continue
    geom = shapely.set_precision(shapely.make_valid(shape(record.shape.__geo_interface__)),.00001)
    pieces = [p for p in shapely.get_parts(geom) if p.geom_type=='Polygon' and p.area]
    if not pieces: continue
    geom = shapely.MultiPolygon(pieces) if len(pieces)>1 else pieces[0]
    main = max(pieces,key=lambda p:p.area)
    x,y = polylabel(main,tolerance=.015).coords[0]
    area = sum(abs(geod.geometry_area_perimeter(p)[0]) for p in pieces)/1e6
    north,south = geom.bounds[3],geom.bounds[1]
    entry = dict(item,area=max(1,round(area)),span=round(geod.inv(x,north,x,south)[2]/1000),
                 center=[round(x,5),round(y,5)],geometry=mapping(geom),towns=[],near=[],facts=[])
    if key in corrections:
        code=corrections[key]
        assert code.startswith(country+'-')
        entry['flag']=flag(code)
        entry['iso']=code
    elif item['iso'] in icons and counts[item['iso']]==1 and item['iso'].startswith(country+'-'):
        try: entry['flag']=flag(item['iso'])
        except Exception as e: print(key,str(e)[:70])
    data[country].append((geom,entry))
places = defaultdict(list)
for c in shapefile.Reader(towns).iterRecords():
    places[c['ISO_A2']].append((c['POP_MAX'],Point(c['LONGITUDE'],c['LATITUDE']),[c['NAME_RU'] or c['NAME'],c['NAME']]))
facts=defaultdict(list)
for f in ('landmarks.geojson','landmarks_world_heritage.geojson'):
    for rec in read(f)['features']:
        p=rec['properties']
        if p.get('explanation_ru') and p.get('source_url'):
            facts[p['country_id']].append((shape(rec['geometry']),[p['explanation_ru'],p['explanation_en'],p['source_url']]))
for rec in read('history_events.json')['records']:
    if len(rec['countries'])==1 and rec.get('location'):
        facts[rec['countries'][0]].append((Point(rec['location']),[rec['summary_ru'],rec['summary_en'],rec['source_url']]))
for country,group in data.items():
    group.sort(key=lambda pair:-pair[1]['area'])
    tree=shapely.STRtree([g for g,e in group])
    for _,point,label in sorted(places[country],key=lambda row:-row[0]):
        for i in tree.query(point,predicate='within'):
            names=group[i][1]['towns']
            if label not in names and len(names)<4: names.append(label)
    for point,fact in facts[country]:
        for i in tree.query(point,predicate='within'):
            lst=group[i][1]['facts']
            if len(lst)<3 and fact not in lst: lst.append(fact)
    for i,(geom,entry) in enumerate(group):
        for j in sorted(tree.query(geom,predicate='intersects')):
            if j!=i and geom.intersection(group[j][0]).length>.0001:
                other=group[j][1]
                entry['near'].append([other['name_ru'],other['name_en']])
    save('admin1-'+country+'.json',[e for g,e in group])
all_entries=[e for group in data.values() for g,e in group]
print(len(all_entries),sum('flag' in e for e in all_entries),sum(bool(e['facts']) for e in all_entries),sum(bool(e['towns']) for e in all_entries))
save('admin1.json',dict(schema_version='qm-admin1/v2',source='Natural Earth 10m admin_1_states_provinces',features=rows))

def recs(f):
    return json.loads((root/'map_v2'/f).read_bytes())
water=[(shape(f['geometry']),f['properties']) for f in recs('rivers_detail.geojson')['features'] if f['properties'].get('name_ru') and f['properties'].get('name_en')]
tree=shapely.STRtree([g for g,p in water])
titles={}
for f in ('landmarks.geojson','landmarks_world_heritage.geojson'):
    for rec in recs(f)['features']:
        p=rec['properties']
        titles[p.get('explanation_ru')]=[p['name_ru'],p['name_en']]
for rec in recs('history_events.json')['records']:
    titles[rec['summary_ru']]=[rec['title_ru'],rec['title_en']]
for path in root.glob('admin1-??.json'):
    entries=json.loads(path.read_bytes())
    for entry in entries:
        g=shape(entry['geometry'])
        rivers={}
        for idx in tree.query(g,predicate='intersects'):
            line,p=water[idx]
            length=line.intersection(g).length
            if length>.001:
                key=(p['name_ru'],p['name_en'])
                rivers[key]=rivers.get(key,0)+length
        entry['rivers']=sorted(rivers,key=rivers.get,reverse=True)[:4]
        for fact in entry['facts']:
            fact[3:]=titles[fact[0]]
        if entry['iso']=='US-AL':
            entry['facts']=[['В Хантсвилле находится центр Маршалла. Здесь создавали ракеты «Сатурн» для лунной программы и луноход, на котором астронавты ездили по поверхности Луны.','The Marshall Space Flight Center in Huntsville helped develop the Saturn rockets and the lunar rover used by Apollo astronauts.','https://www.nasa.gov/marshall/about-marshall-space-flight-center/','Лунная программа в Алабаме','Alabama and the Moon']]
    path.write_text(json.dumps(entries,ensure_ascii=False,separators=(',',':')),encoding='utf8')
