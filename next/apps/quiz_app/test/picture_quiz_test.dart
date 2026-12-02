import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/picture_quiz.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('licensed media has working asset paths and source metadata', () async {
    for (final (pack, count) in [
      ('paintings', 8),
      ('plants', 6),
      ('classical', 5),
    ]) {
      final rows = jsonDecode(
        await rootBundle.loadString('assets/quizipedia/picture_$pack.json'),
      ) as List;
      expect(rows, hasLength(count));
      for (final row in rows) {
        expect(Uri.parse(row['source'] as String).scheme, 'https');
        expect(row['license'], isNotEmpty);
        final media = await rootBundle.load(row['asset'] as String);
        expect(media.lengthInBytes, greaterThan(4096));
      }
    }
  });

  test('a round uses unique answers and offers four choices per question', () {
    final entries = [
      for (var index = 0; index < 12; index++)
        PictureEntry(name: 'Entry $index', asset: 'image-$index.webp'),
    ];
    final round = buildPictureRound([...entries, entries.first], Random(42));
    expect(round, hasLength(8));
    expect(round.map((question) => question.answer.name).toSet(), hasLength(8));
    for (final question in round) {
      expect(question.options.toSet(), hasLength(4));
      expect(question.options, contains(question.answer.name));
    }
  });
}
