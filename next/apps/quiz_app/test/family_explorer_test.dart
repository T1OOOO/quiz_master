import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/family_data.dart';
import 'package:quiz_app/family_explorer.dart';
import 'package:flutter/material.dart';

void main() {
  test('Greek genealogy resolves both lineages without cycles', () {
    final people = {for (final person in greekFamily) person.id: person};
    expect(people.length, greekFamily.length);
    expect(people.length, greaterThanOrEqualTo(169));
    final checked = <String>{};
    void check(String id, Set<String> path) {
      expect(people.containsKey(id), isTrue, reason: id);
      if (checked.contains(id)) return;
      expect(path.contains(id), isFalse, reason: id);
      final member = people[id]!;
      expect(member.detailRu.length, greaterThan(85), reason: id);
      expect(member.detailEn.length, greaterThan(75), reason: id);
      for (final parent in member.parents) {
        check(parent, {...path, id});
      }
      checked.add(id);
    }

    for (final id in people.keys) {
      check(id, {});
    }
    expect(people['achilles']!.parents, containsAll(['peleus', 'thetis']));
    expect(people['amphitrite']!.parents, containsAll(['nereus', 'doris']));
  });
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
    expect(find.text('Nearby'), findsOneWidget);
    expect(find.text('Ancient Greek gods genealogy'), findsOneWidget);
    expect(find.text('Selected deity connections'), findsOneWidget);
    await tester.tap(find.text('Nearby'));
    await tester.pumpAndSettle();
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
  testWidgets('Greek genealogy supports graph navigation and fit', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: false),
        home: const Scaffold(body: FamilyExplorer(royal: false)),
      ),
    );
    await tester.pump();
    expect(find.text('Whole tree'), findsOneWidget);
    expect(find.text('All · ${greekFamily.length}'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.byType(CustomPaint), findsWidgets);
    expect(find.text('Fit'), findsOneWidget);
    await tester.tap(find.text('Fit'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'Zeus');
    await tester.pump();
    expect(find.text('Zeus'), findsWidgets);
  });
}
