import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Natural Earth admin-1 layer has compact valid regions', () {
    final data = jsonDecode(
      File('assets/quizipedia/admin1.json').readAsStringSync(),
    ) as Map;
    final rows = data['features'] as List;
    expect(data['schema_version'], 'qm-admin1/v1');
    expect(rows.length, greaterThan(4000));
    expect(rows.any((row) => row['country'] == 'US'), isTrue);
    expect(rows.any((row) => row['country'] == 'RU'), isTrue);
    final california = rows.firstWhere(
      (r) => r['country'] == 'US' && r['name_en'] == 'California',
    );
    final geometry = california['geometry'];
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
