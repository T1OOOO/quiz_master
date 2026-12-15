import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Natural Earth admin-1 layer has compact valid regions', () {
    final data = jsonDecode(
      File('assets/quizipedia/admin1.json').readAsStringSync(),
    ) as Map;
    final index = data['features'] as List;
    final rows = <dynamic>[];
    for (final code in index.map((r) => r['country']).toSet()..remove('-1')) {
      final regions = jsonDecode(
        File('assets/quizipedia/admin1-$code.json').readAsStringSync(),
      ) as List;
      expect(regions.every((r) => r['country'] == code), isTrue);
      final geo = jsonDecode(
        File('assets/quizipedia/map_v2/regions/outlines-$code.json')
            .readAsStringSync(),
      ) as Map;
      final general = File(
        'assets/quizipedia/map_v2/regions/general-$code.json',
      );
      if (general.existsSync()) {
        final low = jsonDecode(general.readAsStringSync()) as Map;
        expect(low.keys.toSet(), geo.keys.toSet());
      }
      final labels = jsonDecode(
        File('assets/quizipedia/map_v2/regions/labels-$code.json')
            .readAsStringSync(),
      ) as List;
      for (final r in regions) {
        expect(r.containsKey('geometry'), isFalse);
        final label = labels.singleWhere((l) => l['id'] == r['id']);
        rows.add({...r as Map, ...label as Map, 'geometry': geo[r['id']]});
      }
    }
    expect(rows.where((r) => r['flag'] != null).length, greaterThan(2300));
    expect(
      rows.where((r) => r['facts'].isNotEmpty as bool).length,
      greaterThan(2040),
    );
    for (final r in rows) {
      expect(r['nature'], hasLength(2));
      expect(r['nature'][0], contains('солнцестояние'));
      expect(r['nature'][1], contains('solstices'));
      expect(r['area'], greaterThan(0));
      expect(r['center'], hasLength(2));
      for (final fact in r['facts']) {
        expect(fact, hasLength(5));
        expect(Uri.parse(fact[2]).hasAuthority, isTrue);
      }
    }
    expect(rows.singleWhere((r) => r['iso'] == 'RU-MOW')['name_ru'], 'Москва');
    expect(
      rows.singleWhere((r) => r['iso'] == 'RU-MOS')['name_ru'],
      'Московская область',
    );
    expect(rows.singleWhere((r) => r['iso'] == 'US-AL')['rivers'], isNotEmpty);
    expect(data['schema_version'], 'qm-admin1/v2');
    expect(rows.length, greaterThan(4000));
    expect(rows.any((row) => row['country'] == 'US'), isTrue);
    expect(rows.any((row) => row['country'] == 'RU'), isTrue);
    final california = rows.firstWhere(
      (r) => r['country'] == 'US' && r['name_en'] == 'California',
    );
    final geometry = california['geometry'];
    expect(jsonEncode(geometry).length, greaterThan(5000));
    final point = geometry['type'] == 'Polygon'
        ? geometry['coordinates'][0][0]
        : geometry['coordinates'][0][0][0];
    expect(point[0], inInclusiveRange(-125, -113));
    expect(point[1], inInclusiveRange(32, 43));
    for (final row in rows) {
      expect((row['geometry'] as Map)['coordinates'], isNotEmpty);
      expect(row['name_en'], isNotEmpty);
    }
  });
}
