import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/knowledge_map/geo_guide.dart';
import 'package:quiz_app/knowledge_map/place_article.dart';

void main() {
  final root = Directory('assets/quizipedia');
  dynamic read(String path) =>
      jsonDecode(File('${root.path}/$path').readAsStringSync());
  final guide = GeoGuide(read('geo-guide.json') as Map<String, dynamic>);
  final places = read('geo-places.json') as Map;
  test('Every atlas region offers a settlement or a sight.', () {
    final all = <String>{};
    for (final f in root.listSync().whereType<File>().where(
      (f) => RegExp(r'admin1-[A-Z0-9]+\.json$').hasMatch(f.path),
    )) {
      final rows = jsonDecode(f.readAsStringSync()) as List;
      for (final r in rows) {
        all.add(r['id']);
        expect(
          places[r['id']],
          contains(
            predicate(
              (row) =>
                  row is List && (row.first == 'city' || row.first == 'sight'),
            ),
          ),
          reason: r['id'],
        );
      }
    }
    expect(all.length, 4575);
    expect(places.keys.toSet(), all);
    for (final key in guide.regions.keys) {
      expect(all.contains(key), true, reason: key);
    }
    final packs = <String, List<int>>{};
    for (final entry in [
      ...guide.waters.values,
      ...guide.regions.values.expand((r) => r as List),
    ]) {
      if (entry['photo'] case final List pic) {
        expect(File(pic[0]).existsSync(), true);
        if ((pic[0] as String).endsWith('.bin')) {
          final bytes = packs.putIfAbsent(
            pic[0],
            () => File(pic[0]).readAsBytesSync(),
          );
          final offset = pic[5] as int;
          final length = pic[6] as int;
          expect(offset + length, lessThanOrEqualTo(bytes.length));
          expect(ascii.decode(bytes.sublist(offset + 8, offset + 12)), 'WEBP');
          final h = bytes.sublist(offset + 4, offset + 8);
          expect(h[0] + (h[1] << 8) + (h[2] << 16) + (h[3] << 24) + 8, length);
        }
        expect(pic[1], isNotEmpty);
        expect(pic[2], isNotEmpty);
        expect(Uri.parse(pic[3]).host, 'commons.wikimedia.org');
      }
    }
  });
  test(
    'All detailed lake outlines are linked, rivers retain canonical identity',
    () {
      final lakes = read('map_v2/lakes_detail.geojson')['features'] as List;
      for (final l in lakes) {
        final p = l['properties'] as Map;
        guide.identify(p);
        expect(guide.waters[p['water_id']]?['kind'], 'lake');
      }
      for (final q in ['Q5513', 'Q626', 'Q1653', 'Q15288', 'Q3392']) {
        expect(guide.waters[q]?['body'], isNotEmpty, reason: q);
        expect(guide.waters[q]?['photo'], isNotEmpty, reason: q);
      }
    },
  );
  test('Reject a namesake and keep all valid location chips', () {
    final row = {'kind': 'city', 'x': 30, 'y': 61};
    expect(
      PlaceArticle.matches(row, {
        'coordinates': [
          {'lat': 60, 'lon': 30},
        ],
      }),
      false,
    );
    expect(
      PlaceArticle.matches(row, {
        'coordinates': [
          {'lat': 61.01, 'lon': 30},
        ],
      }),
      true,
    );
    expect(
      PlaceArticle.matches(
        {'id': 'Q626'},
        {
          'pageprops': {'wikibase_item': 'Q5513'},
        },
      ),
      false,
    );
    expect(
      GeoGuide.combine([
        {'name_ru': 'Москва', 'name_en': 'Moscow'},
      ], places['RUS-2365']).where((p) => p['name_ru'] == 'Москва').length,
      1,
    );
  });
  testWidgets(
    'An interactive sight picker fits small screens and updates the article',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: GuidePanel(
                entries: [
                  for (final title in ['А', 'Б'])
                    {
                      'name_ru': title,
                      'kind': 'heritage',
                      'body': 'Описание $title',
                      'photo': [
                        'assets/missing.jpg',
                        'Author',
                        'CC0',
                        'https://commons.wikimedia.org',
                        '',
                      ],
                    },
                ],
                ru: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Описание А'), findsOneWidget);
      await tester.tap(find.byType(ChoiceChip).last);
      await tester.pumpAndSettle();
      expect(find.text('Описание Б'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('A city chip reports its coordinates to the atlas', (
    tester,
  ) async {
    Map? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GuidePanel(
            entries: const [
              {
                'name_ru': 'Кокшетау',
                'name_en': 'Kokshetau',
                'kind': 'city',
                'x': 69.39,
                'y': 53.28,
              },
              {
                'name_ru': 'Щучинск',
                'name_en': 'Shchuchinsk',
                'kind': 'city',
                'x': 70.20,
                'y': 52.93,
              },
            ],
            ru: true,
            onCitySelected: (city) => selected = city,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Щучинск'));
    await tester.pumpAndSettle();
    expect(selected?['name_ru'], 'Щучинск');
    expect(selected?['x'], 70.20);
  });
}
