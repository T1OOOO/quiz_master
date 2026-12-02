import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/atlas_search.dart';
import 'package:quiz_app/brand_atlas.dart';

void main() {
  testWidgets(
    'atlas search filters by collection and opens the matched brand',
    (tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(const MaterialApp(home: AtlasSearchPage()));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Toyota');
      await tester.pumpAndSettle();
      final result = find.widgetWithText(ListTile, 'Toyota');
      expect(result, findsOneWidget);
      await tester.tap(find.text('Dog breeds'));
      await tester.pumpAndSettle();
      expect(result, findsNothing);
      await tester.tap(find.text('Brands'));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(result);
        await tester.pump();
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pumpAndSettle();
      expect(
        tester.widget<BrandAtlasPage>(find.byType(BrandAtlasPage)).initialBrand,
        'toyota',
      );
    },
  );
}
