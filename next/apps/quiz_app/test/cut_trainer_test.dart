import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:quiz_app/main.dart';

void main() {
  test('projected cut surfaces, not only badges, resolve by depth', () {
    const size = Size(620, 322.4);
    for (final (pork, id, yaw) in [
      (false, 'rib', -.18),
      (false, 'head', .52),
      (false, 'round', -.63),
      (true, 'pork_loin', .18),
      (true, 'pork_ham', -.48),
    ]) {
      final point = cutTrainerProjectRegion(
        id: id,
        pork: pork,
        size: size,
        yaw: yaw,
        pitch: .08,
      );
      expect(
        cutTrainerRegionAt(
          pork: pork,
          size: size,
          yaw: yaw,
          pitch: .08,
          point: point,
        ),
        id,
      );
    }
    expect(
      cutTrainerRegionAt(
        pork: false,
        size: size,
        yaw: -.18,
        pitch: .08,
        point: Offset.zero,
      ),
      isNull,
    );
  });

  testWidgets(
    'unified cut trainer switches animal, rotates, and gives feedback',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: ThemeData(useMaterial3: true),
          home: buildCutTrainerForTest(kind: 'steaks', ru: true),
        ),
      );

      expect(find.text('Говядина'), findsOneWidget);
      expect(find.byKey(const Key('cut-3d-model')), findsOneWidget);
      await tester.drag(
        find.byKey(const Key('cut-3d-model')),
        const Offset(80, 12),
      );
      await tester.pump();
      await tester.tap(find.text('Свинина'));
      await tester.pump();
      expect(find.text('Свинина'), findsOneWidget);
      await tester.tap(find.text('Говядина'));
      await tester.pump();

      await tester.tap(find.byKey(const Key('cut-region-rib')));
      await tester.pump();
      expect(find.text('Рибай'), findsOneWidget);
      expect(find.text('3 · Рёберная часть'), findsOneWidget);

      final start = find.byKey(const Key('cut-trainer-start'));
      await tester.ensureVisible(start);
      await tester.tap(start);
      await tester.pump();
      expect(find.textContaining('Где находится'), findsOneWidget);
      expect(find.text('Голова и щёки'), findsNothing);
      expect(find.textContaining('· Рёберная часть'), findsNothing);
      expect(find.text('Участок 1'), findsOneWidget);
      final wrongOption = find.byKey(const Key('cut-option-chuck'));
      await tester.ensureVisible(wrongOption);
      await tester.tap(wrongOption);
      await tester.pump();
      expect(find.textContaining('Правильный ответ'), findsOneWidget);
      final next = find.byKey(const Key('cut-trainer-next'));
      await tester.ensureVisible(next);
      await tester.tap(next);
      await tester.pump();
      expect(find.textContaining('Что получают'), findsOneWidget);
    },
  );
}
