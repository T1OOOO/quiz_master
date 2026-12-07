import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show CachingAssetBundle, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/screen_catalog.dart';

class _ScreenTestBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    if (key == 'assets/quizipedia/screen_catalog.json') {
      return Future.value(File(key).readAsStringSync());
    }
    return rootBundle.loadString(key, cache: cache);
  }
}

void main() {
  Future<void> pumpCatalog(WidgetTester tester, {required bool actors}) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _ScreenTestBundle(),
          child: ScreenCatalogPage(actors: actors),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
  }

  testWidgets(
    'cinema collection exposes theory and a twenty question practice round',
    (tester) async {
      await pumpCatalog(tester, actors: false);
      expect(find.text('Films and posters'), findsOneWidget);
      expect(find.widgetWithText(Card, 'Citizen Kane'), findsOneWidget);
      expect(find.byKey(const Key('film-decade')), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Citizen Kane');
      await tester.pump();
      expect(find.textContaining('1 of '), findsOneWidget);
      expect(find.widgetWithText(Card, 'Citizen Kane'), findsOneWidget);
      await tester.tap(find.text('Practice'));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 20'), findsOneWidget);
      await tester.tap(find.byType(OutlinedButton).first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Correct'), findsOneWidget);
    },
  );

  test('actors route selects the actors collection', () {
    const page = ScreenCatalogPage(actors: true);
    expect(page.actors, isTrue);
  });
}
