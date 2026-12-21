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
    expect(find.text('Origin: Region 0', findRichText: true), findsOneWidget);
    // Each fact is its own card: subject and topic above the answer.
    final card = find.byKey(const Key('fact-card-instrument-0-description'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(
        of: card,
        matching: find.text('Instrument 0 · Description'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Description 0')),
      findsOneWidget,
    );
    expect(find.textContaining('What is listed under'), findsNothing);
  });

  testWidgets('country theory cards lay comparisons out as labelled chips', (
    tester,
  ) async {
    StudyFact fact(
      String code,
      String name,
      String path,
      String field,
      String value,
    ) => StudyFact(
      id: '$code-$path',
      scope: 'countries',
      entityId: path.endsWith('.relation')
          ? '$code:${path.replaceAll('.', ':')}'
          : code,
      nameRu: name,
      nameEn: name,
      fieldPath: path,
      fieldRu: field,
      fieldEn: field,
      valueRu: value,
      valueEn: value,
      sources: const [
        FactSource(
          url: 'https://example.test/factbook',
          titleRu: 'Справочник',
          titleEn: 'Factbook',
        ),
      ],
    );
    final facts = [
      for (final (code, name, region, capital, resources) in [
        (
          'AD',
          'Andorra',
          'Europe',
          'Andorra la Vella',
          ['hydropower', 'iron', 'lead', 'timber'],
        ),
        // A second country supplies the wrong choices for practice.
        ('JP', 'Japan', 'Asia', 'Tokyo', ['fish', 'coal', 'gold', 'copper']),
      ]) ...[
        fact(code, name, 'region', 'Region', region),
        fact(code, name, 'capital', 'Capital', capital),
        for (final item in resources) ...[
          fact(code, name, 'links.resource.$item.name', 'Resource', item),
          fact(
            code,
            name,
            'links.resource.$item.relation',
            'Link: $item',
            'Natural resource of $item',
          ),
        ],
      ],
    ];
    await tester.binding.setSurfaceSize(const Size(900, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: FactPracticePage(scope: 'countries', facts: facts),
      ),
    );
    await tester.pumpAndSettle();

    final card = find.byKey(
      const Key('fact-card-AD-links.resource.hydropower.name'),
    );
    expect(card, findsOneWidget);
    Finder inCard(Finder matching) =>
        find.descendant(of: card, matching: matching);
    expect(inCard(find.text('Andorra · Resource')), findsOneWidget);
    expect(inCard(find.text('hydropower')), findsOneWidget);
    expect(find.textContaining('Choose the matching answer'), findsNothing);
    expect(inCard(find.text('Compare')), findsOneWidget);
    expect(
      inCard(find.text('iron — Natural resource of iron', findRichText: true)),
      findsOneWidget,
    );
    // The region and capital lines stay labelled rows, not comparisons.
    expect(
      inCard(find.text('Andorra\nEurope', findRichText: true)),
      findsOneWidget,
    );
    expect(
      inCard(find.text('Capital\nAndorra la Vella', findRichText: true)),
      findsOneWidget,
    );
    expect(inCard(find.text('Related facts')), findsOneWidget);
    expect(
      inCard(find.text('Capital: Andorra la Vella', findRichText: true)),
      findsOneWidget,
    );
    expect(inCard(find.text('Answer source: Factbook')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
