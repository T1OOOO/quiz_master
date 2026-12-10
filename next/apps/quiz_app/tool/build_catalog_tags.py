from __future__ import annotations

import argparse
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re
import time
import unicodedata
from urllib.parse import unquote, urlencode, urlsplit
from urllib.request import Request, urlopen

ASSETS = Path(__file__).resolve().parents[1] / 'assets' / 'quizipedia'
API = 'https://www.wikidata.org/w/api.php'
QID = re.compile(r'Q[1-9][0-9]*$')
YEAR = re.compile(r'^\+?(\d{4})(?:-|$|–)')

SETS = {
    'athletes': ('sports_athletes', None, 'person'),
    'clubs': ('sports_teams', None, 'team'),
    'notablePeople': ('notable_people', None, 'person'),
    'childhoodPhotos': ('childhood_photos', None, 'person'),
    'actors': ('screen_catalog', 'actors', 'person'),
    'films': ('screen_catalog', 'films', 'film'),
    'worldDishes': ('world_dishes', None, 'food'),
    'foodVarieties': ('food_varieties', None, 'food'),
    'recipes': ('food_atlas', 'dishes', 'food'),
    'drinks': ('study_drinks', None, 'drink'),
    'animals': ('animals', 'animals', 'animal'),
    'rarePlants': ('picture_rare_plants', None, 'plant'),
    'plants': ('picture_plants', None, 'plant'),
    'placesAndCars': ('picture_places_and_cars', None, 'visual'),
    'bands': ('music_bands', None, 'band'),
    'landmarks': ('catalog', 'landmarks', 'landmark'),
    'constellations': ('catalog', 'constellations', 'constellation'),
}


# The display names omit disambiguators or use nicknames. Resolve these to the
# specific English Wikipedia articles before checking the returned sitelinks.
ARTICLE_TITLES = {
    'sport-athlete-taylor': 'Katie Taylor',
    'sport-athlete-zhu-ting': 'Zhu Ting (volleyball)',
    'sport-athlete-kim-woo-jin': 'Kim Woo-jin (archer)',
    'sport-athlete-jessica-fox': 'Jessica Fox (canoeist)',
    'sport-athlete-david-smith-boccia': 'David Smith (boccia)',
    'sport-team-real-madrid': 'Real Madrid CF',
    'sport-team-liverpool': 'Liverpool F.C.',
    'sport-team-man-united': 'Manchester United F.C.',
    'sport-team-man-city': 'Manchester City F.C.',
    'sport-team-arsenal': 'Arsenal F.C.',
    'sport-team-chelsea': 'Chelsea F.C.',
    'sport-team-juventus': 'Juventus FC',
    'sport-team-napoli': 'SSC Napoli',
    'sport-team-bayern': 'FC Bayern Munich',
    'sport-team-psg': 'Paris Saint-Germain FC',
    'sport-team-ajax': 'AFC Ajax',
    'sport-team-benfica': 'S.L. Benfica',
    'sport-team-porto': 'FC Porto',
    'sport-team-river': 'Club Atlético River Plate',
    'sport-team-celtic': 'Celtic F.C.',
    'sport-team-rangers': 'Rangers F.C.',
    'sport-team-argentina-2022': 'Argentina national football team',
    'sport-team-brazil-worldcup': 'Brazil national football team',
    'sport-team-france-worldcup': 'France national football team',
    'sport-team-germany-worldcup': 'Germany national football team',
    'sport-team-italy-worldcup': 'Italy national football team',
    'sport-team-japan-women': "Japan women's national football team",
    'sport-team-usa-women': "United States women's national soccer team",
    'sport-team-all-blacks': 'New Zealand national rugby union team',
    'sport-team-springboks': 'South Africa national rugby union team',
    'sport-team-fiji-seven': 'Fiji national rugby sevens team',
}


ENTITY_IDS = {
    'sport-athlete-peaty': 'Q17465546',
    'sport-athlete-athing-mu': 'Q61874466',
    'sport-athlete-jiri-prskavec': 'Q13434479',
    'sport-team-flamengo': 'Q17479',
}

BIRTH_YEAR_SOURCES = {
    'sport-athlete-katarina': (1965, 'https://www.olympedia.org/athletes/83053'),
}


def entry_key(row):
    return next((row[key] for key in ('article_id', 'id', 'asset', 'image', 'wiki_title', 'name_en')
                 if row.get(key)), None)


def normalized(value):
    return ''.join(c for c in unicodedata.normalize('NFKC', value).casefold() if c.isalnum())


def values(entity, prop):
    statements = entity.get('claims', {}).get(prop, [])
    preferred = [s for s in statements if s.get('rank') == 'preferred']
    return [
        s['mainsnak']['datavalue']['value']
        for s in (preferred or statements)
        if s.get('rank') != 'deprecated' and s['mainsnak'].get('snaktype') == 'value'
    ]


def ids(entity, prop):
    return sorted({v['id'] for v in values(entity, prop) if isinstance(v, dict) and 'id' in v})


