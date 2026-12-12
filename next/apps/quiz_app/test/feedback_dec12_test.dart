import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiz_app/main.dart';

void main() {
  test('guinea pig practice has 20 explained questions, each with six distinct choices and known sources', () {
    final m = StudyModule.fromJson(
      jsonDecode(File('assets/study/guinea-pigs.json').readAsStringSync()),
    );
    expect(m.questions, hasLength(20));
    final sources = m.sources.map((x) => x.id).toSet();
    for (final q in m.questions) {
      expect(q.options.toSet(), hasLength(6));
      expect(q.correctAnswer, inInclusiveRange(0, 5));
      expect(q.sourceRefs, isNotEmpty);
      expect(q.sourceRefs.every(sources.contains), isTrue);
      expect(q.explanation, isNotEmpty);
    }
  });
  testWidgets(
    'Nature opens illustrated animal groups before individual quizzes',
    (tester) async {
      tester.view.physicalSize = const Size(361, 682);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final pigs = StudyModule.fromJson(
        jsonDecode(File('assets/study/guinea-pigs.json').readAsStringSync()),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith(
              (_) async => [
                const CatalogPack(
                  'cats-breeds',
                  'Породы',
                  'Кошки',
                  'Природа',
                  25,
                ),
              ],
            ),
            studyModulesProvider.overrideWith((_) async => [pigs]),
          ],
          child: const QuizApp(initialLocation: '/quizipedia?topic=Природа'),
        ),
      );
      await tester.pumpAndSettle();
      for (final id in ['cats', 'dogs', 'guinea-pigs', 'birds']) {
        expect(find.byKey(ValueKey('nature:$id')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('/play/cats')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('nature:cats')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('/play/cats')), findsOneWidget);
      expect(find.byKey(const ValueKey('/play/dogs')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}
