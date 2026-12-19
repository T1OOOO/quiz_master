import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/family_data.dart';
import 'package:quiz_app/family_explorer.dart';
import 'package:flutter/material.dart';

void main() {
  testWidgets('Greek practice gives one valid answer and advances', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: false),
        home: const Scaffold(body: FamilyExplorer(royal: false)),
      ),
    );
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.byType(OutlinedButton), findsNWidgets(4));
    await tester.tap(find.byType(OutlinedButton).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 / '), findsOneWidget);
  });
  test('Greek selection is broad and connected', () {
    expect(greekFamily.length, greaterThanOrEqualTo(60));
    expect(greekFamily.where((m) => m.parents.isNotEmpty), isNotEmpty);
    expect(
      greekFamily.map((m) => m.id),
      containsAll(['zeus', 'cronus', 'gaia']),
    );
  });
  testWidgets('both explorers expose a searchable diagram', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: false),
        home: const Scaffold(body: FamilyExplorer(royal: false)),
      ),
    );
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Chaos'), findsOneWidget);
    expect(find.text('Ancient Greek gods genealogy'), findsOneWidget);
    expect(find.text('Selected deity connections'), findsOneWidget);
    await tester.tap(find.text('Cronus').first);
    await tester.pumpAndSettle();
    expect(find.text('Zeus'), findsWidgets);
    expect(find.text('Hera'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'Zeus');
    await tester.pump();
    expect(find.text('Zeus'), findsWidgets);
    expect(find.byType(Image), findsWidgets);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FamilyExplorer(key: ValueKey('royal'), royal: true),
        ),
      ),
    );
    expect(find.text('William I'), findsOneWidget);
  });
}
