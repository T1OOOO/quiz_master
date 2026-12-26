import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/constellation_atlas.dart';

void main() {
  final rows = {
    for (final row
        in ((jsonDecode(
                  File('assets/quizipedia/catalog.json').readAsStringSync(),
                ) as Map)['constellations']
                as List)
            .cast<Map<String, dynamic>>())
      row['id'] as String: row,
  };

  test('evening month and latitudes follow the star coordinates', () {
    // Orion: a January evening figure that straddles the celestial equator.
    expect(constellationBestMonth(rows['ori']!), 1);
    // Crux culminates in May and stays below the horizon in most of Europe.
    expect(constellationBestMonth(rows['cru']!), 5);
    final (north, south) = constellationLatitudes(rows['cru']!);
    expect(north, inInclusiveRange(25, 28));
    expect(south, -90);
    // Ursa Minor is a northern figure seen in full from the pole.
    expect(constellationLatitudes(rows['umi']!).$1, 90);
  });

  test('every constellation has a story in both languages', () {
    final stories = jsonDecode(
      File('assets/quizipedia/constellation_stories.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    expect(stories.keys.toSet(), rows.keys.toSet());
    for (final MapEntry(:key, :value) in stories.entries) {
      for (final field in ['story_ru', 'story_en', 'find_ru', 'find_en']) {
        expect((value as Map)[field], isA<String>(), reason: '$key $field');
        expect((value[field] as String).length, greaterThan(80));
      }
    }
  });
}
