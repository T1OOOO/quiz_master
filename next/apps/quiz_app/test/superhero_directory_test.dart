import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';
import 'package:quiz_app/l10n/app_localizations.dart';

void main() {
  for (final ru in [true, false]) {
    testWidgets('Directory search, universe filter, reset (ru=$ru)', (t) async {
      t.view.physicalSize = const Size(345, 700);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(
        MaterialApp(
          locale: Locale(ru ? 'ru' : 'en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const SuperheroDirectory(initialQuery: 'человек паук'),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('1 / 52'), findsOneWidget);
      expect(find.text(ru ? 'Человек-паук' : 'Spider-Man'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'Donnie');
      await t.pumpAndSettle();
      expect(find.text(ru ? 'Донателло' : 'Donatello'), findsOneWidget);
      await t.tap(find.byIcon(Icons.clear));
      await t.pumpAndSettle();
      expect(find.text('52 / 52'), findsOneWidget);
      await t.tap(find.byType(DropdownButton<int>));
      await t.pumpAndSettle();
      await t.tap(find.text('DC').last);
      await t.pumpAndSettle();
      expect(find.text('14 / 52'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'no such name');
      await t.pumpAndSettle();
      await t.tap(find.byType(TextButton));
      await t.pumpAndSettle();
      expect(find.text('52 / 52'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
