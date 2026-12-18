import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('question readings cover every quiz and the full reference sets', () {
    final rounds =
        jsonDecode(
              File('assets/study/round-materials.json').readAsStringSync(),
            )['rounds']
            as List;
    final quizzes = <String>{};
    final covered = <String>{};
    final counts = <String, int>{};
    const complete = {
      'prep-musicals',
      'prep-compositions',
      'prep-history-events',
      'film-craft-20261013',
      'prep-opera',
    };
    final seen = <String>{};
    var total = 0;
    for (final round in rounds) {
      final id = round['quiz_id'] as String;
      quizzes.add(id);
      for (final item in round['materials']) {
        total++;
        final related = item['related'];
        if (related != null) expect(related, hasLength(3));
        final article = item['reading'];
        if (complete.contains(id) || article?['kind'] == 'geo') {
          seen.add(id);
          final parts = (item['explanation'] as String).split('\n');
          final content =
              [
                  ...parts.skip(2),
                  if (article != null && article['kind'] != 'context') ...[
                    article['body'] as String,
                    if (article['fact'] case final String fact) fact,
                  ],
                ].map((p) => p.trim()).toSet()
                ..remove(parts.first)
                ..remove(parts[1].replaceFirst('Ответ: ', ''));
          final text = content.join(' ').trim().replaceAll(RegExp(r'\s+'), ' ');
          expect(
            text.length,
            greaterThanOrEqualTo(350),
            reason: '$id ${parts.first}',
          );
        }
        if (article == null) continue;
        covered.add(id);
        for (final field in ['title', 'body']) {
          expect((article[field] as String).trim(), isNotEmpty, reason: id);
        }
        final kind = article['kind'] as String;
        if (kind == 'questionArticle') {
          final body = (article['body'] as String).trim();
          final fact = (article['fact'] as String).trim();
          expect(body.length, greaterThanOrEqualTo(200), reason: id);
          expect(fact.length, greaterThanOrEqualTo(50), reason: id);
          expect('$body $fact'.length, greaterThanOrEqualTo(350), reason: id);
          expect(item['related'], isNull, reason: id);
        }
        counts[kind] = (counts[kind] ?? 0) + 1;
      }
    }
    expect(complete.difference(seen), isEmpty);
    expect(total, greaterThanOrEqualTo(6747));
    expect(quizzes.length, greaterThanOrEqualTo(120));
    expect(quizzes.difference(covered), isEmpty);
    expect(counts['questionArticle'], greaterThanOrEqualTo(500));
    expect(counts['geo'], greaterThanOrEqualTo(870));
    expect(counts['book']! + counts['retelling']!, greaterThanOrEqualTo(100));
    for (final kind in ['ballet', 'painting', 'opera']) {
      expect(counts[kind], greaterThanOrEqualTo(50));
    }
  });
}
