import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiz_app/main.dart';

/// Reads the checked-in quiz assets while keeping these tests independent of
/// Flutter's generated asset manifest.
class _DirectoryAssets extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();

  @override
  Future<ByteData> load(String key) async => key == 'AssetManifest.bin'
      ? rootBundle.load(key)
      : ByteData.sublistView(File(key).readAsBytesSync());
}

class _GuidePhotoAssets extends _DirectoryAssets {
  static const _photo = 'assets/quizipedia/guide-photos/pilaf.bin';
  static const _pixel =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVQIHWP4z8DwHwAFgAI/ScLQJwAAAABJRU5ErkJggg==';

  @override
  Future<String> loadString(String key, {bool cache = true}) {
    if (key == 'assets/quizipedia/guide-photos.json') {
      return Future.value(
        jsonEncode({
          'pilaf/Kashmiri pulao': {
            'caption': 'Кашмирская подача',
            'captionEn': 'Kashmiri presentation',
            'offset': 0,
            'size': base64Decode(_pixel).length,
            'ai': true,
          },
          'pilaf/Unavailable': {
            'asset': 'assets/quizipedia/guide-photos/add-99.bin',
            'offset': 0,
            'size': 1,
            'ai': true,
          },
          'pilaf/Havij polo': {
            'asset': 'assets/quizipedia/guide-photos/add-01.bin',
            'caption': 'Подача плова',
            'captionEn': 'Pilaf presentation',
            'offset': 0,
            'size': base64Decode(_pixel).length,
            'source': 'https://commons.wikimedia.org/wiki/File:Test.webp',
            'author': 'Example photographer',
            'license': 'CC BY 4.0',
            'licenseUrl': 'https://creativecommons.org/licenses/by/4.0/',
          },
          // This invalid record must not hide either valid image.
          'pilaf/Broken': {
            'offset': 0,
            'size': base64Decode(_pixel).length,
            'author': 'No license',
          },
        }),
      );
    }
    return super.loadString(key, cache: cache);
  }

  @override
  Future<ByteData> load(String key) {
    if (key == 'assets/quizipedia/guide-photos/add-99.bin') {
      return Future.error(StateError('offline'));
    }
    if (key == _photo || key == 'assets/quizipedia/guide-photos/add-01.bin') {
      return Future.value(
        ByteData.sublistView(Uint8List.fromList(base64Decode(_pixel))),
      );
    }
    return super.load(key);
  }
}

