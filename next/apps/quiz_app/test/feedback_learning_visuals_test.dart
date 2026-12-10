import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/music_learning.dart';
import 'package:quiz_app/organ_atlas.dart';
import 'package:quiz_app/organ_atlas_models.dart';

void main() {
  testWidgets(
    'atlas uses direct structure cards instead of paged numbered callouts',
    (tester) async {
      await tester.runAsync(() async {
        await tester.pumpWidget(const MaterialApp(home: OrganAtlasPage()));
        await tester.pump();
        final future = tester.widget<FutureBuilder<OrganAtlas>>(
          find.byWidgetPredicate(
            (widget) => widget is FutureBuilder<OrganAtlas>,
          ),
        );
        await future.future!;
      });
      await tester.pump();

      expect(find.byKey(const Key('organ-callouts-next')), findsNothing);
      expect(find.byKey(const Key('organ-map-card-brain')), findsOneWidget);
      expect(find.byKey(const Key('organ-map-target-brain')), findsOneWidget);

      await tester.ensureVisible(find.byKey(const Key('organ-search')));
      await tester.enterText(find.byKey(const Key('organ-search')), 'pineal');
      await tester.pump();
      await tester.ensureVisible(find.byKey(const Key('organ-list-pineal')));
      await tester.tap(find.byKey(const Key('organ-list-pineal')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('organ-detail')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.textContaining('see the card for location and function'),
        findsOneWidget,
      );

      await tester.enterText(find.byKey(const Key('organ-search')), 'no-match');
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'notation cards show their real glyph preview in the reference list',
    (tester) async {
      await tester.runAsync(() async {
        await MusicCatalog.load();
        await tester.pumpWidget(const MaterialApp(home: MusicLearningPage()));
        await tester.pump();
      });
      await tester.pump();

      // The reference now opens with topic cards. Choosing note reading is also
      // what makes the optional notation font relevant to this test.
      await tester.tap(find.byKey(const Key('music-topic-notes')));
      await tester.pump();
      await _settleNotationFont(tester);

      final note = find.byKey(const Key('music-entry-note-0'));
      expect(note, findsOneWidget);
      expect(
        find.descendant(of: note, matching: find.byType(MusicVisual)),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'compact notation visuals contain native-size painters and text',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Center(
            child: SizedBox(
              width: 76,
              height: 72,
              child: MusicVisual(
                compact: true,
                visual: {'text': 'tie'},
                label: 'tie preview',
              ),
            ),
          ),
        ),
      );
      for (var frame = 0; frame < 250; frame++) {
        await tester.runAsync(() async {
          await tester.pump(const Duration(milliseconds: 16));
          await Future<void>.delayed(const Duration(milliseconds: 20));
        });
        if (find.byType(FittedBox).evaluate().isNotEmpty) break;
      }
      expect(find.byType(FittedBox), findsOneWidget);
      expect(find.text('⌒'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

/// The notation font loads through real asset I/O; let it finish and pump
/// the relayout frame it schedules, so no frame is left after the tree is
/// disposed (Flutter 3.50 reports that as a leaked animation).
Future<void> _settleNotationFont(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pumpAndSettle();
}
