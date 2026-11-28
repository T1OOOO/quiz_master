import json
from collections import Counter
from pathlib import Path
import re
import unittest
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[1]
ASSET = ROOT / 'next/apps/quiz_app/assets/quizipedia/map_v2/history_events.json'

class HistoryEventsTest(unittest.TestCase):
    def test_records_have_dates_locations_and_sources(self):
        records = json.loads(ASSET.read_text(encoding='utf-8'))['records']
        self.assertGreaterEqual(len(records), 499)
        self.assertGreaterEqual(len({c for r in records for c in r['countries']}), 228)
        self.assertGreaterEqual(
            len({c for r in records if r['start'] <= 1800 for c in r['countries']}), 206
        )
        self.assertEqual(len({r['id'] for r in records}), len(records))
        self.assertEqual({(r['start'] - 1) // 100 + 1 for r in records}, {16, 17, 18, 19, 20})
        per_century = Counter((r['start'] - 1) // 100 + 1 for r in records)
        for century, minimum in [(16, 100), (17, 108), (18, 115)]:
            self.assertGreaterEqual(per_century[century], minimum, century)
        labels = json.loads((ASSET.parent / 'country_labels.geojson').read_text(encoding='utf-8'))
        country_ids = {f['properties']['country_id'] for f in labels['features']}
        self.assertEqual(len(records), len({(r['title_ru'], r['start']) for r in records}))
        self.assertTrue({'epidemic', 'war', 'science', 'treaty'} <= {r['kind'] for r in records})
        self.assertGreaterEqual(sum('location' in r for r in records), 180)
        for r in records:
            if 'location' in r:
                lon, lat = r['location']
                self.assertTrue(-180 <= lon <= 180 and -90 <= lat <= 90, r['id'])
                self.assertTrue(r['place_ru'].strip() and r['place_en'].strip(), r['id'])
            self.assertTrue(1501 <= r['start'] <= r['end'] <= 2000, r['id'])
            self.assertIn(r['kind'], {
                'war', 'event', 'epidemic', 'health', 'revolution', 'disaster',
                'treaty', 'science', 'culture', 'independence', 'exploration',
            })
            self.assertTrue(r['countries'])
            self.assertEqual(len(r['countries']), len(set(r['countries'])))
            self.assertTrue(all(re.fullmatch(r'[A-Z]{2}', c) for c in r['countries']))
            self.assertTrue(set(r['countries']) <= country_ids, r['id'])
            for key in ('title_ru', 'title_en', 'summary_ru', 'summary_en'):
                self.assertTrue(r[key].strip(), (r['id'], key))
            self.assertEqual(urlparse(r['source_url']).scheme, 'https')
        self.assertTrue(any(r['kind'] == 'war' and r['end'] > r['start'] for r in records))

    def test_new_early_events_match_country_and_date_filters(self):
        records = json.loads(ASSET.read_text(encoding='utf-8'))['records']
        for country, year, event_id in [
            ('LA', 1566, 'la-pha-that-luang-1566'),
            ('MN', 1586, 'mn-erdene-zuu-1586'),
            ('ID', 1620, 'id-aceh-iskandar-muda'),
            ('UZ', 1619, 'uz-sher-dor-1619'),
            ('MG', 1790, 'mg-ambohimanga-fortifications'),
            ('TH', 1782, 'th-bangkok-capital-1782'),
            ('HN', 1538, 'hn_lempira_1537'),
            ('TV', 1568, 'tv_mendana_nui_1568'),
            ('BF', 1690, 'bf_loropeni_gan_1700'),
            ('TT', 1699, 'tt_arena_uprising_1699'),
            ('AM', 1771, 'am-etchmiadzin-press-1771'),
            ('KM', 1792, 'km-mutsamudu-capital-1792'),
        ]:
            visible = [r for r in records if country in r['countries'] and r['start'] <= year <= r['end']]
            self.assertIn(event_id, {r['id'] for r in visible}, (country, year))

if __name__ == '__main__':
    unittest.main()
