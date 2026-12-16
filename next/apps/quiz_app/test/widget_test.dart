import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:quiz_app/main.dart';
import 'package:quiz_app/quizipedia.dart';

void main() {
  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'quiz preparation fills the $width viewport with a readable preview',
      (tester) async {
        await tester.binding.setSurfaceSize(Size(width, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        const articlePath =
            'assets/study/quiz-prep/gastronomy-traditions-and-etiquette.md';
        addTearDown(() => rootBundle.evict(articlePath));
        await tester.runAsync(() => rootBundle.loadString(articlePath));
        final api = await _QuizTestServer.start()
          ..quizId = 'gastronomy-traditions-and-etiquette';
        addTearDown(api.close);
        final client = QuizApiClient(baseUri: api.baseUri);
        final adapter = _QuizTestAdapter(api);
        client.dio.httpClientAdapter = adapter;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [quizApiProvider.overrideWithValue(client)],
            child: const QuizApp(
              initialLocation:
                  '/quiz/gastronomy-traditions-and-etiquette?read=0',
              defaultLocale: Locale('ru'),
            ),
          ),
        );
        // Let the bundled preview load outside the fake animation clock.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        final backdrop = find.byKey(const Key('quiz-prep-backdrop'));
        expect(backdrop, findsOneWidget);
        expect(tester.getSize(backdrop).width, greaterThan(width - 112));
        final cover = find.byKey(const Key('quiz-prep-cover'));
        final read = find.byKey(const Key('quiz-prep-read'));
        final start = find.byKey(const Key('quiz-prep-start'));
        expect(tester.getTopLeft(cover).dy, lessThan(175));
        expect(tester.getSize(cover).height, greaterThanOrEqualTo(180));
        expect(tester.getSize(read), tester.getSize(start));
        expect(tester.getSize(read).height, greaterThanOrEqualTo(48));
        expect(Theme.of(tester.element(read)).brightness, Brightness.dark);
        final preview = find.byKey(const Key('quiz-prep-preview'));
        for (var frame = 0; frame < 60 && preview.evaluate().isEmpty; frame++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(preview, findsOneWidget);
        if (width < 500) {
          final previewBody = find.descendant(
            of: preview,
            matching: find.byType(MarkdownBody),
          );
          expect(tester.getRect(previewBody).right, lessThanOrEqualTo(330));
        }
        expect(
          find.textContaining(
            'На французской праздничной трапезе сначала предлагают аперитив',
            findRichText: true,
          ),
          findsOneWidget,
        );
        expect(adapter.selectedAttempt, isNull);
        expect(find.text('Теория'), findsOneWidget);
        await tester.tap(find.text('Практика'));
        await tester.pumpAndSettle();
        expect(start.hitTestable(), findsNothing);
        expect(adapter.selectedAttempt, api.quizId);
        await tester.tap(find.text('Теория'));
        await tester.pumpAndSettle();
        await tester.tap(read);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('quiz-prep-article')), findsOneWidget);
        expect(backdrop, findsNothing);
        expect(adapter.selectedAttempt, api.quizId);
      },
    );
  }

  testWidgets('art and music rounds live inside regular library categories', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [discoveryCatalogProvider.overrideWith((ref) async => [])],
        child: const QuizApp(
          initialLocation: '/library?browse=1',
          defaultLocale: Locale('ru'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final art = find.byKey(const Key('folder-Искусство'));
    expect(art, findsOneWidget);
    expect(find.byKey(const Key('folder-Музыка')), findsOneWidget);
    expect(find.byKey(const Key('culture-text-quizzes')), findsNothing);
    expect(find.byKey(const Key('interactive-atlas-quizzes')), findsNothing);
    await tester.tap(art);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('learning-topic-artTest')), findsOneWidget);
    expect(find.byKey(const Key('learning-topic-paintings')), findsOneWidget);
  });

  testWidgets('question grid stays above the global feedback button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(361, 738);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = await _QuizTestServer.start();
    final client = QuizApiClient(baseUri: api.baseUri);
    client.dio.httpClientAdapter = _QuizTestAdapter(api);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [quizApiProvider.overrideWithValue(client)],
        child: const QuizApp(
          initialLocation: '/quiz/quiz-many',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('question-navigation-menu')));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Send feedback').hitTestable(), findsNothing);
    await tester.tap(find.byKey(const Key('question-nav-18')));
    await tester.pumpAndSettle();
    expect(find.text('19 / 25'), findsOneWidget);
  });
  testWidgets(
    'browse from a failed selected quiz preserves its difficulty band',
    (tester) async {
      final api = await _QuizTestServer.start(failFirstCatalog: true);
      final client = QuizApiClient(baseUri: api.baseUri);
      client.dio.httpClientAdapter = _QuizTestAdapter(api);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            quizApiProvider.overrideWithValue(client),
            discoveryCatalogProvider.overrideWith((ref) async => []),
          ],
          child: const QuizApp(
            initialLocation: '/quiz/quiz-many?difficulty=hard',
            defaultLocale: Locale('en'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Browse quizzes'));
      await tester.pumpAndSettle();
      final router = GoRouter.of(tester.element(find.byType(DiscoveryPage)));
      expect(
        router.routeInformationProvider.value.uri.queryParameters['difficulty'],
        'hard',
      );
      expect(tester.takeException(), isNull);
    },
  );
  for (final size in [const Size(390, 736), const Size(360, 640)]) {
    testWidgets('six phone answers are visible and tappable at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = await _QuizTestServer.start();
      api.firstQuestion = {
        ..._questionJson(1),
        'stem':
            'Как называется аргентинский ритуал приготовления мяса на гриле?',
        'options': [
          for (final entry in [
            'Асадо',
            'Кебаб',
            'Барбекю',
            'Сате',
            'Шашлык',
            'Тандури',
          ].indexed)
            {'option_id': 'opt-${entry.$1 + 1}', 'text': entry.$2},
        ],
      };
      final client = QuizApiClient(baseUri: api.baseUri);
      client.dio.httpClientAdapter = _QuizTestAdapter(api);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            quizApiProvider.overrideWithValue(client),
            discoveryCatalogProvider.overrideWith(
              (ref) async => [
                CatalogPack(
                  'quiz-many',
                  'Гастрономический этикет',
                  '',
                  'Гастрономия',
                  20,
                ),
              ],
            ),
          ],
          child: const QuizApp(
            initialLocation: '/quiz/quiz-many',
            defaultLocale: Locale('ru'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final viewport = tester.getRect(find.byType(SingleChildScrollView).first);
      for (final label in [
        'Асадо',
        'Кебаб',
        'Барбекю',
        'Сате',
        'Шашлык',
        'Тандури',
      ]) {
        expect(
          find.text(label).hitTestable(),
          findsOneWidget,
          reason: '$label is clipped',
        );
      }
      for (final label in [
        'Асадо',
        'Кебаб',
        'Барбекю',
        'Сате',
        'Шашлык',
        'Тандури',
      ]) {
        final control = find
            .ancestor(of: find.text(label), matching: find.byType(DecoratedBox))
            .first;
        final rect = tester.getRect(control);
        expect(rect.height, greaterThanOrEqualTo(48));
        expect(rect.top, greaterThanOrEqualTo(viewport.top));
        expect(rect.bottom, lessThanOrEqualTo(viewport.bottom));
      }
      await tester.tap(find.text('Тандури'));
      await tester.pumpAndSettle();
      expect((api.answerBodies.single['answer'] as Map)['option_id'], 'opt-6');
      expect(find.byType(Dialog), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'long phone answers at large text scale remain reachable by scrolling',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final api = await _QuizTestServer.start();
      api.firstQuestion = {
        ..._questionJson(1),
        'stem':
            'Как называется аргентинский ритуал приготовления мяса на гриле?',
        'options': [
          for (var i = 1; i <= 6; i++)
            {
              'option_id': 'opt-$i',
              'text':
                  'Длинный вариант ответа номер $i с дополнительным пояснением',
            },
        ],
      };
      final client = QuizApiClient(baseUri: api.baseUri);
      client.dio.httpClientAdapter = _QuizTestAdapter(api);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [quizApiProvider.overrideWithValue(client)],
          child: const QuizApp(
            initialLocation: '/quiz/quiz-many',
            defaultLocale: Locale('en'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final last = find.text(
        'Длинный вариант ответа номер 6 с дополнительным пояснением',
      );
      await tester.scrollUntilVisible(
        last,
        140,
        scrollable: find.byType(Scrollable).first,
      );
      await Scrollable.ensureVisible(tester.element(last), alignment: 0.5);
      await tester.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget);
      await tester.tap(last);
      await tester.pumpAndSettle();
      expect((api.answerBodies.single['answer'] as Map)['option_id'], 'opt-6');
      expect(tester.takeException(), isNull);
    },
  );
  for (final size in [const Size(1262, 576), const Size(390, 640)]) {
    testWidgets('library categories fit $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith(
              (ref) async => [
                for (final category in [
                  'Гастрономия',
                  'Кино',
                  'Новый Год',
                  'Природа',
                  'Психология',
                  'Филии',
                  'Филология',
                ])
                  CatalogPack(category, category, 'Description', category, 20),
              ],
            ),
          ],
          child: const QuizApp(
            initialLocation: '/library?browse=1',
            defaultLocale: Locale('ru'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final title in [
        'Гастрономия',
        'Кино',
        'Новый Год',
        'Природа',
        'Психология',
        'Филии',
        'Филология',
      ]) {
        expect(find.byKey(Key('folder-$title')), findsOneWidget);
      }
      for (final card in find.byType(SourceFolderCard).evaluate()) {
        final rect = tester.getRect(find.byWidget(card.widget));
        expect(rect.left, greaterThanOrEqualTo(0));
        expect(rect.right, lessThanOrEqualTo(size.width));
      }
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('folder-Гастрономия')));
      await tester.pumpAndSettle();
      final cover = tester.widget<Image>(
        find.byKey(const Key('category-hub-cover')),
      );
      expect(cover.image, isA<ResizeImage>());
    });
  }
  testWidgets('library scrolls by dragging with a mouse', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          discoveryCatalogProvider.overrideWith(
            (ref) async => [
              for (var i = 0; i < 40; i++)
                CatalogPack(
                  'pack-$i',
                  'Quiz $i',
                  'Description',
                  'Folder $i',
                  20,
                ),
            ],
          ),
        ],
        child: const QuizApp(
          initialLocation: '/library?browse=1',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final list = find.byType(ListView).first;
    final scrollable = find
        .descendant(of: list, matching: find.byType(Scrollable))
        .first;
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(position.pixels, 0);
    await tester.drag(
      list,
      const Offset(0, -180),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(100));
    expect(tester.takeException(), isNull);
  });
  testWidgets('manual correct feedback leaves the question layout stable', (
    tester,
  ) async {
    final api = await _QuizTestServer.start();
    final client = QuizApiClient(baseUri: api.baseUri);
    client.dio.httpClientAdapter = _QuizTestAdapter(api);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [quizApiProvider.overrideWithValue(client)],
        child: const QuizApp(
          initialLocation: '/quiz/quiz-many',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final before = tester.getRect(find.byType(QuestionCard));
    await tester.tap(find.text('Option 4'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(find.text('Because question 1.'), findsOneWidget);
    expect(tester.getRect(find.byType(QuestionCard)).top, before.top);
    expect(
      find.descendant(
        of: find.byType(QuestionCard),
        matching: find.text('Correct'),
      ),
      findsOneWidget,
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Question 1'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('Question 1'), findsOneWidget);
    await tester.tap(find.byKey(const Key('feedback-next')));
    await tester.pumpAndSettle();
    expect(find.text('Question 2'), findsOneWidget);
    expect(api.answerBodies, hasLength(1));
  });
  for (final size in [const Size(390, 640), const Size(1262, 576)]) {
    testWidgets('flag media keeps four choices stable at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final url = 'https://quiz.kotopedia.org/flags/al-${size.width}.gif';
      final question = PublicQuestion.fromJson({
        ..._questionJson(1, flagMedia: true),
        'media': [
          {'uri': url, 'kind': 'image', 'alt': 'Флаг страны'},
        ],
      });
      final pending = Completer<ImageInfo>();
      final key = NetworkImage(url);
      PaintingBinding.instance.imageCache.putIfAbsent(
        key,
        () => OneFrameImageStreamCompleter(pending.future),
      );
      await tester.pumpWidget(
        MaterialApp(
          home: QuestionCard(question: question, onAnswer: (_) {}),
        ),
      );
      final mediaBefore = tester.getRect(
        find.byKey(const Key('question-media')),
      );
      final choicesBefore = [
        for (var option = 1; option <= 4; option++)
          tester.getRect(find.text('Option $option')),
      ];
      expect(find.byType(Image), findsOneWidget);
      expect(find.byKey(const Key('question-media-error')), findsNothing);
      for (final bounds in choicesBefore) {
        expect(bounds.bottom, lessThanOrEqualTo(size.height));
      }

      pending.completeError(StateError('test image failure'));
      await tester.pump();
      expect(find.byKey(const Key('question-media-error')), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const Key('question-media'))),
        mediaBefore,
      );
      for (var option = 1; option <= 4; option++) {
        expect(
          tester.getRect(find.text('Option $option')),
          choicesBefore[option - 1],
        );
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'correct feedback waits for explicit Continue and advances immediately',
    (tester) async {
      final api = await _QuizTestServer.start();
      addTearDown(api.close);
      final client = QuizApiClient(baseUri: api.baseUri);
      client.dio.httpClientAdapter = _QuizTestAdapter(api);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [quizApiProvider.overrideWithValue(client)],
          child: const QuizApp(
            initialLocation: '/quiz/quiz-many',
            defaultLocale: Locale('en'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Option 4'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('feedback-next')), findsOneWidget);
      expect(find.byKey(const Key('auto-pause')), findsNothing);
      await tester.pump(const Duration(seconds: 5));
      expect(find.byType(Dialog), findsNothing);
      expect(find.text('Question 1'), findsOneWidget);
      await tester.tap(find.byKey(const Key('feedback-next')));
      await tester.pumpAndSettle();
      expect(find.text('Question 2'), findsOneWidget);
    },
  );

  testWidgets('question arrows skip answered questions in both directions', (
    tester,
  ) async {
    final api = await _QuizTestServer.start();
    addTearDown(api.close);
    final client = QuizApiClient(baseUri: api.baseUri);
    client.dio.httpClientAdapter = _QuizTestAdapter(api);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [quizApiProvider.overrideWithValue(client)],
        child: const QuizApp(
          initialLocation: '/quiz/quiz-many',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final previous = find.byWidgetPredicate(
      (widget) =>
          widget is IconButton &&
          widget.tooltip == 'Previous unanswered question',
    );
    final next = find.byTooltip('Next unanswered question');
    expect(tester.widget<IconButton>(previous).onPressed, isNull);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('2 / 25'), findsOneWidget);
    await tester.tap(find.text('Option 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('feedback-next')));
    await tester.pumpAndSettle();
    expect(find.text('1 / 25'), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('3 / 25'), findsOneWidget);
    await tester.tap(previous);
    await tester.pumpAndSettle();
    expect(find.text('1 / 25'), findsOneWidget);
  });

  testWidgets('reselecting Quizipedia closes the open atlas', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: QuizApp(initialLocation: '/quizipedia')),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final context = tester.element(find.byType(QuizipediaPage));
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const Scaffold(body: Text('Nested atlas')),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Nested atlas'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Темы'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Nested atlas'), findsNothing);
    expect(find.byType(QuizipediaPage), findsOneWidget);
  });

  testWidgets('practice tap checks once, feedback retry does not resubmit', (
    tester,
  ) async {
    final api = await _QuizTestServer.start(failFirstReveal: true);
    final client = QuizApiClient(baseUri: api.baseUri);
    client.dio.httpClientAdapter = _QuizTestAdapter(api);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [quizApiProvider.overrideWithValue(client)],
        child: const QuizApp(
          initialLocation: '/quiz/quiz-many',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Option 1'));
    await tester.pumpAndSettle();
    expect(api.answerBodies, hasLength(1));
    expect(find.byKey(const Key('journey-error')), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(api.answerBodies, hasLength(1));
    expect(find.text('Incorrect'), findsWidgets);
    expect(find.byKey(const Key('feedback-your-answer')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('feedback-your-answer')),
        matching: find.text('Option 1'),
      ),
      findsOneWidget,
    );
    expect(find.text('Because question 1.'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.byKey(const Key('feedback-next')), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    expect(find.byKey(const Key('auto-pause')), findsNothing);
    expect(find.text('Question 1'), findsOneWidget);
    await tester.tap(find.byKey(const Key('feedback-next')));
    await tester.pumpAndSettle();
    expect(find.text('Question 2'), findsOneWidget);
    await tester.tap(find.text('Option 4'));
    await tester.pumpAndSettle();
    expect(find.text('Correct'), findsWidgets);
    expect(api.answerBodies, hasLength(2));
  });
  testWidgets('quiz controls fit a short phone viewport', (tester) async {
    tester.view.physicalSize = const Size(390, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final api = await _QuizTestServer.start();
    addTearDown(api.close);
    final client = QuizApiClient(
      baseUri: Uri.parse('https://api.example.test'),
    );
    client.dio.httpClientAdapter = _QuizTestAdapter(api);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [quizApiProvider.overrideWithValue(client)],
        child: const QuizApp(
          initialLocation: '/quiz/quiz-many',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Question 1'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Continue'), findsNothing);
    final before = tester.getRect(find.byType(QuestionCard));
    await tester.tap(find.text('Option 1'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(tester.getRect(find.byType(QuestionCard)).top, before.top);
    expect(
      tester.getRect(find.byKey(const Key('feedback-next'))).bottom,
      lessThanOrEqualTo(640),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'decoded flag media survives the shuffled quiz page and has stable failure UI',
    (tester) async {
      tester.view.physicalSize = const Size(390, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = await _QuizTestServer.start(flagMedia: true);
      addTearDown(api.close);
      final client = QuizApiClient(baseUri: api.baseUri);
      client.dio.httpClientAdapter = _QuizTestAdapter(api);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [quizApiProvider.overrideWithValue(client)],
          child: const QuizApp(
            initialLocation: '/quiz/quiz-many',
            defaultLocale: Locale('en'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('question-media')), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics && widget.properties.label == 'Флаг страны',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('question-media-error')), findsOneWidget);
      for (var option = 1; option <= 4; option++) {
        final bounds = tester.getRect(find.text('Option $option'));
        expect(bounds.top, greaterThanOrEqualTo(0));
        expect(bounds.bottom, lessThanOrEqualTo(640));
      }
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('catalog selection uses a shareable quiz URL', (tester) async {
    final api = await _QuizTestServer.start();
    addTearDown(api.close);
    final client = QuizApiClient(
      baseUri: Uri.parse('https://api.example.test'),
    );
    client.dio.httpClientAdapter = _QuizTestAdapter(api);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quizApiProvider.overrideWithValue(client),
          discoveryCatalogProvider.overrideWith(
            (ref) async => const [
              CatalogPack(
                'quiz-many',
                'Selected quiz',
                'Description',
                'General',
                25,
              ),
            ],
          ),
        ],
        child: const QuizApp(
          initialLocation: '/library?browse=1',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pack-quiz-many')));
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.byType(CatalogPage)));
    expect(router.routeInformationProvider.value.uri.path, '/quiz/quiz-many');
    expect(find.text('Display name'), findsNothing);
    expect(find.text('Question 1'), findsOneWidget);
  });
  for (final (quizId, heading, imageLabel) in [
    (
      'prep-ballet',
      'Кто написал музыку к спектаклю',
      'Иллюстрация к музыкальному разделу Quiz Master',
    ),
    (
      'prep-musicals',
      'Кто сочинил музыку, слова и историю',
      'Иллюстрация к музыкальному атласу',
    ),
    (
      'prep-wave20-paintings',
      'Как разобраться в деталях и контексте',
      'Кацусика Хокусай. Большая волна',
    ),
    (
      'prep-greek-mythology',
      'Как узнать персонажа по сюжету',
      'Вазы, свиток и оливковая ветвь',
    ),
    (
      'prep-history-events',
      'Что произошло в эту дату',
      'Письмо, карта и предмет на столе исследователя',
    ),
    (
      'prep-capitals-1',
      'Почему известный город не всегда столица',
      'Глобус, карта и компас',
    ),
    (
      'prep-film-actors-1',
      'Как запомнить роль вместе с исполнителем',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'preparation-books-classic',
      'Как запомнить автора по книге',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
    (
      'prep-capitals-africa',
      'В 2018 году Танзания отдельным законом закрепила за Додомой',
      'Иллюстрация к разделу столиц Quiz Master',
    ),
    (
      'prep-capitals-americas',
      'На плане Бразилиа жилые кварталы идут вдоль изогнутой оси.',
      'Иллюстрация к разделу столиц Quiz Master',
    ),
    (
      'prep-capitals-asia-oceania',
      'В 1995 году правительство Малайзии утвердило план Путраджаи',
      'Иллюстрация к разделу столиц Quiz Master',
    ),
    (
      'prep-capitals-europe',
      'Когда Швейцария стала федерацией в 1848 году',
      'Иллюстрация к разделу столиц Quiz Master',
    ),
    (
      'prep-capitals-world',
      '26 июля 1865 года парламент Новой Зеландии собрался в Веллингтоне.',
      'Иллюстрация к разделу столиц Quiz Master',
    ),
    (
      'prep-film-directors-1',
      'Четыре почерка советской комедии и ловушка соавторства',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'prep-flags-africa',
      'К независимости Ганы в 1957 году художница Теодосия Око',
      'Иллюстрация к разделу флагов Quiz Master',
    ),
    (
      'prep-flags-americas',
      '15 февраля 1965 года кленовый лист подняли',
      'Иллюстрация к разделу флагов Quiz Master',
    ),
    (
      'prep-flags-asia-oceania',
      'В японском законе 1999 года красному диску отвели точное место',
      'Иллюстрация к разделу флагов Quiz Master',
    ),
    (
      'prep-flags-europe',
      'Скандинавский крест связывает флаги Северных стран',
      'Иллюстрация к разделу флагов Quiz Master',
    ),
    (
      'prep-flags-world',
      'В 2015 году избиратели Новой Зеландии выбрали рисунок флага',
      'Иллюстрация к разделу флагов Quiz Master',
    ),
    (
      'prep-folklore',
      'Устная традиция, пересказы и книжные сборники',
      'Иллюстрация к разделу фольклора Quiz Master',
    ),
    (
      'prep-norse-mythology',
      '«Младшая Эдда» и границы канона',
      'Иллюстрация к разделу мифологии Quiz Master',
    ),
    (
      'preparation-books-modern',
      'Антиутопии, фантастика и мифотворчество',
      'Иллюстрация к разделу литературы Quiz Master',
    ),
    (
      'animation-studios-pixar-dreamworks',
      'Персонажи и внутренние миры Pixar',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'cinema-science-fiction-worlds',
      'от Татуина до Джакку',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'dogs-science-and-experiments',
      'В опыте Александры Горовиц собакам предлагали собственный запах в',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'gastronomy-spices-and-ingredients',
      'Ру, уваривание и эмульсия',
      'Кот-повар и пряности',
    ),
    (
      'gastronomy-sweets-and-desserts',
      'Что держит форму и даёт блеск',
      'Иллюстрация к разделу гастрономии Quiz Master',
    ),
    (
      'planet-paradoxes-20261010',
      'Когда привычное правило даёт сбой',
      'Голубой закат в кратере Гейла на Марсе',
    ),
    (
      'prep-film-actors-2',
      'Классический Голливуд',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'theme-game-worlds',
      'В одной серии герой строит мост, в другой шляпа',
      'Иллюстрация к разделу игровых миров Quiz Master',
    ),
    (
      'theme-tv-series',
      'Фантастика и драма: Netflix',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'vocabulary-foreign',
      'Значение, ситуация и оттенок',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
    (
      'vocabulary-society',
      'Ситуации и слова для описания человека',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
    (
      'home-alone-1-part-1',
      'Семья, аэропорт и дорога домой',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'home-alone-1-part-2',
      'Электричество, реквизит и развязка',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'home-alone-1-part-3',
      'Съёмочная группа и сцены по порядку',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'home-alone-1-part-4',
      'Виннетка, соседи и страхи',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'home-alone-1-part-5',
      'Реквизит и вымышленный фильм',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'nature-raccoons-anatomy',
      'Передние лапы как сенсорный орган',
      'Енот-полоскун с тёмной маской вокруг глаз',
    ),
    (
      'nature-raccoons-behavior',
      'Как енот ищет пищу',
      'Енот-полоскун с тёмной маской вокруг глаз',
    ),
    (
      'nature-raccoons-habitat',
      'Природный ареал и расселение',
      'Енот-полоскун с тёмной маской вокруг глаз',
    ),
    (
      'tf-animation-series',
      'Три сериала и три способа рассказать о героях',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'tf-general',
      'Кибертрон, команды и меняющиеся образы',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'tf-movies-bayverse',
      'Три фильма, три сюжетных ориентира',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'tf-movies-modern',
      'От Кейда и Чарли до Ноа, Элены и Максималов',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'theme-harry-potter',
      'Предмет, его правило и исключение',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'cats-behavior-and-psychology',
      'Как кошки различают голоса и сигналы',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'cats-biology-senses-part-1',
      'Вкус и запах связаны с разными группами рецепторов, а',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'cats-biology-senses-part-2',
      'Исследование медленного моргания — не бытовая примета, а наблюдение',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'cats-biology-senses-part-3',
      'История Фелисетт начинается с точной даты и типа траектории',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'cats-biology-senses-part-4',
      'Семейное дерево домашних кошек восстанавливают по генетике, а не',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'dogs-biology-senses-part-1',
      'У одной собаки вопрос начинается с пальцев, у другой',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'dogs-biology-senses-part-2',
      'Здесь соседствуют два результата, которые нельзя сводить к общей',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'dogs-biology-senses-part-3',
      'Собачье зрение удобно разбирать как набор измерений: цветовой выбор,',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'nature-raccoons-culture',
      'Силуэт енота в массовой культуре узнаваем, но его значение',
      'Грейс Кулидж держит енота Ребекку',
    ),
    (
      'nature-raccoons-science',
      'Островная география особенно хорошо показывает границы бытового узнавания: косумельский',
      'Енот-полоскун с тёмной маской вокруг глаз',
    ),
    (
      'nature-raccoons-trivia',
      'В проверяемом поведенческом опыте важен не эффектный трюк, а',
      'Енот-полоскун с тёмной маской вокруг глаз',
    ),
    (
      'tf-animation-unicron-tech',
      'Юникрон, мини-коны и технологии разных сериалов',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'tf-hardcore',
      'Как узнавать версию по одной детали',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'tf-lore',
      'Комикс, серия и издатель',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'tf-toys',
      'От Diaclone до японских сериалов и Masterpiece',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'gastronomy-animal-products',
      'Молоко, мясо и происхождение продуктов',
      'Иллюстрация к разделу гастрономии Quiz Master',
    ),
    (
      'gastronomy-drinks-and-alcohol',
      'Напиток, сырьё и география',
      'Иллюстрация к теме о напитках',
    ),
    (
      'gastronomy-fruits-and-vegetables',
      'Что считать плодом, овощем и ягодой',
      'Иллюстрация к разделу гастрономии Quiz Master',
    ),
    (
      'home-alone-2',
      'Нью-Йорк вместо семейной поездки',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'new-year-arts-literature',
      'Праздничная сказка на странице, сцене и экране',
      'Скрудж и призрак Марли на иллюстрации Джона Лича',
    ),
    (
      'new-year-cinema-intl',
      'Рождественское кино по эпохам и жанрам',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'new-year-cinema-ru',
      'Праздник в кинокомедии, телефильме и сказке',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'new-year-food-drinks',
      'Что подают на зимние праздники в разных странах',
      'Иллюстрация к разделу гастрономии Quiz Master',
    ),
    (
      'philias-abstract-other',
      'От философии до библиофилии',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
    (
      'philias-animals',
      'Как узнавать животных по корням слов',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
    (
      'philias-people',
      'В письме о любимой стране слово «англофил» звучит как',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
    (
      'cats-biology-anatomy',
      'Кошачий глаз и гибкий корпус дают две разные анатомические',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'cats-breeds',
      'Манчкин, ликой и селкирк-рекс запоминаются по трём разным признакам',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'cats-history-culture',
      'Что важно различать',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'cats-trivia-records',
      'Что важно различать',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'cinema-people-20261011',
      'Как читать титры и списки наград',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'dogs-biology-anatomy',
      'Собачий нос даёт два разных анатомических сюжета: воздушный поток',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'dogs-breeds',
      'Такса, бордер-колли и комондор ведут к трём разным рабочим',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'dogs-history-culture',
      'Балто, Лайка и Оуни запоминаются не одной «историей собак»,',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'dogs-trivia-records-and-sports-part-1',
      'Лундехунд, липучка и Сьюзен выглядят как случайный набор, пока',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'dogs-trivia-records-and-sports-part-2',
      'У этого набора есть визуальная подсказка и два архивных',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'dogs-trivia-records-and-sports-part-3',
      'Флайбол начинается не с красивого прыжка, а с регламента',
      'Иллюстрация к разделу природы Quiz Master',
    ),
    (
      'gastronomy-1',
      'Что подсказывают сырьё, форма и название',
      'Иллюстрация к разделу гастрономии Quiz Master',
    ),
    (
      'gastronomy-traditions-and-etiquette',
      'Трапеза, блюдо и обычай',
      'Иллюстрация к разделу гастрономии Quiz Master',
    ),
    (
      'lotr-trilogy',
      'Как ориентироваться в эпохах и изданиях',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'music-people-20261011',
      'Автор, голос и версия записи',
      'Портрет Эллы Фицджеральд, снятый Карлом Ван Вехтеном в 1940 году',
    ),
    (
      'new-year-history-science-1',
      'Календарь и природные явления',
      'Иллюстрация к праздничному разделу Quiz Master',
    ),
    (
      'new-year-history-science-2',
      'Опорные даты',
      'Иллюстрация к праздничному разделу Quiz Master',
    ),
    (
      'new-year-mythology',
      'Имена и роли',
      'Иллюстрация к разделу мифологии Quiz Master',
    ),
    (
      'new-year-traditions-1',
      'Как читать сезонный обычай',
      'Иллюстрация к праздничному разделу Quiz Master',
    ),
    (
      'new-year-traditions-2',
      'Место важнее громкого эпитета',
      'Иллюстрация к праздничному разделу Quiz Master',
    ),
    (
      'philias-lifestyle-part-1',
      'Как устроены слова',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
    (
      'philias-lifestyle-part-2',
      'Культура и предметы',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
    (
      'philias-nature',
      'Основы слов о природе',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
    (
      'phobias-animals',
      'Объект и термин',
      'Иллюстрация к разделу психологии Quiz Master',
    ),
    (
      'phobias-celebrities',
      'Как читать биографический факт',
      'Иллюстрация к разделу психологии Quiz Master',
    ),
    (
      'phobias-general',
      'Объект и ситуация',
      'Иллюстрация к разделу психологии Quiz Master',
    ),
    (
      'phobias-medical',
      'Термины и контекст',
      'Иллюстрация к разделу психологии Quiz Master',
    ),
    (
      'pub-connections-20261014',
      'Смешанный раунд начинается с перекрёстка: маска Орлока ведёт к',
      'Иллюстрация к разделу кино Quiz Master',
    ),
    (
      'vocabulary-art-intellectual',
      'В музейном зале сначала заметен светотеневой удар, а уже',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
    (
      'vocabulary-historical',
      'В летописной строке «пенязь» выглядит знакомо, но современный читатель',
      'Иллюстрация к разделу филологии Quiz Master',
    ),
  ]) {
    testWidgets(
      'quiz preparation for $quizId opens reading and keeps round options',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 730));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final api = await _QuizTestServer.start()
          ..quizId = quizId;
        addTearDown(api.close);
        final client = QuizApiClient(baseUri: api.baseUri);
        final adapter = _QuizTestAdapter(api);
        client.dio.httpClientAdapter = adapter;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [quizApiProvider.overrideWithValue(client)],
            child: QuizApp(
              initialLocation: '/quiz/$quizId?round=0&difficulty=easy',
              defaultLocale: const Locale('ru'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final start = find.byKey(const Key('quiz-prep-start'));
        expect(start.hitTestable(), findsNothing);
        expect(adapter.selectedAttempt, isNull);
        expect(
          find.textContaining(heading, findRichText: true),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(
            (widget) => widget is Image && widget.semanticLabel == imageLabel,
          ),
          findsOneWidget,
        );
        if (quizId != 'philias-lifestyle-part-1' &&
            quizId != 'philias-lifestyle-part-2') {
          for (
            var frame = 0;
            frame < 50 &&
                find
                    .byKey(const Key('study-image-fallback'))
                    .evaluate()
                    .isNotEmpty;
            frame++
          ) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)),
            );
            await tester.pump(const Duration(milliseconds: 16));
          }
          expect(find.byKey(const Key('study-image-fallback')), findsNothing);
        }
        expect(adapter.selectedAttempt, isNull);
        if (quizId == 'prep-capitals-world' || quizId == 'prep-flags-world') {
          final scrollable = tester.state<ScrollableState>(
            find.descendant(
              of: find.byKey(const Key('quiz-prep-article')),
              matching: find.byType(Scrollable),
            ).first,
          );
          expect(scrollable.position.maxScrollExtent, greaterThan(10000));
          scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
          await tester.pumpAndSettle();
          expect(
            find.text('Источники', findRichText: true).hitTestable(),
            findsOneWidget,
          );
        }
        expect(start.hitTestable(), findsNothing);
        await tester.tap(find.text('Практика'));
        await tester.pumpAndSettle();
        expect(start.hitTestable(), findsNothing);
        expect(adapter.selectedAttempt, quizId);
        expect(find.text('Question 1'), findsOneWidget);
        final router = GoRouter.of(tester.element(find.byType(QuestionCard)));
        final uri = router.routerDelegate.currentConfiguration.uri;
        expect(uri.queryParameters['round'], '0');
        expect(uri.queryParameters['difficulty'], 'easy');
      },
    );
  }

  testWidgets('selected quiz opens directly without asking for a name', (
    tester,
  ) async {
    final api = await _QuizTestServer.start();
    addTearDown(api.close);
    final client = QuizApiClient(
      baseUri: Uri.parse('https://api.example.test'),
    );
    final adapter = _QuizTestAdapter(api);
    client.dio.httpClientAdapter = adapter;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [quizApiProvider.overrideWithValue(client)],
        child: const QuizApp(
          initialLocation: '/quiz/quiz-many',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Display name'), findsNothing);
    expect(find.text('Question 1'), findsOneWidget);
    expect(find.textContaining('Unable'), findsNothing);
    expect(find.byKey(const Key('quiz-cover')).hitTestable(), findsOneWidget);
    expect(adapter.selectedCatalog, 'quiz-many');
    expect(adapter.selectedAttempt, 'quiz-many');
  });
  testWidgets(
    'real 25-question API journey finishes once and preserves result navigation',
    (tester) async {
      final api = await _QuizTestServer.start(failFirstReveal: true);
      addTearDown(api.close);
      await _pumpApiApp(tester, api);

      await tester.enterText(find.byType(TextField), ' Ada ');
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('quiz-many'), findsOneWidget);
      expect(find.text('25 questions'), findsOneWidget);

      await tester.tap(find.text('Start quiz'));
      await tester.pumpAndSettle();
      for (var index = 0; index < 25; index++) {
        expect(find.text('Question ${index + 1}'), findsOneWidget);
        expect(find.textContaining('Because question'), findsNothing);
        if (index == 0) {
          final visibleOptions = tester
              .widgetList<Text>(
                find.descendant(
                  of: find.byType(QuestionCard),
                  matching: find.byType(Text),
                ),
              )
              .map((text) => text.data)
              .where((text) => text?.startsWith('Option ') ?? false)
              .toList();
          expect(visibleOptions, [
            'Option 4',
            'Option 3',
            'Option 2',
            'Option 1',
          ]);
        }
        await tester.tap(find.text('Option 4'));
        await tester.pump();
        await tester.tap(find.text('Continue'));
        await tester.tap(find.text('Continue'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(api.answerBodies, hasLength(index + 1));
        expect(find.byKey(const Key('journey-error')), findsNothing);
      }

      expect(api.answerBodies, hasLength(25));
      expect(
        api.answerBodies.map((body) => body['question_id']).toSet(),
        hasLength(25),
      );
      expect(
        api.answerBodies.every(
          (body) =>
              (body['answer'] as Map<String, dynamic>)['option_id'] == 'opt-4',
        ),
        isTrue,
      );

      await tester.tap(find.text('Finish quiz'));
      await tester.tap(find.text('Finish quiz'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(api.finishCount, 1);
      expect(find.text('Unable to load results.'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(api.finishCount, 1);
      expect(api.revealCount, 2);
      expect(find.text('Score: 25'), findsOneWidget);
      expect(find.text('Because question 1.'), findsOneWidget);

      expect(find.byType(FloatingActionButton), findsNothing);
      final resultFeedback = find.widgetWithText(TextButton, 'Send feedback');
      await tester.ensureVisible(resultFeedback);
      await tester.pumpAndSettle();
      await tester.tap(resultFeedback);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);

      await tester.ensureVisible(find.text('My results'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My results'));
      await tester.pumpAndSettle();
      expect(find.text('Score: 25'), findsOneWidget);
      expect(api.historyCount, 1);
      await tester.tap(find.byTooltip('Русский'));
      await tester.tap(find.byTooltip('Dark theme'));
      await tester.pumpAndSettle();
      expect(find.text('Мои результаты'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Счёт: 25'), findsOneWidget);
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );
      await tester.ensureVisible(find.text('Мои результаты'));
      await tester.tap(find.text('Мои результаты'));
      await tester.pumpAndSettle();
      expect(api.historyCount, 2);
    },
  );

  testWidgets('catalog empty and retryable errors are localized in EN and RU', (
    tester,
  ) async {
    final api = await _QuizTestServer.start(
      failFirstCatalog: true,
      empty: true,
      holdFirstCatalog: true,
    );
    addTearDown(api.close);
    await _pumpApiApp(tester, api);

    await tester.enterText(find.byType(TextField), 'Ada');
    await tester.tap(find.text('Continue'));
    await tester.pump();
    expect(find.text('Loading…'), findsOneWidget);
    api.releaseCatalog();
    await tester.pumpAndSettle();
    expect(api.catalogCount, 1);
    expect(find.text('Unable to load quizzes.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.byTooltip('Русский'));
    await tester.pumpAndSettle();
    expect(find.text('Не удалось загрузить викторины.'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Доступных викторин пока нет.'), findsOneWidget);
    expect(api.catalogCount, 2);
  });

  testWidgets('history error retry resolves to localized empty state', (
    tester,
  ) async {
    final api = await _QuizTestServer.start(
      empty: true,
      failFirstHistory: true,
    );
    addTearDown(api.close);
    await _pumpApiApp(tester, api);
    await tester.enterText(find.byType(TextField), 'Ada');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My results'));
    await tester.pumpAndSettle();
    expect(find.text('Unable to load history.'), findsOneWidget);
    await tester.tap(find.byTooltip('Русский'));
    await tester.pumpAndSettle();
    expect(find.text('Не удалось загрузить историю.'), findsOneWidget);
    await tester.tap(find.text('Повторить'));
    await tester.pumpAndSettle();
    expect(find.text('Завершённых викторин пока нет'), findsOneWidget);
  });

  testWidgets('shows the localized play home', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: QuizApp()));

    expect(find.text('Выбрать тему'), findsOneWidget);
  });

  testWidgets('switches catalog labels between English and Russian', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: QuizApp(initialLocation: '/session')),
    );

    expect(find.text('Каталог викторин'), findsOneWidget);

    await tester.tap(find.byTooltip('English'));
    await tester.pumpAndSettle();
    expect(find.text('Quiz catalog'), findsOneWidget);

    await tester.tap(find.byTooltip('Русский'));
    await tester.pumpAndSettle();
    expect(find.text('Каталог викторин'), findsOneWidget);
  });

  testWidgets('question stems render Markdown without literal delimiters', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuestionCard(
          question: PublicQuestion.fromJson({
            ..._questionJson(1),
            'stem': '**Офидиофобия** — это боязнь:',
          }),
          onAnswer: (_) {},
        ),
      ),
    );

    expect(find.byType(MarkdownBody), findsOneWidget);
    expect(
      find.text('Офидиофобия — это боязнь:', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text('**Офидиофобия** — это боязнь:', findRichText: true),
      findsNothing,
    );
  });

  testWidgets('question stems reject inline Markdown images', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuestionCard(
          question: PublicQuestion.fromJson({
            ..._questionJson(1),
            'stem':
                'Текст вопроса ![нельзя](https://example.invalid/image.png)',
          }),
          onAnswer: (_) {},
        ),
      ),
    );

    expect(find.byType(Image), findsNothing);
  });

  testWidgets('offers light dark and system theme controls', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: QuizApp(
          initialLocation: '/session',
          defaultLocale: Locale('en'),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Light theme'));
    await tester.pump();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    await tester.tap(find.byTooltip('System theme'));
    await tester.pump();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
  });

  testWidgets('gallery route and history survive locale and theme changes', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: QuizApp(
          initialLocation: '/session',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    final router = tester
        .widget<MaterialApp>(find.byType(MaterialApp))
        .routerConfig;

    await tester.tap(find.text('Open gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Public fixture gallery'), findsOneWidget);

    await tester.tap(find.byTooltip('Русский'));
    await tester.pumpAndSettle();
    expect(find.text('Галерея публичных примеров'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.dark_mode));
    await tester.pumpAndSettle();
    expect(find.text('Галерея публичных примеров'), findsOneWidget);
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).routerConfig,
      same(router),
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Каталог викторин'), findsOneWidget);
  });

  testWidgets('deep links show join admission boundary and back returns home', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: QuizApp(
          initialLocation: '/join/0123456789abcdef0123456789abcdef',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('admission-only'), findsOneWidget);

    await tester.tap(find.byTooltip('Русский'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('0123456789abcdef0123456789abcdef'),
      findsOneWidget,
    );
    await tester.tap(find.byIcon(Icons.light_mode));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('0123456789abcdef0123456789abcdef'),
      findsOneWidget,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Выбрать тему'), findsOneWidget);
  });
  testWidgets(
    'answer explanation keeps Markdown formatting and supports selection',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: ExplanationPanel(
              reveal: Reveal(
                answer: 'Spoons',
                explanation: '**Spoons** — a table utensil.',
              ),
            ),
          ),
        ),
      );
      final markdown = find.descendant(
        of: find.byType(ExplanationPanel),
        matching: find.byType(MarkdownBody),
      );
      expect(markdown, findsOneWidget);
      expect(
        find.ancestor(of: markdown, matching: find.byType(SelectionArea)),
        findsOneWidget,
      );
      expect(find.byType(SelectableText), findsNothing);
      expect(find.text('**Spoons** — a table utensil.'), findsNothing);
      expect(find.text('Spoons — a table utensil.'), findsOneWidget);
    },
  );

  for (final (contextName, foreground) in [
    ('result', const Color(0xffe7d8c4)),
    ('feedback modal', const Color(0xff655444)),
  ]) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'answer heading uses the $contextName foreground in ${brightness.name} mode',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: ThemeData(
                brightness: brightness,
                textTheme: ThemeData(brightness: brightness).textTheme.apply(
                  bodyColor: const Color(0xff655444),
                  displayColor: const Color(0xff655444),
                ),
              ),
              home: Scaffold(
                body: DefaultTextStyle.merge(
                  style: TextStyle(color: foreground),
                  child: const ExplanationPanel(
                    reveal: Reveal(
                      answer: 'Test answer',
                      explanation: 'Readable explanation.',
                    ),
                  ),
                ),
              ),
            ),
          );

          final heading = tester.widget<Text>(find.text('Test answer'));
          expect(heading.style?.color, foreground);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

Future<void> _pumpApiApp(WidgetTester tester, _QuizTestServer api) {
  final client = QuizApiClient(baseUri: api.baseUri);
  client.dio.httpClientAdapter = _QuizTestAdapter(api);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [quizApiProvider.overrideWithValue(client)],
      child: const QuizApp(
        initialLocation: '/session',
        defaultLocale: Locale('en'),
      ),
    ),
  );
}

class _QuizTestServer {
  _QuizTestServer._({
    required this.failFirstCatalog,
    required this.failFirstReveal,
    required this.failFirstHistory,
    required this.empty,
    required bool holdFirstCatalog,
  }) : _catalogGate = holdFirstCatalog ? Completer<void>() : null;

  final bool failFirstCatalog;
  final bool failFirstReveal;
  final bool failFirstHistory;
  final bool empty;
  final Completer<void>? _catalogGate;
  final answerBodies = <Map<String, dynamic>>[];
  var catalogCount = 0;
  var finishCount = 0;
  var revealCount = 0;
  var historyCount = 0;
  var feedbackCount = 0;
  var flagMedia = false;
  var quizId = 'quiz-many';
  Map<String, Object>? firstQuestion;

  static Future<_QuizTestServer> start({
    bool failFirstCatalog = false,
    bool failFirstReveal = false,
    bool failFirstHistory = false,
    bool empty = false,
    bool holdFirstCatalog = false,
    bool flagMedia = false,
  }) async => _QuizTestServer._(
    failFirstCatalog: failFirstCatalog,
    failFirstReveal: failFirstReveal,
    failFirstHistory: failFirstHistory,
    empty: empty,
    holdFirstCatalog: holdFirstCatalog,
  )..flagMedia = flagMedia;

  Uri get baseUri => Uri.parse('https://quiz.test');

  Future<void> close() async {}

  void releaseCatalog() => _catalogGate?.complete();

  (int, Object) respond(String method, String path, Object? data) {
    Object response;
    var status = 200;
    if (method == 'POST' && path == '/v1/guests') {
      status = 201;
      response = _guestJson;
    } else if (method == 'GET' && path == '/v1/catalog') {
      catalogCount++;
      if (failFirstCatalog && catalogCount == 1) {
        status = 503;
        response = _retryableError;
      } else {
        response = _catalogJson(
          empty: empty,
          flagMedia: flagMedia,
          quizId: quizId,
        );
        if (firstQuestion != null) {
          ((response as Map)['quiz']['questions'] as List)[0] = firstQuestion;
        }
      }
    } else if (method == 'POST' && path == '/v1/attempts') {
      status = 201;
      response = _attemptJson;
      if (firstQuestion != null) {
        final ids = (firstQuestion!['options'] as List)
            .map((o) => (o as Map)['option_id'])
            .toList();
        response = {
          ..._attemptJson,
          'question_snapshots': [
            {
              ...(_attemptJson['question_snapshots'] as List).first as Map,
              'option_order': ids,
              'position_to_option_id': {
                for (final entry in ids.indexed) '${entry.$1}': entry.$2,
              },
            },
            ...(_attemptJson['question_snapshots'] as List).skip(1),
          ],
        };
      }
    } else if (method == 'POST' && path.endsWith('/answers')) {
      final body = data is String
          ? jsonDecode(data) as Map<String, dynamic>
          : Map<String, dynamic>.from(data! as Map);
      answerBodies.add(body);
      final questionId = body['question_id'] as String;
      final index = int.parse(questionId.substring(2));
      response = _receiptJson(index);
    } else if (method == 'POST' && path.endsWith('/finish')) {
      finishCount++;
      response = _finishJson;
    } else if (method == 'GET' && path.contains('/feedback/')) {
      feedbackCount++;
      final id = path.split('/').last;
      final index = int.parse(id.substring(2));
      if (failFirstReveal && feedbackCount == 1) {
        status = 503;
        response = _retryableError;
      } else {
        response = {
          'correct':
              (answerBodies.last['answer'] as Map)['option_id'] == 'opt-4',
          'reveal': _revealsJson[index - 1],
        };
      }
    } else if (method == 'GET' && path.endsWith('/reveals')) {
      revealCount++;
      if (failFirstReveal && revealCount == 1) {
        status = 503;
        response = _retryableError;
      } else {
        response = _revealsJson;
      }
    } else if (method == 'GET' && path == '/v1/history') {
      historyCount++;
      if (failFirstHistory && historyCount == 1) {
        status = 503;
        response = _retryableError;
      } else {
        response = empty ? <Object>[] : [_finishJson];
      }
    } else {
      status = 404;
      response = _retryableError;
    }
    return (status, response);
  }
}

class _QuizTestAdapter implements HttpClientAdapter {
  _QuizTestAdapter(this.api);
  final _QuizTestServer api;
  String? selectedCatalog, selectedAttempt;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.path == '/v1/catalog') {
      selectedCatalog = options.uri.queryParameters['quiz_id'];
    }
    if (options.uri.path == '/v1/attempts') {
      selectedAttempt = (options.data as Map)['quiz_id'] as String?;
    }
    final catalogGate = api._catalogGate;
    if (options.uri.path == '/v1/catalog' &&
        catalogGate != null &&
        !catalogGate.isCompleted) {
      await catalogGate.future;
    }
    final result = api.respond(options.method, options.uri.path, options.data);
    return ResponseBody.fromString(
      jsonEncode(result.$2),
      result.$1,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _participantId = 'p-0123456789abcdef0123456789abcdef';
final _guestJson = <String, Object>{
  'participant_id': _participantId,
  'kind': 'guest',
  'display_name': 'Ada',
  'token': 'opaque-test-token',
  'expires_at': '2026-09-20T10:00:00Z',
};
const _retryableError = <String, Object>{
  'code': 'deadline_exceeded',
  'message': 'not rendered',
  'retryable': true,
  'details': <String, String>{},
};

Map<String, Object> _catalogJson({
  required bool empty,
  bool flagMedia = false,
  String quizId = 'quiz-many',
}) => {
  'bundle_version': 'v25',
  'bundle_sha256': 'a' * 64,
  'quiz': {
    'quiz_id': quizId,
    'revision': {'number': 1, 'sha256': 'b' * 64},
    'locale': 'en',
    'questions': empty
        ? <Object>[]
        : [
            for (var index = 1; index <= 25; index++)
              _questionJson(
                index,
                flagMedia: flagMedia && index == 1,
                quizId: quizId,
              ),
          ],
  },
};

Map<String, Object> _questionJson(
  int index, {
  bool flagMedia = false,
  String quizId = 'quiz-many',
}) => {
  'quiz_id': quizId,
  'question_id': 'q-${index.toString().padLeft(3, '0')}',
  'revision': {'number': index, 'sha256': '${index % 10}' * 64},
  'stem': 'Question $index',
  'options': [
    for (var option = 1; option <= 4; option++)
      {'option_id': 'opt-$option', 'text': 'Option $option'},
  ],
  'difficulty': 'easy',
  'source': {'uri': 'https://example.test/$index'},
  if (flagMedia)
    'media': [
      {
        'uri': 'https://quiz.kotopedia.org/flags/al.gif',
        'kind': 'image',
        'alt': 'Флаг страны',
      },
    ],
  'answer_kind': 'single_choice',
};

final _attemptJson = <String, Object>{
  'attempt_id': 'attempt-many',
  'participant_id': _participantId,
  'bundle_version': 'v25',
  'bundle_sha256': 'a' * 64,
  'scoring_policy_version': 'scoring/v1',
  'status': 'started',
  'question_snapshots': [
    for (var index = 1; index <= 25; index++)
      {
        'question_id': 'q-${index.toString().padLeft(3, '0')}',
        'question_revision': {'number': index, 'sha256': '${index % 10}' * 64},
        'option_order': ['opt-4', 'opt-3', 'opt-2', 'opt-1'],
        'position_to_option_id': {
          '0': 'opt-4',
          '1': 'opt-3',
          '2': 'opt-2',
          '3': 'opt-1',
        },
      },
  ],
};

Map<String, Object> _receiptJson(int index) => {
  'receipt_id': 'receipt-${index.toString().padLeft(3, '0')}',
  'attempt_id': 'attempt-many',
  'participant_id': _participantId,
  'question_id': 'q-${index.toString().padLeft(3, '0')}',
  'question_revision': {'number': index, 'sha256': '${index % 10}' * 64},
  'accepted_at': '2026-09-20T10:00:${index.toString().padLeft(2, '0')}Z',
};

final _finishJson = <String, Object>{
  'attempt_id': 'attempt-many',
  'participant_id': _participantId,
  'status': 'finished',
  'finished_at': '2026-09-20T10:01:00Z',
  'server_score': 25,
  'history': [
    for (var index = 1; index <= 25; index++)
      {
        'question_id': 'q-${index.toString().padLeft(3, '0')}',
        'question_revision': {'number': index, 'sha256': '${index % 10}' * 64},
        'receipt_id': 'receipt-${index.toString().padLeft(3, '0')}',
      },
  ],
};

final _revealsJson = <Map<String, Object>>[
  for (var index = 1; index <= 25; index++)
    {
      'quiz_id': 'quiz-many',
      'question_id': 'q-${index.toString().padLeft(3, '0')}',
      'question_revision': {'number': index, 'sha256': '${index % 10}' * 64},
      'correct_answer': {'option_id': 'opt-4', 'text': 'Option 4'},
      'explanation': 'Because question $index.',
    },
];
