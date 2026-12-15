"""Compile supplementary profiles. Run from quiz_app with the following files:
1. NASA Meteorite_Landings.csv (https://data.nasa.gov/dataset/meteorite-landings)
2. Smithsonian GVP WFS Smithsonian_VOTW_Holocene_Volcanoes GeoJSON
4. directory with Paleobiology Database extracts (parameters below).
3. Beck et al. 1991-2020 1 km Köppen-Geiger classification (CC BY 4.0)
   https://www.gloh2o.org/koppen/ via Stanford Natural Capital Data Hub.
Call after build_regions.py. Keep the atlas coordinates in WGS84.
"""
from pathlib import Path
from collections import Counter, defaultdict
from math import acos, cos, sin, radians, degrees
import json, csv, sys
from PIL import Image
from shapely.geometry import Point, shape
from shapely import STRtree
from pyproj import Geod

root = Path('assets/quizipedia')
files = sorted(root.glob('admin1-??.json'))
entries = {p:json.loads(p.read_bytes()) for p in files}
rows = {r['id']:r for group in entries.values() for r in group}
ids = list(rows)
outlines = {}
for code in {r['country'] for r in rows.values() if 'geometry' not in r}:
    outlines.update(json.loads((root/f'map_v2/regions/outlines-{code}.json').read_bytes()))
shapes = [shape(rows[i].get('geometry') or outlines[i]) for i in ids]
tree = STRtree(shapes)
def locate(lon,lat):
    pt = Point(lon,lat)
    found = tree.query(pt,predicate='within')
    if len(found)!=1: return None
    i = found[0]
    # Approximate records at borders are unsafe for assigning a region.
    if shapes[i].boundary.distance(pt) < .025: return None
    return ids[i]
def clean_name(s):
    return s.strip().replace('  ',' ')
meteor = defaultdict(list)
for d in csv.DictReader(open(sys.argv[1],encoding='utf-8-sig')):
    if d['nametype']!='Valid' or not all(d[k] for k in ('reclong','reclat','mass (g)','year')): continue
    lon,lat=float(d['reclong']),float(d['reclat'])
    if not (lon and lat and -180<lon<180 and 1000<int(d['year'])<=2013):continue
    mass=float(d['mass (g)'])
    if mass<20:continue
    rid=locate(lon,lat)
    if rid:meteor[rid].append((d['fall']=='Fell',mass,d['id'],d))
volcano = defaultdict(list)
for item in json.loads(Path(sys.argv[2]).read_bytes())['features']:
    d=item['properties']
    if not d['Elevation'] or d['Elevation']<100: continue
    rid=locate(d['Longitude'],d['Latitude'])
    if rid:volcano[rid].append((d['Elevation'],d['Volcano_Number'],d))

# Occurrences from https://paleobiodb.org/data1.2/occs/list.csv
# base_name=<group>&show=coords,class,loc&limit=all
# Select one named genus from a precisely located collection in the same country.
import re
fossil={}
groups=[
 ('Dinosauria%5EAves','динозавра','dinosaur'),
 ('Mammuthus','мамонта','mammoth'),
 ('Trilobita','трилобита','trilobite'),
 ('Cetacea','китообразного','cetacean'),
 ('Proboscidea','хоботного млекопитающего','proboscidean'),
 ('Ammonoidea','морского моллюска из группы аммоноидей','ammonoid'),
 ('Carnivora','млекопитающего из отряда хищных','carnivoran')]
