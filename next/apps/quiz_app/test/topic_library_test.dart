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
    await tester.tap(find.byKey(const Key('study-topic-practice')));
    await tester.pumpAndSettle();
    expect(find.text('1 / 20'), findsOneWidget);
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
  sources: const [],
  questions: [
    StudyQuestion(
      id: 'terms-question-$index',
      text: 'Отдельный вопрос $index?',
      options: const ['A', 'B', 'C', 'D'],
      correctAnswer: 2,
      explanation: 'Пояснение',
      sourceRefs: const [],
    ),
  ],
);
