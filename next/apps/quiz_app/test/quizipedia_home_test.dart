import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/quizipedia.dart';

void main() {
  for (final size in [
    const Size(320, 680),
    const Size(844, 390),
    const Size(1280, 800),
  ]) {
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
      expect(atlas.hitTestable(), findsOneWidget);
      expect(quizzes.hitTestable(), findsOneWidget);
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
      await tester.scrollUntilVisible(find.text('Science and the body'), 160);
      expect(find.text('Science and the body'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