def tag_year(entity, prop):
    years = {
        int(m[1]) for v in values(entity, prop)
        if isinstance(v, dict) and v.get('precision', 0) >= 9
        and (m := YEAR.match(v.get('time', '')))
    }
    return next(iter(years)) if len(years) == 1 else None


def fetch(cache, lookup, terms, props):
    if not terms:
        return {}
    batches = [sorted(terms)[i:i + 20] for i in range(0, len(terms), 20)]

    def batch(terms):
        from hashlib import sha256

        params = dict(action='wbgetentities', props=props, languages='ru|en',
                      sitefilter='enwiki', format='json', redirects='yes', maxlag='5')
        params[lookup] = '|'.join(terms)
        if lookup == 'titles':
            params['sites'] = 'enwiki'
        url = API + '?' + urlencode(params)
        path = cache / (sha256(url.encode()).hexdigest() + '.json')
        if not path.exists():
            request = Request(url, headers={'User-Agent': 'QuizipediaCatalog/1.0 (https://quiz.kotopedia.org)'})
            for attempt in range(4):
                try:
                    with urlopen(request, timeout=40) as response:
                        payload = json.load(response)
                    if 'entities' in payload:
                        break
                except OSError:
                    if attempt == 3:
                        raise
                time.sleep(2 << attempt)
            if 'entities' not in payload:
                raise RuntimeError('Wikidata returned no entities after retrying')
            temporary = path.with_suffix('.tmp')
            temporary.write_text(json.dumps(payload), encoding='utf8')
            temporary.replace(path)
        return json.loads(path.read_text(encoding='utf8'))['entities']

    with ThreadPoolExecutor(max_workers=3) as pool:
        return {key: value for group in pool.map(batch, batches) for key, value in group.items()
                if QID.fullmatch(key) and 'missing' not in value}


