import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'the expanded music catalog has sources, lineups and distinct genres',
    () {
      final groups = jsonDecode(
        File('assets/quizipedia/music_bands.json').readAsStringSync(),
      ) as List;
      expect(groups, hasLength(greaterThanOrEqualTo(35)));
      final ids = <String>{};
      final genres = <String>{};
      for (final row in groups.cast<Map<String, dynamic>>()) {
        expect(ids.add(row['id'] as String), isTrue);
        expect(row['summary_ru'], isNotEmpty);
        expect(row['summary_en'], isNotEmpty);
        genres.addAll((row['genres'] as List).cast<String>());
        expect(row['members'], hasLength(greaterThanOrEqualTo(2)));
        for (final member in row['members'] as List) {
          expect(member['role_ru'], isNotEmpty);
          expect(member['role_en'], isNotEmpty);
        }
        expect(row['sources'], isNotEmpty);
        for (final source in row['sources'] as List) {
          expect(Uri.parse(source['url'] as String).scheme, 'https');
        }
      }
      expect(genres, containsAll(['rock', 'pop', 'hiphop', 'electronic']));
      expect(
        groups
            .where((g) => (g['changes'] as List?)?.isNotEmpty ?? false)
            .length,
        greaterThanOrEqualTo(20),
      );
    },
  );
}
