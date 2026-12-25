import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/organ_atlas_models.dart';
import 'package:quiz_app/quizipedia.dart';
import 'package:quiz_app/vascular_atlas.dart';

class _AnatomyBundle extends CachingAssetBundle {
  _AnatomyBundle(this.assets);
  final Map<String, String> assets;

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      assets[key] ?? await rootBundle.loadString(key, cache: cache);
}

Future<_AnatomyBundle?> _anatomyBundle(WidgetTester tester) => tester.runAsync(
  () async => _AnatomyBundle({
    for (final asset in [organAtlasAsset, vascularAtlasAsset])
      asset: await rootBundle.loadString(asset),
  }),
);

class _AnimalsBundle extends CachingAssetBundle {
  _AnimalsBundle(this.json);
  final String json;

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async => json;
}

void main() {
  for (final size in [
    const Size(320, 680),
    const Size(844, 390),
    const Size(1280, 800),
  ]) {
    testWidgets('compact home opens the periodic table at $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: QuizipediaPage(
            simpleHome: true,
            onOpenMap: () {},
            onExit: () {},
          ),
        ),
      );
      final entry = find.byKey(const Key('home-periodic-table'));
      await Scrollable.ensureVisible(tester.element(entry), alignment: .5);
      await tester.pumpAndSettle();
      expect(entry.hitTestable(), findsOneWidget);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('periodic-grid')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('home prioritizes atlas, quizzes and topics at $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final bundle = await _anatomyBundle(tester);
      var atlasOpened = false;
      var quizzesOpened = false;
      await tester.pumpWidget(
        MaterialApp(
          home: QuizipediaPage(
            bundle: bundle,
            onOpenMap: () => atlasOpened = true,
            onExit: () => quizzesOpened = true,
          ),
        ),
      );
      final atlas = find.byKey(const Key('world-atlas-preview'));
      final quizzes = find.byKey(const Key('home-quiz-library'));
      final science = find.byKey(const Key('home-category-science'));
      for (final category in [
        atlas,
        quizzes,
        science,
        find.byKey(const Key('home-category-culture')),
        find.byKey(const Key('home-category-nature')),
        find.byKey(const Key('quizipedia-all-facts')),
      ]) {
        expect(category.hitTestable(), findsOneWidget);
        expect(tester.getSize(category).height, greaterThanOrEqualTo(96));
        expect(
          find.descendant(of: category, matching: find.byType(Image)),
          findsOneWidget,
        );
      }
      final semantics = tester.ensureSemantics();
      try {
        await tester.pump();
        expect(find.bySemanticsLabel('Open the world atlas'), findsOneWidget);
      } finally {
        semantics.dispose();
      }
      await tester.tap(atlas);
      await tester.tap(quizzes);
      expect(atlasOpened, isTrue);
      expect(quizzesOpened, isTrue);
      await tester.tap(science);
      await tester.pumpAndSettle();
      expect(find.text('Periodic table'), findsOneWidget);
      expect(find.text('Human atlas'), findsOneWidget);
      await tester.tap(find.text('Human atlas'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('human-atlas-body')), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      final topic = find.byKey(const Key('home-topic-science'));
      final table = find.descendant(
        of: topic,
        matching: find.text('Periodic table'),
      );
      await tester.scrollUntilVisible(table, 160);
      await tester.pumpAndSettle();
      expect(table.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('human atlas switches detail levels within a single route', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(361, 692));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bundle = await _anatomyBundle(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: QuizipediaPage(
          simpleHome: true,
          bundle: bundle,
          onOpenMap: () {},
        ),
      ),
    );
    final entry = find.byKey(const Key('home-body-atlas'));
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.text('Human atlas'), findsOneWidget);
    final overview = find.byKey(const Key('human-atlas-body'));
    expect(overview, findsOneWidget);
    expect(find.byKey(const Key('body-scene')), findsOneWidget);
    expect(find.text('Skeleton · Organs'), findsOneWidget);
    final brain = find.byKey(const Key('human-atlas-brain'));
    final systems = find.byKey(const Key('human-atlas-systems'));
    await tester.tap(brain);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Human atlas'), findsOneWidget);
    expect(find.byKey(const Key('anatomy-scene')), findsOneWidget);
    await tester.tap(systems);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Human atlas'), findsOneWidget);
    expect(find.byKey(const Key('human-atlas-context')), findsOneWidget);
    expect(find.byKey(const Key('body-scene')), findsOneWidget);
    expect(find.byKey(const Key('body-fit')).hitTestable(), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const Key('body-fit'))).bottom,
      lessThan(
        tester.getRect(find.byKey(const Key('human-atlas-context'))).bottom,
      ),
    );
    expect(find.byKey(const Key('organ-directory-systems')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(entry, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('home opens separate breed catalogues', (tester) async {
    final json = await tester.runAsync(
      () => rootBundle.loadString('assets/quizipedia/animals.json'),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: const [Locale('ru'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: QuizipediaPage(
          simpleHome: true,
          bundle: _AnimalsBundle(json!),
          onOpenMap: () {},
          onExit: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final (group, title, count) in [
      ('cats', 'Породы кошек', 50),
      ('dogs', 'Породы собак', 72),
    ]) {
      final card = find.byKey(Key('home-$group-atlas'));
      await Scrollable.ensureVisible(tester.element(card), alignment: .5);
      await tester.pumpAndSettle();
      await tester.tap(card);
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Найдено: $count'), findsOneWidget);
      expect(find.textContaining('Не удалось'), findsNothing);
      // The Russian back button is not found by pageBack's English tooltip.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('editorial home opens image and listening topics', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuizipediaPage(simpleHome: true, onOpenMap: () {}, onExit: () {}),
      ),
    );
    await tester.tap(find.byKey(const Key('home-picture-quiz')));
    await tester.pumpAndSettle();
    expect(find.text('Pictures and music'), findsOneWidget);
    final plant = find.text('Plants');
    expect(plant, findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Classical music: the work'),
      300,
    );
    expect(find.text('Classical music: the work'), findsOneWidget);
  });

  testWidgets('home opens the thematic collections', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuizipediaPage(simpleHome: true, onOpenMap: () {}, onExit: () {}),
      ),
    );
    final collections = find.byKey(const Key('home-topic-collections'));
    await tester.ensureVisible(collections);
    await tester.tap(collections);
    await tester.pumpAndSettle();
    for (final label in [
      'Famous athletes',
      'Teams and clubs',
      'World dishes',
      'Cocktails',
      'Drinks',
      'Rare plants',
      'Classical works',
      'Famous artworks',
      'Historical political figures',
      'Iconic TV shows',
      'Iconic series',
      'Iconic films',
      'Devices from the past',
      'Dances',
      'Language terms',
      'Unusual fruits',
      'Salads',
      'Rare animals',
      'Rare birds',
      'Rare fish',
      'Opera numbers',
      'Musicals',
      'Arias',
      'Historical trials',
      'Space missions',
      'Cosmonauts and astronauts',
      'Sayings and quotations',
      'Popular poems',
      'Iconic songs',
    ]) {
      final result = find.text(label);
      await tester.scrollUntilVisible(result, 140);
      expect(result, findsOneWidget);
    }
  });

  testWidgets('home opens the six science disciplines', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuizipediaPage(simpleHome: true, onOpenMap: () {}, onExit: () {}),
      ),
    );
    final science = find.byKey(const Key('home-science'));
    await tester.ensureVisible(science);
    await tester.tap(science);
    await tester.pumpAndSettle();
    for (final label in [
      'Biology',
      'Chemistry',
      'Physics',
      'Astronomy',
      'Geology',
      'Ecology',
    ]) {
      final result = find.text(label);
      await tester.scrollUntilVisible(result, 140);
      expect(result, findsOneWidget);
    }
  });

  testWidgets('editorial home lists every atlas as a tile', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: QuizipediaPage(simpleHome: true, onOpenMap: () {}, onExit: () {}),
      ),
    );
    for (final id in [
      'body',
      'sky',
      'history',
      'landmarks',
      'food',
      'brands',
      'religions',
      'greek',
      'people',
    ]) {
      final tile = find.byKey(Key('home-$id-atlas'));
      expect(tile, findsOneWidget, reason: id);
      await Scrollable.ensureVisible(tester.element(tile), alignment: .5);
      await tester.pumpAndSettle();
      expect(tile.hitTestable(), findsOneWidget, reason: id);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('editorial home gives access to the full topic catalogue', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: QuizipediaPage(simpleHome: true, onOpenMap: () {}, onExit: () {}),
      ),
    );
    final directory = find.byKey(const Key('home-all-atlases'));
    await tester.ensureVisible(directory);
    await tester.tap(directory);
    await tester.pumpAndSettle();
    expect(find.text('All atlases and topics'), findsOneWidget);
    expect(find.text('World history'), findsOneWidget);
  });
}
