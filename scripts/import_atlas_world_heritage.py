"""Import UNESCO DataHub whc001 into the atlas.

Install shapely, then run `python scripts/import_atlas_world_heritage.py`.
Use --input downloaded.json to reproduce a specific DataHub snapshot. The source
is CC BY-SA 4.0 (https://data.unesco.org/explore/dataset/whc001/export/).
Coordinates are actual UNESCO component points, never the computed centroid.
For transboundary properties choose the first component inside a listed country.
"""
import argparse
import html
import json
import re
import urllib.request
from pathlib import Path

from shapely.geometry import Point, shape
from shapely.prepared import prep

ROOT = Path(__file__).resolve().parents[1]
MAP = ROOT / 'next/apps/quiz_app/assets/quizipedia/map_v2'
DATA_URL = 'https://data.unesco.org/api/explore/v2.1/catalog/datasets/whc001/exports/json'
LICENSE = 'https://creativecommons.org/licenses/by-sa/4.0/'


def clean(s):
    return re.sub(r'\s+', ' ', html.unescape(re.sub(r'<[^>]*>', ' ', s or ''))).strip()


def run():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--input', type=Path, help='previously downloaded DataHub JSON')
    args = parser.parse_args()
    if args.input:
        records = json.loads(args.input.read_text(encoding='utf-8'))
    else:
        with urllib.request.urlopen(DATA_URL, timeout=120) as response:
            records = json.load(response)
    countries = json.loads((MAP / 'countries.geojson').read_text(encoding='utf-8'))['features']
    polygons = {f['properties']['country_id']: prep(shape(f['geometry'])) for f in countries if f.get('geometry')}
    existing = json.loads((MAP / 'landmarks.geojson').read_text(encoding='utf-8'))['features']
    existing_ids = set()
    existing_names = set()
    for f in existing:
        p = f['properties']
        for key in ('source_url', 'coordinate_source_url'):
            match = re.search(r'whc\.unesco\.org/(?:en|fr)/list/(\d+)', p.get(key, ''))
            if match:
                existing_ids.add(match.group(1))
        existing_names.add(clean(p.get('name_en')).casefold())
    features = []
    skipped = {}
    for row in sorted(records, key=lambda r: int(r['id_no'])):
        whc_id = str(row['id_no'])
        name_en = clean(row.get('name_en'))
        if whc_id in existing_ids or name_en.casefold() in existing_names:
            skipped['duplicate'] = skipped.get('duplicate', 0) + 1
            continue
        coords = ((row.get('coordinates') or {}).get('geometry') or {}).get('coordinates') or []
        countries_for_row = sorted(row.get('iso_codes') or [])
        chosen = None
        for coord in coords:
            if len(coord) < 2:
                continue
            point = Point(coord[:2])
            for country in countries_for_row:
                if country in polygons and polygons[country].covers(point):
                    chosen = (coord[:2], country)
                    break
            if chosen:
                break
        if not chosen or not name_en:
            skipped['no matched component'] = skipped.get('no matched component', 0) + 1
            continue
        name_ru = clean(row.get('name_ru')) or name_en
        year = str(row.get('date_inscribed') or '')
        category = {'Cultural': ('cultural', 'культурного'), 'Natural': ('natural', 'природного'), 'Mixed': ('mixed', 'смешанного')}.get(row.get('category'), ('', ''))
        desc_en = clean(row.get('short_description_en')) or f'UNESCO inscribed this {category[0]} World Heritage property in {year}.'
        desc_ru = clean(row.get('short_description_ru')) or f'Объект {category[1]} Всемирного наследия ЮНЕСКО включён в список в {year} году.'
        fid = 'unesco-whc-' + whc_id
        url = f'https://whc.unesco.org/en/list/{whc_id}/'
        properties = {'id': fid, 'kind': 'landmark', 'country_id': chosen[1], 'name_en': name_en, 'name_ru': name_ru,
                      'explanation_en': desc_en, 'explanation_ru': desc_ru, 'source_url': url,
                      'coordinate_source_url': url + 'maps/', 'categories': ['unesco'],
                      'data_attribution': 'UNESCO, World Heritage List (adapted)', 'data_license': 'CC BY-SA 4.0',
                      'data_license_url': LICENSE, 'data_source_url': 'https://data.unesco.org/explore/dataset/whc001/'}
        features.append({'type': 'Feature', 'id': fid, 'geometry': {'type': 'Point', 'coordinates': chosen[0]}, 'properties': properties})
    rows = ',\n'.join(json.dumps(f, ensure_ascii=False, separators=(',', ':')) for f in features)
    (MAP / 'landmarks_world_heritage.geojson').write_bytes(
        ('{"type":"FeatureCollection","features":[\n' + rows + '\n]}\n').encode('utf-8')
    )
    print(f'Imported {len(features)}; skipped {skipped}')


if __name__ == '__main__':
    run()
