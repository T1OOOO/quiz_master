import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/picture_quiz.dart';
import 'package:quiz_app/fact_practice.dart';
import 'package:quiz_app/fact_practice_models.dart';
import 'package:quiz_app/periodic_elements.dart';
import 'package:quiz_app/playable_counts.dart';
import 'package:quiz_app/screen_catalog.dart';

class _CatalogFiles extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(await File(key).readAsBytes());
}

void main() {
  testWidgets('home counts the full bank of eligible prompts', (tester) async {
    final files = _CatalogFiles();
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale('ru'),
        supportedLocales: [Locale('ru')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: DefaultAssetBundle(
          bundle: files,
          child: const SizedBox(key: Key('catalog')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final context = tester.element(find.byKey(const Key('catalog')));
    final counts = await tester.runAsync(() async {
      final counts = <String, int>{};
      for (final item in PictureQuizPage.games(true)) {
        counts[item.id] = await PictureQuizPage.questionCount(
          context,
          item.id,
          fullPool: true,
        );
      }
      for (final id in factPracticeSections.keys) {
        counts['fact-$id'] = buildFactQuestions(
          await loadStudyFacts(id, bundle: files),
        ).length;
      }
      counts['elements'] = counts['name-element'] = periodicElements.length;
      Future<Map<String, dynamic>> read(String name) async =>
          jsonDecode(await files.loadString('assets/quizipedia/$name'))
              as Map<String, dynamic>;
      final screens = await read('screen_catalog.json');
      counts['films'] = (screens['films'] as List)
          .where((e) => !(e['credit'] as String).contains(' / '))
          .length;
      counts['actors'] = (await screenChapters(
        files,
        true,
        true,
      )).fold<int>(0, (sum, chapter) => sum + chapter.count);
      counts['hits'] =
          ((await read('music_popular.json'))['entries'] as List).length;
      final countries =
          ((await read('country_facts.json'))['countries'] as List)
              .map((e) => e['id'])
              .toSet();
      final outlines =
          ((await read('map_v2/countries_overview.geojson'))['features']
                  as List)
              .map((e) => e['properties']['country_id'])
              .toSet();
      counts['find'] = counts['outline'] = countries
          .intersection(outlines)
          .length;
      // The detailed atlas has its own decks after these default ones.
      final decks = (await File(
        'tool/anatomy_web/practice.js',
      ).readAsString()).split('export const detailedDecks').first;
      for (final (key, layer) in [
        ('organs', 'organs'),
        ('bones', 'skeleton'),
      ]) {
        final block = decks.split('$layer: [').last.split('\n  ],').first;
        counts[key] = RegExp(r"\n    \['").allMatches(block).length;
      }
      return counts;
    });
    expect(counts, isNotNull);
    expect(counts, playableQuestionCounts);
    expect(counts!.values, everyElement(greaterThanOrEqualTo(50)));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
