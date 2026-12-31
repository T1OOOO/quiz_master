import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/after_midnight.dart';

void main() {
  test('Each language has 240 distinct questions with four choices', () {
    expect(midnightRounds.length, 12);
    for (final ru in [true, false]) {
      final prompts = <String>{};
      for (final round in midnightRounds) {
        expect(round.cards.length, 20);
        for (final pair in round.cards) {
          final q = ru ? pair.ru : pair.en;
          expect(prompts.add(q.prompt), isTrue);
          expect(q.options.toSet().length, 4);
          expect(q.joke, isNotEmpty);
          expect(q.options, everyElement(isNotEmpty));
          expect(q.prompt, isNotEmpty);
        }
      }
    }
  });
  test('Both photo rounds cover their entire contact sheet once', () {
    for (final game in [memoryRound, costumeRound]) {
      expect(
        game.cards.map((q) => q.tile),
        unorderedEquals(List.generate(20, (i) => i)),
      );
    }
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
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('ru'), Locale('en')],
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
