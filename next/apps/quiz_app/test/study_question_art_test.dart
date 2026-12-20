import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all practice guide questions resolve to a usable visual', () {
    Map<String, dynamic> read(String name) =>
        jsonDecode(File('assets/study/$name.json').readAsStringSync());
    final art = read('question-art');
    final images = art['questions'] as Map;
    final symbols = art['icons'] as Map;
    final bytes = File('assets/quizipedia/question-symbols.bin')
        .readAsBytesSync();
    for (final range in symbols.values) {
      final offset = range[0] as int;
      final end = offset + (range[1] as int);
      expect(end, lessThanOrEqualTo(bytes.length));
      expect(bytes.sublist(offset, offset + 4), [137, 80, 78, 71]);
    }
    final modules = [
      ...read('catalog')['modules'],
      for (final file in ['chess-practice', 'guinea-pigs', 'logic-practice'])
        read(file),
    ];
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
        expect(
          const {
            'photo',
            'focus',
            'scene',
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
        if (kind == 'photo' || kind == 'focus' || kind == 'element') {
          final path = kind == 'element' ? visual.last : visual[1];
          if (path != '')
            expect(File(path).existsSync(), isTrue, reason: '$id · $path');
        }
        if (kind == 'focus' || kind == 'scene') {
          final codes = visual.skip(kind == 'focus' ? 2 : 1);
          expect(codes.length, greaterThanOrEqualTo(2), reason: id);
          for (final code in codes) {
            expect(symbols.containsKey(code), isTrue, reason: id);
          }
        }
      }
    }
    expect(images.keys.toSet(), seen);
  });
}
