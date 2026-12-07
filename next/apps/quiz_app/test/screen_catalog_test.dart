import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/screen_catalog.dart';

void main() {
  Future<void> pumpCatalog(WidgetTester tester, {required bool actors}) async {
    await tester.pumpWidget(
      MaterialApp(home: ScreenCatalogPage(actors: actors)),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
  }

  testWidgets(
    'cinema collection exposes theory and a twenty question practice round',
    (tester) async {
      await pumpCatalog(tester, actors: false);
      expect(find.text('Illustrated film guide'), findsOneWidget);
      expect(find.text('Citizen Kane'), findsOneWidget);
      expect(find.text('20 of 20'), findsOneWidget);
      await tester.tap(find.text('Practice'));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 20'), findsOneWidget);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Orson Welles'));
      await tester.pumpAndSettle();
      expect(find.text('Correct'), findsOneWidget);
    },
  );

  test('actors route selects the actors collection', () {
    const page = ScreenCatalogPage(actors: true);
    expect(page.actors, isTrue);
  });
}
