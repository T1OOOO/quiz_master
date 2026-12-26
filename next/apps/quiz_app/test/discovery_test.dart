import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';

void main() {
  testWidgets('all categories leaves the folder and keeps the difficulty', (
    tester,
  ) async {
    await _pumpDiscovery(
      tester,
      '/library?folder=%D0%9C%D0%B8%D1%84%D0%BE%D0%BB%D0%BE%D0%B3%D0%B8%D1%8F&difficulty=easy',
    );
    expect(find.byKey(const Key('catalog-root')), findsOneWidget);
    bool easy() => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Easy'))
        .selected;
    expect(easy(), isTrue);
    await tester.tap(find.byKey(const Key('catalog-root')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('catalog-root')), findsNothing);
    expect(find.byKey(const Key('folder-Мифология')), findsOneWidget);
    expect(easy(), isTrue);
  });
  test('category cover resolver uses topic art and a stable fallback', () {
    expect(
      categoryCoverAsset('География/Столицы'),
      'assets/categories/geography-capitals-cover.webp',
    );
    expect(
      categoryCoverAsset('Мифология/Греция/Боги'),
      'assets/categories/mythology-greece-cover.webp',
    );
    expect(
      categoryCoverAsset('География/СтолицыЛайф'),
      'assets/categories/geography.jpg',
    );
    expect(categoryCoverAsset('Неизвестное'), 'assets/categories/nature.jpg');
  });

  for (final height in [568.0, 768.0]) {
    testWidgets(
      'twelve category cards fit a desktop screen of height $height',
      (tester) async {
        tester.view.physicalSize = Size(1262, height);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        const roots = [
          'Гастрономия',
          'География',
          'История',
          'Кино',
          'Литература',
          'Мифология',
          'Музыка',
          'Новый Год',
          'Природа',
          'Психология',
          'Филии',
          'Филология',
        ];
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              discoveryCatalogProvider.overrideWith(
                (ref) async => [
                  for (var i = 0; i < roots.length; i++)
                    CatalogPack(
                      'category-$i',
                      'Quiz $i',
                      'Description',
                      '${roots[i]}/Test',
                      20,
                    ),
                ],
              ),
            ],
            child: QuizApp(initialLocation: '/library?browse=1'),
          ),
        );
        await tester.pumpAndSettle();
        for (final root in roots) {
          // A category with one folder opens that folder directly.
          final key = root == 'Гастрономия' ? 'Test' : root;
          expect(
            tester.getBottomRight(find.byKey(Key('folder-$key'))).dy,
            lessThanOrEqualTo(height),
            reason: '$root is below the viewport',
          );
        }
        const covers = {
          'Литература': 'literature',
          'Музыка': 'music',
          'История': 'history',
          'Мифология': 'mythology',
        };
        for (final entry in covers.entries) {
          final image = tester.widget<Image>(
            find.descendant(
              of: find.byKey(Key('folder-${entry.key}')),
              matching: find.byType(Image),
            ),
          );
          expect(
            (image.image as ResizeImage).imageProvider,
            isA<AssetImage>().having(
              (asset) => asset.assetName,
              'assetName',
              'assets/categories/cat-atlas/${entry.value}.webp',
            ),
          );
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'mobile folders have equal heights and show topic and question counts',
    (tester) async {
      tester.view.physicalSize = const Size(361, 682);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith(
              (ref) async => const [
                CatalogPack('first', 'One', 'Description', 'А/Квиз', 24),
                CatalogPack(
                  'second',
                  'Two',
                  'Description',
                  'Большой длинный заголовок/Квиз',
                  36,
                ),
              ],
            ),
            studyModulesProvider.overrideWith((ref) async => []),
          ],
          child: const QuizApp(
            initialLocation: '/library?browse=1',
            defaultLocale: Locale('en'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final first = find.byKey(const Key('folder-А'));
      final second = find.byKey(const Key('folder-Большой длинный заголовок'));
      expect(tester.getSize(first).height, tester.getSize(second).height);
      expect(find.text('Topics: 1 · 24 questions'), findsOneWidget);
      expect(find.text('Topics: 1 · 36 questions'), findsOneWidget);
    },
  );

  testWidgets('full catalog can be browsed without creating a guest', (
    tester,
  ) async {
    await _pumpDiscovery(tester, '/library?browse=1');
    // Feedback rep_ff3e/rep_c63e: no title search and no root crumb on the root.
    expect(find.byKey(const Key('catalog-search')), findsNothing);
    expect(find.byKey(const Key('catalog-root')), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image && _assetName(widget) == 'assets/library-bg-v1.png',
      ),
      findsNothing,
    );
    expect(find.text('105 quizzes · 6270 questions'), findsOneWidget);
    expect(find.text('Display name'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(SourceFolderCard),
        matching: find.byType(Image),
      ),
      findsAtLeastNWidgets(15),
    );
  });

  testWidgets('q deep link still filters the catalog', (tester) async {
    await _pumpDiscovery(tester, '/library?q=%D1%81%D1%8B%D1%80');
    expect(
      find.byKey(const Key('pack-gastronomy-animal-products')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('folder-Кино')), findsNothing);
    final card = tester.widget<ListTile>(
      find.byKey(const Key('pack-gastronomy-animal-products')),
    );
    expect(card.onTap, isNotNull);
  });

  testWidgets('q deep link without matches says so', (tester) async {
    await _pumpDiscovery(tester, '/library?q=no-such-quiz');
    expect(find.text('No quizzes match your search.'), findsOneWidget);
  });

  testWidgets(
    'a single-round pack starts from its card without round buttons',
    (tester) async {
      // Feedback rep_da16.
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            discoveryCatalogProvider.overrideWith(
              (ref) async => const [
                CatalogPack('one', 'One round', 'Description', 'Разное', 20),
                CatalogPack('two', 'Two rounds', 'Description', 'Разное', 40),
              ],
            ),
          ],
          child: QuizApp(initialLocation: '/library?browse=1'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('pack-one')), findsOneWidget);
      expect(find.byKey(const Key('round-one-0')), findsNothing);
      expect(find.byKey(const Key('round-two-0')), findsNothing);
      expect(find.byKey(const Key('round-two-1')), findsNothing);
    },
  );

  testWidgets('geography has its own category cover', (tester) async {
    await _pumpDiscovery(tester, '/library?browse=1');
    final cover = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const Key('folder-География')),
        matching: find.byType(Image),
      ),
    );
    expect(
      (cover.image as ResizeImage).imageProvider,
      isA<AssetImage>().having(
        (image) => image.assetName,
        'assetName',
        'assets/categories/cat-atlas/geography.webp',
      ),
    );
  });

  testWidgets('folder deep link and breadcrumbs restore catalog navigation', (
    tester,
  ) async {
    await _pumpDiscovery(tester, '/library?folder=%D0%9A%D0%B8%D0%BD%D0%BE');
    expect(find.byKey(const Key('catalog-root')), findsOneWidget);
    await tester.tap(find.byKey(const Key('catalog-root')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('folder-Кино')), findsOneWidget);
  });

  testWidgets('narrow text-scaled catalog keeps its quiz card actionable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 738);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await _pumpDiscovery(
      tester,
      '/library?q=%D0%A1%D1%82%D0%BE%D0%BB%D0%B8%D1%86%D1%8B',
    );
    final card = find.byKey(const Key('pack-prep-capitals-1'));
    expect(card, findsOneWidget);
    expect(
      find.descendant(
        of: find.ancestor(of: card, matching: find.byType(Card)),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    final rounds = find.descendant(
      of: find.ancestor(of: card, matching: find.byType(Card)),
      matching: find.byType(FilledButton),
    );
    // Feedback rep_02b6: each round row spans the whole card width.
    final cardBox = tester.getRect(
      find.ancestor(of: card, matching: find.byType(Card)),
    );
    for (final element in rounds.evaluate()) {
      expect((element.widget as FilledButton).onPressed, isNotNull);
    }
    if (rounds.evaluate().length > 1) {
      final last = tester.getRect(rounds.last);
      expect(last.right, closeTo(cardBox.right - 12, 1));
    }
    expect(tester.widget<ListTile>(card).onTap, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'long merged books title remains available on a narrow text-scaled card',
    (tester) async {
      tester.view.physicalSize = const Size(361, 738);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await _pumpDiscovery(
        tester,
        '/library?q=%D0%BF%D0%BE%D1%81%D0%BB%D0%B5%D0%B2%D0%BE%D0%B5%D0%BD%D0%BD%D0%B0%D1%8F',
      );
      expect(
        find.byKey(const Key('pack-preparation-books-modern')),
        findsOneWidget,
      );
      expect(
        find.text('Литература: послевоенная и современная — авторы'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}

String? _assetName(Image image) {
  final provider = image.image;
  if (provider is AssetImage) return provider.assetName;
  if (provider is ResizeImage && provider.imageProvider is AssetImage) {
    return (provider.imageProvider as AssetImage).assetName;
  }
  return null;
}

Future<void> _pumpDiscovery(WidgetTester tester, String location) async {
  // Wait for real asset IO outside fake-async, not for an arbitrary delay.
  await tester.runAsync(() async {
    await tester.pumpWidget(
      ProviderScope(
        child: QuizApp(initialLocation: location, defaultLocale: Locale('en')),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DiscoveryPage)),
    );
    await container
        .read(discoveryCatalogProvider.future)
        .timeout(const Duration(seconds: 5));
  });
  await tester.pumpAndSettle();
}