from functools import lru_cache
locate=lru_cache(maxsize=100000)(locate)
for key,ru,en in groups:
    with (Path(sys.argv[4])/(key+'-32.csv')).open(encoding='utf-8-sig') as src:
        for d in csv.DictReader(src):
            # PBDB may return trace taxa (footprints) and modern birds for
            # Dinosauria. Do not describe either as a non-avian dinosaur genus.
            if d['flags']:continue
            if key.startswith('Dinosauria') and (
                not d['min_ma'] or float(d['min_ma'])<66 or
                d['class'] not in ('Ornithischia','Saurischia') and
                d['genus'] not in ('Appalachiosaurus','Tyrannosaurus','Triceratops','Stegosaurus','Iguanodon','Allosaurus')
            ):continue
            if d['accepted_rank'] not in ('genus','species') or not re.fullmatch('[A-Z][a-z]+',d['genus']):continue
            if d['geogscale'] not in ('small collection','outcrop','hand sample','local area',''):continue
            if d['latlng_precision'] not in ('seconds','minutes','2','3','4','5','6'):continue
            if not all(d[k] for k in ('lat','lng','min_ma','max_ma','collection_no')):continue
            if not d['accepted_name'].startswith(d['genus']) or '?' in d['identified_name']:continue
            if float(d['max_ma'])<=0 or float(d['max_ma'])-float(d['min_ma'])>35:continue
            rid=locate(float(d['lng']),float(d['lat']))
            if not rid or rid in fossil or rows[rid]['country']!={'UK':'GB'}.get(d['cc'],d['cc']):continue
            genus=d['genus']
            if genus=='Homo':continue
            def age(v):
                n=float(v)
                return f'{n:.1f}'.rstrip('0').rstrip('.') if n>=1 else f'{n:g}'
            lo,hi=age(d['min_ma']),age(d['max_ma'])
            dated=(lo!=hi and float(lo)>0)
            ages=f'{lo}–{hi}'.replace('.',',')
            a=f' Возраст слоя оценивают в {ages} млн лет.' if dated else ''
            b=f' The layer is dated to {lo}–{hi} million years ago.' if dated else ''
            fossil[rid]=[f'В этом регионе описана находка {ru} рода {genus}.'+a,
                f'The Paleobiology Database records the {en} genus {genus} here.'+b,
                'https://paleobiodb.org/classic/basicCollectionSearch?collection_no='+d['collection_no'],
                'Ископаемые · '+genus,'Fossils · '+genus]
print('Fossils',len(fossil))

Image.MAX_IMAGE_PIXELS=950000000
climate=Image.open(sys.argv[3])
assert climate.size==(43200,21600) and climate.mode=='P'
climate.load()
codes='- Af Am Aw BWh BWk BSh BSk Csa Csb Csc Cwa Cwb Cwc Cfa Cfb Cfc Dsa Dsb Dsc Dsd Dwa Dwb Dwc Dwd Dfa Dfb Dfc Dfd ET EF'.split()
assert codes[climate.getpixel((int(182.35*120),int((90-48.86)*120)))]=='Cfb'

def sunlight(lat,tilt,ru):
    a,t=radians(lat),radians(tilt)
    ratio=(cos(radians(90.833))-sin(a)*sin(t))/(cos(a)*cos(t))
    minutes=round(8*degrees(acos(max(-1,min(1,ratio))))/5)*5
    if minutes==1440:return '24 ч' if ru else '24 h'
    if minutes==0:return '0 ч' if ru else '0 h'
    return f'{minutes//60} ч {minutes%60:02} мин' if ru else f'{minutes//60} h {minutes%60:02} min'
def weather(code,ru):
    glossary={
      'Af':('Влажные тропики без сухого сезона','Rainforest climate without a dry season'),
      'Am':('Тропический муссонный климат с коротким сухим сезоном','Tropical monsoon climate with a short dry season'),
      'Aw':('Тропики с выраженным сухим сезоном','Tropical climate with a pronounced dry season'),
      'BWh':('Жаркая пустыня','Hot desert'),'BWk':('Холодная пустыня','Cold desert'),
      'BSh':('Жаркий полузасушливый климат','Hot semi-arid climate'),'BSk':('Прохладный полузасушливый климат','Cold semi-arid climate'),
      'ET':('Климат тундры. Даже в самый тёплый месяц средняя температура ниже 10 °C','Tundra climate. Even the warmest month averages below 10 °C'),
      'EF':('Климат вечных льдов. Все месяцы в среднем холоднее 0 °C','Ice cap climate. All months average below freezing')}
    if code in glossary:return glossary[code][0 if ru else 1]
    family={'C':('Умеренный климат','Temperate climate'),'D':('Континентальный климат','Continental climate')}[code[0]]
    rain={'f':('без сухого сезона','no dry season'),'s':('с сухим летом','dry summer'),'w':('с сухой зимой','dry winter')}[code[1]]
    heat={'a':('жаркое лето','hot summer'),'b':('тёплое лето','warm summer'),'c':('короткое прохладное лето','short cool summer'),'d':('очень суровая зима','very cold winter')}[code[2]]
    return f'{family[0]} {rain[0]}, {heat[0]}' if ru else f'{family[1]}, {rain[1]}, {heat[1]}'