def build(cache):
    collections = {}
    population = []
    for name, (asset, field, kind) in SETS.items():
        raw = json.loads((ASSETS / (asset + '.json')).read_bytes())
        rows = raw[field] if field else raw
        collections[name] = (asset, field, rows, kind)
        for row in rows:
            if kind not in ('person', 'film', 'team'):
                continue
            qid = row.get('id', '')
            title = row.get('name_en') or row.get('en', {}).get('title', '')
            source = urlsplit(row.get('source', ''))
            if source.netloc == 'en.wikipedia.org' and source.path.startswith('/wiki/'):
                title = unquote(source.path.removeprefix('/wiki/')).replace('_', ' ')
            population.append((name, kind, row, qid if QID.fullmatch(qid) else '', title))

    properties = 'claims|labels|aliases|sitelinks'
    entities = fetch(cache, 'ids', {q for _, _, _, q, _ in population if q}, properties)
    entities.update(fetch(cache, 'ids', set(ENTITY_IDS.values()), properties))
    by_title = fetch(cache, 'titles', {t for _, _, _, q, t in population if not q and t}, properties)
    by_title.update(fetch(cache, 'titles', set(ARTICLE_TITLES.values()), properties))
    titles = {}
    for entity in by_title.values():
        names = [
            entity.get('sitelinks', {}).get('enwiki', {}).get('title', ''),
            entity.get('labels', {}).get('en', {}).get('value', ''),
            *(x['value'] for x in entity.get('aliases', {}).get('en', [])),
        ]
        for name in filter(None, names):
            titles.setdefault(normalized(name), {})[entity['id']] = entity

    modules = json.loads((ASSETS.parent / 'study' / 'catalog.json').read_bytes())['modules']
    study = {row['id']: row['article_markdown'] for row in modules}
    output = {}
    counts = Counter()
    needed_labels = set()
    for name, (asset, field, rows, kind) in collections.items():
        entries = {}
        for row in rows:
            key = entry_key(row)
            if not key or key in entries:
                raise ValueError((name, key, 'missing or duplicate entry key'))
            tags = {'type': [kind]}
            facts = (row.get('fact_ru') or row.get('summary_ru') or row.get('summary')
                     or row.get('astronomy_fact_ru') or row.get('explanation_ru'))
            source = row.get('practice_source') or row.get('source_url') or row.get('source')
            entry = {'name': row.get('name_ru') or row.get('title') or row.get('name') or row.get('id'), 'tags': tags}
            if source:
                entry['source'] = source
            if facts:
                entry['fact_ru'] = facts
            if name == 'worldDishes' and not facts:
                article = study.get(key, '')
                dish = re.search(r'(?m)^## Что это за блюдо\n\n([^\n]+)', article)
                if dish:
                    entry['fact_ru'] = dish[1]
                    entry['fact_source'] = 'https://quiz.kotopedia.org/#/study/' + key
            if row.get('highlights_ru'):
                entry['fact_ru'] = row['highlights_ru'][0]

            def add(facet, value):
                if value not in (None, '', []):
                    tags[facet] = value if isinstance(value, list) else [value]

            if name in ('athletes', 'clubs'):
                parts = row['caption_ru'].split(' · ')
                add('sport', row['comparison_group'].split(' · ')[0])
                add('represented_country' if kind == 'person' else 'team_country', parts[0])
                if kind == 'team':
                    add('team_type', 'national' if row['comparison_group'].endswith('Сборная') else 'club')
            if kind in ('food', 'drink'):
                add('food_type', row.get('kind') or row.get('category_ru') or row.get('comparison_group'))
                add('cuisine_country', row.get('country_ru'))
                add('cuisine_region', row.get('region_ru'))
                add('ingredient', [i['name_ru'] for i in row.get('ingredients', [])])
            if name == 'notablePeople':
                add('specialty', row['kind'])
            if name == 'childhoodPhotos':
                specialty, _, year = row['caption_ru'].partition(' · ')
                add('specialty', specialty)
                if YEAR.fullmatch(year):
                    add('birth_year', int(year))
            if name == 'actors':
                add('specialty', 'acting')
                year = YEAR.match(row['years'])
                if year:
                    add('birth_year', int(year[1]))
            if name == 'films':
                year = YEAR.match(row['year'])
                if year:
                    add('release_year', int(year[1]))
            if kind == 'animal':
                add('animal_group', row.get('group_ru'))
                add('animal_type', row.get('kind_ru'))
            if kind == 'plant':
                add('scientific_name', row.get('latin') or row.get('fact'))
                add('plant_group', row.get('comparison_group'))
            if kind == 'visual':
                add('subject', row.get('kind'))
                add('subject_group', row.get('comparison_group'))
            if kind == 'landmark':
                add('country_code', row.get('country_iso2'))
                add('city', row.get('city_ru'))
            if kind in ('constellation', 'landmark'):
                add('subject_group', row.get('tag_ids'))
            if kind == 'band':
                add('music_genre', row.get('genres'))
            entries[key] = entry
            counts[name] += 1
        output[name] = {'asset': asset + '.json', 'field': field, 'entries': entries}

    for name, kind, row, qid, title in population:
        qid = ENTITY_IDS.get(entry_key(row), qid)
        entity = entities.get(qid)
        title = ARTICLE_TITLES.get(entry_key(row), title)
        if not qid and title:
            candidates = titles.get(normalized(title), {})
            if len(candidates) == 1:
                entity = next(iter(candidates.values()))
        if not entity:
            continue
        entry = output[name]['entries'][entry_key(row)]
        human = 'Q5' in ids(entity, 'P31')
        if (kind == 'person') != human:
            continue
        if kind == 'team' and not ids(entity, 'P641'):
            continue
        if kind == 'film' and not qid:
            continue
        entry['wikidata'] = entity['id']
        if kind == 'person':
            facets = {'gender': ids(entity, 'P21'), 'citizenship': ids(entity, 'P27'),
                      'occupation': ids(entity, 'P106'), 'birth_place': ids(entity, 'P19'),
                      'sport_entity': ids(entity, 'P641')}
            year = tag_year(entity, 'P569')
            if entry_key(row) in BIRTH_YEAR_SOURCES:
                year, source = BIRTH_YEAR_SOURCES[entry_key(row)]
                entry.setdefault('field_sources', {})['birth_year'] = source
            if year:
                facets['birth_year'] = [year]
        elif kind == 'film':
            facets = {'genre': ids(entity, 'P136'), 'production_country': ids(entity, 'P495'),
                      'director': ids(entity, 'P57'), 'original_language': ids(entity, 'P364')}
        else:
            facets = {'sport_entity': ids(entity, 'P641'), 'league': ids(entity, 'P118')}
            founded = tag_year(entity, 'P571')
            if founded:
                facets['founded_year'] = [founded]
        for facet, tag in facets.items():
            if tag:
                entry['tags'][facet] = tag
                needed_labels.update(v for v in tag if isinstance(v, str))
        counts[name + ':wikidata'] += 1

    for collection in output.values():
        for entry in collection['entries'].values():
            tags = entry['tags']
            for facet, decade in (('birth_year', 'birth_decade'), ('release_year', 'release_decade')):
                if facet in tags:
                    tags[decade] = sorted({year // 10 * 10 for year in tags[facet]})

    label_entities = fetch(cache, 'ids', needed_labels, 'labels')
    labels = {q: {lang: label['value'] for lang, label in entity.get('labels', {}).items()
                  if lang in ('ru', 'en')} for q, entity in sorted(label_entities.items())}
    return {
        'schema_version': 1,
        'external_source': 'https://www.wikidata.org/wiki/Wikidata:Data_access',
        'collections': output,
        'labels': labels,
    }, counts


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description='Build a source-backed index for quiz collections.')
    parser.add_argument('--cache', type=Path, required=True, help='Directory for reusable Wikidata responses')
    args = parser.parse_args()
    args.cache.mkdir(parents=True, exist_ok=True)
    index, counts = build(args.cache)
    result = ASSETS / 'catalog_tags.json'
    temporary = result.with_suffix('.tmp')
    temporary.write_text(json.dumps(index, ensure_ascii=False, indent=2) + '\n', encoding='utf8')
    temporary.replace(result)
    print(dict(counts))
