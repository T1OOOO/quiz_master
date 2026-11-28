import json
import tempfile
import unittest
from pathlib import Path
import build_knowledge_map as m

class MapBuildTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.layers, cls.manifest = m.build()

    def test_country_coverage_and_identity(self):
        countries=self.layers['countries.geojson']['features']
        ids={f['id'] for f in countries}
        old_ids={f['id'] for f in json.loads((m.ROOT/'next/apps/quiz_app/assets/quizipedia/catalog.json').read_text(encoding='utf8'))['countries']}
        self.assertTrue((old_ids - {'ne-sol','ne-twn','ne-cyn','ne-kos'}) <= ids)
        self.assertGreaterEqual(len(countries), 230)
        self.assertEqual(len(ids),len(countries))
        self.assertTrue(any(len(poly)>1 for f in countries for poly in (f['geometry']['coordinates'] if f['geometry']['type']=='MultiPolygon' else [f['geometry']['coordinates']])))
        for iso in ('US','TW','XK','AD','MC','MT','VA','MS'):
            self.assertIn(iso, {f['properties']['country_id'] for f in countries})
        source=m.checked_read(m.ROOT/'quizipedia/sources/map_v2/ne_10m_admin_0_countries.geojson', m.SOURCES['quizipedia/sources/map_v2/ne_10m_admin_0_countries.geojson'][0])
        tw=next(f for f in source['features'] if f['properties']['ADM0_A3']=='TWN')
        self.assertEqual(next(f for f in countries if f['id']=='TW')['geometry'],tw['geometry'])
        for layer in self.layers.values():
            for f in layer['features']:
                self.assertEqual(f['id'],f['properties']['id'])
                m.validate_geometry(f['geometry'])

    def test_overview_keeps_country_identities_in_a_smaller_payload(self):
        detail = self.layers['countries.geojson']
        overview = self.layers['countries_overview.geojson']
        self.assertEqual(
            [f['properties'] for f in overview['features']],
            [f['properties'] for f in detail['features']],
        )
        self.assertLess(len(m.encoded(overview)), len(m.encoded(detail)) / 5)

    def test_2021_boundaries_and_control_lines_stay_separate(self):
        snapshot = m.checked_read(m.ROOT / m.EASTERN_EUROPE, m.SOURCES[m.EASTERN_EUROPE][0])
        for layer, scale in [('countries.geojson', '10m'), ('countries_overview.geojson', '110m')]:
            countries = {f['id']: f['geometry'] for f in self.layers[layer]['features']}
            self.assertEqual(countries['UA'], snapshot[scale]['ukraine'])
            self.assertNotIn(snapshot[scale]['crimea'], countries['RU']['coordinates'])
        lines = self.layers['control_lines_2021.geojson']['features']
        self.assertEqual({f['id'] for f in lines}, {'crimea-control', 'donbas-control'})
        self.assertTrue(all(f['geometry']['type'] == 'LineString' for f in lines))

    def test_existing_country_anchor_retained_and_ms_not_plymouth(self):
        labels={f['id']:f for f in self.layers['country_labels.geojson']['features']}
        self.assertGreaterEqual(len(labels),219)
        self.assertEqual(labels['US']['geometry']['coordinates'],[-97.482602,39.538479])
        lon,lat=labels['MS']['geometry']['coordinates']
        self.assertTrue(-63 < lon < -61 and 16 < lat < 17)
        capitals=[f for f in self.layers['capitals.geojson']['features'] if f['properties'].get('country_id')=='MS']
        self.assertEqual(len(capitals),1)
        self.assertEqual(capitals[0]['id'],'capital-geonames-7266440')
        self.assertEqual(capitals[0]['geometry']['coordinates'],[-62.21058,16.79183])
        self.assertEqual(capitals[0]['properties']['name_en'],'Brades')
        self.assertEqual(capitals[0]['properties']['name_ru'],'Брейдс')
        countries=json.loads((m.ROOT/'next/apps/quiz_app/assets/quizipedia/country_facts.json').read_text(encoding='utf8'))['countries']
        self.assertEqual(next(c for c in countries if c['id']=='MS')['capital'],'Brades')
        facts=json.loads((m.ROOT/'next/apps/quiz_app/assets/quizipedia/map_feature_facts.json').read_text(encoding='utf8'))
        self.assertTrue(facts['capitals'][capitals[0]['id']])
        self.assertNotIn('capital-1159135121',facts['capitals'])

    def test_equatorial_guinea_capital_after_2026_relocation(self):
        capitals=[f for f in self.layers['capitals.geojson']['features'] if f['properties'].get('country_id')=='GQ']
        self.assertEqual(len(capitals),1)
        capital=capitals[0]
        self.assertEqual(capital['id'],'capital-geonames-12226438')
        self.assertEqual(capital['properties']['name_en'],'Ciudad de la Paz')
        self.assertEqual(capital['properties']['name_ru'],'Сьюдад-де-ла-Пас')
        self.assertEqual(capital['geometry']['coordinates'],[10.82361,1.5925])
        countries=json.loads((m.ROOT/'next/apps/quiz_app/assets/quizipedia/country_facts.json').read_text(encoding='utf8'))
        self.assertEqual(next(c for c in countries['countries'] if c['id']=='GQ')['capital'],'Ciudad de la Paz')
        self.assertIn('decreto_ley',countries['sources']['equatorial_guinea_capital']['url'])
        facts=json.loads((m.ROOT/'next/apps/quiz_app/assets/quizipedia/map_feature_facts.json').read_text(encoding='utf8'))['capitals']
        self.assertTrue(facts[capital['id']])
        self.assertNotIn('capital-1159150867',facts)

    def test_water_labels_and_anchor(self):
        waters={f['id']:f for f in self.layers['waterways.geojson']['features']}
        existing=m.checked_read(m.ROOT/'next/apps/quiz_app/assets/quizipedia/waterways.json', m.SOURCES['next/apps/quiz_app/assets/quizipedia/waterways.json'][0])
        self.assertEqual(set(waters),{r['id'] for r in existing['features']})
        lakes=m.checked_read(m.ROOT/'quizipedia/sources/map_v2/ne_10m_lakes.geojson',m.SOURCES['quizipedia/sources/map_v2/ne_10m_lakes.geojson'][0])
        source_lakes={f['properties']['wikidataid']:f['geometry'] for f in lakes['features']}
        for ident,f in waters.items():
            if f['properties']['kind']=='lake': self.assertEqual(f['geometry'],source_lakes[ident])
        expected={k for k,v in waters.items() if v['properties']['kind'] in ('river','lake')}
        labels=self.layers['water_labels.geojson']['features']
        self.assertEqual({f['id'] for f in labels},expected)
        self.assertEqual(len(labels),len(expected))
        for f in labels:
            w=waters[f['id']]
            self.assertEqual(f['properties']['kind'],w['properties']['kind'])
            self.assertEqual(f['geometry']['coordinates'],m.water_anchor(w['geometry']))
        polygon={'type':'Polygon','coordinates':[[[0,0],[10,0],[10,10],[0,10],[0,0]],[[3,3],[7,3],[7,7],[3,7],[3,3]]]}
        point=m.water_anchor(polygon)
        self.assertTrue(0 < point[0] < 10 and 0 < point[1] < 10)
        self.assertFalse(3 <= point[0] <= 7 and 3 <= point[1] <= 7)
        self.assertEqual(m.water_anchor({'type':'LineString','coordinates':[[0,0],[2,2],[4,4]]}),[2,2])

    def test_detailed_rivers_preserve_ids_and_geographic_coverage(self):
        waters={f['id']:f for f in self.layers['waterways.geojson']['features']}
        self.assertEqual(m.DETAILED_RIVER_IDS,{'Q1653','Q46841'})
        path='quizipedia/sources/map_v2/ne_10m_rivers_lake_centerlines_scale_rank.geojson'
        source=m.checked_read(m.ROOT/path,m.SOURCES[path][0])
        path='quizipedia/sources/map_v2/ne_110m_rivers_lake_centerlines.geojson'
        old=m.checked_read(m.ROOT/path,m.SOURCES[path][0])
        for ident in m.DETAILED_RIVER_IDS:
            reference=[f['geometry'] for f in old['features'] if f['properties']['wikidataid']==ident]
            selected=[f['geometry'] for f in source['features'] if f['properties']['wikidataid']==ident]
            self.assertTrue(selected,ident)
            self.assertTrue(m.river_reference_covered(reference,selected),ident)
            self.assertTrue(m.river_segments_connected(selected),ident)
            for geometry in selected:
                self.assertTrue(m.river_near_reference(geometry,reference),ident)
            actual=waters[ident]['geometry']
            self.assertEqual(actual['type'],'MultiLineString')
            self.assertEqual(actual['coordinates'],[line for g in selected for line in m.line_points(g)])
            self.assertGreater(sum(len(line) for line in actual['coordinates']),250)
        reference=[{'type':'LineString','coordinates':[[100,40],[101,41]]}]
        distant={'type':'LineString','coordinates':[[0,0],[1,1]]}
        self.assertFalse(m.river_near_reference(distant,reference))
        self.assertFalse(m.river_reference_covered(reference,[distant]))
        self.assertFalse(m.river_segments_connected(reference+[distant]))

    def test_physical_river_detail_is_pinned_and_complete(self):
        path='quizipedia/sources/map_v2/ne_10m_rivers_lake_centerlines_scale_rank.geojson'
        source=m.checked_read(m.ROOT/path,m.SOURCES[path][0])['features']
        expected={f'ne10-river-{index}': f for index,f in enumerate(source) if f['properties']['featurecla'] in ('River','River (Intermittent)')}
        output=self.layers['rivers_detail.geojson']['features']
        self.assertEqual(len(output),3739)
        self.assertEqual({f['id'] for f in output},set(expected))
        for f in output:
            source_row=expected[f['id']]
            self.assertEqual(f['geometry'],source_row['geometry'])
            self.assertEqual(f['properties']['min_zoom'],source_row['properties']['min_zoom'])
            self.assertEqual(f['properties']['intermittent'],source_row['properties']['featurecla']=='River (Intermittent)')
            for key in ('name_en','name_ru'):
                self.assertEqual(f['properties'].get(key), source_row['properties'].get(key) or None)
            source_id = source_row['properties'].get('wikidataid') or ''
            self.assertEqual(f['properties'].get('source_water_id'), source_id if source_id.startswith('Q') and source_id[1:].isdigit() else None)
            self.assertEqual(f['properties']['kind'],'river')
        self.assertEqual(self.manifest['counts']['rivers_detail.geojson'],3739)
        self.assertIn('rivers_detail.geojson',json.loads(m.serialize_build(self.layers,self.manifest)['manifest.json'])['outputs'])

    def test_physical_lake_detail_matches_pinned_source(self):
        path='quizipedia/sources/map_v2/ne_10m_lakes.geojson'
        source=m.checked_read(m.ROOT/path,m.SOURCES[path][0])['features']
        expected={f'ne10-lake-{index}': f for index,f in enumerate(source)}
        output=self.layers['lakes_detail.geojson']['features']
        self.assertEqual(len(output),1355)
        self.assertEqual({f['id'] for f in output},set(expected))
        for f in output:
            src=expected[f['id']]
            self.assertIn(f['geometry']['type'],('Polygon','MultiPolygon'))
            self.assertEqual(f['geometry'],src['geometry'])
            self.assertEqual({k:v for k,v in f['properties'].items() if k!='water_id'},{'id':f['id'],'kind':'lake','min_zoom':src['properties']['min_zoom']})
        self.assertEqual(self.manifest['counts']['lakes_detail.geojson'],1355)
        self.assertIn('lakes_detail.geojson',json.loads(m.serialize_build(self.layers,self.manifest)['manifest.json'])['outputs'])

    def test_detail_water_ids_are_verified_and_unique(self):
        waters={f['id']:f for f in self.layers['waterways.geojson']['features']}
        lakes=self.layers['lakes_detail.geojson']['features']
        rivers=self.layers['rivers_detail.geojson']['features']
        linked_lakes=[f for f in lakes if 'water_id' in f['properties']]
        linked_rivers=[f for f in rivers if 'water_id' in f['properties']]
        self.assertEqual({f['properties']['water_id'] for f in linked_lakes}, {i for i,v in waters.items() if v['properties']['kind']=='lake'})
        self.assertEqual({f['properties']['water_id'] for f in linked_rivers}, {'Q1653','Q46841'})
        self.assertEqual(len(linked_lakes),24)
        self.assertEqual(len(linked_rivers),28)
        for f in linked_lakes:
            self.assertEqual(f['geometry'],waters[f['properties']['water_id']]['geometry'])
        for f in linked_rivers:
            ident=f['properties']['water_id']
            self.assertTrue(m.river_near_reference(f['geometry'],[waters[ident]['geometry']]))
        self.assertEqual(len({f['id'] for f in lakes+rivers}),len(lakes+rivers))

    def test_landmark_catalog_provenance_and_positions(self):
        rows=self.layers['landmarks.geojson']['features']
        catalog=m.checked_read(m.ROOT/'next/apps/quiz_app/assets/quizipedia/catalog.json',m.SOURCES['next/apps/quiz_app/assets/quizipedia/catalog.json'][0])['landmarks']
        curated=m.checked_read(m.ROOT/'quizipedia/map_v2_curated_landmarks.json',m.SOURCES['quizipedia/map_v2_curated_landmarks.json'][0])
        catalog_ids={r['id'] for r in catalog}
        self.assertEqual({f['id'] for f in rows},catalog_ids | {f['id'] for f in curated['features']})
        lookup={f['id']:f for f in rows}
        self.assertEqual(len(rows), len(lookup))
        unesco = {f['id'] for f in rows if 'unesco' in f['properties'].get('categories', [])}
        self.assertEqual(unesco, {
            'giants-causeway', 'matera-sassi', 'meteora', 'monarch-butterfly-reserve',
            'socotra', 'te-wahipounamu', 'wulingyuan',
            'ambohimanga', 'ancient-merv', 'historic-bukhara', 'hue-citadel',
            'itchan-kala', 'koutammakou-togo', 'lamu-old-town', 'luang-prabang',
            'mbanza-kongo', 'prambanan', 'saryarka-naurzum', 'simien-national-park',
            'sinharaja', 'sulaiman-too', 'svetitskhoveli', 'vat-phou',
        })
        for ident in unesco:
            properties = lookup[ident]['properties']
            self.assertTrue(properties['source_url'].startswith('https://whc.unesco.org/en/list/'))
            self.assertTrue(properties['coordinate_source_url'].startswith(properties['source_url']))
        self.assertEqual(lookup['wadi-rum']['properties']['source_url'], 'https://whc.unesco.org/en/list/1377/')
        self.assertEqual(lookup['victoria-falls']['properties']['source_url'], 'https://whc.unesco.org/en/list/509/')
        self.assertEqual(lookup['namib-sand-sea']['properties']['source_url'], 'https://whc.unesco.org/en/list/1430/')
        self.assertEqual(lookup['everglades-national-park']['properties']['source_url'], 'https://whc.unesco.org/en/list/76/')
        self.assertEqual(lookup['mount-everest']['geometry']['coordinates'],[86.925,27.988])
        self.assertEqual(lookup['denali']['geometry']['coordinates'],[-151.007,63.069])
        for ident,lon,lat in [('eiffel',2.294479,48.858296),('colosseum',12.492222,41.890278),('badaling',116.00649,40.35428)]:
            self.assertEqual(lookup[ident]['geometry']['coordinates'],[lon,lat])
        for f in rows:
            if f['id'] not in catalog_ids: continue
            for key in ('coordinate_source_url','wikidata_id','source_url','image_attribution','image_license','image_source_url','name_ru','name_en','explanation_ru','explanation_en'):
                self.assertTrue(f['properties'][key], (f['id'],key))

    def test_world_heritage_catalog(self):
        data = json.loads((m.OUT / 'landmarks_world_heritage.geojson').read_bytes())
        self.assertEqual(data['type'], 'FeatureCollection')
        features = data['features']
        self.assertGreaterEqual(len(features), 1000)
        self.assertEqual(len(features), len({f['id'] for f in features}))
        countries = {f['properties']['country_id'] for f in self.layers['countries.geojson']['features']}
        featured = self.layers['landmarks.geojson']['features']
        self.assertTrue({f['id'] for f in featured}.isdisjoint(f['id'] for f in features))
        self.assertTrue(
            {f['properties']['source_url'].rstrip('/') for f in featured}.isdisjoint(
                f['properties']['source_url'].rstrip('/') for f in features
            )
        )
        self.assertGreaterEqual(len({f['properties']['country_id'] for f in features}), 150)
        for feature in features:
            props = feature['properties']
            self.assertEqual(feature['id'], props['id'])
            self.assertIn(props['country_id'], countries, feature['id'])
            self.assertEqual(feature['geometry']['type'], 'Point')
            m.validate_geometry(feature['geometry'])
            for field in ('name_ru', 'name_en', 'explanation_ru', 'explanation_en', 'data_attribution'):
                self.assertTrue(props[field].strip(), (feature['id'], field))
            self.assertEqual(props['data_license_url'], 'https://creativecommons.org/licenses/by-sa/4.0/')
            self.assertEqual(props['coordinate_source_url'], props['source_url'] + 'maps/')

    def test_determinism_tamper_and_invalid_geometry(self):
        self.assertEqual(m.serialize_build(self.layers,self.manifest),m.serialize_build(*m.build()))
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'source';p.write_bytes(b'bad')
            with self.assertRaisesRegex(ValueError,'hash mismatch'):m.checked_read(p,'0'*64)
        for g in [{'type':'Point','coordinates':[True,0]}, {'type':'Point','coordinates':[float('nan'),0]}, {'type':'Point','coordinates':[float('inf'),0]}, {'type':'Point','coordinates':[-float('inf'),0]}, {'type':'Point','coordinates':[181,0]}, {'type':'Point','coordinates':[0,91]}, {'type':'MultiLineString','coordinates':[]}, {'type':'MultiPolygon','coordinates':[]}, {'type':'Polygon','coordinates':[[[0,0],[1,0],[1,1],[0,1]]]}]:
            with self.assertRaises(ValueError):m.validate_geometry(g)

if __name__=='__main__':unittest.main()
