import 'package:quiz_app/quiz_emblem.dart';
import 'package:quiz_app/picture_quiz.dart';
import 'package:flutter/services.dart';

import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';
import 'package:quiz_app/element_stories.dart';
import 'package:quiz_app/heavy_stories.dart';

class _DirectoryAssets extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
  @override
  Future<ByteData> load(String key) async => key == 'AssetManifest.bin'
      ? await rootBundle.load(key)
      : ByteData.sublistView(File(key).readAsBytesSync());
}

void main() {
  test('Every tile has independent bilingual catalogue copy', () async {
    final copy = jsonDecode(
      File('assets/quizipedia/card-copy.json').readAsStringSync(),
    ) as Map;
    final amounts = RegExp(
      r'\d+\s*(?:г|мл|ml|oz)\b|^(?:состав|ingredients)\s*:',
      caseSensitive: false,
    );
    void check(String slug, String name) {
      final key = '$slug/$name';
      final row = copy[key] as List?;
      expect(row, hasLength(4), reason: key);
      for (final line in row!.take(2).cast<String>()) {
        expect(line.trim().length, greaterThan(24), reason: key);
        expect(amounts.hasMatch(line), isFalse, reason: key);
      }
      if (const {
        'soups',
        'mixes',
        'dumplings',
        'pilaf',
        'pizza',
      }.contains(slug)) {
        expect(row[2], isNotEmpty, reason: key);
        expect(row[3], isNotEmpty, reason: key);
      }
    }

    for (final ru in [true, false]) {
      final collections = await collectionNames(_DirectoryAssets(), ru);
      for (final entry in collections.entries) {
        for (final name in entry.value) {
          check(entry.key, name);
        }
      }
    }
    for (final group in ['food', 'nature', 'tasting', 'world']) {
      final data = jsonDecode(
        File('assets/quizipedia/guide-$group.json').readAsStringSync(),
      ) as Map;
      data.forEach((slug, rows) {
        for (final row in rows) {
          check(slug, row['en']);
          expect(copy['$slug/${row['ru']}'], copy['$slug/${row['en']}']);
        }
      });
    }
  });

  for (final kind in ['cocktails', 'pastadishes', 'soups', 'sauces', 'pilaf']) {
    testWidgets('Ingredient mode $kind has six choices and advances', (
      tester,
    ) async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _DirectoryAssets(),
          child: ProviderScope(
            child: QuizApp(initialLocation: '/varieties/$kind'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Угадать по составу').first);
      await tester.pumpAndSettle();
      expect(find.byType(Chip), findsAtLeastNWidgets(2));
      final choices = find.byType(OutlinedButton);
      if (choices.evaluate().isEmpty) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -300));
        await tester.pumpAndSettle();
      }
      expect(choices, findsNWidgets(6));
      // Leave space for the bottom navigation overlay on short screens.
      await Scrollable.ensureVisible(
        tester.element(choices.first),
        alignment: .5,
      );
      await tester.pumpAndSettle();
      await tester.tap(choices.first.hitTestable());
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('Дальше'),
        find.byType(ListView).last,
        const Offset(0, -180),
      );
      await tester.tap(find.text('Дальше'));
      await tester.pumpAndSettle();
      expect(find.text('2 / 20'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Flags practice follows the continent filter', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DirectoryAssets(),
        child: const ProviderScope(
          child: QuizApp(initialLocation: '/varieties/flags'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final europe = find.text('Европа');
    await tester.ensureVisible(europe);
    await tester.tap(europe);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Играть').first);
    await tester.pumpAndSettle();
    expect(find.text('Чей это флаг?'), findsOneWidget);
    final options = find.byType(OutlinedButton);
    expect(options, findsNWidgets(6));
    final entries = await PictureQuizPage.collectionEntries(
      _DirectoryAssets(),
      'flags',
      true,
    );
    for (final button in tester.widgetList<OutlinedButton>(options)) {
      final name = (button.child as Text).data;
      expect(entries.firstWhere((c) => c.name == name).region, 'Europe');
    }
    await tester.tap(options.first);
    await tester.pumpAndSettle();
    // With longer country names the next action is below the list cache.
    await tester.drag(find.byType(ListView).first, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Дальше'), findsOneWidget);
  });

  test('Each card in both reading languages has a full description', () async {
    final assets = _DirectoryAssets();
    for (final ru in [true, false]) {
      final all = await collectionDescriptions(assets, ru);
      expect(all['salads'], hasLength(60));
      expect(all['pilaf'], hasLength(21));
      expect(all['burgers'], hasLength(27));
      expect(all['cider'], hasLength(12));
      expect(all.length, 183);
      expect(all['branding']!.length, greaterThan(41));
      expect(all['mocktails'], hasLength(5));
      expect(all['mixes']!.length, greaterThan(90));
      expect(all['beverages']!.join(' '), isNot(contains('Отвёртка')));
      expect(all['fermented'], isNotEmpty);
      expect(all['fermented']!.toSet().length, all['fermented']!.length);
      expect(all.values.expand((x) => x).length, greaterThan(2399));
      for (final group in all.entries) {
        final cover = File(
          'assets/quizipedia/collection-${switch (group.key) {
            'mocktails' => 'beverages',
            'fermented' => 'cheese',
            _ => group.key,
          }}.webp',
        );
        final packed = packedCollectionCover(group.key);
        if (const {
          'nuts',
          'vegetables',
          'berries',
          'mushrooms',
          'herbs',
          'minerals',
          'dinosaurs',
          'spacecraft',
          'instruments',
          'games',
          'paintings',
          'writing',
          'solar',
          'aircraft',
          'ships',
          'tools',
          'sculptures',
          'myths',
          'sports',
          'inventions',
          'trains',
          'devices',
          'scientists',
          'composers',
          'writers',
          'explorers',
          'bridges',
          'clothing',
          'trees',
          'butterflies',
          'mountains',
          'galaxies',
          'castles',
          'dances',
          'knots',
          'molecules',
          'projections',
          'rhythms',
          'fractals',
          'surfaces',
          'automata',
          'heraldry',
          'graphs',
          'waves',
          'optics',
          'mechanisms',
          'orbits',
          'atoms',
          'numerals',
          'chords',
          'verse',
          'orchids',
          'coins',
          'amulets',
          'books',
          'egypt',
          'rulers',
          'beasts',
          'photohist',
          'gardens',
          'circus',
          'netsuke',
          'scent',
          'lamps',
          'stage',
          'clocks',
          'armor',
          'playcards',
          'fans',
          'wallpapers',
          'morris',
          'carpets',
          'locks',
          'vases',
          'masks',
          'headfoot',
          'teaware',
          'tiles',
          'stainedglass',
          'rareinstruments',
          'knotart',
          'travelart',
          'pastimes',
          'jewels',
          'prints',
          'mail',
          'eastpaint',
          'furniture',
          'fabrics',
          'orient',
          'knives',
          'luxuries',
          'reef',
          'skulls',
          'curios',
          'fossils',
          'rocks',
          'artists',
          'arms',
          'masterworks',
          'aristocracy',
          'kitchenware',
          'orders',
          'architecture',
          'colors',
          'wonders',
          'crafts',
          'toys',
          'cacti',
          'scales',
          'arches',
          'tilings',
          'circuits',
          'hieroglyphs',
          'solids',
          'curves',
          'illusions',
          'chess',
          'notation',
          'reptiles',
          'shells',
          'patterns',
        }.contains(group.key)) {
          final pack = File('assets/quizipedia/guide-photos/${group.key}.bin');
          expect(pack.existsSync(), isTrue, reason: group.key);
        } else if (packed == null) {
          expect(cover.existsSync(), isTrue, reason: group.key);
        } else {
          final parts = packed.split('#');
          final bytes = File(parts.first).readAsBytesSync();
          final range = parts.last.split(',').map(int.parse);
          expect(range.first + range.last, lessThanOrEqualTo(bytes.length));
          expect(
            String.fromCharCodes(
              bytes.sublist(range.first + 8, range.first + 12),
            ),
            'WEBP',
          );
        }
        for (final (i, description) in group.value.indexed) {
          expect(
            description.length,
            greaterThanOrEqualTo(350),
            reason: '${group.key} #$i ru=$ru',
          );
          if (!ru) {
            expect(
              description,
              isNot(matches(RegExp('[А-Яа-яЁё]{4,}'))),
              reason: '${group.key} #$i',
            );
          }
        }
      }
    }
  });

  test('Feedback identifies a collection without sending the search or card number', () {
    expect(
      feedbackRoute(Uri.parse('/varieties/apples/card/2?q=private')),
      '/varieties/apples',
    );
    expect(feedbackRoute(Uri.parse('/varieties/unknown')), '/');
  });
  testWidgets('Burger gallery shows and searches the identifying detail', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DirectoryAssets(),
        child: const ProviderScope(
          child: QuizApp(initialLocation: '/varieties/burgers'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final copy = jsonDecode(
      File('assets/quizipedia/card-copy.json').readAsStringSync(),
    );
    expect(find.text(copy['burgers/Гамбургер'][0]), findsOneWidget);
    expect(find.text('Одна котлета, овощи, без сыра'), findsNothing);
    await tester.enterText(
      find.byType(TextField).first,
      'Картофель фри и капуста внутри',
    );
    await tester.pumpAndSettle();
    expect(find.text('Питтсбургский бургер'), findsWidgets);
    expect(find.text('Гамбургер'), findsNothing);
  });

  testWidgets('Search by a card in the picture catalogue', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DirectoryAssets(),
        child: const ProviderScope(
          child: QuizApp(initialLocation: '/varieties'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('varieties-search')),
      'Фарфалле',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('variety-pasta-read')), findsOneWidget);
    expect(find.byKey(const Key('variety-dumplings-read')), findsNothing);
    expect(find.byIcon(Icons.support_agent), findsOneWidget);
  });

  testWidgets('Index loads behind a loading state, then shows themed '
      'sections and equal contents thumbnails', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1400, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    VarietyPage.coversReady = false;
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DirectoryAssets(),
        child: const ProviderScope(
          child: QuizApp(initialLocation: '/varieties'),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Загружаем материалы…'), findsOneWidget);
    expect(find.byKey(const Key('varieties-search')), findsNothing);
    await tester.pumpAndSettle();
    expect(find.text('Загружаем материалы…'), findsNothing);
    expect(find.byKey(const Key('varieties-search')), findsOneWidget);

    final side = find.byKey(const Key('contents-side'));
    await tester.scrollUntilVisible(
      find.descendant(of: side, matching: find.text('Ягоды')),
      200,
      scrollable: find
          .descendant(of: side, matching: find.byType(Scrollable))
          .first,
    );
    final thumbs = find.descendant(of: side, matching: find.byType(ClipRRect));
    expect(thumbs, findsAtLeastNWidgets(5));
    for (final thumb in thumbs.evaluate()) {
      expect(thumb.size, const Size.square(32));
    }

    final animals = find.byKey(const Key('variety-section-Животные'));
    expect(animals, findsOneWidget);
    expect(
      tester.getTopLeft(animals).dy,
      lessThan(tester.getTopLeft(find.byKey(const Key('variety-insects'))).dy),
    );
    await tester.tap(animals);
    await tester.pumpAndSettle();
    expect(animals, findsNothing);
    expect(find.byKey(const Key('variety-insects')), findsOneWidget);
    expect(find.byKey(const Key('variety-soups')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test(
    'Every linked picture collection has readable cards and local media',
    () async {
      final bundle = _DirectoryAssets();

      for (final id in [
        'pasta',
        'dumplings',
        'bread',
        'salads',
        'worldDishes',
        'cocktails',
        'cats',
        'dogs',
        'birds',
        'animals',
        'rareAnimals',
        'plants',
        'rarePlants',
        'cars',
        'landmarks',
        'flags',
      ]) {
        final rows = await PictureQuizPage.collectionEntries(bundle, id, true);
        final cards = rows.where((e) => e.parentKey == null).toList();
        expect(cards, isNotEmpty, reason: id);
        expect(
          cards.map((e) => e.name).toSet(),
          hasLength(cards.length),
          reason: id,
        );
        for (final entry in cards) {
          expect(entry.name.trim(), isNotEmpty);
          expect(
            entry.flag != null ||
                entry.imageUrl != null ||
                File(entry.illustration ?? entry.asset ?? '').existsSync(),
            isTrue,
            reason: '$id: ${entry.name} ${entry.asset}',
          );
        }
      }
    },
  );

  for (final size in [const Size(360, 780), const Size(1280, 800)]) {
    testWidgets('Browse, filter by use and return to the grid $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _DirectoryAssets(),
          child: const ProviderScope(
            child: QuizApp(initialLocation: '/varieties/apples'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Гренни Смит'), findsOneWidget);
      await tester.tap(find.text('Гала'));
      await tester.pumpAndSettle();
      expect(find.textContaining('4 / 16'), findsOneWidget);
      expect(find.text('Где используют'), findsOneWidget);
      await tester.tap(find.byTooltip('Следующая карточка'));
      await tester.pumpAndSettle();
      expect(find.text('Фуджи'), findsWidgets);
      if (size.width >= 890)
        expect(find.byKey(const Key('close-side-card')), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'ШАРЛОТК');
      await tester.pumpAndSettle();
      expect(find.text('Антоновка'), findsOneWidget);
      expect(find.text('Гала'), findsNothing);
      await tester.tap(find.byKey(const Key('variety-layout')));
      await tester.pumpAndSettle();
      expect(find.textContaining('В шарлотке'), findsOneWidget);
      await tester.tap(find.byTooltip('Очистить'));
      await tester.pumpAndSettle();
      expect(find.text('Гренни Смит'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  for (final item in [
    ('insects', 72),
    ('beer', 29),
    ('wine', 24),
    ('whisky', 16),
    ('cider', 12),
    ('cheese', 47),
    ('sausage', 24),
    ('ham', 22),
    ('cuts', 12),
    ('cured', 24),
    ('pizza', 23),
    ('pastadishes', 27),
    ('peppers', 24),
    ('steaks', 24),
    ('beef', 12),
    ('pork', 12),
    ('sauces', 36),
    ('extra', 24),
    ('shawarma', 15),
    ('marine', 57),
    ('freshwater', 25),
    ('flowers', 26),
    ('conifers', 29),
  ]) {
    testWidgets('Nature gallery ${item.$1}', (tester) async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _DirectoryAssets(),
          child: ProviderScope(
            child: QuizApp(initialLocation: '/varieties/${item.$1}'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(item.$2.toString()), findsOneWidget);
      await tester.tap(find.byKey(const Key('specimen-0')));
      await tester.pumpAndSettle();
      if (packedCollectionCover(item.$1) != null ||
          const {
            'beer',
            'cider',
            'whisky',
            'wine',
            'cheese',
            'ham',
            'cuts',
            'sausage',
            'cured',
          }.contains(item.$1)) {
        // The identifying clue and the full article are separate paragraphs.
        expect(
          find.byWidgetPredicate(
            (w) => w is Text && (w.data?.length ?? 0) > 45,
          ),
          findsAtLeastNWidgets(2),
        );
      } else {
        expect(find.text('Где встречается'), findsOneWidget);
      }
      expect(
        find.text(
          const {
                'sauces',
                'extra',
                'pastadishes',
                'pizza',
                'shawarma',
              }.contains(item.$1)
              ? 'Состав и подача'
              : 'Подробнее',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Only unlabelled marks before choosing a brand', (tester) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DirectoryAssets(),
        child: const ProviderScope(
          child: QuizApp(initialLocation: '/varieties'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('varieties-search')), 'Бренды');
    await tester.pumpAndSettle();
    final open = find.byKey(const Key('variety-branding-read'));
    await tester.ensureVisible(open);
    await tester.tap(open);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Играть').first);
    await tester.pumpAndSettle();
    expect(find.byType(QuizEmblem), findsNWidgets(6));
    final pick = find.byType(OutlinedButton).first;
    await tester.ensureVisible(pick);
    await tester.tap(pick);
    await tester.pumpAndSettle();
    expect(find.byType(QuizEmblem), findsNWidgets(6));
    expect(find.text('Дальше'), findsOneWidget);
  });

  test('Every element and book has reading material', () {
    final entries = {...elementStoriesRu, ...heavyStoriesRu};
    for (var n = 1; n <= 118; n++) {
      expect(entries[n]!.toSet().length, greaterThanOrEqualTo(2));
    }
    final books =
        jsonDecode(
              File('assets/quizipedia/literature_catalog.json')
                  .readAsStringSync(),
            )['works']
            as List;
    for (final book in books) {
      expect(book['summaryRu'], isNotEmpty);
      expect(book['factRu'], isNotEmpty);
    }
  });
  for (final size in [const Size(360, 800), const Size(844, 390)]) {
    testWidgets('Variety reader and practice $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _DirectoryAssets(),
          child: const ProviderScope(
            child: QuizApp(initialLocation: '/varieties'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('varieties-search')), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('varieties-search')),
        'бургер',
      );
      await tester.pumpAndSettle();
      final open = find.byKey(const Key('variety-burgers-read'));
      if (size.height < 450) {
        await tester.dragFrom(const Offset(200, 270), const Offset(0, -275));
        await tester.pumpAndSettle();
      } else {
        await tester.ensureVisible(open);
      }
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(find.byType(VarietyPractice), findsOneWidget);
      expect(find.text('Гамбургер'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Играть').first);
      await tester.pumpAndSettle();
      expect(find.byType(OutlinedButton), findsNWidgets(6));
      await tester.tap(find.byType(OutlinedButton).first);
      await tester.pumpAndSettle();
      // Tall answers can leave the next action outside ListView's build cache.
      if (find.text('Дальше').evaluate().isEmpty) {
        await tester.drag(find.byType(ListView).last, const Offset(0, -350));
        await tester.pumpAndSettle();
      }
      expect(find.text('Дальше'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
