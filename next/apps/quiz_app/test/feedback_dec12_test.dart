import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/knowledge_map/country_label_layout.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiz_app/main.dart';

void main() {
  test('a large clipped country moves to the center of its visible land', () {
    final country = {
      'properties': {'country_id': 'A'},
      'geometry': {
        'type': 'Polygon',
        'coordinates': [
          [
            [-25, 0],
            [12, 0],
            [12, 10],
            [-25, 10],
            [-25, 0],
          ],
        ],
      },
    };
    final label = {
      'properties': {'country_id': 'A'},
      'geometry': {
        'type': 'Point',
        'coordinates': [1, 5],
      },
    };
    final pos = visibleCountryLabelAnchors(
      [label],
      [country],
      const GeoViewport(west: 0, east: 10, south: 0, north: 10),
      previous: const {'A': (1.0, 5.0)},
      centerClipped: true,
    );
    expect(pos['A']!.$1, closeTo(5, .1));
    expect(pos['A']!.$2, closeTo(5, .1));
  });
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
