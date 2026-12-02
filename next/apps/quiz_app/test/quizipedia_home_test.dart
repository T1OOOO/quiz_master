import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/organ_atlas.dart';
import 'package:quiz_app/quizipedia.dart';

void main() {
  for (final size in [
    const Size(320, 680),
    const Size(844, 390),
    const Size(1280, 800),
  ]) {
    testWidgets('simple home keeps three entry points at $size', (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var mapOpens = 0;
      var quizOpens = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: QuizipediaPage(
            simpleHome: true,
            onOpenMap: () => mapOpens++,
            onExit: () => quizOpens++,
          ),
        ),
      );
      final map = find.byKey(const Key('world-atlas-preview'));
      final quizzes = find.byKey(const Key('home-quiz-library'));
      final anatomy = find.byKey(const Key('home-body-atlas'));
      for (final card in [map, quizzes, anatomy]) {
        expect(card.hitTestable(), findsOneWidget);
      }
      expect(find.byKey(const Key('home-category-culture')), findsNothing);
      expect(find.byKey(const Key('home-topic-geography')), findsNothing);
      expect(find.byKey(const Key('quizipedia-all-facts')), findsNothing);
      await tester.tap(map);
      await tester.tap(quizzes);
      expect(mapOpens, 1);
      expect(quizOpens, 1);
      await tester.tap(anatomy);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(OrganAtlasPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('home prioritizes atlas, quizzes and topics at $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      var atlasOpened = false;
      var quizzesOpened = false;
      await tester.pumpWidget(
        MaterialApp(
          home: QuizipediaPage(
            onOpenMap: () => atlasOpened = true,
            onExit: () => quizzesOpened = true,
          ),
        ),
      );
      final atlas = find.byKey(const Key('world-atlas-preview'));
      final quizzes = find.byKey(const Key('home-quiz-library'));
      final science = find.byKey(const Key('home-category-science'));
      for (final category in [
        atlas,
        quizzes,
        science,
        find.byKey(const Key('home-category-culture')),
        find.byKey(const Key('home-category-nature')),
        find.byKey(const Key('quizipedia-all-facts')),
      ]) {
        expect(category.hitTestable(), findsOneWidget);
        expect(
          tester.getSize(category).height,
          inInclusiveRange(96, size.width == 320 ? 148 : 120),
        );
        final artwork = find.descendant(
          of: category,
          matching: find.byType(Image),
        );
        expect(artwork, findsOneWidget);
        expect(tester.getSize(artwork).height, greaterThanOrEqualTo(56));
      }
      final semantics = tester.ensureSemantics();
      try {
        await tester.pump();
        expect(find.bySemanticsLabel('Open the world atlas'), findsOneWidget);
      } finally {
        semantics.dispose();
      }
      await tester.tap(atlas);
      await tester.tap(quizzes);
      expect(atlasOpened, isTrue);
      expect(quizzesOpened, isTrue);
      await tester.tap(science);
      await tester.pumpAndSettle();
      expect(find.text('Periodic table'), findsOneWidget);
      expect(find.text('Bones and skeleton'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      final topic = find.byKey(const Key('home-topic-science'));
      final table = find.descendant(
        of: topic,
        matching: find.text('Periodic table'),
      );
      await tester.scrollUntilVisible(table, 160);
      await tester.pumpAndSettle();
      expect(table.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
