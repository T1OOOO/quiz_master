import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:quiz_app/knowledge_map/knowledge_map_page.dart';
import 'package:quiz_app/knowledge_map/atlas_controls.dart';
import 'package:quiz_app/knowledge_map/landmarks_browser.dart';
import 'package:quiz_app/knowledge_map/map_state.dart';

Future<void> openMapSection(WidgetTester tester, String section) async {
  await tester.tap(find.byTooltip('Map menu'));
  await tester.pumpAndSettle();
  final item = find.widgetWithText(ListTile, section).last;
  await tester.ensureVisible(item);
  await tester.pumpAndSettle();
  await tester.tap(item);
  await tester.pumpAndSettle();
}

Future<void> toggleMapData(WidgetTester tester) async {
  if (find.byTooltip('Close map data').evaluate().isNotEmpty) {
    await tester.tap(find.byTooltip('Close map data'));
  } else if (find.byTooltip('Layers').evaluate().isNotEmpty) {
    await tester.tap(find.byTooltip('Layers'));
  } else {
    await openMapSection(tester, 'Map data');
  }
  await tester.pumpAndSettle();
}

class MapFixtureBundle extends CachingAssetBundle {
  bool fail = false;
  bool missingRiverDetail = false;
  bool missingLakeDetail = false;
  String? invalidLakeDetail;
  final requested = <String>[];
  bool missingInterestingFacts = false;
  bool withFlags = false;
  bool withHeritage = false;
  Completer<void>? factsGate;
  Completer<void>? foodGate;
  @override
  Future<ByteData> load(String key) async {
    requested.add(key);
    if (key.endsWith('/geo-guide.json')) {
      return ByteData.sublistView(
        utf8.encode('{"regions":{},"water":{},"ids":{}}'),
      );
    }
    if (key.endsWith('/geo-places.json'))
      return ByteData.sublistView(utf8.encode('{}'));
    if (key.endsWith('food_atlas.json') && foodGate != null) {
      await foodGate!.future;
    }
    if (key.endsWith('lakes_detail.geojson') && invalidLakeDetail != null) {
      final content = invalidLakeDetail == 'json'
          ? '{'
          : invalidLakeDetail == 'geometry'
          ? jsonEncode({
              'type': 'FeatureCollection',
              'features': [
                {
                  'type': 'Feature',
                  'geometry': {
                    'type': 'Point',
                    'coordinates': [0, 0],
                  },
                },
              ],
            })
          : jsonEncode({'type': 'Feature', 'features': []});
      return ByteData.sublistView(Uint8List.fromList(utf8.encode(content)));
    }
    if (key.endsWith('country_interesting_facts.json') && factsGate != null) {
      await factsGate!.future;
    }
    if (fail ||
        (missingRiverDetail && key.endsWith('rivers_detail.geojson')) ||
        (missingLakeDetail && key.endsWith('lakes_detail.geojson')) ||
        (missingInterestingFacts &&
            key.endsWith('country_interesting_facts.json'))) {
      throw const FormatException('broken test asset');
    }
    final Object data;
    if (key.endsWith('country_waters.json')) {
      data = {
        'countries': {
          'FR': [
            {
              'name_en': 'Test sea',
              'name_ru': 'Тестовое море',
              'source_id': 'water',
            },
          ],
        },
        'sources': [
          {'id': 'water', 'url': 'https://example.org/water'},
        ],
      };
    } else if (key.endsWith('food_atlas.json')) {
      data = {
        'dishes': [
          {
            'name_en': 'Test dish',
            'name_ru': 'Тестовое блюдо',
            'country_en': 'France',
            'source_ids': ['food'],
          },
        ],
        'sources': [
          {'id': 'food', 'url': 'https://example.org/food'},
        ],
      };
    } else if (key.endsWith('map_feature_facts.json')) {
      data = {
        'capitals': {
          'capital-paris': [
            {
              'text_ru': 'Факт о Париже',
              'text_en': 'Paris fact',
              'source_url': 'https://example.org/paris',
            },
          ],
        },
        'waterways': {
          'Q1653': [
            {
              'text_ru': 'Факт о Дунае',
              'text_en': 'Danube fact',
              'source_url': 'https://example.org/danube',
            },
          ],
          'Q1062': [
            {
              'text_ru': 'Факт об Онтарио',
              'text_en': 'Ontario fact',
              'source_url': 'https://example.org/ontario',
            },
          ],
        },
      };
    } else if (key.endsWith('country_interesting_facts.json')) {
      data = {
        'countries': {
          'FR': [
            {
              'text_en': 'First France fact',
              'text_ru': 'Первый факт о Франции',
              'source_url': 'https://example.org/one',
            },
            {
              'text_en': 'Second France fact',
              'text_ru': 'Второй факт о Франции',
              'source_url': 'https://example.org/two',
            },
            {
              'text_en': 'Third France fact',
              'text_ru': 'Третий факт о Франции',
              'source_url': 'https://example.org/three',
            },
          ],
        },
      };
    } else if (key.endsWith('country_facts.json')) {
      data = {
        'countries': [
          {
            'id': 'FR',
            'capital': 'Paris',
            'region': 'Europe',
            'subregion': 'Central Europe',
            'area_km2': 551695,
            'population': 68000000,
            'population_year': 2024,
            'currencies': ['EUR'],
            'languages': ['French', 'Unknown language'],
          },
        ],
      };
    } else if (key.endsWith('country_flag_images.json')) {
      data = {
        'flags': withFlags
            ? {
                'FR': 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=',
              }
            : <String, String>{},
      };
    } else if (key.endsWith('landmarks_world_heritage.geojson')) {
      data = {
        'type': 'FeatureCollection',
        'features': [
          if (withHeritage)
            {
              'type': 'Feature',
              'id': 'unesco-demo',
              'geometry': {
                'type': 'Point',
                'coordinates': [2.2, 48.8],
              },
              'properties': {
                'id': 'unesco-demo',
                'country_id': 'FR',
                'name_en': 'Heritage garden',
                'name_ru': 'Исторический сад',
                'explanation_en':
                    'A garden conserved with its historic layout.',
                'explanation_ru': 'Сад сохранил историческую планировку.',
                'source_url': 'https://example.org/site',
                'coordinate_source_url': 'https://example.org/maps',
                'data_attribution': 'UNESCO',
                'data_license': 'CC BY-SA 4.0',
                'data_license_url':
                    'https://creativecommons.org/licenses/by-sa/4.0/',
                'categories': ['unesco'],
              },
            },
        ],
      };
    } else if (key.endsWith('landmarks.geojson')) {
      data = {
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'id': 'eiffel',
            'geometry': {
              'type': 'Point',
              'coordinates': [2.3, 48.8],
            },
            'properties': {
              'id': 'eiffel',
              'country_id': 'FR',
              'name_en': 'Eiffel Tower',
              'name_ru': 'Эйфелева башня',
              'explanation_en': 'A landmark in Paris.',
              'explanation_ru': 'Памятник Парижа.',
              'source_url': 'https://example.org/source',
              'coordinate_source_url': 'https://example.org/location',
              'thumbnail_asset': 'assets/example.png',
              'image_attribution': 'Photographer',
              'image_license': 'CC BY',
              'image_source_url': 'https://example.org/image',
              'image_license_url': 'https://example.org/licence',
            },
          },
        ],
      };
    } else if (key.endsWith('waterways_overview.geojson')) {
      data = {
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': {
              'id': 'Q1653',
              'kind': 'river',
              'name_en': 'Danube',
              'name_ru': 'Дунай',
            },
            'geometry': {
              'type': 'LineString',
              'coordinates': [
                [10, 48],
                [20, 45],
              ],
            },
          },
          {
            'type': 'Feature',
            'properties': {
              'id': 'Q1062',
              'kind': 'lake',
              'name_en': 'Ontario',
              'name_ru': 'Онтарио',
            },
            'geometry': {'type': 'Polygon', 'coordinates': []},
          },
        ],
      };
    } else if (key.endsWith('country_labels.geojson')) {
      data = {
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'id': 'FR',
            'properties': {
              'country_id': 'FR',
              'name_ru': 'Франция',
              'name_en': 'France',
            },
            'geometry': {
              'type': 'Point',
              'coordinates': [2.0, 48.0],
            },
          },
          {
            'type': 'Feature',
            'id': 'MC',
            'properties': {
              'country_id': 'MC',
              'name_ru': 'Монако',
              'name_en': 'Monaco',
            },
            'geometry': {
              'type': 'Point',
              'coordinates': [7.4, 43.7],
            },
          },
        ],
      };
    } else {
      data = {
        'type': 'FeatureCollection',
        'features': key.endsWith('countries_overview.geojson')
            ? [
                {
                  'type': 'Feature',
                  'id': 'FR',
                  'properties': {
                    'country_id': 'FR',
                    'name_ru': 'Франция',
                    'name_en': 'France',
                  },
                  'geometry': {'type': 'Polygon', 'coordinates': []},
                },
              ]
            : [],
      };
    }
    return ByteData.sublistView(
      Uint8List.fromList(utf8.encode(jsonEncode(data))),
    );
  }
}

