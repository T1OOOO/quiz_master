import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_app/main.dart';
import 'package:quiz_app/cat_theme_art.dart';
import 'package:quiz_app/topic_collections.dart';

void main() {
  test(
    'Every club and national side has a flag, identity and match story',
    () async {
      final rows = jsonDecode(
        await rootBundle.loadString('assets/quizipedia/sports_teams.json'),
      ) as List;
      final profiles = jsonDecode(
        await rootBundle.loadString('assets/quizipedia/team_profiles.json'),
      ) as Map;
      expect(
        profiles.keys.toSet(),
        rows.map((row) => row['article_id']).toSet(),
      );
      for (final row in profiles.values) {
        final code = row['flag'];
        final file = code == 'eng' || code == 'sct'
            ? 'team-$code'
            : 'flag-$code';
        expect(
          (await rootBundle.load('assets/quizipedia/$file.png')).lengthInBytes,
          greaterThan(20),
        );
        expect(row['symbol'], isNotEmpty);
        expect(row['highlight'], isNotEmpty);
        expect(Uri.parse(row['source']).scheme, 'https');
      }
    },
  );
  for (final phone in [true, false]) {
    testWidgets('Contents opens an exact part directly, phone=$phone', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = phone
          ? const Size(390, 844)
          : const Size(1100, 760);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith((_) async => []),
            studyModulesProvider.overrideWith((_) async => []),
          ],
          child: const QuizApp(),
        ),
      );
      await tester.pumpAndSettle();
      if (phone) {
        await tester.tap(find.byKey(const Key('contents-open')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('toc-browse')), findsNothing);
      }
      await tester.enterText(find.byKey(const Key('toc-search')), 'кино стих');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('toc:/series/study/mix-world?part=0')),
        findsNothing,
      );
      final second = find.byKey(
        const ValueKey('toc:/series/study/mix-world?part=1'),
      );
      expect(second, findsOneWidget);
      final router = GoRouter.of(tester.element(second));
      await tester.tap(second);
      await tester.pump();
      expect(
        router.routeInformationProvider.value.uri.toString(),
        '/series/study/mix-world?part=1&read=1',
      );
    });
  }
  testWidgets(
    'First quiz is immediately visible after rotating the catalogue',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith((_) async => []),
            studyModulesProvider.overrideWith((_) async => []),
          ],
          child: const QuizApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('contents-open')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('catalogue-contents')),
          matching: find.text('Природа'),
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('contents-back')));
      await tester.pumpAndSettle();
      tester.view.physicalSize = const Size(844, 390);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('shelf-Новый Год')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('/series/study/fun-rebus?part=0')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('block:Новый Год')), findsNothing);
    },
  );

  testWidgets(
    'illustrated shelves keep one topic entry across sizes and text scales',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(1440, 900);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith((_) async => []),
            studyModulesProvider.overrideWith((_) async => []),
          ],
          child: const QuizApp(),
        ),
      );
      await tester.pumpAndSettle();
      for (final (width, scale) in [
        (1440.0, 1.0),
        (1024.0, 1.0),
        (980.0, 1.0),
        (768.0, 1.0),
        (390.0, 1.3),
        (320.0, 1.6),
      ]) {
        tester.view.physicalSize = Size(width, 844);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'width $width scale $scale',
        );
        if (width >= 660) {
          expect(
            find.descendant(
              of: find.byKey(const Key('catalogue-contents')),
              matching: find.text('Природа'),
            ),
            findsOneWidget,
          );
          expect(find.text('Оглавление'), findsOneWidget);
          expect(
            tester.getTopLeft(find.byKey(const Key('contents-side'))).dx,
            greaterThan(width / 2),
          );
        } else {
          expect(find.byKey(const Key('contents-open')), findsOneWidget);
        }
      }
    },
  );

  testWidgets(
    'geography shows illustrated subtopics and distinct regional covers',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1440, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const packs = [
        CatalogPack(
          'prep-capitals-africa',
          'Столицы Африки',
          '',
          'География/Столицы',
          54,
        ),
        CatalogPack(
          'prep-capitals-europe',
          'Столицы Европы',
          '',
          'География/Столицы',
          45,
        ),
        CatalogPack(
          'prep-flags-africa',
          'Флаги Африки',
          '',
          'География/Флаги',
          54,
        ),
        CatalogPack(
          'prep-flags-europe',
          'Флаги Европы',
          '',
          'География/Флаги',
          45,
        ),
      ];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith((_) async => packs),
            studyModulesProvider.overrideWith((_) async => []),
          ],
          child: QuizApp(
            initialLocation: Uri(
              path: '/quizipedia',
              queryParameters: {'topic': 'География'},
            ).toString(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final covers = <String>{};
      for (final id in [
        'flags-africa',
        'flags-europe',
        'capitals-africa',
        'capitals-europe',
      ]) {
        final tile = find.byKey(ValueKey('/quiz/prep-$id?round=0&play=1'));
        await tester.scrollUntilVisible(
          tile,
          200,
          scrollable: find
              .byWidgetPredicate(
                (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
              )
              .first,
        );
        final image = tester.widget<Image>(
          find.descendant(of: tile, matching: find.byType(Image)).first,
        );
        final source = image.image;
        final provider = source is ResizeImage ? source.imageProvider : source;
        covers.add((provider as AssetImage).assetName);
      }
      expect(covers, hasLength(4));
      final flags = find.widgetWithText(ListTile, 'Страны и флаги');
      expect(tester.widget<ListTile>(flags).leading, isA<ClipRRect>());
      await tester.tap(flags);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('toc-browse')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('toc-browse')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('/quiz/prep-flags-africa?round=0&play=1')),
        180,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey('play-home-География')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(
        find.byKey(const ValueKey('/quiz/prep-flags-africa?round=0&play=1')),
        findsOneWidget,
      );
      final capitals = find.byKey(
        const ValueKey('/quiz/prep-capitals-africa?round=0&play=1'),
      );
      await tester.scrollUntilVisible(
        capitals,
        180,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey('play-home-География')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(capitals, findsOneWidget);
    },
  );

  testWidgets(
    'global search finds a reading-only article and opens its stable route',
    (tester) async {
      final article = StudyModule(
        id: 'reader-one',
        title: 'Пчёлы в городе',
        description: 'Опылители',
        category: 'Городская экология',
        readingMinutesEstimate: 2,
        articleMarkdown: 'Текст',
        objectives: [],
        sourceQuizIds: [],
        sources: [],
        questions: [],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith((_) async => []),
            studyModulesProvider.overrideWith((_) async => [article]),
          ],
          child: const QuizApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'пчелы');
      await tester.pumpAndSettle();
      final entry = find.byKey(const ValueKey('/study/reader-one'));
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byType(StudyArticlePage), findsOneWidget);
      expect(find.text('Пчёлы в городе'), findsWidgets);
    },
  );

  testWidgets('sports discipline selects illustrated rounds on a phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(361, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          discoveryCatalogProvider.overrideWith((_) async => []),
          studyModulesProvider.overrideWith((_) async => []),
        ],
        child: const QuizApp(),
      ),
    );
    for (final file in ['sports_athletes', 'sports_teams']) {
      rootBundle.evict('assets/quizipedia/$file.json');
    }
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(Scaffold).first));
    router.go(
      Uri(path: '/quizipedia', queryParameters: {'topic': 'Спорт'}).toString(),
    );
    await tester.pumpAndSettle();
    final open = find.byKey(const Key('contents-open'));
    for (var i = 0; open.evaluate().isEmpty && i < 25; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(open);
    await tester.pumpAndSettle();
    for (
      var i = 0;
      i < 25 &&
          find.widgetWithText(ListTile, 'Все дисциплины').evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    final football = find.widgetWithText(ListTile, 'Футбол');
    await tester.scrollUntilVisible(
      football,
      140,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('catalogue-contents')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(
      football,
      findsOneWidget,
      reason: tester
          .widgetList<Text>(find.byType(Text))
          .map((w) => w.data)
          .join(' | '),
    );
    await Scrollable.ensureVisible(tester.element(football), alignment: 0.35);
    await tester.pumpAndSettle();
    await tester.tap(football);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('toc-browse')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('toc-browse')));
    await tester.pumpAndSettle();
    final path = Uri(
      path: '/play/athletes',
      queryParameters: {'group': 'Футбол'},
    ).toString();
    final tile = find.byKey(ValueKey(path));
    await tester.ensureVisible(tile);
    expect(
      find.descendant(of: tile, matching: find.byType(Image)),
      findsOneWidget,
    );
    expect(find.text('Хоккей · Спортсмены'), findsNothing);
    await tester.tap(tile);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(BottomSheet), findsNothing);
    expect(router.state.uri.queryParameters['group'], 'Футбол');
    expect(tester.takeException(), isNull);
  });

  testWidgets('landscape shows topic names before scrolling', (tester) async {
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          discoveryCatalogProvider.overrideWith((_) async => []),
          studyModulesProvider.overrideWith((_) async => []),
        ],
        child: const QuizApp(),
      ),
    );
    await tester.pumpAndSettle();
    for (final name in ['Новый год', 'Миксы']) {
      expect(
        find
            .descendant(
              of: find.byKey(const Key('catalogue-contents')),
              matching: find.text(name),
            )
            .hitTestable(),
        findsOneWidget,
      );
    }
  });
  for (final route in ['/', '/library', '/quizipedia']) {
    testWidgets('$route opens games and searches without submitting', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith(
              (_) async => [
                const CatalogPack(
                  'prep-capitals-world',
                  'Столицы мира',
                  'Города и столицы',
                  'География',
                  20,
                ),
              ],
            ),
            studyModulesProvider.overrideWith((_) async => []),
          ],
          child: QuizApp(initialLocation: route),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Быстрый старт'), findsNothing);
      expect(find.text('Выбрать тему'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'столицы');
      await tester.pumpAndSettle();
      final game = find.byKey(
        const ValueKey('/quiz/prep-capitals-world?round=0&play=1'),
      );
      expect(game, findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '');
      await tester.pumpAndSettle();
      if (find.byKey(const Key('contents-open')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const Key('contents-open')));
        await tester.pumpAndSettle();
      }
      final topic = find.descendant(
        of: find.byKey(const Key('catalogue-contents')),
        matching: find.text('География'),
      );
      // Countries and flags close the contents, below the general topics.
      await tester.scrollUntilVisible(
        topic,
        200,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('catalogue-contents')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(topic);
      await tester.tap(topic);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('shelf-География')), findsOneWidget);
      expect(find.byKey(const Key('toc-browse')), findsNothing);
      final item = find.byKey(const ValueKey('/series/play/flags?part=0'));
      await tester.ensureVisible(item);
      await tester.pumpAndSettle();
      final router = GoRouter.of(tester.element(item));
      await tester.tap(item);
      await tester.pump();
      expect(
        router.routeInformationProvider.value.uri.path,
        '/series/play/flags',
      );
      expect(find.text('Практика'), findsNothing);
    });
  }

  testWidgets('catalogue opens quiz theory without a choice sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          discoveryCatalogProvider.overrideWith(
            (_) async => [
              const CatalogPack(
                'prep-capitals-world',
                'Столицы мира',
                'Города и столицы',
                'География',
                20,
              ),
              const CatalogPack(
                'gastronomy-spices-and-ingredients',
                'Специи и соусы',
                'Ингредиенты',
                'Гастрономия',
                22,
              ),
            ],
          ),
          studyModulesProvider.overrideWith((_) async => []),
        ],
        child: const QuizApp(initialLocation: '/quizipedia?topic=Гастрономия'),
      ),
    );
    await tester.pumpAndSettle();
    final item = find.byKey(
      const ValueKey('/quiz/gastronomy-spices-and-ingredients?round=0&play=1'),
    );
    await tester.scrollUntilVisible(
      item,
      200,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
    );
    final router = GoRouter.of(tester.element(item));
    await Scrollable.ensureVisible(tester.element(item), alignment: 0.5);
    await tester.pumpAndSettle();
    expect(item.hitTestable(), findsOneWidget);
    await tester.tap(item);
    await tester.pump();
    expect(
      router.routeInformationProvider.value.uri.path,
      '/quiz/gastronomy-spices-and-ingredients/prepare',
    );
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('selected topic switches between theory and practice', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          discoveryCatalogProvider.overrideWith(
            (_) async => [
              const CatalogPack(
                'prep-capitals-world',
                'Столицы мира',
                'Города и столицы',
                'География',
                20,
              ),
            ],
          ),
          studyModulesProvider.overrideWith((_) async => []),
        ],
        child: const QuizApp(initialLocation: '/quizipedia?topic=География'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('topic-atlases')), findsOneWidget);
    expect(find.text('Карта мира'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('topic-atlases')),
        matching: find.text('Страны'),
      ),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('read:/play/flags')), findsNothing);
    expect(find.byKey(const Key('topic-mode-toggle')), findsNothing);
    expect(find.text('Теория'), findsNothing);
    expect(find.text('Вопросы'), findsNothing);
    expect(
      find.byKey(const ValueKey('/series/play/flags?part=0')),
      findsOneWidget,
    );
  });

  testWidgets('countries, flags and their guide share one geography section', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          discoveryCatalogProvider.overrideWith(
            (_) async => [
              const CatalogPack(
                'prep-flags-world',
                'Флаги мира',
                'Флаги стран',
                'География',
                20,
              ),
            ],
          ),
          studyModulesProvider.overrideWith(
            (_) async => [
              const StudyModule(
                id: 'geography-countries',
                title: 'Страны',
                description: 'Страны и их флаги',
                category: 'География и страны',
                readingMinutesEstimate: 1,
                articleMarkdown: '',
                objectives: [],
                sourceQuizIds: [],
                sources: [],
                questions: [],
              ),
            ],
          ),
        ],
        child: const QuizApp(initialLocation: '/quizipedia?topic=География'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Страны и флаги'), findsWidgets);
    final flags = find.byKey(const ValueKey('country-filter/Флаги мира'));
    expect(flags, findsOneWidget);
    await tester.tap(flags);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(flags).selected, isTrue);
    expect(
      find.byKey(const ValueKey('/atlas/map-preview?practice=find')),
      findsNothing,
    );
    await tester.tap(flags);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(flags).selected, isFalse);
  });
  testWidgets(
    'every shipped theme has unique art and announces its topic count',
    (tester) async {
      final data = ProviderContainer();
      addTearDown(data.dispose);
      final packs = await tester.runAsync(
        () => data.read(discoveryCatalogProvider.future),
      );
      final modules = await tester.runAsync(
        () => data.read(studyModulesProvider.future),
      );
      final router = createRouter();
      addTearDown(router.dispose);
      final paths = [
        for (final pack in packs!) '/quiz/${Uri.encodeComponent(pack.id)}',
        for (final article in modules!) ...[
          '/study/${Uri.encodeComponent(article.id)}',
          if (article.questions.isNotEmpty)
            '/study/${Uri.encodeComponent(article.id)}/practice',
        ],
        for (final theme in TopicCollections.groups)
          '/topics/${Uri.encodeComponent(theme.$1)}',
        '/atlas/map-preview',
        '/atlas/history-map',
        '/atlases',
        '/atlases/anatomy',
        '/atlases/elements',
        '/study',
      ];
      for (final path in paths) {
        expect(
          router.configuration.findMatch(Uri.parse(path)).isError,
          isFalse,
          reason: path,
        );
      }
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith((_) async => packs),
            studyModulesProvider.overrideWith((_) async => modules),
          ],
          child: const QuizApp(initialLocation: '/quizipedia'),
        ),
      );
      await tester.pumpAndSettle();
      final seen = <String>{};
      final list = find.byKey(const Key('catalogue-contents'));
      for (var i = 0; i < 8; i++) {
        for (final semantics in tester.widgetList<Semantics>(
          find.byType(Semantics),
        )) {
          final label = semantics.properties.label ?? '';
          final match = RegExp(r'^([^,]+), ([\d ]+) тем(?:а|ы)?$')
              .firstMatch(label);
          if (match == null) continue;
          expect(
            int.parse(match[2]!.replaceAll(' ', '')),
            greaterThan(0),
            reason: label,
          );
          // The category id is capitalised; readers see the usual spelling.
          seen.add(match[1] == 'Новый год' ? 'Новый Год' : match[1]!);
        }
        await tester.drag(list, const Offset(0, -270));
        await tester.pumpAndSettle();
      }
      expect(seen, catThemeCovers.keys.toSet());
      expect(catThemeCovers.values.toSet(), hasLength(seen.length));
    },
  );
}
