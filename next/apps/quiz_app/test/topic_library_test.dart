import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';

void main() {
  testWidgets('a library chapter opens its article and a full topic round', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final modules = [for (var i = 0; i < 20; i++) _module(i)];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          discoveryCatalogProvider.overrideWith((ref) async => []),
          studyModulesProvider.overrideWith((ref) async => modules),
        ],
        child: QuizApp(
          initialLocation: Uri(
            path: '/library',
            queryParameters: {'folder': 'Филология/Языковые термины'},
          ).toString(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final entry = find.byKey(const Key('study-module-terms-test-0'));
    expect(entry, findsOneWidget);
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.text('Материал 0'), findsOneWidget);
    final heading = find.byKey(const Key('study-answer-heading'));
    await tester.scrollUntilVisible(heading, 100);
    expect(heading, findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Источник 0'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('study-topic-practice')));
    await tester.tap(find.byKey(const Key('study-topic-practice')));
    await tester.pumpAndSettle();
    expect(find.text('1 / 20'), findsOneWidget);
    final question = tester.widget<QuestionCard>(find.byType(QuestionCard));
    final sourceNumber = question.question.stem
        .split('\n')
        .first
        .split(' ')
        .last;
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(find.text('Источник $sourceNumber'), findsOneWidget);
  });
}

StudyModule _module(int index) => StudyModule(
  id: 'terms-test-$index',
  title: 'Материал $index',
  description: 'Описание',
  category: 'Языковые термины',
  readingMinutesEstimate: 2,
  articleMarkdown: 'Текст статьи',
  objectives: const [],
  sourceQuizIds: const [],
  sources: [
    StudySource(
      id: 'main',
      title: 'Источник $index',
      url: 'https://example.org/$index',
    ),
  ],
  questions: [
    StudyQuestion(
      id: 'terms-question-$index',
      text: 'Отдельный вопрос $index?',
      options: const ['A', 'B', 'C', 'D'],
      correctAnswer: 2,
      explanation: 'Пояснение',
      sourceRefs: const ['main'],
    ),
  ],
);
