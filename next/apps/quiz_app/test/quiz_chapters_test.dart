import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/quiz_chapters.dart';
import 'package:quiz_app/playable_counts.dart';
import 'package:quiz_app/picture_quiz.dart';
import 'package:quiz_app/screen_catalog.dart';

class _Files extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

void main() {
  test('short practice keeps every question once with no small tail', () {
    for (var n = 40; n <= 300; n++) {
      final all = List.generate(n, (i) => i);
      final groups = shortQuizGroups(all);
      expect(groups.expand((e) => e), orderedEquals(all));
      expect(
        groups.map((e) => e.length),
        everyElement(inInclusiveRange(20, 30)),
      );
    }
  });
  test('supplementary questions are distinct within a subject and have four usable choices', () {
    final data = jsonDecode(
      File('assets/quizipedia/topic_challenges.json').readAsStringSync(),
    ) as Map;
    for (final topic in data.entries) {
      final prompts = <String>{};
      for (final row in topic.value as List) {
        expect(row, hasLength(5));
        expect((row[0] as String).trim(), isNotEmpty);
        expect(
          prompts.add((row[1] as String).trim().toLowerCase()),
          isTrue,
          reason: row[1] as String,
        );
        final choices = (row[2] as List).cast<String>();
        expect(choices, hasLength(4));
        expect(
          choices.map((s) => s.trim().toLowerCase()).toSet(),
          hasLength(4),
        );
        expect(choices.every((s) => s.trim().isNotEmpty), isTrue);
        expect((row[3] as String).trim(), isNotEmpty);
      }
    }
  });

  test(
    'food rounds have matching illustrated topics in both languages',
    () async {
      for (final ru in [true, false]) {
        for (final id in ['pasta', 'dumplings']) {
          final rounds = await pictureChapters(_Files(), id, ru);
          expect(
            rounds.map((r) => r.count).toList()..sort(),
            ru
                ? (id == 'pasta' ? [50, 56] : [55, 57])
                : (id == 'pasta' ? [25, 28] : [26, 27]),
          );
          expect(rounds.map((r) => r.name).toSet(), hasLength(2));
          for (final r in rounds) {
            expect(r.art, isNotNull);
            expect(File(r.art!).existsSync(), isTrue);
          }
        }
      }
    },
  );
  test(
    'balanced chapters cover the source exactly, preferring topic boundaries',
    () {
      for (final n in [
        1,
        20,
        30,
        31,
        39,
        40,
        41,
        50,
        60,
        61,
        91,
        118,
        195,
        251,
        350,
        7031,
      ]) {
        final all = List.generate(n, (i) => i);
        final parts = chapterGroups(all, (v) => '${v ~/ 23}');
        expect(parts.expand((e) => e), orderedEquals(all));
        expect(parts.length, chapterCount(n));
        if (n >= 50)
          expect(
            parts.map((e) => e.length),
            everyElement(greaterThanOrEqualTo(50)),
          );
      }
      expect(
        chapterGroups(
          List.generate(110, (i) => i),
          (i) => i < 52 ? 'A' : 'B',
        ).first.length,
        52,
      );
    },
  );
  test(
    'all photo, music and screen collections offer named chapters with a level',
    () async {
      final bundle = _Files();
      for (final id in [
        ...PictureQuizPage.games(true).map((e) => e.id),
        'actors',
        'films',
      ]) {
        final parts = id == 'films' || id == 'actors'
            ? await screenChapters(bundle, id == 'actors', true)
            : await pictureChapters(bundle, id, true);
        expect(
          parts.length,
          topicChapterCount(id, playableQuestionCount(id)),
          reason: id,
        );
        expect(
          parts.map((p) => p.count),
          everyElement(
            id == 'actors' || id == 'films'
                ? inInclusiveRange(20, 30)
                // Marine and land animals stay separate, so one is smaller.
                : id == 'animals'
                ? greaterThanOrEqualTo(28)
                : greaterThanOrEqualTo(50),
          ),
          reason: id,
        );
        if (id == 'flags' || id == 'athletes') {
          expect(parts.map((p) => p.level).toSet(), containsAll([1, 2, 3]));
          expect(
            parts.map((p) => p.name),
            contains(
              id == 'flags' ? 'Северная и Западная Африка' : 'Футбол и регби',
            ),
          );
        }
        expect(
          parts.fold<int>(0, (n, p) => n + p.count),
          playableQuestionCount(id),
          reason: id,
        );
        if (id == 'landmarks') {
          expect(
            parts.map((c) => c.name),
            containsAll([
              'Мосты, башни и памятники',
              'Дворцы, замки и театры',
              'Древние цивилизации и святыни',
            ]),
          );
          expect(parts.every((c) => c.read != null), isTrue);
        }
        if (id == 'rareAnimals')
          expect(parts.map((c) => c.name).toSet(), hasLength(6));
        for (final p in parts) {
          expect(p.name.trim(), isNotEmpty, reason: id);
          expect(p.level, inInclusiveRange(1, 4));
          expect(p.play, isNotNull);
        }
      }
    },
  );
}
