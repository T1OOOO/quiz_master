import 'dart:convert';
import 'dart:io';

import 'package:quiz_app/essay_pack.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart' show homeChapterIndex;

void main() {
  test('Every home topic has a distinct illustrated article and a source', () {
    final paragraphs = <String>{};
    final titles = <String>{};
    final files = Directory('assets/study/essays/source')
        .listSync()
        .where((f) => f.path.endsWith('.json'));
    expect(files.length, homeChapterIndex.length);
    for (final key in homeChapterIndex.keys) {
      final file = File(
        'assets/study/essays/source/${key.replaceFirst('/', '-')}.json',
      );
      final data = jsonDecode(file.readAsStringSync()) as Map;
      final id = key.replaceFirst('/', '-');
      final pack = jsonDecode(File(essayPackPath(id)).readAsStringSync());
      expect(pack[id], data, reason: 'Run dart run tool/pack_essays.dart');
      final body = data['body'] as String;
      expect(titles.add(data['title']), isTrue, reason: key);
      expect(
        body.split(RegExp(r'\s+')).length,
        greaterThanOrEqualTo(240),
        reason: key,
      );
      expect(body, isNot(contains('Механизм здесь важнее')));
      final blocks = body.split('\n\n');
      expect(blocks.length, greaterThanOrEqualTo(3), reason: key);
      for (final b in blocks) {
        expect(paragraphs.add(b.trim()), isTrue, reason: '$key $b');
      }
      expect(body, isNot(contains('Полезно сравнить «')), reason: key);
      if (data['extraImage'] != null) {
        expect(data['extraImage'], isNot(data['image']), reason: key);
        expect(File(data['extraImage']).existsSync(), isTrue, reason: key);
        expect(data['extraCaption'], isNotEmpty, reason: key);
      }
      for (final source in [data['source'], ...?data['sources'] as List?]) {
        final uri = Uri.parse(source);
        expect(uri.host, isNotEmpty, reason: key);
        expect(uri.scheme, 'https', reason: key);
      }
      expect(data['caption'], isNotEmpty, reason: key);
      expect(File(data['image']).existsSync(), isTrue, reason: key);
      expect(Uri.parse(data['source']).scheme, 'https', reason: key);
    }
  });
}
