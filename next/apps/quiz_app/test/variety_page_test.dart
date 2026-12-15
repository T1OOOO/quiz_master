import 'package:quiz_app/quiz_emblem.dart';

import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';
import 'package:quiz_app/element_stories.dart';
import 'package:quiz_app/heavy_stories.dart';

void main() {
  testWidgets('Only unlabelled marks before choosing a brand', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: QuizApp(initialLocation: '/varieties')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('varieties-search')), 'Бренды');
    await tester.pumpAndSettle();
    final open = find.byKey(const Key('variety-branding-read'));
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Играть').first);
    await tester.pumpAndSettle();
    expect(find.byType(QuizEmblem), findsNWidgets(4));
    final pick = find.byType(OutlinedButton).first;
    await tester.ensureVisible(pick);
    await tester.tap(pick);
    await tester.pumpAndSettle();
    expect(find.byType(QuizEmblem), findsNothing);
    expect(find.text('Дальше'), findsOneWidget);
  });

  test('Every element and book has reading material', () {
    final entries = {...elementStoriesRu, ...heavyStoriesRu};
    for (var n = 1; n <= 118; n++) {
      expect(entries[n]!.toSet().length, greaterThanOrEqualTo(2));
    }
    final books =
        jsonDecode(
              File('assets/quizipedia/literature_catalog.json')
                  .readAsStringSync(),
            )['works']
            as List;
    for (final book in books) {
      expect(book['summaryRu'], isNotEmpty);
      expect(book['factRu'], isNotEmpty);
    }
  });
  for (final size in [const Size(360, 800), const Size(844, 390)]) {
    testWidgets('Variety reader and practice $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        const ProviderScope(child: QuizApp(initialLocation: '/varieties')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('varieties-search')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('varieties-search')),
        'бургер',
      );
      await tester.pumpAndSettle();
      final open = find.byKey(const Key('variety-burgers-read'));
      await tester.ensureVisible(open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.byType(VarietyPractice), findsOneWidget);
      expect(find.text('Гамбургер'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Играть').first);
      await tester.pumpAndSettle();
      expect(find.byType(OutlinedButton), findsNWidgets(4));
      await tester.tap(find.byType(OutlinedButton).first);
      await tester.pumpAndSettle();
      expect(find.text('Дальше'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
