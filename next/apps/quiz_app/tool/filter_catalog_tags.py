"""Filter published catalogue items by facets for building new quiz selections."""

import argparse
import json
from pathlib import Path

from build_catalog_tags import ASSETS


def select(index, collection, filters):
    entries = index['collections'][collection]['entries']
    available = {facet for entry in entries.values() for facet in entry['tags']}
    unknown = [facet for facet, _ in filters if facet not in available]
    if unknown:
        raise ValueError(f"Unknown facets: {', '.join(unknown)}")
    for key, entry in entries.items():
        for facet, expected in filters:
            options = entry['tags'].get(facet, [])
            spellings = {
                label.casefold()
                for value in options
                for label in (str(value), *index['labels'].get(str(value), {}).values())
            }
            if expected.casefold() not in spellings:
                break
        else:
            yield {'id': key, **entry}


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('collection', nargs='?')
    parser.add_argument('filters', nargs='*', metavar='FACET=VALUE',
                        help='Repeat for intersection. Values can be Wikidata IDs or labels.')
    args = parser.parse_args()
    index = json.loads((ASSETS / 'catalog_tags.json').read_bytes())
    if args.collection is None:
        print('\n'.join(index['collections']))
    elif args.collection not in index['collections']:
        parser.error(f'Unknown collection: {args.collection}')
    elif any('=' not in f or not all(f.split('=', 1)) for f in args.filters):
        parser.error('Filters must use FACET=VALUE.')
    else:
        try:
            results = list(select(index, args.collection, [f.split('=', 1) for f in args.filters]))
        except ValueError as error:
            parser.error(str(error))
        print(json.dumps(results, ensure_ascii=False, indent=2))
