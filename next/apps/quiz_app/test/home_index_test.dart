import 'dart:io';

import 'package:quiz_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/picture_quiz.dart';
import 'package:quiz_app/fact_practice.dart';
import 'package:quiz_app/fact_practice_models.dart';
import 'package:quiz_app/screen_catalog.dart';
import 'package:quiz_app/quiz_chapters.dart';

class _Files extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Every flat chapter points at a playable bank and editorial cover',
    () async {
      final b = _Files();
      final cards = homeChapterIndex;
      final assets = <String>{};
      for (final rows in cards.values) {
        for (final row in rows) {
          assets.add(row[5] as String);
          expect((row[0] as String).trim(), isNotEmpty);
          expect(row[0], isNot(contains(' · Раунд')));
          expect((row[6] as String).trim(), isNotEmpty);
          expect(
            File('assets/quizipedia/${row[5]}').lengthSync(),
            greaterThan(100),
          );
        }
      }
      expect(assets.length, greaterThan(500));
      final provider = ProviderContainer();
      addTearDown(provider.dispose);
      for (final m in await provider.read(studyModulesProvider.future)) {
        if (m.questions.length < 20) continue;
        expect(
          cards['study/' + m.id]!.length,
          shortQuizGroups(m.questions).length,
          reason: m.id,
        );
      }
      for (final pack in await provider.read(discoveryCatalogProvider.future)) {
        if (pack.questions < 20) continue;
        expect(
          cards['quiz/' + playableQuizId(pack.id)]!.length,
          questionRoundCount(pack.questions),
          reason: pack.id,
        );
      }
      for (final id in [
        ...PictureQuizPage.games(true).map((g) => g.id),
        'actors',
        'films',
      ]) {
        final parts = await ({'actors', 'films'}.contains(id)
            ? screenChapters(b, id == 'actors', true)
            : pictureChapters(b, id, true));
        expect(cards['play/' + id]!.length, parts.length, reason: id);
      }
      for (final scope in factPracticeSections.keys) {
        final bank = buildFactQuestions(await loadStudyFacts(scope, bundle: b));
        final fields = bank
            .map((q) => q.fact.fieldPath.split('.').first)
            .toSet();
        final parts = cards['play/fact-' + scope] as List;
        for (final row in parts) {
          final allowed = (row[4] as String).split(',');
          expect(
            row[2],
            bank
                .where(
                  (q) =>
                      row[4] == '' ||
                      allowed.contains(q.fact.fieldPath.split('.').first),
                )
                .length,
            reason: row[0] as String,
          );
        }
        if (parts.length > 1)
          expect({
            for (final row in parts) ...(row[4] as String).split(','),
          }, fields);
      }
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
