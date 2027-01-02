import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';

void main() {
  testWidgets('the feedback button steps aside while reading down', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final article = StudyModule(
      id: 'a',
      title: 'A',
      description: 'D',
      category: 'Океан',
      readingMinutesEstimate: 1,
      articleMarkdown: List.filled(60, 'A paragraph to read.').join('\n\n'),
      objectives: const [],
      sourceQuizIds: const [],
      sources: const [],
      questions: const [],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studyModulesProvider.overrideWith((ref) async => [article]),
        ],
        child: const QuizApp(
          initialLocation: '/study/a',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final button = find.byTooltip('Send feedback');
    expect(tester.getRect(button).right, lessThan(400));
    await tester.dragFrom(const Offset(180, 600), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.getRect(button).left, greaterThan(400));
    await tester.dragFrom(const Offset(180, 400), const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(tester.getRect(button).right, lessThan(400));
    expect(tester.takeException(), isNull);
  });
}
