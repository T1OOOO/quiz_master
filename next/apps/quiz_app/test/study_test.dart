import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:quiz_app/main.dart';

double _contrast(Color first, Color second) {
  final a = first.computeLuminance() + .05;
  final b = second.computeLuminance() + .05;
  return a >= b ? a / b : b / a;
}

void main() {
  testWidgets('theory fact picture is a third of a wide card, full width on a '
      'narrow one', (tester) async {
    // A real id from assets/study/question-art.json (a drawn diagram).
    const id = 'science-biology-1';
    // Its photograph is more than twice as tall as it is wide.
    const tall = 'library-medicine-0d5dd5c2fc7604';
    final module = StudyModule(
      id: moduleFixture.id,
      title: moduleFixture.title,
      description: moduleFixture.description,
      category: moduleFixture.category,
      readingMinutesEstimate: 1,
      articleMarkdown: 'A short lesson.',
      objectives: const [],
      sourceQuizIds: const [],
      sources: moduleFixture.sources,
      questions: const [
        StudyQuestion(
          id: id,
          text: 'Which force wins?',
          options: ['Left', 'Right'],
          correctAnswer: 1,
          explanation: 'The larger force wins.',
          sourceRefs: ['src'],
        ),
        StudyQuestion(
          id: tall,
          text: 'Whose temple was it?',
          options: ['Zeus', 'Asclepius'],
          correctAnswer: 1,
          explanation: 'Pilgrims slept there.',
          sourceRefs: ['src'],
        ),
      ],
    );
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.devicePixelRatio = 1;
    final art = find.byKey(const ValueKey('study-fact-art-$id'));
    final heading = find.byKey(const ValueKey('study-fact-heading-$id'));

    tester.view.physicalSize = const Size(1200, 1900);
    await _pumpStudyArticle(tester, module);
    // The art index is a static future read from a large asset, which only
    // loads in real time: give it that time. This test runs first so that
    // the future belongs to this test's zone.
    for (var i = 0; i < 100 && art.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(heading).data, 'Right');
    final wide = tester.getSize(art).width;
    final text = tester.getSize(heading).width;
    expect(wide / (wide + text + 16), closeTo(1 / 3, .02));
    expect(wide, greaterThan(220));
    expect(
      tester.getTopLeft(art).dx,
      greaterThan(tester.getTopLeft(heading).dx),
    );

    tester.view.physicalSize = const Size(400, 1900);
    await tester.pumpAndSettle();
    expect(tester.getSize(art).width, tester.getSize(heading).width);
    expect(tester.getTopLeft(art).dy, lessThan(tester.getTopLeft(heading).dy));

    // A tall portrait must stay inside its frame, above the heading.
    final portrait = find.descendant(
      of: find.byKey(const ValueKey('study-fact-art-$tall')),
      matching: find.byType(RawImage),
    );
    bool loaded() =>
        portrait.evaluate().isNotEmpty &&
        tester.widget<RawImage>(portrait).image != null;
    for (var i = 0; i < 100 && !loaded(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    expect(loaded(), isTrue);
    expect(tester.getSize(portrait).height, inInclusiveRange(200, 312));
    expect(
      tester.getBottomLeft(portrait).dy,
      lessThan(
        tester
            .getTopLeft(find.byKey(const ValueKey('study-fact-heading-$tall')))
            .dy,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a reference starts with 25 questions drawn from its full topic',
    (tester) async {
      StudyModule fixture(String id, {String? practiceId}) => StudyModule(
        id: id,
        title: id,
        description: 'Details',
        category: 'History',
        readingMinutesEstimate: 1,
        articleMarkdown: 'Context',
        objectives: const [],
        sourceQuizIds: const [],
        sources: moduleFixture.sources,
        practiceId: practiceId,
        review: practiceId == null ? const [] : [moduleFixture.questions.first],
        questions: practiceId == null
            ? List.generate(50, (i) => moduleFixture.questions[i % 20])
            : const [],
      );
      await _pump(
        tester,
        const StudyArticlePage(moduleId: 'entry', startInPractice: true),
        modules: [
          fixture('entry', practiceId: 'chapter'),
          fixture('chapter'),
        ],
      );
      expect(find.text('1 / 25'), findsOneWidget);
      expect(find.byType(QuestionCard), findsOneWidget);
    },
  );
  testWidgets('study card uses its own illustrated cover', (tester) async {
    await _pump(tester, const StudyLibraryPage());
    final path =
        'assets/quizipedia/${homeChapterIndex['study/history']!.first[5]}';
    expect(find.byKey(ValueKey('study-preview/$path')), findsOneWidget);
    final index = jsonDecode(
      File('assets/quizipedia/study-thumbs.json').readAsStringSync(),
    );
    final bytes = File('assets/quizipedia/study-thumbs.bin').readAsBytesSync();
    for (final row in index.values) {
      final offset = row[0] as int;
      final length = row[1] as int;
      expect(offset + length, lessThanOrEqualTo(bytes.length));
      expect(ascii.decode(bytes.sublist(offset + 8, offset + 12)), 'WEBP');
    }
    expect(index[path], isNotNull);
  });

  testWidgets('library card shows the article excerpt over a backdrop', (
    tester,
  ) async {
    await _pump(tester, const StudyLibraryPage());
    final card = find.byKey(const ValueKey('/study/history'));
    // The first prose paragraph: the heading, image and table are skipped.
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: card,
              matching: find.byKey(const Key('study-library-excerpt')),
            ),
          )
          .data,
      'A paragraph.',
    );
    expect(
      find.descendant(of: card, matching: find.text('A short lesson')),
      findsOneWidget,
    );
    // The picture fills the full height of the card's side.
    expect(
      tester
          .getSize(
            find.descendant(
              of: card,
              matching: find.byKey(
                ValueKey(
                  'study-preview/assets/quizipedia/${homeChapterIndex['study/history']!.first[5]}',
                ),
              ),
            ),
          )
          .height,
      tester.getSize(card).height,
    );
    expect(find.byKey(const Key('study-library-backdrop')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('library groups athletes by sport and exposes draggable rails', (
    tester,
  ) async {
    StudyModule athlete(String id, String title, String sport) => StudyModule(
      id: id,
      title: title,
      description: 'Country · $sport',
      category: 'Известные спортсмены',
      readingMinutesEstimate: 1,
      articleMarkdown: 'Context',
      objectives: const [],
      sourceQuizIds: const [],
      sources: moduleFixture.sources,
      questions: moduleFixture.questions,
    );
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pump(
      tester,
      const StudyLibraryPage(),
      modules: [
        athlete('sport-athlete-a', 'Basketball player', 'Баскетбол'),
        athlete('sport-athlete-b', 'Tennis player', 'Теннис'),
      ],
    );

    expect(find.text('Баскетбол'), findsWidgets);
    expect(find.text('Теннис'), findsWidgets);
    final feed = tester.widget<Scrollbar>(
      find.byKey(const Key('study-library-feed-scrollbar')),
    );
    final contents = tester.widget<Scrollbar>(
      find.byKey(const Key('study-library-contents-scrollbar')),
    );
    expect(feed.thumbVisibility, isTrue);
    expect(contents.thumbVisibility, isTrue);
    expect(feed.interactive, isTrue);
    expect(contents.interactive, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide library keeps its catalogue while an article opens aside', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pump(tester, const StudyLibraryPage());

    await tester.tap(find.byKey(const Key('contents-collapse')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('/study/history')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('study-library-detail')), findsOneWidget);
    expect(find.byKey(const Key('study-library-open-page')), findsOneWidget);
    expect(find.byKey(const Key('study-contents')), findsNothing);

    await tester.tap(find.byKey(const Key('study-library-detail-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('study-library-detail')), findsNothing);
    expect(find.byKey(const ValueKey('/study/history')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('feedback blocks background answers and focuses pause', (
    tester,
  ) async {
    await _pump(tester, const StudyPracticePage(moduleId: 'history'));
    await tester.tap(find.text('Choice C').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.widget<QuestionCard>(find.byType(QuestionCard)).submitting,
      isTrue,
    );
    expect(find.byKey(const Key('study-feedback-barrier')), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(find.text('Reason from the source.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('1 / 20'), findsOneWidget);
  });

  testWidgets('backgrounding pauses the correct-answer timer', (tester) async {
    await _pump(tester, const StudyPracticePage(moduleId: 'history'));
    await tester.tap(find.text('Choice C').first);
    await tester.pump(const Duration(milliseconds: 100));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 2));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('1 / 20'), findsOneWidget);
    expect(find.text('Reason from the source.'), findsOneWidget);
  });

  testWidgets('catalog refresh pauses feedback until manual continuation', (
    tester,
  ) async {
    await _pump(tester, const StudyPracticePage(moduleId: 'history'));
    await tester.tap(find.text('Choice C').first);
    await tester.pump(const Duration(milliseconds: 100));
    final container = ProviderScope.containerOf(
      tester.element(find.byType(StudyPracticePage)),
    );
    container.invalidate(studyModulesProvider);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('1 / 20'), findsOneWidget);
    expect(find.text('Reason from the source.'), findsOneWidget);
  });

  testWidgets(
    'bundled library retains existing chapters and adds six science primers',
    (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final modules = await tester.runAsync(
        () => container.read(studyModulesProvider.future),
      );
      expect(modules, isNotNull);
      const oldIds = {
        'nature',
        'geography-countries',
        'history',
        'greek-mythology',
        'nature-evolution',
        'geography-maps',
      };
      final science = modules!.where((item) => item.id.startsWith('science-'));
      final original = modules.where((item) => oldIds.contains(item.id));
      final additions = modules
          .where(
            (item) =>
                !oldIds.contains(item.id) && !item.id.startsWith('science-'),
          )
          .toList();
      expect(additions.length, greaterThanOrEqualTo(54));
      expect(
        additions.fold(0, (total, module) => total + module.questions.length),
        greaterThanOrEqualTo(109),
      );
      for (final module in additions) {
        final sourceIds = module.sources.map((item) => item.id).toSet();
        expect(module.articleMarkdown, isNotEmpty);
        final usesPhotoPractice =
            module.id.startsWith('sport-athlete-') ||
            module.id.startsWith('sport-team-');
        if (module.practiceId != null) {
          final bank = module.practiceIn(modules);
          expect(bank.category, module.category);
          expect(
            bank.questions.length,
            greaterThanOrEqualTo(50),
            reason: module.id,
          );
          expect(module.questions, isEmpty);
          if (!usesPhotoPractice) expect(module.review, isNotEmpty);
        } else {
          expect(
            module.questions.length,
            // Party quizzes are one short round each.
            greaterThanOrEqualTo(module.id.startsWith('fun-') ? 20 : 50),
            reason: module.id,
          );
        }
        for (final question in [...module.questions, ...module.review]) {
          final size = module.id == 'guinea-pigs' ? 6 : 4;
          expect(question.options.toSet(), hasLength(size));
          expect(question.correctAnswer, inInclusiveRange(0, size - 1));
          expect(question.sourceRefs, isNotEmpty);
          expect(question.sourceRefs.every(sourceIds.contains), isTrue);
        }
      }
      expect(
        science.map((module) => module.id),
        unorderedEquals([
          'science-biology',
          'science-chemistry',
          'science-physics',
          'science-astronomy',
          'science-geology',
          'science-ecology',
        ]),
      );
      for (final module in science) {
        final sourceIds = module.sources.map((source) => source.id).toSet();
        expect(module.articleMarkdown, isNotEmpty);
        expect(module.questions.length, greaterThanOrEqualTo(50));
        for (final question in module.questions) {
          expect(question.options.toSet(), hasLength(4));
          expect(question.correctAnswer, inInclusiveRange(0, 3));
          expect(question.sourceRefs, isNotEmpty);
          expect(question.sourceRefs.every(sourceIds.contains), isTrue);
        }
      }
      expect(original.map((module) => module.id).toSet(), {
        'nature',
        'geography-countries',
        'history',
        'greek-mythology',
        'nature-evolution',
        'geography-maps',
      });
      for (final module in original) {
        expect(module.questions.length, greaterThanOrEqualTo(50));
        expect(module.articleMarkdown, contains('resource:assets/study/'));
        expect(
          module.questions.every(
            (q) =>
                q.correctAnswer >= 0 &&
                q.correctAnswer < q.options.length &&
                q.sourceRefs.isNotEmpty,
          ),
          isTrue,
        );
        final image = await tester.runAsync(
          () => rootBundle.load('assets/study/${module.id}-hero.webp'),
        );
        expect(image!.lengthInBytes, greaterThan(0));
      }
    },
  );

  testWidgets('article shows the actual self-check question count', (
    tester,
  ) async {
    await _pumpStudyArticle(
      tester,
      _moduleWithMarkdown('A short lesson.', questionCount: 3),
    );
    expect(find.text('Practice · 3 questions'), findsOneWidget);
  });

  testWidgets(
    'twenty answers finish once with exact score and retry resets state',
    (tester) async {
      await _pump(tester, const StudyPracticePage(moduleId: 'history'));
      final answered = <String>{};
      for (var i = 0; i < 20; i++) {
        expect(answered.add(_currentQuestion(tester)), isTrue);
        final card = tester.widget<QuestionCard>(find.byType(QuestionCard));
        final correctId = card.question.options
            .singleWhere((option) => option.text == 'Choice C')
            .id;
        card.onAnswer(correctId);
        card.onAnswer(correctId);
        await tester.pump();
        await tester.tap(find.byKey(const Key('study-continue')));
        await tester.pump();
      }
      expect(find.text('Self-check complete\n20 of 20'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pump();
      expect(find.text('1 / 20'), findsOneWidget);
      expect(find.byKey(const Key('study-feedback-inline')), findsNothing);
    },
  );

  testWidgets('practice shows the picture its question is about', (
    tester,
  ) async {
    const path = 'assets/quizipedia/world-dish-arancini.webp';
    final module = StudyModule(
      id: 'study-world-dishes',
      title: 'Dishes',
      description: 'Dishes',
      category: 'food',
      readingMinutesEstimate: 1,
      articleMarkdown: '# Dishes',
      objectives: const [],
      sourceQuizIds: const [],
      sources: const [],
      questions: const [
        StudyQuestion(
          id: 'pictured',
          text: 'What does the shape evoke?',
          options: ['Etna', 'A dome', 'A shell', 'A hat'],
          correctAnswer: 0,
          explanation: 'The cone recalls the volcano.',
          sourceRefs: [],
          illustrationAsset: path,
        ),
      ],
    );
    await _pump(
      tester,
      StudyPracticePage(moduleId: module.id, localModule: module),
    );
    expect(find.byType(QuestionCard), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => switch (widget) {
          Image(
            image: ResizeImage(imageProvider: AssetImage(assetName: path)),
          ) =>
            true,
          Image(image: AssetImage(assetName: path)) => true,
          _ => false,
        },
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'study practice deep link opens the same article and has shared navigation',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            studyModulesProvider.overrideWith((ref) async => [moduleFixture]),
            _quizCatalogOverride,
          ],
          child: const QuizApp(
            initialLocation: '/study/history/practice',
            defaultLocale: Locale('en'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(StudyArticlePage), findsOneWidget);
      expect(find.byType(QuestionCard), findsOneWidget);
      await tester.tap(find.text('Theory'));
      await tester.pumpAndSettle();
      expect(find.byType(StudyArticlePage), findsOneWidget);
      expect(find.byType(QuestionCard), findsNothing);
      expect(find.byKey(const Key('study-contents')), findsOneWidget);
      await tester.tap(find.byKey(const Key('nav-back')));
      await tester.pumpAndSettle();
      expect(find.byType(StudyLibraryPage), findsNothing);
      expect(find.byKey(const PageStorageKey('play-home-all')), findsOneWidget);
    },
  );
  testWidgets('article follows the light theme and keeps its title readable', (
    tester,
  ) async {
    await _pump(tester, const StudyArticlePage(moduleId: 'history'));
    final description = find.text('A short lesson');
    final context = tester.element(description);
    final palette = Theme.of(context).colorScheme;
    final surface = tester
        .widget<Card>(
          find.ancestor(of: description, matching: find.byType(Card)),
        )
        .color!;
    expect(surface, palette.surfaceContainerLow);
    for (final text in [description, find.text(moduleFixture.title).first]) {
      final style = tester.widget<Text>(text).style;
      final inherited = DefaultTextStyle.of(tester.element(text)).style;
      expect(
        _contrast(surface, (style?.color ?? inherited.color)!),
        greaterThan(4.5),
      );
    }
  });
  testWidgets(
    'correct choice uses stable option ID and advances after one second',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await _pump(tester, const StudyPracticePage(moduleId: 'history'));
      expect(find.text('1 / 20'), findsOneWidget);
      final firstQuestion = _currentQuestion(tester);
      final before = tester.getTopLeft(find.text('Choice C').first);
      await tester.tap(find.text('Choice C').first);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.getTopLeft(find.text('Choice C').first), before);
      expect(find.byKey(const Key('study-feedback-inline')), findsOneWidget);
      expect(find.text('Reason from the source.'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      expect(_currentQuestion(tester), isNot(firstQuestion));
      await tester.binding.setSurfaceSize(null);
    },
  );

  testWidgets(
    'pause reveals source-backed explanation and prevents timed advance',
    (tester) async {
      await _pump(tester, const StudyPracticePage(moduleId: 'history'));
      final firstQuestion = _currentQuestion(tester);
      await tester.tap(find.text('Choice C').first);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(const Key('study-pause')));
      await tester.pump();
      expect(find.text('Reason from the source.'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'A primary source'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(_currentQuestion(tester), firstQuestion);
    },
  );

  testWidgets(
    'wrong answer shows centered explanation and waits for manual continue',
    (tester) async {
      await _pump(tester, const StudyPracticePage(moduleId: 'history'));
      final firstQuestion = _currentQuestion(tester);
      await tester.tap(find.text('Choice A').first);
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(const Key('study-feedback-inline')), findsOneWidget);
      expect(find.text('More context.'), findsOneWidget);
      expect(find.text('Reason from the source.'), findsOneWidget);
      expect(find.byKey(const Key('study-continue')), findsOneWidget);
      expect(_currentQuestion(tester), firstQuestion);
      await tester.tap(find.byKey(const Key('study-continue')));
      await tester.pump();
      expect(_currentQuestion(tester), isNot(firstQuestion));
    },
  );

  testWidgets('repeated taps cannot score the same question twice', (
    tester,
  ) async {
    await _pump(tester, const StudyPracticePage(moduleId: 'history'));
    await tester.tap(find.text('Choice C').first);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Choice A').first, warnIfMissed: false);
    await tester.pump();
    expect(find.byKey(const Key('study-feedback-inline')), findsOneWidget);
  });

  testWidgets(
    'article shows contents, readable quiz title, sources and handles missing image',
    (tester) async {
      await _pump(tester, const StudyArticlePage(moduleId: 'history'));
      expect(find.byKey(const Key('study-contents')), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -1600));
      await tester.pumpAndSettle();
      expect(find.text('A primary source'), findsNothing);
      final sources = find.widgetWithIcon(ExpansionTile, Icons.link).last;
      for (var i = 0; i < 40 && sources.hitTestable().evaluate().isEmpty; i++) {
        final delta = tester.getCenter(sources).dy - 270;
        await tester.drag(
          find.byType(ListView).first,
          Offset(0, -delta.clamp(-430.0, 430.0)),
        );
        await tester.pumpAndSettle();
      }
      await tester.tap(sources);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'A primary source'), findsOneWidget);
      expect(find.text('World History'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('theory keeps a complete answer guide before practice', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final module = _moduleWithMarkdown('A short lesson.', questionCount: 7);
    await _pumpStudyArticle(tester, module);
    expect(find.text('Complete practice guide · 7'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Icon && w.semanticLabel == 'Related fact',
      ),
      findsNWidgets(7),
    );
    expect(find.text('More context.'), findsNWidgets(7));
    // Each card leads with the fact (the answer), not with the question.
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('study-fact-heading-q-00')))
          .data,
      'Choice C',
    );
    expect(find.text('Question 0: which choice is correct?'), findsNothing);
    expect(
      find.text('Question: Question 0: which choice is correct?'),
      findsOneWidget,
    );
    expect(find.text('Reason from the source.'), findsNWidgets(7));
    await tester.enterText(find.byType(TextField).first, 'unmatched');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'more context');
    await tester.pumpAndSettle();
    expect(find.text('More context.'), findsNWidgets(7));
    await tester.tap(find.text('Complete practice guide · 7'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.byType(QuestionCard), findsOneWidget);
    expect(find.text('1 / 7'), findsOneWidget);
  });

  testWidgets('article loads an illustrated catalog photo', (tester) async {
    const asset = 'assets/quizipedia/drink-mojito.webp';
    await _pumpStudyArticle(
      tester,
      _moduleWithMarkdown('![Mojito](resource:$asset)'),
    );
    final photo = tester
        .widgetList<Image>(find.byType(Image))
        .singleWhere(
          (image) =>
              image.image is ResizeImage &&
              (image.image as ResizeImage).imageProvider ==
                  const AssetImage(asset),
        );
    expect(photo.fit, BoxFit.contain);
    expect(photo.semanticLabel, 'Mojito');
  });

  testWidgets(
    'article follows the dark theme and keeps all sections readable',
    (tester) async {
      tester.view.physicalSize = const Size(361, 682);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.binding.setSurfaceSize(const Size(361, 682));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            studyModulesProvider.overrideWith((ref) async => [moduleFixture]),
            _quizCatalogOverride,
          ],
          child: MaterialApp(
            theme: ThemeData.dark(),
            darkTheme: ThemeData.dark(),
            themeMode: ThemeMode.dark,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: const StudyArticlePage(moduleId: 'history'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final markdown = tester.widget<MarkdownBody>(
        find.byType(MarkdownBody).first,
      );
      final style = markdown.styleSheet!;
      final scheme = Theme.of(tester.element(find.byType(MarkdownBody).first))
          .colorScheme;
      final surface = tester.widget<Card>(find.byType(Card).first).color!;
      expect(surface, scheme.surfaceContainerLow);
      expect(style.p!.color, scheme.onSurface);
      expect(style.a!.color, scheme.primary);
      expect(style.tableBody!.color, scheme.onSurface);
      expect(_contrast(surface, style.p!.color!), greaterThan(4.5));
      expect(_contrast(surface, style.a!.color!), greaterThan(4.5));
      expect(find.byKey(const Key('study-mobile-table')), findsOneWidget);
      expect(find.text('Heading'), findsOneWidget);
      expect(find.text('Detail'), findsOneWidget);
      expect(find.text('One'), findsOneWidget);
      expect(
        find.text(
          'A longer detail that remains visible in a labeled card on a narrow screen.',
        ),
        findsOneWidget,
      );
      expect(find.byType(Table), findsNothing);
      expect(find.byType(SingleChildScrollView), findsNothing);
      await tester.drag(find.byType(ListView).first, const Offset(0, -1500));
      await tester.pumpAndSettle();
      expect(find.text('A primary source'), findsNothing);
      final sources = find.widgetWithIcon(ExpansionTile, Icons.link).last;
      for (var i = 0; i < 40 && sources.hitTestable().evaluate().isEmpty; i++) {
        final delta = tester.getCenter(sources).dy - 270;
        await tester.drag(
          find.byType(ListView).first,
          Offset(0, -delta.clamp(-430.0, 430.0)),
        );
        await tester.pumpAndSettle();
      }
      await tester.tap(sources);
      await tester.pumpAndSettle();
      final source = find.ancestor(
        of: find.text('A primary source'),
        matching: find.byType(ListTile),
      );
      final sourceColor = DefaultTextStyle.of(
        tester.element(find.text('A primary source')),
      ).style.color!;
      final sourceSurface = tester
          .widget<Card>(find.ancestor(of: source, matching: find.byType(Card)))
          .color!;
      expect(_contrast(sourceSurface, sourceColor), greaterThan(4.5));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('article adapts tables to the space beside its contents', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 682));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pump(tester, const StudyArticlePage(moduleId: 'history'));
    expect(find.byKey(const Key('contents-side')), findsOneWidget);
    expect(find.byKey(const Key('study-mobile-table')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('article keeps its Markdown table on desktop widths', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 682));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pump(tester, const StudyArticlePage(moduleId: 'history'));

    expect(find.byKey(const Key('study-mobile-table')), findsNothing);
    expect(find.byType(Table), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile table cards preserve escaped pipes and backslashes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(361, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.binding.setSurfaceSize(const Size(361, 682));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpStudyArticle(
      tester,
      _moduleWithMarkdown(
        '# Lesson\n\n| Label | Detail |\n|---|---|\n| Path | C:\\path \\| before |',
      ),
    );

    expect(find.byKey(const Key('study-mobile-table')), findsOneWidget);
    expect(find.text('C:\\path | before'), findsOneWidget);
  });

  testWidgets('mobile leaves fenced and formatted tables to Markdown', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(361, 682);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.binding.setSurfaceSize(const Size(361, 682));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await _pumpStudyArticle(
      tester,
      _moduleWithMarkdown(
        '# Lesson\n\n```text\n| Header | Detail |\n|---|---|\n| A | B |\n```\n\n| Header | Detail |\n|---|---|\n| <em>A</em> | ~~B~~ |',
      ),
    );

    expect(find.byKey(const Key('study-mobile-table')), findsNothing);
    expect(find.byType(Table), findsOneWidget);
  });

  testWidgets(
    'library cards avoid overflow on narrow screens at large text scale',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            studyModulesProvider.overrideWith((ref) async => [moduleFixture]),
            _quizCatalogOverride,
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('en'),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: const StudyLibraryPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.binding.setSurfaceSize(null);
    },
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  List<StudyModule>? modules,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        studyModulesProvider.overrideWith(
          (ref) async => modules ?? [moduleFixture],
        ),
        _quizCatalogOverride,
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpStudyArticle(WidgetTester tester, StudyModule module) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        studyModulesProvider.overrideWith((ref) async => [module]),
        _quizCatalogOverride,
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const StudyArticlePage(moduleId: 'history'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _quizCatalogOverride = discoveryCatalogProvider.overrideWith(
  (ref) async => [
    const CatalogPack(
      'history-quiz',
      'World History',
      'A history pack',
      'History',
      20,
    ),
  ],
);

String _currentQuestion(WidgetTester tester) =>
    tester.widget<QuestionCard>(find.byType(QuestionCard)).question.id;

final moduleFixture = StudyModule(
  id: 'history',
  title: 'History',
  description: 'A short lesson',
  category: 'History',
  readingMinutesEstimate: 3,
  articleMarkdown: '# A lesson\n\nA paragraph.\n\n![Missing illustration](resource:assets/study/does-not-exist.png)\n\n| Heading | Detail |\n|---|---|\n| One | A longer detail that remains visible in a labeled card on a narrow screen. |\n\n## Sources\n\nA sourced section.',
  objectives: const ['Learn one thing'],
  sourceQuizIds: const ['history-quiz'],
  sources: const [
    StudySource(
      id: 'src',
      title: 'A primary source',
      url: 'https://example.org',
    ),
  ],
  questions: [
    for (var i = 0; i < 20; i++)
      StudyQuestion(
        id: 'q-${i.toString().padLeft(2, '0')}',
        text: 'Question $i: which choice is correct?',
        options: const ['Choice A', 'Choice B', 'Choice C', 'Choice D'],
        correctAnswer: 2,
        explanation: 'Reason from the source.',
        additionalFact: 'More context.',
        sourceRefs: const ['src'],
      ),
  ],
);

StudyModule _moduleWithMarkdown(
  String articleMarkdown, {
  int questionCount = 20,
}) => StudyModule(
  id: moduleFixture.id,
  title: moduleFixture.title,
  description: moduleFixture.description,
  category: moduleFixture.category,
  readingMinutesEstimate: moduleFixture.readingMinutesEstimate,
  articleMarkdown: articleMarkdown,
  objectives: moduleFixture.objectives,
  sourceQuizIds: moduleFixture.sourceQuizIds,
  sources: moduleFixture.sources,
  questions: moduleFixture.questions.take(questionCount).toList(),
);
