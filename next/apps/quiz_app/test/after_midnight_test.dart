import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/after_midnight.dart';
import 'package:quiz_app/album_frame.dart';

void main() {
  test('Each language has 380 distinct questions and 60 contest tasks', () {
    expect(midnightRounds.length, 22);
    expect(midnightRounds.where((r) => r.contest).length, 3);
    for (final ru in [true, false]) {
      final prompts = <String>{};
      for (final round in midnightRounds) {
        expect(round.cards.length, 20);
        for (final pair in round.cards) {
          final q = ru ? pair.ru : pair.en;
          expect(prompts.add(q.prompt), isTrue);
          expect(q.options.toSet().length, round.contest ? 0 : 4);
          expect(q.joke, isNotEmpty);
          expect(q.options, everyElement(isNotEmpty));
          expect(q.prompt, isNotEmpty);
        }
      }
    }
  });
  test('Photo rounds cover their entire contact sheet once', () {
    final games = midnightRounds.where((r) => r.album != null).toList();
    expect(games.map((r) => r.album).toSet(), {
      52,
      53,
      54,
      55,
      56,
      57,
      59,
      60,
      62,
      63,
      64,
      65,
    });
    for (final game in games) {
      expect(
        game.cards.map((q) => q.tile),
        unorderedEquals(List.generate(20, (i) => i)),
      );
    }
  });
  testWidgets('Spoiler pictures wait for the answer', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MidnightParty()));
    for (final (round, before) in [(weirdRound, false), (literalRound, true)]) {
      await tester.ensureVisible(find.text(round.en));
      await tester.pump();
      await tester.tap(find.text(round.en));
      await tester.pump();
      expect(find.byType(AlbumFrame), before ? findsOneWidget : findsNothing);
      await tester.ensureVisible(find.byKey(const ValueKey('answer-1')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('answer-1')));
      await tester.pump();
      expect(find.byType(AlbumFrame), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byType(BackButton));
      await tester.pump();
    }
  });
  testWidgets('A contest runs a minute and scores by hand', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: MidnightParty()));
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
      await tester.pump(const Duration(milliseconds: 300));
    }

    await tap(find.text('AI charades'));
    for (int i = 0; i < 10; i++) {
      expect(find.byType(AlbumFrame), findsNothing);
      await tap(find.text('I am the actor, show me'));
      expect(find.byType(AlbumFrame), findsOneWidget);
      if (i == 0) {
        await tap(find.text('Start the minute'));
        await tester.pump(const Duration(seconds: 30));
        expect(find.text('Time!'), findsNothing);
        for (int s = 0; s < 31; s++) {
          await tester.pump(const Duration(seconds: 1));
        }
        expect(find.text('Time!'), findsOneWidget);
      }
      await tap(
        find.byKey(
          ValueKey(
            'point-${i < 5
                ? 1
                : i - 5 > 2
                ? 2
                : 0}',
          ),
        ),
      );
      await tap(find.byType(FilledButton));
    }
    expect(find.text('Poppers win!'), findsOneWidget);
    expect(find.text('Tangerines  3  :  5  Poppers'), findsOneWidget);
    await tap(find.text('Next · Copy the AI'));
    await tap(find.text('Start the minute'));
    await tap(find.byType(BackButton));
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
  for (final (teams, ru) in [(false, false), (true, false), (false, true)]) {
    testWidgets('play to results and restart, teams=$teams, ru=$ru', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(340, 690);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final data = File('assets/quizipedia/nye.webp').readAsBytesSync();
      tester.binding.defaultBinaryMessenger.setMockMessageHandler(
        'flutter/assets',
        (msg) async {
          final key = String.fromCharCodes(msg!.buffer.asUint8List());
          if (key.endsWith('nye.webp')) return ByteData.sublistView(data);
          if (key == 'AssetManifest.bin')
            return const StandardMessageCodec().encodeMessage(
              <String, Object>{},
            );
          return null;
        },
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(ru ? 'ru' : 'en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const MidnightParty(),
        ),
      );
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      if (teams) await tap(find.text('Two teams'));
      final round = midnightRounds.singleWhere((r) => r.en == 'Block chat');
      await tap(find.text(ru ? round.ru : round.en));
      for (int i = 0; i < 20; i++) {
        final card = round.cards
            .map((p) => ru ? p.ru : p.en)
            .singleWhere((q) => find.text(q.prompt).evaluate().isNotEmpty);
        expect(find.text(card.joke), findsNothing);
        final key = i.isEven ? 0 : 2;
        await tap(find.byKey(ValueKey('answer-$key')));
        expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
        expect(find.text(card.joke), findsOneWidget);
        await tap(find.byType(FilledButton));
      }
      expect(find.text(teams ? 'Tangerines win!' : '10 / 20'), findsOneWidget);
      await tap(find.text(ru ? 'Сыграть ещё раз' : 'Play again'));
      expect(find.text('1 / 20'), findsOneWidget);
      await tap(find.byType(BackButton));
      expect(
        find.text(ru ? 'Диванная олимпиада' : 'Sofa Olympics'),
        findsOneWidget,
      );
    });
  }
}
