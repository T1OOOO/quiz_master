import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart' show homeChapterIndex;

void main() {
  test('Every home topic has a distinct illustrated article and a source', () {
    final paragraphs = <String>{};
    final titles = <String>{};
    final files = Directory('assets/study/essays')
        .listSync()
        .where((f) => f.path.endsWith('.json'));
    expect(files.length, homeChapterIndex.length);
    for (final key in homeChapterIndex.keys) {
      final file = File(
        'assets/study/essays/${key.replaceFirst('/', '-')}.json',
      );
      final data = jsonDecode(file.readAsStringSync()) as Map;
      final body = data['body'] as String;
      expect(titles.add(data['title']), isTrue, reason: key);
      expect(
        body.split(RegExp(r'\s+')).length,
        greaterThanOrEqualTo(90),
        reason: key,
      );
      expect(body, isNot(contains('Механизм здесь важнее')));
      final blocks = body.split('\n\n');
      expect(blocks.length, greaterThanOrEqualTo(3), reason: key);
      for (final b in blocks) {
        expect(paragraphs.add(b.trim()), isTrue, reason: '$key $b');
      }
      expect(data['caption'], isNotEmpty, reason: key);
      expect(File(data['image']).existsSync(), isTrue, reason: key);
      expect(Uri.parse(data['source']).scheme, 'https', reason: key);
    }
  });
}
