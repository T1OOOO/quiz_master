import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/after_midnight.dart';

void main() {
  test('Each language has 32 distinct questions with four choices', () {
    expect(midnightRounds.length, 4);
    for (final ru in [true, false]) {
      final prompts = <String>{};
      for (final round in midnightRounds) {
        expect(round.cards.length, 8);
        for (final pair in round.cards) {
          final q = ru ? pair.ru : pair.en;
          expect(prompts.add(q.prompt), isTrue);
          expect(q.options.toSet().length, 4);
          expect(q.joke, isNotEmpty);
        }
      }
    }
  });
  for (final teams in [false, true]) {
    testWidgets('play to results and restart, teams=$teams', (tester) async {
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
      await tester.pumpWidget(const MaterialApp(home: MidnightParty()));
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      if (teams) await tap(find.text('Two teams'));
      await tap(find.text('Block chat'));
      for (int i = 0; i < 8; i++) {
        final key = i.isEven ? 0 : 2;
        await tap(find.byKey(ValueKey('answer-$key')));
        expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
        await tap(find.byType(FilledButton));
      }
      expect(find.text(teams ? 'Tangerines win!' : '4 / 8'), findsOneWidget);
      await tap(find.text('Play again'));
      expect(find.text('1 / 8'), findsOneWidget);
      await tap(find.byType(BackButton));
      expect(find.text('Sofa Olympics'), findsOneWidget);
    });
  }
}