void main() {
  testWidgets('quiz entry starts a map question without opening the menu', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (_, _) => const SizedBox.expand(),
          initialPracticeMode: 2,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Which country is outlined?'), findsOneWidget);
  });

  testWidgets('history opened from the map keeps the atlas home action', (
    tester,
  ) async {
    var homeTaps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (_, _) => const SizedBox.expand(),
          onHome: () => homeTaps++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Historical atlas'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(find.byTooltip('Home').hitTestable());
    expect(homeTaps, 1);
  });

  testWidgets('atlas groups its tools and shows country data above them', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(361, 682));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    late void Function(String?) select;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (_, callback) {
            select = callback;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final toolbar = find.byKey(const ValueKey('atlas-bottom-tools'));
    for (final name in [
      'Map menu',
      'Map layers',
      'Practice',
      'Whole map',
      'Zoom in',
      'Zoom out',
    ]) {
      expect(
        find.descendant(of: toolbar, matching: find.byTooltip(name)),
        findsOneWidget,
      );
    }
    for (final caption in ['Menu', 'Layers', 'Practice', 'Overview']) {
      final label = find.descendant(of: toolbar, matching: find.text(caption));
      expect(label, findsOneWidget);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: label, matching: find.byType(RichText)),
      );
      expect(paragraph.didExceedMaxLines, isFalse);
    }
    expect(find.byType(AtlasCameraControls), findsNothing);
    expect(find.byTooltip('Search'), findsNothing);
    await tester.tap(find.byTooltip('Map menu'));
    await tester.pumpAndSettle();
    expect(find.text('Places'), findsOneWidget);
    await tester.tap(find.byTooltip('Close menu'));
    await tester.pumpAndSettle();
    select('FR');
    await tester.pumpAndSettle();
    final preview = find.byKey(const ValueKey('atlas-country-preview'));
    expect(
      find.descendant(of: preview, matching: find.text('France')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: preview, matching: find.text('Capital: Paris')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: preview, matching: find.text('Central Europe')),
      findsOneWidget,
    );
    expect(
      tester.getRect(preview).bottom,
      lessThan(tester.getRect(toolbar).top),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('practice lists distinct modes and docks beside a wide map', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(682, 361));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const map = ValueKey('practice-wide-map');
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (_, _) => const SizedBox.expand(key: map),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Practice'));
    await tester.pumpAndSettle();
    final panel = find.byKey(const ValueKey('atlas-practice-panel'));
    final fit = find.byTooltip('Whole map');
    expect(fit.hitTestable(), findsOneWidget);
    expect(tester.getRect(fit).right, lessThan(tester.getRect(panel).left));
    expect(
      tester.getRect(find.byKey(map)).right,
      lessThanOrEqualTo(tester.getRect(panel).left),
    );
    await tester.tap(find.byTooltip('Practice mode'));
    await tester.pumpAndSettle();
    expect(find.text('Find on the map'), findsOneWidget);
    expect(find.text('Identify the outline'), findsOneWidget);
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<int>, 'Map › name'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, 'France'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('1 correct'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsNothing);
    expect(find.text('Question 2 of 10 · remaining 9'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'corner menu stays off the map center and layers can be cleared',
    (tester) async {
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            mapBuilder: (_, _) => const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Map menu'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(tester.getRect(find.text('Atlas menu')).right, lessThan(422));

      await tester.tap(find.byTooltip('Map layers'));
      await tester.pumpAndSettle();
      expect(find.text('Atlas menu'), findsNothing);
      final flags = find.widgetWithText(FilterChip, 'Country names and flags');
      final rivers = find.widgetWithText(FilterChip, 'Rivers');
      expect(tester.widget<FilterChip>(flags).selected, isTrue);
      expect(tester.widget<FilterChip>(rivers).selected, isTrue);
      await tester.ensureVisible(rivers);
      await tester.tap(rivers);
      await tester.pumpAndSettle();
      expect(tester.widget<FilterChip>(rivers).selected, isFalse);
      await tester.tap(find.byTooltip('Hide all layers'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<FilterChip>(find.byType(FilterChip))
            .every((tile) => !tile.selected),
        isTrue,
      );
      await tester.tap(find.byTooltip('Restore country names and flags'));
      await tester.pumpAndSettle();
      expect(tester.widget<FilterChip>(flags).selected, isTrue);
      expect(tester.widget<FilterChip>(rivers).selected, isFalse);
    },
  );

  test('river segments resolve canonical and source identifiers', () {
    expect(
      waterFeatureId({'id': 'ne10-river-1', 'source_water_id': 'Q1653'}),
      'Q1653',
    );
    expect(
      waterFeatureId({
        'id': 'ne10-river-1',
        'source_water_id': 'Q1653',
        'water_id': 'Q42',
      }),
      'Q42',
    );
    expect(waterFeatureId({'id': 'ne10-river-1'}), 'ne10-river-1');
  });
  testWidgets('wide country click opens the detail rail immediately', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    late void Function(String?) select;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, onSelect) {
            select = onSelect;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    select('FR');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('country-bottom-panel')), findsOneWidget);
    expect(find.text('Capital: Paris'), findsOneWidget);
  });

  testWidgets('atlas mode switch keeps the same bounds and labels', (
    tester,
  ) async {
    const header = ValueKey('atlas-header');
    var history = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: StatefulBuilder(
            builder: (context, refresh) => AtlasHeader(
              key: header,
              russian: true,
              title: history ? 'Исторический атлас' : 'Атлас мира',
              history: history,
              globe: history,
              onBack: () {},
              onAtlasSwitch: () => refresh(() => history = !history),
            ),
          ),
        ),
      ),
    );
    final globeButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, '3D'),
    );
    expect(globeButton.onPressed, isNull);
    final disabledInk = globeButton.style?.foregroundColor?.resolve({
      WidgetState.disabled,
    });
    // The switch uses a navy surface in both themes.
    expect(disabledInk?.computeLuminance(), greaterThan(.7));
    final world = tester.getRect(find.text('Мир'));
    final size = tester.getSize(find.byKey(header));
    await tester.tap(find.text('История'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(header)), size);
    expect(tester.getRect(find.text('Мир')).center, world.center);
    expect(find.text('История'), findsOneWidget);
    expect(find.text('2D'), findsOneWidget);
    expect(find.text('3D'), findsOneWidget);
  });

  testWidgets('projection and back still fit beside a docked panel', (
    tester,
  ) async {
    var switched = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 72,
            child: AtlasHeader(
              russian: false,
              title: 'World atlas',
              globe: false,
              onBack: () {},
              onProjection: () => switched = true,
            ),
          ),
        ),
      ),
    );
    final back = tester.getRect(find.byTooltip('Back'));
    final projection = tester.getRect(find.byTooltip('3D globe'));
    expect(back.right, lessThanOrEqualTo(72));
    expect(projection.right, lessThanOrEqualTo(72));
    expect(back.overlaps(projection), isFalse);
    await tester.tap(find.byTooltip('3D globe'));
    expect(switched, isTrue);
  });

  testWidgets('a narrow world header with boundary help keeps mode text', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 296,
            child: AtlasHeader(
              russian: true,
              title: 'Атлас мира',
              globe: false,
              onBack: () {},
              onProjection: () {},
              onAtlasSwitch: () {},
              onBoundaryLegend: () {},
            ),
          ),
        ),
      ),
    );
    for (final label in ['Мир', 'История', '2D', '3D']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byTooltip('Границы на карте').hitTestable(), findsOneWidget);
    expect(
      tester.getSize(find.byType(AtlasHeader)).height,
      lessThanOrEqualTo(52),
    );
  });

  testWidgets('mobile atlas exposes its globe and returns to the same map', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('3D globe'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('2D map'), findsOneWidget);
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pump();
    await tester.tap(find.byTooltip('2D map'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('3D globe'), findsOneWidget);
    expect(find.byTooltip('Map menu'), findsOneWidget);
  });
  testWidgets('map opens while supplementary facts are still loading', (
    tester,
  ) async {
    final gate = Completer<void>();
    final bundle = MapFixtureBundle()..foodGate = gate;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: bundle,
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Map menu'), findsOneWidget);
    expect(
      bundle.requested,
      isNot(contains('assets/quizipedia/food_atlas.json')),
    );
    expect(
      bundle.requested.where(
        (s) =>
            s.contains('/detail/') ||
            s.contains('/regions/') ||
            s.contains('admin1-'),
      ),
      isEmpty,
    );
    expect(gate.isCompleted, isFalse);
    gate.complete();
    await tester.pumpAndSettle();
  });
  testWidgets(
    'map puts tools at the bottom and opens searchable countries from menu',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            visibleCountryIds: const ['FR'],
            mapBuilder: (context, select) => const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Map menu'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byTooltip('Map menu')).dy,
        greaterThan(500),
      );
      expect(
        tester.getBottomRight(find.byTooltip('Zoom in')).dy,
        greaterThan(500),
      );
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Countries'), findsNothing);
      expect(find.text('Places'), findsOneWidget);
      await openMapSection(tester, 'Countries');
      expect(find.byType(TextField), findsOneWidget);
    },
  );
  test(
    'failed country source update does not commit the thematic mode',
    () async {
      var applied = 'none';
      await expectLater(
        commitCountryLabelsUpdate(
          update: () async => throw StateError('source unavailable'),
          commit: () => applied = 'population',
        ),
        throwsStateError,
      );
      expect(applied, 'none');
      await commitCountryLabelsUpdate(
        update: () async {},
        commit: () => applied = 'population',
      );
      expect(applied, 'population');
    },
  );

  test('symbol fade is disabled only when requested for a map', () {
    expect(MapLibreMap().disableSymbolPlacementFade, isFalse);
    expect(
      MapLibreMap(disableSymbolPlacementFade: true).disableSymbolPlacementFade,
      isTrue,
    );
  });

  test('thematic population and area use rounded labels', () {
    expect(
      thematicNumberLabel(68551653, russian: true, area: false),
      '≈ 69 млн',
    );
    expect(
      thematicNumberLabel(551695, russian: true, area: true),
      '≈ 550 тыс. км²',
    );
    expect(thematicNumberLabel(null, russian: true, area: true), 'Нет данных');
  });
  test(
    'country overlays keep catalogue values short and skip missing data',
    () {
      const france = MapCountry(
        id: 'FR',
        nameRu: 'Франция',
        nameEn: 'France',
        area: 500000,
        population: 50000000,
        subregion: 'Western Europe',
        currencies: ['EUR'],
        languages: ['French', 'German', 'Spanish'],
        neighbors: ['BE', 'DE'],
      );
      String? datum(String mode) => countryThematicDatum(
        france,
        mode,
        russian: true,
        border: const {'total_known': true, 'total_km': 3985},
        waters: const [
          {'id': 'a', 'name_ru': 'Сена'},
          {'id': 'b', 'name_ru': 'Луара'},
        ],
      );
      expect(datum('region'), 'Западная Европа');
      expect(datum('currency'), 'EUR');
      expect(datum('language'), endsWith(' +1'));
      expect(datum('density'), '≈ 100 чел./км²');
      expect(datum('neighbors'), '2');
      expect(datum('borders'), '≈ 4 тыс. км');
      expect(datum('waters'), 'Сена +1');
      expect(countryThematicDatum(france, 'borders', russian: true), isNull);
      expect(countryThematicDatum(france, 'none', russian: true), isNull);
    },
  );
  test(
    'capital thematic value uses capital and locale, tolerating missing data',
    () {
      const france = MapCountry(
        id: 'FR',
        nameRu: 'Франция',
        nameEn: 'France',
        capital: 'Paris',
      );
      expect(capitalThematicLabel(france, russian: false), 'Paris');
      expect(capitalThematicLabel(france, russian: true), 'Париж');
      expect(capitalThematicLabel(null, russian: true), isNull);
    },
  );
  for (final size in [const Size(320, 480), const Size(390, 844)]) {
    testWidgets('countries control is accessible at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            visibleCountryIds: const ['FR'],
            mapBuilder: (context, select) => const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final menu = tester.getRect(find.byTooltip('Map menu'));
      expect(
        menu.overlaps(tester.getRect(find.byTooltip('Zoom out'))),
        isFalse,
      );
      await openMapSection(tester, 'Countries');
      expect(find.byTooltip('Close'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Close'), findsNothing);
    });
  }
  testWidgets('country details open only on request and can be reopened', (
    tester,
  ) async {
    late void Function(String?) select;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, callback) {
            select = callback;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    select('FR');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('country-bottom-panel')), findsNothing);
    await tester.tap(find.byTooltip('Country details'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('country-bottom-panel')), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('country-bottom-panel')), findsNothing);
    expect(find.byTooltip('Country details'), findsOneWidget);
    await tester.tap(find.byTooltip('Country details'));
    await tester.pumpAndSettle();
    expect(find.text('Capital: Paris'), findsOneWidget);
    await toggleMapData(tester);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('country-bottom-panel')), findsOneWidget);
    expect(find.text('Capital: Paris'), findsOneWidget);
  });

  testWidgets('country panel resizes the same map and closing restores it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    late void Function(String?) select;
    var builds = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, callback) {
            select = callback;
            builds++;
            return const SizedBox(
              key: ValueKey('map-area'),
              width: double.infinity,
              height: double.infinity,
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final mapElement = tester.element(find.byKey(const ValueKey('map-area')));
    final before = tester.getSize(find.byKey(const ValueKey('map-area')));
    select('FR');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Country details'));
    await tester.pumpAndSettle();
    final after = tester.getSize(find.byKey(const ValueKey('map-area')));
    expect(
      tester.element(find.byKey(const ValueKey('map-area'))),
      same(mapElement),
    );
    expect(after.height, lessThan(before.height));
    expect(after.height, greaterThan(before.height * .6));
    expect(
      tester.getRect(find.byKey(const ValueKey('map-area'))).bottom,
      tester.getRect(find.byKey(const ValueKey('country-bottom-panel'))).top,
    );
    for (final size in [const Size(640, 360), const Size(800, 600)]) {
      tester.view.physicalSize = size;
      await tester.pumpAndSettle();
      final map = tester.getSize(find.byKey(const ValueKey('map-area')));
      expect(map.height, size.height);
      expect(map.width, inInclusiveRange(size.width * .6, size.width - 1));
      expect(find.byTooltip('Close').hitTestable(), findsOneWidget);
    }
    await tester.tap(find.byTooltip('Close'));
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byKey(const ValueKey('map-area'))), before);
    expect(
      tester.element(find.byKey(const ValueKey('map-area'))),
      same(mapElement),
    );
    expect(builds, greaterThan(0));
  });

  testWidgets('country panel can be resized and docks automatically', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 660);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    late void Function(String?) select;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, callback) {
            select = callback;
            return const SizedBox.expand(key: ValueKey('map-area'));
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    select('FR');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Country details'));
    await tester.pumpAndSettle();
    final map = find.byKey(const ValueKey('map-area'));
    final height = tester.getSize(map).height;
    await tester.drag(
      find.byKey(const ValueKey('country-panel-resize')),
      const Offset(0, -90),
    );
    await tester.pumpAndSettle();
    expect(tester.getSize(map).height, lessThan(height));
    expect(find.byTooltip('Move panel to side'), findsNothing);
    tester.view.physicalSize = const Size(1000, 660);
    await tester.pumpAndSettle();
    expect(tester.getSize(map).height, 660);
    expect(tester.getSize(map).width, lessThan(1000));
    expect(
      tester.getRect(find.byTooltip('Zoom in')).right,
      lessThanOrEqualTo(tester.getRect(map).right),
    );
    expect(
      tester.getRect(find.byTooltip('Map menu')).right,
      lessThanOrEqualTo(tester.getRect(map).right),
    );
    expect(
      tester.getRect(map).right,
      tester.getRect(find.byKey(const ValueKey('country-bottom-panel'))).left,
    );
    tester.view.physicalSize = const Size(320, 600);
    await tester.pumpAndSettle();
    final narrowMap = tester.getRect(map);
    expect(narrowMap.width, greaterThanOrEqualTo(184));
    for (final name in [
      'Map menu',
      'Zoom in',
      '3D globe',
      'Historical atlas',
    ]) {
      final button = find.byTooltip(name).hitTestable();
      expect(button, findsOneWidget, reason: name);
      expect(tester.getRect(button).right, lessThanOrEqualTo(narrowMap.right));
    }
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(800, 660);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Move panel to bottom'), findsNothing);
    expect(tester.getSize(map).width, 800);
    expect(tester.getSize(map).height, lessThan(height));
  });

  for (final kind in ['marine', 'landmark']) {
    testWidgets('docked map details stay open for $kind', (tester) async {
      tester.view.physicalSize = const Size(1200, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      const mapArea = SizedBox.expand(key: ValueKey('map-area'));
      late VoidCallback selectObject;
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            initialView: (country: 'FR', globe: false, camera: null),
            mapBuilder: (context, select) => mapArea,
            featureMapBuilder: kind == 'marine'
                ? (context, select) {
                    selectObject = () => select('marine', {
                      'id': 'mediterranean',
                      'name_en': 'Mediterranean Sea',
                      'name_ru': 'Средиземное море',
                    });
                    return mapArea;
                  }
                : null,
            landmarkMapBuilder: kind == 'landmark'
                ? (context, select, hover) {
                    selectObject = () => select('eiffel');
                    return mapArea;
                  }
                : null,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Country details'));
      await tester.pumpAndSettle();
      final panel = find.byKey(const ValueKey('country-bottom-panel'));
      final map = find.byKey(const ValueKey('map-area'));
      final mapBounds = tester.getRect(map);
      expect(tester.getRect(panel).left, mapBounds.right);

      selectObject();
      await tester.pumpAndSettle();
      expect(tester.getRect(map), mapBounds);
      final name = kind == 'marine' ? 'Mediterranean Sea' : 'Eiffel Tower';
      expect(
        find.descendant(of: panel, matching: find.text(name)),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(panel, findsNothing);
      expect(tester.getSize(map).width, 1200);
    });
  }

  testWidgets('practice checks a map selection and can be exited', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(361, 682));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    late void Function(String?) select;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, callback) {
            select = callback;
            return const SizedBox.expand(key: ValueKey('practice-map'));
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Practice'));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byKey(const ValueKey('practice-map'))).bottom,
      lessThanOrEqualTo(tester.getRect(find.byTooltip('Practice mode')).top),
    );
    final initialMap = tester.getRect(
      find.byKey(const ValueKey('practice-map')),
    );
    expect(find.text('Find the country on the map'), findsOneWidget);
    expect(
      find.text('Choose the answer by tapping the country itself on the map.'),
      findsOneWidget,
    );
    for (var i = 1; i <= 5; i++) {
      await tester.tap(find.byTooltip('Hint $i'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Region highlighted'), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const ValueKey('practice-map'))),
      initialMap,
    );
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Region highlighted'), findsNothing);
    select('MC');
    await tester.pumpAndSettle();
    expect(find.text('Try again'), findsOneWidget);
    expect(find.text('Attempts: 1'), findsOneWidget);
    select('MC');
    await tester.pumpAndSettle();
    expect(find.text('Attempts: 1'), findsOneWidget);
    select('FR');
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const ValueKey('practice-map'))),
      initialMap,
    );
    await tester.tap(find.byTooltip('Practice mode'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<int>, 'Map › name'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Which country is outlined?'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'France'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    await tester.tap(find.byTooltip('Exit practice'));
    await tester.pumpAndSettle();
    expect(find.text('Find the country on the map'), findsNothing);
  });

  testWidgets('flag practice works in both directions', (tester) async {
    late void Function(String?) select;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle()..withFlags = true,
          mapBuilder: (context, callback) {
            select = callback;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Practice'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Practice mode'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<int>, 'Flag › map'),
    );
    await tester.pumpAndSettle();
    select('FR');
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
    await tester.tap(find.byTooltip('Practice mode'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<int>, 'Map › flag'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(OutlinedButton).last);
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
  });

  testWidgets('heritage catalog loads on demand and opens attributed details', (
    tester,
  ) async {
    final bundle = MapFixtureBundle()..withHeritage = true;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: bundle,
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    const asset = 'assets/quizipedia/map_v2/landmarks_world_heritage.geojson';
    expect(bundle.requested, isNot(contains(asset)));
    await openMapSection(tester, 'Places');
    await tester.pumpAndSettle();
    expect(bundle.requested.where((key) => key == asset), hasLength(1));
    await tester.enterText(find.byType(TextField), 'Heritage garden');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Show on map'));
    await tester.pumpAndSettle();
    expect(
      find.text('A garden conserved with its historic layout.'),
      findsOneWidget,
    );
    expect(find.text('UNESCO · CC BY-SA 4.0'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to places'));
    await tester.pumpAndSettle();
    expect(bundle.requested.where((key) => key == asset), hasLength(1));
  });

  testWidgets('landmark collections allow browsing and opening a place', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openMapSection(tester, 'Places');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'eiffel');
    await tester.pumpAndSettle();
    expect(find.text('Eiffel Tower'), findsOneWidget);
    await tester.tap(find.byTooltip('Filter places'));
    await tester.pumpAndSettle();
    expect(find.text('New wonders'), findsOneWidget);
    expect(find.text('Ancient wonders'), findsOneWidget);
    expect(find.text('Mountains'), findsOneWidget);
    expect(find.text('UNESCO sites'), findsOneWidget);
    await tester.tap(
      find.widgetWithText(CheckedPopupMenuItem<String>, 'All places'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Eiffel Tower'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(LandmarksBrowser),
        matching: find.text('A landmark in Paris.'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Show on map'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Photographer'), findsOneWidget);
    await tester.tap(find.byTooltip('Back to places'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Photographer'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text ??
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
      'eiffel',
    );
    expect(
      find.descendant(
        of: find.byType(LandmarksBrowser),
        matching: find.text('A landmark in Paris.'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('places search remains usable with a mobile keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openMapSection(tester, 'Places');
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'eiffel');
    await tester.pumpAndSettle();
    expect(find.text('Eiffel Tower'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('country search remains usable with a mobile keyboard', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openMapSection(tester, 'Countries');
    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'France');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ExpansionTile, 'France'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('late map selection after page disposal is ignored', (
    tester,
  ) async {
    late void Function(String?) select;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, callback) {
            select = callback;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    final errors = <Object>[];
    await tester.runAsync(() async {
      await runZonedGuarded(() async {
        select('FR');
        await Future<void>.delayed(Duration.zero);
      }, (error, stack) => errors.add(error));
    });
    expect(errors, isEmpty);
  });
  testWidgets('search selection dismisses keyboard and accepts another query', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openMapSection(tester, 'Countries');
    await tester.enterText(find.byType(TextField), 'France');
    await tester.pump();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('current-country-fact')), findsOneWidget);
    await tester.tap(find.text('Show on map'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    await tester.tap(find.byTooltip('Country details'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Capital: Paris'), findsOneWidget);
    expect(find.textContaining('Area: ≈ 550 thousand'), findsOneWidget);
    expect(
      find.textContaining('Population (2024): ≈ 68 million'),
      findsOneWidget,
    );
    expect(find.text('Currency: EUR'), findsOneWidget);
    expect(find.text('Languages: French, Unknown language'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('country-bottom-panel')), findsNothing);
    expect(find.text('Capital: Paris'), findsOneWidget);
    await openMapSection(tester, 'Countries');
    await tester.enterText(find.byType(TextField), 'Monaco');
    await tester.pump();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show on map'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Country details'), findsOneWidget);
    await tester.tap(find.byTooltip('Country details'));
    await tester.pumpAndSettle();
    expect(find.text('Monaco'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });
  testWidgets('thematic panel offers data without hiding base map features', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await toggleMapData(tester);
    await tester.pumpAndSettle();
    expect(find.text('Map data'), findsOneWidget);
    expect(find.text('Population'), findsOneWidget);
    expect(find.text('Area'), findsOneWidget);
    for (final label in ['Capital', 'Dishes', 'Population']) {
      await tester.tap(find.widgetWithText(ChoiceChip, label));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      await toggleMapData(tester);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label))
            .selected,
        isTrue,
      );
    }
    expect(find.text('Country labels'), findsNothing);
    await tester.tap(find.byTooltip('Close map data'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Map layers'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.byTooltip('Country data on the map'));
    await tester.pumpAndSettle();
    final currency = find.widgetWithText(
      CheckedPopupMenuItem<String>,
      'Currency',
    );
    await tester.ensureVisible(currency);
    await tester.tap(currency);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Currency'), findsOneWidget);
    expect(find.text('Capitals'), findsOneWidget);
    expect(find.text('Neighbor outlines'), findsNothing);
    final rivers = find.widgetWithText(FilterChip, 'Rivers');
    final lakes = find.widgetWithText(FilterChip, 'Lakes');
    final seas = find.widgetWithText(FilterChip, 'Seas and oceans');
    expect(tester.widget<FilterChip>(rivers).selected, isTrue);
    expect(tester.widget<FilterChip>(rivers).showCheckmark, isFalse);
    expect(tester.widget<FilterChip>(lakes).selected, isTrue);
    expect(tester.widget<FilterChip>(seas).selected, isTrue);
    await tester.ensureVisible(rivers);
    await tester.tap(rivers);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(rivers).selected, isFalse);
    expect(tester.widget<FilterChip>(lakes).selected, isTrue);
    expect(tester.widget<FilterChip>(seas).selected, isTrue);
    await tester.ensureVisible(seas);
    await tester.tap(seas);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(seas).selected, isFalse);
    await tester.ensureVisible(rivers);
    await tester.tap(rivers);
    await tester.pumpAndSettle();
    expect(tester.widget<FilterChip>(rivers).selected, isTrue);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(844, 390);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('Map layers')).dy, greaterThan(64));
    expect(tester.widget<FilterChip>(seas).selected, isFalse);
  });
  testWidgets('hover never duplicates selected country context', (
    tester,
  ) async {
    late void Function(String?, Offset) hover;
    late VoidCallback leave;
    late void Function(String?) select;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
          hoverMapBuilder: (context, selectCountry, onHover, onExit) {
            hover = onHover;
            leave = onExit;
            select = selectCountry;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    select('FR');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Country details'));
    await tester.pumpAndSettle();
    hover('FR', const Offset(790, 590));
    await tester.pump();
    expect(find.text('France'), findsOneWidget);
    expect(find.textContaining('Capital: Paris'), findsOneWidget);
    leave();
    await tester.pump();
    expect(find.text('France'), findsOneWidget);
    expect(find.textContaining('Capital: Paris'), findsOneWidget);
  });
  testWidgets('marker-only country is searchable without a hover tooltip', (
    tester,
  ) async {
    late void Function(String?, Offset) hover;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
          hoverMapBuilder: (context, select, onHover, onExit) {
            hover = onHover;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    hover('MC', const Offset(100, 100));
    await tester.pump();
    expect(find.text('Monaco'), findsNothing);
    await openMapSection(tester, 'Countries');
    await tester.enterText(find.byType(TextField), 'Monaco');
    await tester.pump();
    expect(find.byType(ListTile), findsOneWidget);
  });
  testWidgets(
    'landmark selection shows details and attribution on a narrow screen',
    (tester) async {
      tester.view.physicalSize = const Size(320, 500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      late void Function(String?) select;
      late void Function(String?, Offset) hover;
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            mapBuilder: (context, select) => const SizedBox.expand(),
            landmarkMapBuilder: (context, onSelect, onHover) {
              select = onSelect;
              hover = onHover;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      hover('eiffel', const Offset(300, 480));
      await tester.pump();
      expect(find.text('Eiffel Tower'), findsNothing);
      select('eiffel');
      hover(null, Offset.zero);
      await tester.pumpAndSettle();
      expect(find.text('Eiffel Tower'), findsOneWidget);
      expect(find.textContaining('Photographer'), findsOneWidget);
      expect(find.text('Source'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Eiffel Tower'), findsNothing);
    },
  );
  testWidgets('bottom layers control and country card fit a narrow viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    late void Function(String?) select;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, callback) {
            select = callback;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Map menu'), findsOneWidget);
    select('FR');
    await tester.pump();
    await tester.tap(find.byTooltip('Country details'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('country-bottom-panel')), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const ValueKey('country-bottom-panel'))).bottom,
      480,
    );
    final close = tester.getRect(find.byTooltip('Close'));
    expect(close.top, greaterThanOrEqualTo(0));
    expect(close.bottom, lessThanOrEqualTo(480));
    await toggleMapData(tester);
    await tester.pumpAndSettle();
    expect(find.text('Population'), findsOneWidget);
    expect(find.text('Rivers and lakes'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'visible countries and layers stay usable with a mobile detail card',
    (tester) async {
      WidgetController.hitTestWarningShouldBeFatal = true;
      addTearDown(() => WidgetController.hitTestWarningShouldBeFatal = false);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      late void Function(String?) select;
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            visibleCountryIds: const ['FR'],
            mapBuilder: (context, callback) {
              select = callback;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      select('FR');
      await tester.pumpAndSettle();
      expect(find.text('On screen · 1'), findsNothing);
      await openMapSection(tester, 'Visible countries');
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'France'), findsOneWidget);
      expect(find.byTooltip('Close visible countries'), findsOneWidget);
      await toggleMapData(tester);
      await tester.pumpAndSettle();
      expect(find.text('Population'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'search selection shows its card while visible countries list is open',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            visibleCountryIds: const ['FR'],
            mapBuilder: (context, select) => const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openMapSection(tester, 'Countries');
      await tester.enterText(find.byType(TextField), 'France');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'France'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show on map'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Country details'), findsOneWidget);
      expect(find.widgetWithText(ListTile, 'France'), findsNothing);
    },
  );
  testWidgets(
    'visible countries and detail controls remain tappable at 320 by 480',
    (tester) async {
      WidgetController.hitTestWarningShouldBeFatal = true;
      addTearDown(() => WidgetController.hitTestWarningShouldBeFatal = false);
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      late void Function(String?) select;
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            visibleCountryIds: const ['FR'],
            mapBuilder: (context, callback) {
              select = callback;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      select('FR');
      await tester.pumpAndSettle();
      await openMapSection(tester, 'Visible countries');
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'France'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Country details'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Source'));
      expect(find.text('Source').hitTestable(), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await toggleMapData(tester);
      await tester.pumpAndSettle();
      expect(find.text('Population'), findsOneWidget);
    },
  );
  testWidgets(
    'landmark card remains usable on 390 by 844 at larger text size',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      late void Function(String?) select;
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            mapBuilder: (context, select) => const SizedBox.expand(),
            landmarkMapBuilder: (context, onSelect, onHover) {
              select = onSelect;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      select('eiffel');
      await tester.pumpAndSettle();
      expect(find.text('Eiffel Tower'), findsOneWidget);
      expect(find.textContaining('Photographer'), findsOneWidget);
      final close = tester.getRect(find.byTooltip('Close'));
      expect(close.top, greaterThanOrEqualTo(0));
      expect(close.bottom, lessThanOrEqualTo(844));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Eiffel Tower'), findsNothing);
    },
  );
  testWidgets('map startup does not wait for detailed lakes', (tester) async {
    final bundle = MapFixtureBundle()..missingLakeDetail = true;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: bundle,
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      bundle.requested,
      isNot(contains('assets/quizipedia/map_v2/lakes_detail.geojson')),
    );
    expect(find.byTooltip('Map menu'), findsOneWidget);
    expect(find.text('Map unavailable'), findsNothing);
  });

  for (final invalid in ['json', 'type', 'geometry']) {
    testWidgets('map startup does not depend on detailed lakes $invalid', (
      tester,
    ) async {
      final bundle = MapFixtureBundle()..invalidLakeDetail = invalid;
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: bundle,
            mapBuilder: (context, select) => const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byTooltip('Map menu'), findsOneWidget);
      expect(find.text('Map unavailable'), findsNothing);
    });
  }

  testWidgets('map startup does not wait for detailed rivers', (tester) async {
    final bundle = MapFixtureBundle()..missingRiverDetail = true;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: bundle,
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      bundle.requested,
      isNot(contains('assets/quizipedia/map_v2/rivers_detail.geojson')),
    );
    expect(find.byTooltip('Map menu'), findsOneWidget);
    expect(find.text('Map unavailable'), findsNothing);
  });

  testWidgets(
    'country card shows sourced facts, scrolls, and omits section when absent',
    (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      late void Function(String?) select;
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            mapBuilder: (context, callback) {
              select = callback;
              return const SizedBox.expand();
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      select('FR');
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Country details'));
      await tester.pumpAndSettle();
      final material = tester.widget<Material>(
        find
            .descendant(
              of: find.byKey(const ValueKey('country-bottom-panel')),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(material.color!.computeLuminance(), greaterThan(0.8));
      final fact = find.byKey(const ValueKey('current-country-fact'));
      String current() => tester.widget<Text>(fact).data!;
      final first = current();
      expect(
        tester.getTopLeft(fact).dy,
        lessThan(tester.getTopLeft(find.textContaining('Area:')).dy),
      );
      await tester.ensureVisible(find.byTooltip('Next fact'));
      await tester.tap(find.byTooltip('Next fact'));
      await tester.pumpAndSettle();
      expect(current(), isNot(first));
      final second = current();
      await tester.ensureVisible(find.byTooltip('Previous fact'));
      await tester.tap(find.byTooltip('Previous fact'));
      await tester.pumpAndSettle();
      expect(current(), first);
      await tester.ensureVisible(find.byTooltip('Next fact'));
      await tester.tap(find.byTooltip('Next fact'));
      await tester.pumpAndSettle();
      expect(current(), second);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Country details'));
      await tester.pumpAndSettle();
      expect(current(), isNot(second));
      final reopened = current();
      await tester.ensureVisible(find.text('Places and culture'));
      expect(current(), reopened);
      expect(find.text('Eiffel Tower'), findsOneWidget);
      expect(find.text('Landmarks'), findsOneWidget);
      expect(find.text('Test sea'), findsOneWidget);
      expect(find.text('Test dish'), findsOneWidget);
      expect(find.text('Water source: Test sea'), findsOneWidget);
      expect(find.text('Dish source: Test dish'), findsOneWidget);
      select('MC');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('country-bottom-panel')),
        findsOneWidget,
      );
      expect(find.text('Monaco'), findsWidgets);
      expect(find.text('Interesting facts'), findsNothing);
      expect(find.text('First France fact'), findsNothing);
      select('FR');
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('current-country-fact')),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      select('MC');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('country-bottom-panel')), findsNothing);
    },
  );

  testWidgets('country facts follow Russian locale', (tester) async {
    late void Function(String?) select;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: const [Locale('en'), Locale('ru')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, callback) {
            select = callback;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    select('FR');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('О стране'));
    await tester.pumpAndSettle();
    expect(find.text('Столица: Париж'), findsOneWidget);
    expect(find.text('Языки: французский, Unknown language'), findsOneWidget);
    expect(find.text('Валюта: EUR'), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('current-country-fact')))
          .data,
      matches(RegExp('[А-Яа-я]')),
    );
    expect(find.text('Источник'), findsOneWidget);
    expect(find.text('Регион: Европа · Центральная Европа'), findsOneWidget);
    expect(find.text('First France fact'), findsNothing);
  });

  testWidgets('late facts load after disposal does not update the page', (
    tester,
  ) async {
    final gate = Completer<void>();
    final bundle = MapFixtureBundle()..factsGate = gate;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: bundle,
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpWidget(const SizedBox.shrink());
    gate.complete();
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Russian layers label fits the mobile panel', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: const [Locale('en'), Locale('ru')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Меню карты'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Данные на карте'));
    await tester.pumpAndSettle();
    expect(find.text('Население'), findsOneWidget);
    expect(tester.getSize(find.text('Население')).height, lessThan(30));
    expect(find.text('Условные обозначения'), findsOneWidget);
    expect(
      find.widgetWithText(ChoiceChip, 'Достопримечательности'),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing facts asset shows retry and recovers', (tester) async {
    final bundle = MapFixtureBundle()..missingInterestingFacts = true;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: bundle,
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Map unavailable'), findsOneWidget);
    bundle.missingInterestingFacts = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Map menu'), findsOneWidget);
  });
  testWidgets('broken assets show retry and recover when repaired', (
    tester,
  ) async {
    final bundle = MapFixtureBundle()..fail = true;
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: bundle,
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Map unavailable'), findsOneWidget);
    bundle.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Map menu'), findsOneWidget);
    expect(find.text('Map unavailable'), findsNothing);
  });
  testWidgets('capital and water selections show their own details', (
    tester,
  ) async {
    late void Function(String, Map<String, dynamic>) selectFeature;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
          featureMapBuilder: (context, select) {
            selectFeature = select;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    selectFeature('capital', {
      'id': 'capital-paris',
      'name_en': 'Paris',
      'name_ru': 'Париж',
      'country_id': 'FR',
    });
    await tester.pumpAndSettle();
    expect(find.text('Paris'), findsOneWidget);
    final card = tester.widget<Material>(
      find
          .ancestor(of: find.text('Paris'), matching: find.byType(Material))
          .first,
    );
    expect(card.color!.computeLuminance(), lessThan(0.18));
    expect(find.text('Capital · France'), findsOneWidget);
    expect(find.text('Paris fact'), findsOneWidget);
    expect(find.text('Source'), findsOneWidget);
    selectFeature('lake', {
      'id': 'Q1062',
      'name_en': 'Ontario',
      'name_ru': 'Онтарио',
    });
    await tester.pumpAndSettle();
    expect(find.text('Ontario'), findsOneWidget);
    expect(find.text('Lake'), findsOneWidget);
    expect(find.text('Paris'), findsNothing);
    expect(find.text('Paris fact'), findsNothing);
    selectFeature('lake', {
      'id': 'ne10-lake-1',
      'water_id': 'Q1062',
      'kind': 'lake',
    });
    await tester.pumpAndSettle();
    expect(find.text('Ontario'), findsOneWidget);
    expect(find.text('Ontario fact'), findsOneWidget);
    selectFeature('river', {
      'id': 'ne10-river-1',
      'water_id': 'Q1653',
      'kind': 'river',
    });
    await tester.pumpAndSettle();
    expect(find.text('Danube'), findsOneWidget);
    expect(find.text('Danube fact'), findsOneWidget);
    await tester.tap(find.byTooltip('Close').last);
    await tester.pumpAndSettle();
    expect(find.text('Danube'), findsNothing);
    selectFeature('river', {
      'id': 'ne10-river-2',
      'source_water_id': 'Q1653',
      'kind': 'river',
      'name_en': 'Lower Danube',
      'name_ru': 'Нижний Дунай',
    });
    await tester.pumpAndSettle();
    expect(find.text('Lower Danube'), findsOneWidget);
    expect(find.text('Danube fact'), findsOneWidget);
    selectFeature('river', {'id': 'ne10-river-1', 'kind': 'river'});
    await tester.pumpAndSettle();
    expect(find.text('Unnamed river'), findsOneWidget);
    expect(find.text('River'), findsOneWidget);
    expect(find.text('Source'), findsNothing);
  });
  testWidgets(
    'map search opens from its compact control and selects a country',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: KnowledgeMapPage.test(
            bundle: MapFixtureBundle(),
            mapBuilder: (context, select) => const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await openMapSection(tester, 'Search');
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'France');
      await tester.pumpAndSettle();
      await tester.tap(find.text('France').last);
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(find.byKey(const ValueKey('country-bottom-panel')), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('global search finds a named river', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: KnowledgeMapPage.test(
          bundle: MapFixtureBundle(),
          mapBuilder: (context, select) => const SizedBox.expand(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await openMapSection(tester, 'Search');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Danube');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Danube'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, 'Danube'));
    await tester.pumpAndSettle();
    expect(find.text('River'), findsOneWidget);
    expect(find.text('Danube fact'), findsOneWidget);
  });
}
