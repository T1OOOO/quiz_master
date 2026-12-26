import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:quiz_app/culture_catalog.dart';
import 'package:quiz_app/catalog_tags.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/picture_quiz.dart';
import 'package:quiz_app/main.dart';

void main() {
  test(
    'all song and classical clips point to recording pages, not remix tools',
    () {
      for (final catalog in ['picture_songs', 'picture_classical']) {
        final tracks = jsonDecode(
          File('assets/quizipedia/$catalog.json').readAsStringSync(),
        ) as List;
        for (final track in tracks) {
          final source = Uri.parse(track['source'] as String);
          final page = recordingPage(source.toString());
          if (source.host == 'commons.wikimedia.org') {
            expect(page, source.toString());
          } else {
            expect(
              page,
              'https://www.loc.gov/item/${source.queryParameters['itemId']}/',
            );
          }
        }
      }
    },
  );
  test('each landmark has a separate illustrated reading with provenance', () {
    dynamic load(String file) =>
        jsonDecode(File('assets/quizipedia/$file.json').readAsStringSync());
    final expected = {
      for (final row in load('catalog')['landmarks'])
        row['image_asset'] as String,
      for (final row in load('picture_places_and_cars'))
        if (row['kind'] == 'landmarks') row['asset'] as String,
    };
    final stories = load('landmark_stories') as Map;
    expect(stories.keys.toSet(), expected);
    final paths = <String>{};
    for (final item in stories.entries) {
      final text = item.value['text'] as List;
      expect(text, hasLength(2));
      expect(
        text.join(' ').split(' ').length,
        greaterThan(50),
        reason: item.key,
      );
      final english = item.value['text_en'] as List;
      expect(english, hasLength(2), reason: item.key);
      // Places taken from the collections come with one photograph.
      if ((item.key as String).startsWith('assets/quizipedia/landmark-')) {
        expect(File(item.key).existsSync(), isTrue, reason: item.key);
        continue;
      }
      final image = item.value['image'] as Map;
      final path = image['path'] as String;
      expect(path, isNot(item.key));
      expect(paths.add(path), isTrue);
      expect(File(path).existsSync(), isTrue, reason: path);
      expect(image['caption'], isNotEmpty);
      expect(image['credit'], isNotEmpty);
      expect(Uri.parse(image['source']).host, 'commons.wikimedia.org');
      if (image['license'].startsWith('CC BY'))
        expect(image['licenseUrl'], startsWith('https://creativecommons.org/'));
    }
  });
  test('related reading links have a real, distinct illustration and share a topic', () {
    final catalog = jsonDecode(
      File('assets/study/catalog.json').readAsStringSync(),
    );
    final modules = {
      for (final row in catalog['modules'])
        row['id']: StudyModule.fromJson(row),
    };
    for (final entry in modules.values) {
      expect(entry.relatedIds.toSet(), hasLength(entry.relatedIds.length));
      for (final id in entry.relatedIds) {
        expect(id, isNot(entry.id));
        // Standalone articles on figurative language cross-link across quizzes.
        const language = {'terms-idiom', 'library-sayings', 'sayings-quotes'};
        if (language.contains(entry.id) && language.contains(id)) {
          expect(modules[id]!.articleMarkdown, isNotEmpty);
        } else {
          expect(modules[id]?.practiceId, entry.practiceId ?? entry.id);
        }
        final photo = RegExp(r'!\[[^\]]*\]\(resource:([^)]+)\)')
            .firstMatch(modules[id]!.articleMarkdown)![1]!;
        expect(File(photo).existsSync(), isTrue);
        expect(entry.articleMarkdown, isNot(contains(photo)));
      }
    }
  });

  test(
    'catalogue portraits use six matching alternatives in both directions',
    () {
      final index = CatalogTagIndex(
        jsonDecode(
          File('assets/quizipedia/catalog_tags.json').readAsStringSync(),
        ),
      );
      for (final id in ['athletes', 'notablePeople', 'childhoodPhotos']) {
        final people = index.collections[id]!.values;
        final entries = [
          for (final p in people)
            PictureEntry(
              name: p.name,
              asset: p.id,
              genderKey: p.genderKey,
              year: p.birthYear,
              comparisonGroup: p.tags['sport']?.firstOrNull ?? '',
            ),
        ];
        final genders = {for (final e in entries) e.name: e.genderKey};
        for (final reverse in [false, true]) {
          final questions = buildPictureRound(
            entries,
            Random(3),
            maxQuestions: entries.length,
            pictureOptionsOnly: reverse,
          );
          expect(questions.length, greaterThan(200));
          for (final q in questions) {
            expect(q.options.toSet(), hasLength(6));
            expect(q.options, contains(q.answer.name));
            expect(q.answer.genderKey, isNotNull);
            expect(q.options.map((name) => genders[name]).toSet(), {
              q.answer.genderKey,
            });
          }
        }
      }
    },
  );
  test(
    'small filtered sports groups keep the prompt and use matching peers',
    () {
      final entries = [
        for (var i = 0; i < 14; i++)
          PictureEntry(
            name: 'player $i',
            asset: 'photo $i',
            genderKey: i < 7 ? 'a' : 'b',
            comparisonGroup: i % 7 < 2 ? 'Биатлон' : 'Лыжные гонки',
          ),
      ];
      for (final reverse in [true, false]) {
        final questions = buildPictureRound(
          entries,
          Random(9),
          questionGroup: 'Биатлон',
          pictureOptionsOnly: reverse,
        );
        expect(questions, hasLength(4));
        for (final q in questions) {
          expect(q.answer.comparisonGroup, 'Биатлон');
          expect(q.options.toSet(), hasLength(6));
          expect(
            q.options,
            containsAll(
              entries
                  .where(
                    (e) =>
                        e.genderKey == q.answer.genderKey &&
                        e.comparisonGroup == 'Биатлон',
                  )
                  .map((e) => e.name),
            ),
          );
          expect(
            q.options.every(
              (n) =>
                  entries.firstWhere((e) => e.name == n).genderKey ==
                  q.answer.genderKey,
            ),
            isTrue,
          );
        }
      }
    },
  );

  test('image-choice rounds exclude entries without distinct visuals', () {
    final entries = [
      for (var i = 0; i < 4; i++)
        PictureEntry(name: 'Animal $i', asset: 'animal-$i.webp'),
      const PictureEntry(name: 'Text only'),
      const PictureEntry(name: 'Audio', asset: 'track.mp3', audio: 'track.mp3'),
      const PictureEntry(name: 'Repeated photo', asset: 'animal-0.webp'),
    ];
    final round = buildPictureRound(
      entries,
      Random(9),
      pictureOptionsOnly: true,
    );
    expect(round, hasLength(4));
    for (final question in round) {
      expect(question.options, hasLength(4));
      expect(question.options, contains(question.answer.name));
      expect(question.options, isNot(contains('Text only')));
      expect(question.options, isNot(contains('Audio')));
      expect(
        question.options.where(
          (name) => name == 'Animal 0' || name == 'Repeated photo',
        ),
        hasLength(1),
      );
    }
  });

  test('different paintings by the same artist are distinct prompts', () {
    final entries = [
      for (final pair in [
        ('one', 'A'),
        ('two', 'A'),
        ('three', 'B'),
        ('four', 'C'),
        ('five', 'D'),
      ])
        PictureEntry(name: pair.$2, questionId: pair.$1),
    ];
    final round = buildPictureRound(entries, Random(7));
    expect(round.map((q) => q.answer.questionKey).toSet(), hasLength(5));
    for (final q in round) {
      expect(q.options.toSet(), hasLength(4));
    }
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'authored quizzes have four distinct options and keep repeated answers',
    () async {
      final packs = jsonDecode(
        File('assets/quizipedia/culture_tests.json').readAsStringSync(),
      ) as Map;
      expect(
        packs.keys,
        unorderedEquals([
          'deviceTest',
          'artTest',
          'classicalTest',
          'operaTest',
          'balletTest',
        ]),
      );
      for (final MapEntry(key: pack, value: rows) in packs.entries) {
        expect(rows, hasLength(greaterThanOrEqualTo(50)));
        final entries = (rows as List).map((row) {
          final options = (row[1] as List).cast<String>();
          expect(options.toSet(), hasLength(4));
          expect(Uri.parse(row[3] as String).scheme, 'https');
          return PictureEntry(
            name: options.first,
            prompt: row[0] as String,
            choices: options,
          );
        }).toList();
        final round = buildPictureRound(
          entries,
          Random(42),
          maxQuestions: pack == 'operaTest' ? 20 : 8,
        );
        expect(round, hasLength(pack == 'operaTest' ? 20 : 8));
        for (final item in round) {
          expect(item.answer.choices, unorderedEquals(item.options));
        }
      }
    },
  );

  test('extended listening rounds keep 20 distinct sourced answers', () {
    final entries = List.generate(
      24,
      (index) => PictureEntry(
        name: 'Track $index',
        region: index.isEven ? 'ru' : 'world',
        audio: 'assets/quizipedia/clip-$index.mp3',
      ),
    );
    final round = buildPictureRound(entries, Random(7), maxQuestions: 20);
    expect(round, hasLength(20));
    expect(round.map((item) => item.answer.name).toSet(), hasLength(20));
  });

  test('licensed media has working asset paths and source metadata', () async {
    for (final (pack, count) in [
      ('paintings', 50),
      ('plants', 6),
      ('classical', 50),
    ]) {
      final rows = jsonDecode(
        await rootBundle.loadString('assets/quizipedia/picture_$pack.json'),
      ) as List;
      expect(rows, hasLength(greaterThanOrEqualTo(count)));
      for (final row in rows) {
        expect(Uri.parse(row['source'] as String).scheme, 'https');
        expect(row['license'], isNotEmpty);
        final media = await rootBundle.load(row['asset'] as String);
        expect(media.lengthInBytes, greaterThan(4096));
      }
    }
  });

  test('NGA art bank keeps distinct works and open-access attribution', () {
    final rows = (jsonDecode(
      File('assets/quizipedia/picture_paintings.json').readAsStringSync(),
    ) as List).cast<Map<String, dynamic>>();
    final nga = rows.where((row) => (row['id'] as String).startsWith('nga-'));
    expect(nga, hasLength(greaterThanOrEqualTo(180)));
    expect(nga.map((row) => row['id']).toSet(), hasLength(nga.length));
    expect(nga.map((row) => row['asset']).toSet(), hasLength(nga.length));
    expect(
      nga.every(
        (row) =>
            row['license'] == 'CC0 1.0' &&
            (row['source'] as String).startsWith(
              'https://www.nga.gov/artworks/',
            ),
      ),
      isTrue,
    );
  });

  test('classical clips have a credited composer portrait when available', () {
    final tracks = jsonDecode(
      File('assets/quizipedia/picture_classical.json').readAsStringSync(),
    ) as List;
    expect(tracks, hasLength(greaterThanOrEqualTo(14)));
    final portraits = tracks.cast<Map<String, dynamic>>().where(
      (row) => (row['portrait_asset'] as String?)?.isNotEmpty == true,
    );
    expect(portraits, hasLength(greaterThanOrEqualTo(14)));
    for (final row in portraits) {
      expect(
        File(row['portrait_asset'] as String).lengthSync(),
        greaterThan(4096),
      );
      expect(Uri.parse(row['portrait_source'] as String).scheme, 'https');
      expect(row['portrait_credit'], isNotEmpty);
      expect(row['portrait_license'], isNotEmpty);
    }
  });

  test('public-domain song excerpts keep optional lyrics sourced', () {
    final tracks = jsonDecode(
      File('assets/quizipedia/picture_songs.json').readAsStringSync(),
    ) as List;
    final withLyrics = tracks
        .cast<Map<String, dynamic>>()
        .where(
          (row) =>
              (row['lyrics_ru'] as String?)?.isNotEmpty == true ||
              (row['lyrics_en'] as String?)?.isNotEmpty == true,
        )
        .toList();
    expect(withLyrics, hasLength(greaterThanOrEqualTo(5)));
    for (final row in withLyrics) {
      expect(Uri.parse(row['lyrics_source'] as String).scheme, 'https');
    }
  });

  test('illustrated collections have assets and sourced study cards', () {
    final catalog =
        jsonDecode(File('assets/study/catalog.json').readAsStringSync()) as Map;
    final modules = {
      for (final row in catalog['modules'])
        row['id']: StudyModule.fromJson(row),
    };
    for (final (pack, minimum) in [
      ('picture_rare_plants', 85),
      ('study_drinks', 125),
      ('world_dishes', 95),
    ]) {
      final rows = jsonDecode(
        File('assets/quizipedia/$pack.json').readAsStringSync(),
      ) as List;
      expect(rows.length, greaterThanOrEqualTo(minimum));
      if (pack == 'study_drinks') {
        final drinks = rows.where((row) => row['kind'] == 'drink');
        expect(
          drinks.where((row) => row['alcoholic'] == true).length,
          greaterThanOrEqualTo(40),
        );
        expect(
          drinks.where((row) => row['alcoholic'] != true).length,
          greaterThanOrEqualTo(20),
        );
        expect(
          rows.where((row) => row['kind'] == 'cocktail').length,
          greaterThanOrEqualTo(55),
        );
      }
      expect(
        rows.map((row) => row['article_id']).toSet(),
        hasLength(rows.length),
      );
      for (final row in rows) {
        expect(File(row['asset'] as String).lengthSync(), greaterThan(4000));
        expect(
          File(row['thumbnail_asset'] as String).lengthSync(),
          greaterThan(1000),
        );
        expect(Uri.parse(row['source'] as String).scheme, 'https');
        expect(Uri.parse(row['license_url'] as String).scheme, 'https');
        final article = modules[row['article_id']];
        expect(article, isNotNull);
        expect(article!.articleMarkdown, contains(row['asset']));
        expect(article.sources.length, greaterThanOrEqualTo(2));
        expect(article.review, isNotEmpty, reason: article.id);
        expect(article.practiceId, isNotEmpty, reason: article.id);
        for (final question in article.review) {
          expect(question.options.toSet(), hasLength(4));
        }
        if (pack == 'study_drinks') {
          for (final section in ['Ингредиенты', 'Приготовление', 'Подача']) {
            expect(article.articleMarkdown, contains(section));
          }
        }
      }
    }
  });

  test('sports photos have sourced cards and same-sport distractors', () {
    final catalog =
        jsonDecode(File('assets/study/catalog.json').readAsStringSync()) as Map;
    final modules = {
      for (final row in catalog['modules'])
        row['id']: StudyModule.fromJson(row),
    };
    final photos = <String>{};
    for (final (pack, minimum) in [
      ('sports_athletes', 90),
      ('sports_teams', 55),
    ]) {
      final rows = (jsonDecode(
        File('assets/quizipedia/$pack.json').readAsStringSync(),
      ) as List).cast<Map<String, dynamic>>();
      expect(rows.length, greaterThanOrEqualTo(minimum));
      final groups = <String, String>{
        for (final row in rows) row['name_ru']: row['comparison_group'],
      };
      final counts = <String, int>{};
      for (final row in rows.where((row) => row['photo_quiz'] != false)) {
        counts.update(row['comparison_group'], (n) => n + 1, ifAbsent: () => 1);
      }
      final entries = <PictureEntry>[];
      for (final row in rows) {
        final asset = row['asset'] as String;
        expect(photos.add(row['source']), isTrue);
        expect(File(asset).lengthSync(), greaterThan(4000));
        expect(File(row['thumbnail_asset']).lengthSync(), greaterThan(1000));
        expect(row['credit'], isNotEmpty);
        expect(Uri.parse(row['license_url']).scheme, 'https');
        final article = modules[row['article_id']]!;
        expect(article.articleMarkdown, contains(asset));
        expect(
          article.sources.map((source) => source.url),
          contains(row['source']),
        );
        final group = row['comparison_group'] as String;
        if ((counts[group] ?? 0) >= 4 && row['photo_quiz'] != false) {
          entries.add(
            PictureEntry(name: row['name_ru'], comparisonGroup: group),
          );
        }
      }
      for (var seed = 0; seed < 8; seed++) {
        final round = buildPictureRound(entries, Random(seed));
        expect(round, hasLength(8));
        for (final question in round) {
          final size = min(6, counts[question.answer.comparisonGroup]!);
          expect(question.options.toSet(), hasLength(size));
          for (final name in question.options) {
            expect(groups[name], question.answer.comparisonGroup);
          }
        }
      }
    }
  });

  test('song clips cover both catalogs and credit the recordings', () {
    final songs = jsonDecode(
      File('assets/quizipedia/picture_songs.json').readAsStringSync(),
    ) as List;
    expect(songs, hasLength(greaterThanOrEqualTo(32)));
    expect(
      songs.where((row) => row['region'] == 'ru').length,
      greaterThanOrEqualTo(4),
    );
    expect(
      songs.where((row) => row['region'] == 'world').length,
      greaterThanOrEqualTo(4),
    );
    expect(
      songs
          .map((row) => row['performer_ru'])
          .whereType<String>()
          .toSet()
          .length,
      greaterThanOrEqualTo(8),
    );
    for (final row in songs) {
      final citizenDj =
          Uri.parse(row['source'] as String).host == 'citizen-dj.labs.loc.gov';
      expect(row['seconds'], inInclusiveRange(citizenDj ? 5 : 6, 15));
      expect(Uri.parse(row['source'] as String).scheme, 'https');
      expect(Uri.parse(row['license_url'] as String).scheme, 'https');
      expect(row['credit'], isNotEmpty);
      expect(File(row['asset'] as String).lengthSync(), greaterThan(4096));
      for (final locale in ['ru', 'en']) {
        for (final (mode, field) in [
          ('song', 'name'),
          ('performer', 'performer'),
        ]) {
          final correct = row['${field}_$locale'] as String;
          if (correct.isEmpty) continue;
          final choices = (row['${mode}_choices_$locale'] as List)
              .cast<String>();
          expect(
            choices.toSet(),
            hasLength(4),
            reason: '${row['id']} $mode $locale',
          );
          expect(choices, contains(correct));
        }
      }
    }
  });

  test('the new reading collections parse with sourced questions', () {
    final catalog =
        jsonDecode(File('assets/study/catalog.json').readAsStringSync()) as Map;
    final modules = [
      for (final row in catalog['modules']) StudyModule.fromJson(row),
    ];
    expect(modules.map((m) => m.id).toSet(), hasLength(modules.length));
    for (final prefix in [
      'devices-',
      'films-',
      'series-',
      'television-',
      'statespeople-',
      'paintings-',
      'classical-',
      'song-recording-',
    ]) {
      final collection = modules.where((item) => item.id.startsWith(prefix));
      expect(collection.length, greaterThanOrEqualTo(4), reason: prefix);
      for (final article in collection) {
        expect(article.sources, isNotEmpty);
        expect(article.review, isNotEmpty, reason: article.id);
        expect(article.practiceId, isNotEmpty, reason: article.id);
        for (final question in article.review) {
          expect(question.options.toSet(), hasLength(4));
          expect(question.correctAnswer, inInclusiveRange(0, 3));
          expect(
            question.sourceRefs,
            everyElement(isIn(article.sources.map((source) => source.id))),
          );
        }
      }
    }
  });

  test('a song round contains Russian and international recordings', () {
    final entries = [
      for (final region in ['ru', 'world'])
        for (var i = 0; i < 10; i++)
          PictureEntry(
            name: '$region $i',
            audio: '$region-$i.mp3',
            region: region,
          ),
    ];
    for (var seed = 0; seed < 12; seed++) {
      final round = buildPictureRound(entries, Random(seed));
      expect(round, hasLength(8));
      expect(round.where((q) => q.answer.region == 'ru'), hasLength(4));
    }
  });

  test('catalogues contain the lookup data for all sections', () {
    Map read(String name) =>
        jsonDecode(File('assets/quizipedia/$name.json').readAsStringSync())
            as Map;
    final music = read('music_catalog');
    expect(music['ru'], hasLength(greaterThanOrEqualTo(240)));
    expect(music['world'], hasLength(greaterThanOrEqualTo(950)));
    expect(music['classical'], hasLength(greaterThanOrEqualTo(6800)));
    final art = read('art_catalog_index');
    final works = art['artworks'] as List;
    expect(works, hasLength(greaterThanOrEqualTo(2900)));
    expect(
      works.map((work) => work['by']).toSet(),
      hasLength(greaterThanOrEqualTo(1000)),
    );
    expect(art['galleries'], hasLength(greaterThanOrEqualTo(24)));
    for (final rows in [...music.values, ...art.values].cast<List>()) {
      for (final row in rows) {
        expect(row['title'], isNotEmpty);
        expect(Uri.parse(row['url'] as String).scheme, 'https');
      }
    }
  });

  test('a round uses unique answers and offers six choices per question', () {
    final entries = [
      for (var index = 0; index < 12; index++)
        PictureEntry(name: 'Entry $index', asset: 'image-$index.webp'),
    ];
    final round = buildPictureRound([...entries, entries.first], Random(42));
    expect(round, hasLength(8));
    expect(round.map((question) => question.answer.name).toSet(), hasLength(8));
    for (final question in round) {
      expect(question.options.toSet(), hasLength(6));
      expect(question.options, contains(question.answer.name));
    }
  });

  testWidgets('indexed art opens sourced theory before its practice round', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => PictureQuizPage.indexedArtRound(context, const [
            {
              'by': 'Example artist',
              'artist_en': 'Example artist',
              'title': 'Example work',
              'title_ru': 'Пример работы',
              'info': 'Описание произведения, 1901',
              'image': 'https://example.test/art!144,144',
              'url': 'https://example.test/source',
            },
          ], artist: false),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Theory'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Example work'), findsOneWidget);
    expect(find.textContaining('Описание произведения'), findsOneWidget);

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Not enough pictures for a round'), findsOneWidget);
  });
  test(
    'a small artist selection keeps its questions and borrows distractors',
    () {
      const small = [PictureEntry(name: 'One painting', asset: 'art.webp')];
      final round = buildPictureRound(
        small,
        Random(1),
        extraOptions: ['One painting', 'Other A', 'Other B', 'Other C'],
      );
      expect(round.single.answer, small.single);
      expect(
        round.single.options,
        unorderedEquals(['One painting', 'Other A', 'Other B', 'Other C']),
      );
    },
  );

  test('art training prioritizes related distractors over unrelated works', () {
    const playing = PictureEntry(
      name: 'A painting',
      comparisonGroup: 'Monet',
      year: 1890,
    );
    final round = buildPictureRound(
      [playing],
      Random(8),
      optionEntries: const [
        PictureEntry(
          name: 'Another canvas',
          comparisonGroup: 'Monet',
          year: 1891,
        ),
        PictureEntry(
          name: 'Garden study',
          comparisonGroup: 'Monet',
          year: 1879,
        ),
        PictureEntry(
          name: 'Contemporary work',
          comparisonGroup: 'Renoir',
          year: 1892,
        ),
        PictureEntry(
          name: 'Renaissance panel',
          comparisonGroup: 'Raphael',
          year: 1510,
        ),
      ],
    );
    expect(
      round.single.options,
      unorderedEquals([
        'A painting',
        'Another canvas',
        'Garden study',
        'Contemporary work',
      ]),
    );
  });

  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets(
      'gallery viewer browses adjacent entries and returns to the list at $size',
      (tester) async {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          DefaultAssetBundle(
            bundle: _CatalogueBundle(),
            child: const MaterialApp(home: CultureCatalogPage(art: true)),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Galleries'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('First gallery'));
        await tester.pumpAndSettle();
        expect(find.text('First collection details'), findsOneWidget);
        expect(find.text('1 / 2'), findsOneWidget);
        await tester.tap(find.byTooltip('Next card'));
        await tester.pumpAndSettle();
        expect(find.text('Second collection details'), findsOneWidget);
        expect(find.text('2 / 2'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Art catalogue'), findsOneWidget);
        expect(find.text('Second gallery'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  test('painter dossiers contain only source-linked complete excerpts', () {
    final profiles = jsonDecode(
      File('assets/quizipedia/painter_profiles.json').readAsStringSync(),
    ) as List;
    expect(profiles, isNotEmpty);
    for (final value in profiles) {
      final profile = Map<String, dynamic>.from(value as Map);
      expect(profile['artist_en'], isNotEmpty);
      expect(profile['bio_en'], isNotEmpty);

      expect(profile['source'], startsWith('https://'));
      if (profile['source_label'] == 'National Gallery of Art') {
        expect(profile['source'], startsWith('https://www.nga.gov/artists/'));
        expect(profile['bio_en'], matches(RegExp(r'\d{4}')));
      } else {
        expect(profile['source_label'], 'Wikipedia (CC BY-SA 4.0)');
        expect(profile['bio_en'], endsWith('.'));
      }
      final works = profile['works'] as List;
      expect(works, isNotEmpty);
      for (final work in works) {
        expect((work as Map)['source'], startsWith('https://'));
      }
    }
  });
}

class _CatalogueBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => throw UnsupportedError(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (!key.endsWith('art_catalog_index.json')) throw UnsupportedError(key);
    return jsonEncode({
      'artworks': [],
      'galleries': [
        {
          'title': 'First gallery',
          'by': 'City A',
          'info': 'First collection details',
          'url': 'https://www.nga.gov/artworks',
        },
        {
          'title': 'Second gallery',
          'by': 'City B',
          'info': 'Second collection details',
          'url': 'https://collections.louvre.fr/en/',
        },
      ],
    });
  }
}