editorial=json.loads(Path('tool/region_editorial.json').read_bytes())
geo=Geod(ellps='WGS84')
capital=[(d['geometry']['coordinates'],d['properties']) for d in json.loads((root/'map_v2/capitals.geojson').read_bytes())['features']]
stats=Counter()
for rid,r in rows.items():
    facts=r['facts']=[f for f in r['facts'] if not f[2].startswith((
        'https://paleobiodb.org/classic/basicCollectionSearch?',
        'https://volcano.si.edu/volcano.cfm?vn=',
        'https://data.nasa.gov/dataset/meteorite-landings'))]
    if rid in editorial and editorial[rid] not in facts:facts.insert(0,editorial[rid])
    if rid in fossil and fossil[rid] not in facts:facts.append(fossil[rid])
    if rid in volcano:
        meters,no,v=max(volcano[rid])
        name=clean_name(v['Volcano_Name'])
        year=v.get('Last_Eruption_Year')
        ru=f'{name} входит в каталог вулканов Смитсоновского института. Высота над уровнем моря — {meters} м.'
        en=f'The Smithsonian lists {name} at {meters} m above sea level.'
        if year and 1000<=year<=2025:
            ru+=f' В каталоге отмечено извержение в {year} году.'
            en+=f' Its records include an eruption in {year}.'
        f=[ru,en,f'https://volcano.si.edu/volcano.cfm?vn={no}',f'Вулканизм · {name}',f'Volcanism · {name}']
        if f not in facts:facts.append(f)
    if rid in meteor:
        fell,mass,no,d=max(meteor[rid])
        name,year=d['name'],d['year']
        weight=f'{mass/1000:,.2f}'.replace(',',' ').rstrip('0').rstrip('.') if mass>=1000 else str(round(mass))
        wr=weight.replace('.',',')+(' кг' if mass>=1000 else ' г')
        we=weight+(' kg' if mass>=1000 else ' g')
        ru=f'В {year} году здесь наблюдали падение метеорита {name}.' if fell else f'В {year} году здесь нашли метеорит {name}. Дата находки не говорит о том, когда он упал.'
        en=f'The fall of the {name} meteorite was observed here in {year}.' if fell else f'The {name} meteorite was found here in {year}. Its fall may have been much earlier.'
        ru+=f' В каталоге NASA указана масса {wr}.'
        en+=f' NASA lists a mass of {we}.'
        f=[ru,en,'https://data.nasa.gov/dataset/meteorite-landings','Метеорит '+name,'Meteorite · '+name]
        if f not in facts:facts.append(f)
    stats['with stories']+=bool(facts)
    lon,lat=r['center']
    code=codes[climate.getpixel((int((180+lon)*120)%43200,int((90-lat)*120)))]
    if code!='-':stats['climate']+=1
    # Compare geographically distant cities only if they share a parallel to within 1°.
    matches=[(abs(y-lat),p) for (x,y),p in capital if p['country_id']!=r['country'] and abs(y-lat)<1 and geo.inv(lon,lat,x,y)[2]>1800000]
    peer=min(matches,key=lambda x:x[0])[1] if matches else None
    stats['peer']+=bool(peer)
    def sky(ru):
        june,dec=[sunlight(lat,t,ru) for t in (23.44,-23.44)]
        desc=(weather(code,ru)+f' ({code}). ') if code!='-' else ''
        if ru and code in ('Csa','Csb','Csc','Dsa','Dsb','Dsc','Dsd'):
            desc=desc.replace('с сухим летом, жаркое лето','с жарким сухим летом').replace('с сухим летом, тёплое лето','с тёплым сухим летом').replace('с сухим летом, короткое прохладное лето','с коротким сухим летом')
        if ru:desc+=f'Долгота дня в июньское солнцестояние — {june}, в декабрьское — {dec}.'
        else:desc+=f'Daylight at the solstices lasts about {june} in June and {dec} in December.'
        if peer:desc+=(' Почти на той же широте — '+peer['name_ru']+'.') if ru else (' At nearly the same latitude: '+peer['name_en']+'.')
        return desc
    r['nature']=[sky(True),sky(False)]
for p,group in entries.items():
    p.write_text(json.dumps(group,ensure_ascii=False,separators=(',',':')),encoding='utf8')
print(stats,len(volcano),len(meteor))
