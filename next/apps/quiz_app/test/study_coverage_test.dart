import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Study answers have context and mixed questions keep the right facts',
    () {
      Map<String, dynamic> load(String name) =>
          jsonDecode(File('assets/study/$name.json').readAsStringSync())
              as Map<String, dynamic>;
      final modules = [
        ...(load('catalog')['modules'] as List).cast<Map<String, dynamic>>(),
        for (final file in Directory(
          'assets/study',
        ).listSync().whereType<File>())
          if (file.path.endsWith('.json') &&
              !const {
                'catalog.json',
                'question-art.json',
                'capital-notes.json',
                'english.json',
                'question-articles.json',
                'round-materials.json',
              }.contains(file.uri.pathSegments.last))
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>,
      ];
      final questions = <String, Map<String, dynamic>>{};
      for (final module in modules) {
        for (final q
            in (module['questions'] as List).cast<Map<String, dynamic>>()) {
          final id = q['id'] as String;
          expect(questions.containsKey(id), isFalse, reason: id);
          questions[id] = q;
          final fact = (q['additional_fact'] as String?)?.trim() ?? '';
          final explanation = (q['explanation'] as String).trim();
          expect(explanation, isNotEmpty, reason: id);
          expect(fact.length, greaterThanOrEqualTo(60), reason: id);
          expect(
            explanation.length + fact.length,
            greaterThanOrEqualTo(150),
            reason: id,
          );
          expect(fact, isNot(contains(explanation)), reason: id);
        }
      }
      expect(questions.length, greaterThanOrEqualTo(3032));
      String answer(Map<String, dynamic> q) =>
          q['options'][q['correct_answer']] as String;
      for (final id in questions.keys.where((id) => id.startsWith('mix-'))) {
        final q = questions[id]!;
        final base = questions[id.split('-').skip(2).join('-')]!;
        final same = q['text'] == base['text'] && answer(q) == answer(base);
        expect(
          q['additional_fact'] == base['additional_fact'],
          same,
          reason: id,
        );
      }
    },
  );
}
