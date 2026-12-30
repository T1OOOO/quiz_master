import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all practice guide questions resolve to a usable visual', () {
    Map<String, dynamic> read(String name) =>
        jsonDecode(File('assets/study/$name.json').readAsStringSync());
    final art = read('question-art');
    final images = art['questions'] as Map;
    final modules = [
      ...read('catalog')['modules'],
      for (final file in ['chess-practice', 'guinea-pigs', 'logic-practice'])
        read(file),
    ];
    final packs = <String, List<int>>{};
    final seen = <String>{};
    final subjects = <String, String>{};
    for (final module in modules) {
      for (final row in module['questions']) {
        final id = row['id'] as String;
        expect(seen.add(id), isTrue, reason: id);
        final visual = images[id] as List?;
        expect(visual, isNotNull, reason: id);
        final text = row['text'] as String;
        expect(
          subjects.putIfAbsent(jsonEncode(visual), () => text),
          text,
          reason: id,
        );
        final kind = visual!.first;
        // A Windows file lookup accepts separators that fail in asset URLs.
        for (final value in visual.whereType<String>()) {
          if (value.startsWith('assets')) {
            expect(value, isNot(contains(r'\')), reason: '$id · $value');
          }
        }
        expect(
          const {
            'photo',
            'picture',
            'pair',
            'coat',
            'dna',
            'freq',
            'force',
            'mass',
            'units',
            'latitude',
            'moon',
            'element',
            'contour',
            'scale',
            'word',
            'compare',
          },
          contains(kind),
          reason: id,
        );
        if (kind == 'dna') {
          final answer = (row['options'] as List)[row['correct_answer'] as int];
          expect(visual[2], answer, reason: id);
        }
        if (kind == 'photo' || kind == 'element') {
          final path = kind == 'element' ? visual.last : visual[1];
          if (path != '')
            expect(File(path).existsSync(), isTrue, reason: '$id · $path');
        }
        if (kind == 'pair' || kind == 'coat') {
          expect(File(visual[1]).existsSync(), isTrue);
          if (kind == 'pair') {
            expect(File(visual[2]).existsSync(), isTrue);
          } else {
            expect(
              int.parse(visual[2]),
              inInclusiveRange(0, 3 * int.parse(visual[3]) - 1),
            );
          }
        }
        if (kind == 'picture') {
          final bytes = packs.putIfAbsent(
            visual[1],
            () => File(visual[1]).readAsBytesSync(),
          );
          final start = int.parse(visual[2]);
          final end = start + int.parse(visual[3]);
          expect(end, lessThanOrEqualTo(bytes.length), reason: id);
          expect(ascii.decode(bytes.sublist(start, start + 4)), 'RIFF');
          expect(ascii.decode(bytes.sublist(start + 8, start + 12)), 'WEBP');
          if (visual.length > 4) {
            expect(visual, hasLength(8));
            expect(visual[5], isNotEmpty);
            expect(Uri.parse(visual[7]).host, 'commons.wikimedia.org');
            if (visual[6] != '') expect(Uri.parse(visual[6]).scheme, 'https');
          }
        }
      }
    }
    // capital-XX rows are country photos, not study questions.
    expect(
      images.keys
          .where((key) => !(key as String).startsWith('capital-'))
          .toSet(),
      seen,
    );
  });
}
