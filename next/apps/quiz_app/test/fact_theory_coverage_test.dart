import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/fact_practice.dart';
import 'package:quiz_app/fact_practice_models.dart';

void main() {
  test(
    'every fact-practice question has an answer and reading context',
    () async {
      for (final scope in factPracticeSections.keys) {
        final facts = await loadStudyFacts(scope);
        final questions = buildFactQuestions(facts);
        expect(questions, isNotEmpty, reason: scope);
        expect(
          questions.map((question) => question.fact.id).toSet(),
          facts.map((fact) => fact.id).toSet(),
          reason: '$scope: every practice fact must appear in theory',
        );

        final values = <(String, String), Set<String>>{};
        for (final fact in facts) {
          values
              .putIfAbsent((fact.scope, fact.entityId), () => <String>{})
              .add(fact.valueRu);
        }
        for (final question in questions) {
          final fact = question.fact;
          expect(fact.valueRu.trim(), isNotEmpty, reason: fact.id);
          expect(fact.valueEn.trim(), isNotEmpty, reason: fact.id);
          if (values[(fact.scope, fact.entityId)]!.length > 1) {
            expect(
              question.contextFacts,
              isNotEmpty,
              reason: '${fact.id}: sibling facts must be shown in theory',
            );
            expect(
              question.contextFacts.every(
                (other) =>
                    other.scope == fact.scope &&
                    other.entityId == fact.entityId &&
                    other.id != fact.id,
              ),
              isTrue,
              reason: '${fact.id}: context must stay with the same subject',
            );
          }
        }
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );

  testWidgets('theory shows labelled sibling facts with every answer', (
    tester,
  ) async {
    final facts = [
      for (var i = 0; i < 4; i++) ...[
        StudyFact(
          id: 'instrument-$i-description',
          scope: 'music',
          entityId: 'instrument-$i',
          nameRu: 'Инструмент $i',
          nameEn: 'Instrument $i',
          fieldPath: 'description',
          fieldRu: 'Описание',
          fieldEn: 'Description',
          valueRu: 'Описание $i',
          valueEn: 'Description $i',
          sources: const [],
        ),
        StudyFact(
          id: 'instrument-$i-origin',
          scope: 'music',
          entityId: 'instrument-$i',
          nameRu: 'Инструмент $i',
          nameEn: 'Instrument $i',
          fieldPath: 'origin',
          fieldRu: 'Происхождение',
          fieldEn: 'Origin',
          valueRu: 'Регион $i',
          valueEn: 'Region $i',
          sources: const [],
        ),
      ],
    ];
    await tester.pumpWidget(
      MaterialApp(
        home: FactPracticePage(scope: 'music', facts: facts),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Related facts'), findsWidgets);
    expect(find.text('Origin: Region 0'), findsOneWidget);
  });
}
