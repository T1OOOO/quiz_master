# Tags for quiz collections

`assets/quizipedia/catalog_tags.json` joins tags and facts to catalogue records
through the original ID or asset path. Each collection records the source file
and, for an object with multiple lists, the source field. Existing questions and
answer keys are independent of this index.

Each facet contains a list of values. Wikidata values use stable QIDs and have
Russian and English labels where available. A record can have several genres,
citizenships or occupations. `represented_country` is the country or team shown
in the sports catalogue. `citizenship` is a separate, sourced biographical field.
`cuisine_country` records the attribution in the food catalogue. It is not a
claim of exclusive origin. An absent facet means there is no confirmed value in
the index.

Preview selections from the app directory:

```powershell
python tool/filter_catalog_tags.py athletes sport=Футбол citizenship=Q155
python tool/filter_catalog_tags.py films genre=Q157443 release_year=1999
python tool/filter_catalog_tags.py worldDishes cuisine_country=Италия
```

The output contains record IDs and facts so that another tool can build a
collection or draft questions. Filters intersect and accept QIDs or available
localized labels. Rebuild the index with
`python tool/build_catalog_tags.py --cache <directory>`. Preserve the cache
when a reproducible refresh is needed. Wikidata statements are used only for
existing catalogue QIDs or unambiguous English Wikipedia title matches.
