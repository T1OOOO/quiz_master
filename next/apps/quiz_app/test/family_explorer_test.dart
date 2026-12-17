import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/family_data.dart';
import 'package:quiz_app/family_explorer.dart';
import 'package:flutter/material.dart';

void main() {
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
      const MaterialApp(home: Scaffold(body: FamilyExplorer(royal: false))),
    );
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Chaos'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Zeus');
    await tester.pump();
    expect(find.text('Zeus'), findsWidgets);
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
