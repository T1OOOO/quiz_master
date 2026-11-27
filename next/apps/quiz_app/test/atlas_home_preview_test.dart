import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/quizipedia.dart';

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(375, 812),
    const Size(667, 375),
    const Size(768, 1024),
    const Size(1200, 800),
  ]) {
    testWidgets('atlas preview opens the map at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var opened = false;
      await tester.pumpWidget(
        MaterialApp(home: QuizipediaPage(onOpenMap: () => opened = true)),
      );
      expect(find.byKey(const Key('world-atlas-preview')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('world-atlas-preview'))).dy,
        lessThan(300),
      );
      await tester.tap(find.byKey(const Key('world-atlas-preview')));
      expect(opened, isTrue);
      expect(tester.takeException(), isNull);
    });
  }
}