void main() {
  test(
    'Every collection has a bilingual guide with unique named entries',
    () async {
      final assets = _DirectoryAssets();
      final names = await collectionNames(assets, true);
      final englishNames = await collectionNames(assets, false);
      final guides = <String, List<Map<String, dynamic>>>{};
      for (final file in [
        'guide-food.json',
        'guide-nature.json',
        'guide-science.json',
        'guide-tasting.json',
        'guide-world.json',
      ]) {
        final raw = jsonDecode(
          File('assets/quizipedia/$file').readAsStringSync(),
        ) as Map<String, dynamic>;
        for (final entry in raw.entries) {
          guides[entry.key] = (entry.value as List)
              .cast<Map<String, dynamic>>();
        }
      }
      expect(guides.keys.toSet(), names.keys.toSet());
      for (final row in guides.entries) {
        expect(row.value, isNotEmpty, reason: row.key);
        final titles = <String>{};
        for (final article in row.value) {
          final ru = article['ru'] as String;
          final en = article['en'] as String;
          expect(
            (article['text'] as String).length,
            greaterThanOrEqualTo(350),
            reason: '${row.key} ru',
          );
          expect(
            (article['english'] as String).length,
            greaterThanOrEqualTo(350),
            reason: '${row.key} en',
          );
          expect(en.trim(), isNotEmpty);
          if (!const {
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
          }.contains(row.key)) {
            expect(names[row.key], isNot(contains(ru)));
            expect(englishNames[row.key], isNot(contains(en)));
          } else {
            expect(article['clue'], isNotEmpty);
            expect(article['clueEn'], isNotEmpty);
            expect(names[row.key], contains(ru));
            expect(englishNames[row.key], contains(en));
          }
          expect(article['source'], startsWith('https://'), reason: row.key);
          expect(
            titles.add(ru.trim().toLowerCase()),
            isTrue,
            reason: '${row.key} duplicate title',
          );
          expect(
            ru.trim().toLowerCase() == en.trim().toLowerCase() ||
                titles.add(en.trim().toLowerCase()),
            isTrue,
            reason: '${row.key} duplicate English title',
          );
        }
      }
    },
  );

  testWidgets(
    'Pilaf guide fits a narrow screen, searches, and practices six choices',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _DirectoryAssets(),
          child: const ProviderScope(
            child: QuizApp(initialLocation: '/varieties/pilaf?guide=1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final search = find.byType(TextField);
      expect(search, findsOneWidget);
      await tester.enterText(search, 'рис');
      await tester.pumpAndSettle();
      expect(find.byType(Card), findsAtLeastNWidgets(1));

      await tester.tap(find.byKey(const Key('guide-practice')));
      await tester.pumpAndSettle();
      final choices = find.byType(OutlinedButton);
      expect(choices, findsNWidgets(6));
      await tester.ensureVisible(choices.first);
      await tester.tap(choices.first);
      await tester.pumpAndSettle();
      expect(find.byType(FilledButton), findsAtLeastNWidgets(1));
      expect(find.text('Дальше'), findsOneWidget);
      await tester.ensureVisible(find.text('Дальше'));
      await tester.tap(find.text('Дальше'));
      await tester.pumpAndSettle();
      final count =
          (jsonDecode(
                    File('assets/quizipedia/guide-food.json')
                        .readAsStringSync(),
                  )['pilaf']
                  as List)
              .length;
      expect(find.text('2 / $count'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final slug in [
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
  ]) {
    testWidgets('$slug opens its guide and starts six-choice practice', (
      tester,
    ) async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _DirectoryAssets(),
          child: ProviderScope(
            child: QuizApp(initialLocation: '/varieties/$slug?guide=1'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('guide-practice')), findsOneWidget);
      final entries = [
        for (final file in [
          'guide-nature.json',
          'guide-science.json',
          'guide-world.json',
        ])
          ...?(jsonDecode(
                File('assets/quizipedia/$file').readAsStringSync(),
              )[slug]
              as List?),
      ];
      expect(find.text('Всего · ${entries.length}'), findsOneWidget);
      await tester.tap(find.byKey(const Key('guide-practice')));
      await tester.pumpAndSettle();
      expect(find.byType(OutlinedButton), findsNWidgets(6));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Drawings made from data are not labelled as AI pictures', (
    tester,
  ) async {
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: _DirectoryAssets(),
        child: const ProviderScope(
          child: QuizApp(initialLocation: '/varieties/chess?guide=1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Испанская партия');
    await tester.pumpAndSettle();
    expect(find.text('Рисунок Квизипедии'), findsOneWidget);
    expect(find.text('ИИ-иллюстрация'), findsNothing);
  });

  testWidgets(
    'Guide pictures keep AI labelling and photo credit when one record is bad',
    (tester) async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _GuidePhotoAssets(),
          child: const ProviderScope(
            child: QuizApp(initialLocation: '/varieties/pilaf?guide=1'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Кашмирский');
      await tester.pumpAndSettle();
      expect(find.text('ИИ-иллюстрация'), findsOneWidget);
      expect(find.text('Кашмирская подача'), findsOneWidget);
      expect(find.byType(Image), findsAtLeastNWidgets(1));

      await tester.enterText(find.byType(TextField), 'Хавидж');
      await tester.pumpAndSettle();
      expect(find.text('Подача плова'), findsOneWidget);
      expect(find.textContaining('Example photographer'), findsOneWidget);
      expect(find.text('CC BY 4.0'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
