import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';

void main() {
  testWidgets('wide layout opens the combined library using a rail', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          discoveryCatalogProvider.overrideWith((ref) async => []),
          studyModulesProvider.overrideWith((ref) async => []),
        ],
        child: const QuizApp(
          initialLocation: '/quizipedia',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final rail = find.byType(NavigationRail);
    expect(rail, findsOneWidget);
    expect(tester.widget<NavigationRail>(rail).destinations, hasLength(3));
    expect(find.text('Study'), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    for (final (label, index) in [('Library', 1), ('Topics', 0)]) {
      await tester.tap(find.descendant(of: rail, matching: find.text(label)));
      await tester.pumpAndSettle();
      expect(tester.widget<NavigationRail>(rail).selectedIndex, index);
    }
    expect(find.byKey(const Key('world-atlas-preview')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Russian phone menu opens the combined library', (tester) async {
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          discoveryCatalogProvider.overrideWith((ref) async => []),
          studyModulesProvider.overrideWith((ref) async => []),
        ],
        child: const QuizApp(initialLocation: '/quizipedia'),
      ),
    );
    await tester.pumpAndSettle();
    final menu = find.byType(NavigationBar);
    expect(menu, findsOneWidget);
    for (final label in ['Темы', 'Библиотека']) {
      expect(
        find.descendant(of: menu, matching: find.text(label)).hitTestable(),
        findsOneWidget,
      );
    }
    expect(tester.widget<NavigationBar>(menu).destinations, hasLength(3));
    expect(
      find.descendant(of: menu, matching: find.text('Результаты')),
      findsNothing,
    );
    await tester.tap(
      find.descendant(of: menu, matching: find.text('Библиотека')),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationBar>(menu).selectedIndex, 1);
    expect(tester.takeException(), isNull);
  });
}
