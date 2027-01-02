import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';
import 'package:quiz_app/l10n/app_localizations.dart';

void main() {
  testWidgets('chapter theory includes a worked practice guide', (
    tester,
  ) async {
    final module = _module(0);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studyModulesProvider.overrideWith((_) async => [module]),
        ],
        child: MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StudyArticlePage(
            moduleId: module.id,
            chapterQuestions: module.questions,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Текст статьи', findRichText: true), findsOneWidget);
    expect(find.text('Вопрос: Отдельный вопрос 0?'), findsOneWidget);
    expect(find.text('Полный разбор практики · 1'), findsOneWidget);
  });

  testWidgets('a library chapter opens its article and its own questions', (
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
    expect(find.byKey(const Key('study-back-to-library')), findsOneWidget);
    expect(find.byKey(const Key('study-next-article')), findsOneWidget);
    expect(find.text('Вопрос: Отдельный вопрос 0?'), findsOneWidget);
    expect(find.text('Полный разбор практики · 1'), findsOneWidget);
    await tester.ensureVisible(find.text('Практика'));
    await tester.tap(find.text('Практика'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 1'), findsOneWidget);
    final question = tester.widget<QuestionCard>(find.byType(QuestionCard));
    expect(question.question.stem, contains('Отдельный вопрос 0'));
    // The badge of the first answer is "A" too.
    await tester.tap(find.text('A').last);
    await tester.pumpAndSettle();
    expect(find.text('Источник 0'), findsOneWidget);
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
