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
        if (kind == 'dna') {
          final answer = (row['options'] as List)[row['correct_answer'] as int];
          expect(visual[2], answer, reason: id);
        }
        if (kind == 'photo' || kind == 'element') {
          final path = kind == 'element' ? visual.last : visual[1];
          if (path != '')
            expect(File(path).existsSync(), isTrue, reason: '$id · $path');
        }
        if (kind == 'photo' && visual.length > 2) {
          expect(visual, hasLength(6), reason: id);
          expect(visual[3], isNotEmpty, reason: id);
          expect(Uri.parse(visual[4]).scheme, 'https', reason: id);
          expect(Uri.parse(visual[5]).scheme, 'https', reason: id);
        }
        if (kind == 'scene') {
          expect(visual.length, greaterThanOrEqualTo(3), reason: id);
          for (final code in visual.skip(1)) {
            expect(symbols.containsKey(code), isTrue, reason: id);
          }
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
            final source = Uri.parse(visual[7]);
            expect(source.scheme, 'https', reason: id);
            expect(source.host, isNotEmpty, reason: id);
            if (visual[6] != '') expect(Uri.parse(visual[6]).scheme, 'https');
          }
        }
      }
    }
    expect(images.keys.toSet(), seen);
  });

  test('questions written around a photo show it during practice', () {
    Map<String, dynamic> read(String name) =>
        jsonDecode(File('assets/study/$name.json').readAsStringSync());
    final images = read('question-art')['questions'] as Map;
    final topics = {
      for (final module in read('catalog')['modules'])
        module['id'] as String: module['questions'] as List,
    };
    const minimum = {
      'library-art': 44,
      'library-teams': 42,
      'library-fruit': 3,
      'library-salads': 4,
      'library-classics': 1,
      'study-drinks-world': 50,
      'study-rare-plants': 50,
      'study-sports-portraits': 50,
      'study-world-dishes': 50,
    };
    final pictured = <String, String>{};
    for (final MapEntry(key: id, value: least) in minimum.entries) {
      var shown = 0;
      for (final row in topics[id]!) {
        final visual = images[row['id']] as List;
        // Credited atlas photos only illustrate the study guide.
        if (visual.first != 'photo' || visual.length > 2) continue;
        expect(row['illustration_asset'], visual[1], reason: row['id']);
        pictured[row['text']] = visual[1];
        shown++;
      }
      expect(shown, greaterThanOrEqualTo(least), reason: id);
    }
    // The mixed topics copy questions, so they must copy the picture too.
    for (final MapEntry(key: id, value: rows) in topics.entries) {
      if (!id.startsWith('mix-')) continue;
      for (final row in rows) {
        final path = pictured[row['text']];
        if (path != null) {
          expect(row['illustration_asset'], path, reason: row['id']);
        }
      }
    }
  });
}
