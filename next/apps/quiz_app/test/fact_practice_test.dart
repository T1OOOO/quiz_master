import 'package:quiz_app/country_reading_index.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/fact_practice.dart';
import 'package:quiz_app/fact_practice_models.dart';
import 'package:quiz_app/fact_theory.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'country readings cover practice and join the exact named object',
    () async {
      final facts = await loadStudyFacts('countries');
      final index = CountryReadingIndex(facts);
      final questions = buildFactQuestions(facts);
      expect(questions.length, greaterThan(6000));
      for (final q in questions) {
        final fact = q.fact;
        final text = index.explain(fact, true);
        expect(text, isNotEmpty, reason: fact.id);
        if (fact.fieldPath.endsWith('.name'))
          expect(text, contains(fact.valueRu), reason: fact.id);
      }
    },
  );
  test('every practice section has a bilingual concept-first lesson', () {
    expect(factTheoryLessons.keys, containsAll(factPracticeSections.keys));
    for (final lesson in factTheoryLessons.values) {
      expect(lesson.ideaRu, isNotEmpty);
      expect(lesson.ideaEn, isNotEmpty);
      expect(lesson.exampleRu, isNotEmpty);
      expect(lesson.exampleEn, isNotEmpty);
      expect(Uri.tryParse(lesson.sourceUrl)?.hasScheme, isTrue);
    }
  });

  testWidgets('Theory groups related facts and supports 30 question practice', (
    tester,
  ) async {
    final data = [
      for (var i = 0; i < 32; i++)
        for (var j = 0; j < 2; j++)
          StudyFact(
            id: '$i.$j',
            scope: 'countries',
            entityId: '$i',
            nameRu: 'Страна $i',
            nameEn: 'Country $i',
            fieldPath: j == 0 ? 'capital' : 'languages',
            fieldRu: 'Сведение $j',
            fieldEn: 'Field $j',
            valueRu: 'Пример $i.$j',
            valueEn: 'Value $i.$j',
            sources: const [],
          ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: FactPracticePage(scope: 'countries', facts: data),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Country 0'), findsOneWidget);
    expect(find.text('Why Australia chose Canberra'), findsNothing);
    // Theory leads with the subject, topic and answer, never the question.
    expect(find.text('Country 0 · Field 0'), findsOneWidget);
    expect(find.textContaining('Which city is the capital?'), findsNothing);
    expect(find.textContaining('Choose the matching answer'), findsNothing);
    expect(find.byKey(const Key('fact-card-0.0')), findsOneWidget);
    expect(find.byKey(const Key('fact-card-0.1')), findsOneWidget);
    expect(find.text('Country 1'), findsNothing);
    expect(find.text('Value 0.1'), findsOneWidget);
    await tester.tap(find.byTooltip('Next card'));
    await tester.pumpAndSettle();
    expect(find.text('Country 1'), findsOneWidget);
    await tester.tap(find.text('Play · 20'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Per game · 30'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('fact-practice')));
    await tester.pumpAndSettle();
    expect(find.textContaining('question 1 of 30'), findsOneWidget);
    await tester.tap(find.byType(OutlinedButton).first);
    await tester.pumpAndSettle();
    final current = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((s) => s.startsWith('Country ') && s.contains(' · '));
    await tester.tap(find.text('Theory'));
    await tester.pumpAndSettle();
    // Theory reopens on the country of the question that was on screen.
    expect(find.text(current.split(' · ').first), findsOneWidget);
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.textContaining('question 1 of 30'), findsOneWidget);
    expect(find.byType(ExpansionTile), findsWidgets);
  });

  testWidgets(
    'long six-choice fact answers keep verdict and continuation on the phone',
    (tester) async {
      tester.view.physicalSize = const Size(320, 680);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final facts = [
        for (var i = 0; i < 6; i++)
          StudyFact(
            id: 'long-$i',
            scope: 'music',
            entityId: 'entity-$i',
            nameRu: 'Инструмент $i',
            nameEn: 'Instrument $i',
            fieldPath: 'description',
            fieldRu: 'Описание',
            fieldEn: 'Description',
            valueRu:
                'Описание $i. ${List.filled(18, 'Классическое устройство инструмента.').join(' ')}',
            valueEn:
                'Description $i. ${List.filled(18, 'Classical construction of an instrument.').join(' ')}',
            sources: const [],
          ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: FactPracticePage(scope: 'music', facts: facts),
        ),
      );
      await tester.pumpAndSettle();
      final open = find.byKey(const Key('fact-open-long-0'));
      await tester.scrollUntilVisible(
        open,
        300,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 50,
      );
      await tester.tap(open);
      await tester.pumpAndSettle();
      final choice = find.widgetWithText(OutlinedButton, facts.first.valueEn);
      if (choice.evaluate().isEmpty)
        await tester.scrollUntilVisible(
          choice,
          300,
          scrollable: find.byType(Scrollable).first,
          maxScrolls: 50,
        );
      await tester.pumpAndSettle();
      await tester.ensureVisible(choice);
      await tester.pumpAndSettle();
      final visible = tester
          .getRect(choice)
          .intersect(const Rect.fromLTRB(0, 56, 320, 680));
      expect(visible.height, greaterThan(20));
      await tester.tapAt(visible.center);
      await tester.pumpAndSettle();
      expect(find.text('Correct').hitTestable(), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Finish').hitTestable(),
        findsOneWidget,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Finish'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'phone fact practice checks canonical choices and retries a mistake',
    (tester) async {
      tester.view.physicalSize = const Size(320, 680);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final facts = [
        for (var i = 0; i < 4; i++)
          StudyFact(
            id: 'fact-$i',
            scope: 'music',
            entityId: 'entity-$i',
            nameRu: 'Инструмент $i',
            nameEn: 'Instrument $i',
            fieldPath: 'description',
            fieldRu: 'Описание',
            fieldEn: 'Description',
            valueRu: 'Описание инструмента $i',
            valueEn: 'Description of instrument $i',
            sources: const [],
          ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          supportedLocales: const [Locale('ru'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: FactPracticePage(scope: 'music', facts: facts),
        ),
      );
      await tester.pumpAndSettle();
      final question = find.byKey(const Key('fact-open-fact-0'));
      await tester.scrollUntilVisible(
        question,
        300,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 50,
      );
      await tester.tap(question);
      await tester.pumpAndSettle();
      final wrong = find.widgetWithText(
        OutlinedButton,
        'Описание инструмента 1',
      );
      await tester.ensureVisible(wrong);
      await tester.tap(wrong);
      await tester.pump();
      expect(find.text('Проверить'), findsNothing);
      expect(find.text('Пока неверно'), findsOneWidget);
      expect(
        find.textContaining('Правильный ответ: Описание инструмента 0'),
        findsOneWidget,
      );
      final finish = find.widgetWithText(FilledButton, 'Завершить');
      await tester.scrollUntilVisible(finish, 200);
      await tester.tap(finish);
      await tester.pumpAndSettle();
      expect(find.text('Верных ответов: 0 из 1'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Повторить ошибки'));
      await tester.pumpAndSettle();
      final correct = find.widgetWithText(
        OutlinedButton,
        'Описание инструмента 0',
      );
      await tester.ensureVisible(correct);
      await tester.tap(correct);
      await tester.pump();
      expect(find.text('Верно'), findsOneWidget);
      final done = find.widgetWithText(FilledButton, 'Завершить');
      await tester.scrollUntilVisible(done, 200);
      await tester.tap(done);
      await tester.pumpAndSettle();
      expect(find.text('Верных ответов: 1 из 1'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Следующий раунд'));
      await tester.pumpAndSettle();
      expect(
        find.text('Что указано в разделе «Описание» для «Инструмент 0»?'),
        findsNothing,
      );
      expect(find.text('Без рейтинга · вопрос 1 из 3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
