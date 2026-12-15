import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/knowledge_map/history_timeline.dart';
import 'package:quiz_app/knowledge_map/history_map_pins.dart';
import 'package:quiz_app/knowledge_map/history_event_symbol.dart';
import 'package:quiz_app/knowledge_map/history_period.dart'
    show HistoryPeriodMenu;

import 'package:quiz_app/knowledge_map/history_map.dart';
import 'package:quiz_app/knowledge_map/history_event_index.dart';
import 'package:quiz_app/knowledge_map/history_globe.dart';
import 'package:quiz_app/knowledge_map/atlas_view.dart';

Future<void> setHistoryLayer(
  WidgetTester tester,
  String label,
  bool value,
) async {
  await tester.tap(find.byTooltip('Map layers'));
  await tester.pumpAndSettle();
  final item = find.widgetWithText(SwitchListTile, label);
  await tester.ensureVisible(item);
  if (tester.widget<SwitchListTile>(item).value != value) {
    await tester.tap(item);
  }
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Close layers'));
  await tester.pumpAndSettle();
}

void main() {
  test('historical flags depend on the polity and selected year', () {
    expect(historicalFlagCode('Canada', 1964), isNull);
    expect(historicalFlagCode('Canada', 1965), 'ca');
    expect(historicalFlagCode('French Third Republic', 1914), 'fr');
    expect(historicalFlagCode('Kingdom of Italy', 1914), isNull);
    expect(historicalFlagCode('Republic of Italy', 1948), 'it');
    expect(historicalFlagCode('Swiss Confederation', 1848), 'ch');
    expect(historicalFlagCode('United States of America', 1959), isNull);
    expect(historicalFlagCode('United States of America', 1960), 'us');
  });

  testWidgets(
    'dated flags render in map labels without covering event targets',
    (tester) async {
      const at = Offset(160, 95);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                height: 205,
                child: HistoryMapPins(
                  size: const Size(320, 205),
                  pins: const [
                    (
                      longitude: 0.0,
                      latitude: 0.0,
                      title: 'An event',
                      kind: 'event',
                    ),
                  ],
                  focus: null,
                  caption: null,
                  project: (_) => at,
                  polityLabels: const [
                    (name: 'Canada', longitude: 0.0, latitude: 0.0, flag: 'ca'),
                  ],
                  projectPolity: (_, _) => at,
                  onOpen: (_) {},
                  russian: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final flag = find.byType(Image);
      expect(
        (tester.widget<Image>(flag).image as AssetImage).assetName,
        'assets/quizipedia/flag-ca.png',
      );
      final event = tester.getRect(find.byTooltip('An event'));
      expect(event.overlaps(tester.getRect(flag)), isFalse);
      expect(event.overlaps(tester.getRect(find.text('Canada'))), isFalse);
    },
  );

  testWidgets('history names and event filter follow selection', (
    tester,
  ) async {
    final assets = {
      'history_events.json': {
        'records': [
          for (final (title, country, location) in [
            ('Inside', 'FR', [0, 0]),
            ('Outside', 'BR', [75, 0]),
            ('Regional', 'FR', null),
          ])
            {
              'title_en': title,
              'summary_en': title,
              'source_url': 'https://example.org',
              'start': 1914,
              'end': 1915,
              'kind': 'event',
              'countries': [country],
              'location': ?location,
            },
        ],
      },
      'historical_land.json': [],
      'historical_polity_names_ru.json': {},
      'country_facts.json': {'countries': []},
      'country_labels.geojson': {
        'features': [
          {
            'properties': {'country_id': 'FR'},
            'geometry': {
              'coordinates': [0, 0],
            },
          },
        ],
      },
      'historical_shapes_20.json': {
        'polities': [
          for (final (name, start, end, center) in [
            ('Test polity', 1901, 1914, 0),
            ('(Test polity)', 1901, 1914, 0),
            ('Test polity', 1915, 2000, 75),
          ])
            [
              name,
              start,
              end,
              [
                [
                  [
                    [center - 36, -36],
                    [center + 36, -36],
                    [center + 36, 36],
                    [center - 36, 36],
                    [center - 36, -36],
                  ],
                ],
              ],
            ],
        ],
      },
    };
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMessageHandler('flutter/assets', (bytes) async {
      final path = utf8.decode(Uint8List.sublistView(bytes!));
      if (path == 'AssetManifest.bin')
        return const StandardMessageCodec().encodeMessage(<String, Object>{});
      if (path == 'assets/quizipedia/globe-night.webp')
        return ByteData.sublistView(File(path).readAsBytesSync());
      final data = assets[path.split('/').last];
      return data == null
          ? null
          : ByteData.sublistView(
              Uint8List.fromList(utf8.encode(jsonEncode(data))),
            );
    });
    addTearDown(() {
      messenger.setMockMessageHandler('flutter/assets', null);
      rootBundle.clear();
    });
    await tester.pumpWidget(
      const MaterialApp(home: HistoryMap(russian: false, initialYear: 1914)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Test polity'), findsOneWidget);
    expect(find.text('Events · 3'), findsOneWidget);
    await tester.tap(find.byTooltip('Map layers'));
    await tester.pumpAndSettle();
    for (final label in [
      'Flags',
      'Country names',
      'Event markers',
      'Terrain',
    ]) {
      expect(
        tester
            .widget<SwitchListTile>(find.widgetWithText(SwitchListTile, label))
            .value,
        label == 'Flags' || label == 'Country names',
      );
    }
    await tester.tap(find.byTooltip('Close layers'));
    await tester.pumpAndSettle();
    await setHistoryLayer(tester, 'Country names', true);
    expect(find.text('Test polity'), findsOneWidget);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(20, 180));
    await mouse.moveTo(tester.getCenter(find.byType(InteractiveViewer)));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Test polity'), findsOneWidget);
    await mouse.removePointer();
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Test polity'), findsNothing);
    await setHistoryLayer(tester, 'Country names', false);
    await setHistoryLayer(tester, 'Flags', false);
    await tester.tapAt(tester.getCenter(find.byType(InteractiveViewer)));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Test polity'), findsOneWidget);
    expect(find.text('Events · 2'), findsOneWidget);
    expect(find.text('All countries'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(Chip),
        matching: find.byTooltip('Delete'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Events · 3'), findsOneWidget);
    await setHistoryLayer(tester, 'Country names', true);
    await tester.tap(find.byTooltip('3D globe'));
    await tester.pumpAndSettle();
    expect(find.text('Test polity'), findsOneWidget);
    final globeMouse = await tester.createGesture(
      kind: PointerDeviceKind.mouse,
    );
    await globeMouse.addPointer(location: const Offset(20, 180));
    await globeMouse.moveTo(tester.getCenter(find.byType(HistoryGlobe)));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Test polity'), findsOneWidget);
    await globeMouse.removePointer();
    await setHistoryLayer(tester, 'Country names', false);
    await setHistoryLayer(tester, 'Flags', false);
    expect(find.text('Test polity'), findsNothing);
    await tester.tapAt(tester.getCenter(find.byType(HistoryGlobe)));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(Chip, 'Test polity'), findsOneWidget);
    expect(find.text('Events · 2'), findsOneWidget);
    await tester.tap(find.byTooltip('Next period'));
    await tester.pumpAndSettle();
    expect(find.text('1915'), findsOneWidget);
    expect(find.text('All countries'), findsNothing);
    expect(find.text('Events · 1'), findsOneWidget);
  });

  testWidgets(
    'the year selects all ongoing events, only tapping a pin focuses one',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final records = [
        for (final (title, start, lon) in [
          ('Voyage', 1700, -90),
          ('Treaty', 1701, 90),
        ])
          {
            'title_en': title,
            'summary_en': title,
            'source_url': 'https://example.org',
            'start': start,
            'end': 1703,
            'kind': 'event',
            'countries': ['GB'],
            'location': [lon, 0],
          },
      ];
      final assets = {
        'history_events.json': {'records': records},
        'historical_land.json': [],
        'historical_polity_names_ru.json': {},
        'country_facts.json': {'countries': []},
        'country_labels.geojson': {'features': []},
        'historical_shapes_18.json': {'polities': []},
        'historical_shapes_17.json': {'polities': []},
      };
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMessageHandler('flutter/assets', (bytes) async {
        final path = utf8.decode(Uint8List.sublistView(bytes!));
        if (path == 'AssetManifest.bin')
          return const StandardMessageCodec().encodeMessage(<String, Object>{});
        if (path == 'assets/quizipedia/globe-night.webp')
          return ByteData.sublistView(File(path).readAsBytesSync());
        final data = assets[path.split('/').last];
        return data == null
            ? null
            : ByteData.sublistView(
                Uint8List.fromList(utf8.encode(jsonEncode(data))),
              );
      });
      addTearDown(() {
        messenger.setMockMessageHandler('flutter/assets', null);
        rootBundle.clear();
      });
      await tester.pumpWidget(
        const MaterialApp(home: HistoryMap(russian: false, initialYear: 1701)),
      );
      await tester.pumpAndSettle();
      final camera = tester
          .widget<InteractiveViewer>(find.byType(InteractiveViewer))
          .transformationController!;
      await tester.tap(find.byTooltip('Zoom in'));
      await tester.pumpAndSettle();
      expect(camera.value.getMaxScaleOnAxis(), 1.5);
      await tester.tap(find.byTooltip('3D globe'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Whole map'), findsOneWidget);
      await tester.tap(find.byTooltip('Search'));
      await tester.pumpAndSettle();
      expect(find.text('Events by country'), findsOneWidget);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('2D map'));
      await tester.pumpAndSettle();
      expect(camera.value.getMaxScaleOnAxis(), 1.5);
      await tester.tap(find.byTooltip('Whole map'));
      await tester.pumpAndSettle();
      expect(camera.value, Matrix4.identity());
      await setHistoryLayer(tester, 'Event markers', true);
      HistoryMapPins overlay() => tester.widget(find.byType(HistoryMapPins));
      expect(overlay().pins.map((p) => p.title), ['Voyage', 'Treaty']);
      expect(overlay().focus, isNull);
      await tester.tap(find.byTooltip('Map layers'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(SwitchListTile, 'Event markers'));
      await tester.pumpAndSettle();
      expect(overlay().pins, isEmpty);
      expect(find.text('Events · 2'), findsOneWidget);
      await tester.tap(find.widgetWithText(SwitchListTile, 'Event markers'));
      await tester.pumpAndSettle();
      expect(overlay().pins, hasLength(2));
      await tester.tap(find.byTooltip('Close layers'));
      await tester.pumpAndSettle();
      final mapSize = tester.getSize(find.byType(InteractiveViewer));
      await tester.tap(find.text('Events · 2'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);
      expect(overlay().pins.length, 2);
      expect(
        tester.getSize(find.byType(InteractiveViewer)).height,
        greaterThan(mapSize.height * .43),
      );
      expect(
        tester.getRect(find.byTooltip('Search events')).bottom,
        lessThan(tester.getRect(find.text('Events · 2').first).bottom),
      );
      await tester.tap(find.widgetWithText(ListTile, 'Voyage'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 2'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.widgetWithText(ListTile, 'Treaty'),
        85,
        scrollable: find.descendant(
          of: find.byType(HistoryEventIndex),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Treaty'), findsOneWidget);
      expect(
        tester.getRect(find.byTooltip('Zoom in')).bottom,
        lessThan(tester.getRect(find.byTooltip('Close')).top),
      );
      await tester.tap(find.byTooltip('Next event'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 2'), findsOneWidget);
      expect(overlay().focus, isNull);
      await tester.binding.setSurfaceSize(const Size(640, 360));
      await tester.pumpAndSettle();
      expect(find.text('Show on map'), findsOneWidget);
      expect(
        tester.getSize(find.byType(InteractiveViewer)).width,
        inInclusiveRange(370, 639),
      );
      expect(tester.getSize(find.byType(HistoryTimeline)).height, lessThan(60));
      expect(tester.takeException(), isNull);
      await tester.binding.setSurfaceSize(const Size(600, 760));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back to events'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Search events'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Voyage');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Voyage').last);
      await tester.pumpAndSettle();
      expect(find.text('Source'), findsOneWidget);
      await tester.tap(find.text('Show on map'));
      await tester.pumpAndSettle();
      expect(overlay().focus?.title, 'Voyage');
      await tester.tap(find.text('Events · 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back to events'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'Voyage',
      );
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Treaty'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      final pin = overlay().focus!;
      expect(
        (overlay().project(pin)! - overlay().size.center(Offset.zero)).distance,
        lessThan(1),
      );
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(overlay().focus?.title, 'Treaty');
      expect(find.byType(Slider), findsNothing);
      await tester.tap(find.text('1701'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('1701 · 2 events'), findsOneWidget);
      expect(find.bySemanticsLabel('1704 · 0 events'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('1702 · 2 events'));
      await tester.pumpAndSettle();
      expect(overlay().focus, isNull);
      expect(overlay().pins, hasLength(2));
      expect(find.byType(AlertDialog), findsNothing);

      const incoming = (longitude: -2.5, latitude: 51.4, zoom: 3.75);
      for (final globe in [false, true]) {
        AtlasView? outgoing;
        await tester.pumpWidget(
          MaterialApp(
            home: HistoryMap(
              key: ValueKey(globe),
              russian: false,
              initialYear: 1701,
              initialCountry: 'GB',
              initialGlobe: globe,
              initialCamera: incoming,
              onWorld: (view) => outgoing = view,
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('World'));
        expect(outgoing?.country, 'GB');
        expect(outgoing?.globe, globe);
        expect(outgoing?.camera?.longitude, closeTo(incoming.longitude, 1e-8));
        expect(outgoing?.camera?.latitude, closeTo(incoming.latitude, 1e-8));
        expect(outgoing?.camera?.zoom, closeTo(incoming.zoom, 1e-8));
      }
    },
  );

  testWidgets(
    'decade start choices follow the selected step and support exact years',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      (int, int, bool)? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showDialog<(int, int, bool)>(
                  context: context,
                  builder: (_) => const HistoryPeriodMenu(
                    year: 1734,
                    step: 10,
                    customRange: false,
                    events: [],
                    russian: true,
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('1731–1740 · 0 событий'), findsOneWidget);
      expect(find.bySemanticsLabel('1732–1741 · 0 событий'), findsNothing);
      await tester.tap(find.text('Ввести год'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '1499');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(result, isNull);
      await tester.enterText(find.byType(TextFormField), '1896');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(result, (1896, 10, false));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('XX'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('1991–2000 · 0 событий'), findsOneWidget);
      expect(find.bySemanticsLabel('1731–1740 · 0 событий'), findsNothing);
      await tester.tap(find.text('Весь век'));
      await tester.pumpAndSettle();
      expect(result, (1901, 100, false));
    },
  );

  testWidgets('empty decade can browse the nearest year with events', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: HistoryPeriodMenu(
          year: 1665,
          step: 1,
          customRange: false,
          russian: true,
          events: [
            {'start': 1590, 'end': 1610},
            {'start': 1675, 'end': 1680},
          ],
        ),
      ),
    );
    await tester.tap(find.text('К событиям 1675 года'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('1675 · 1 событие'), findsOneWidget);
    expect(find.text('К событиям 1675 года'), findsNothing);
    expect(find.byType(HistoryPeriodMenu), findsOneWidget);
  });

  testWidgets(
    'custom period rejects reversed dates and includes the last year',
    (tester) async {
      (int, int, bool)? result;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showDialog<(int, int, bool)>(
                  context: context,
                  builder: (_) => const HistoryPeriodMenu(
                    year: 1733,
                    step: 10,
                    customRange: true,
                    events: [],
                    russian: true,
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, '1700');
      await tester.pump();
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextFormField).first, '1698');
      await tester.pump();
      await tester.tap(find.text('Применить'));
      await tester.pumpAndSettle();
      expect(result, (1698, 3, true));
    },
  );

  testWidgets(
    'calendar navigation keeps its height across events and empty years',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const entries = [
        {'start': 1914, 'end': 1918},
        {'start': 1917, 'end': 1917},
      ];
      var year = 1917;
      var step = 1;
      var opened = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: StatefulBuilder(
              builder: (context, refresh) => HistoryTimeline(
                period: historyPeriod(year, step),
                step: step,
                russian: true,
                countryName: 'Все страны',
                eventCount: historyEventsFor(entries, year, year, null).length,
                onYear: (v) => refresh(() => year = v),
                onCentury: (v) => refresh(() => year = v),
                onStep: (v) => refresh(() => step = v),
                openCalendar: () {},
                pickCountry: () {},
                openEvents: () => opened = true,
              ),
            ),
          ),
        ),
      );
      final timeline = tester.getRect(find.byType(HistoryTimeline));
      expect(timeline.height, lessThanOrEqualTo(96));
      expect(find.byType(Slider), findsNothing);
      expect(find.text('События · 2'), findsOneWidget);
      final century = tester.getCenter(find.text('XX век'));
      final date = tester.getCenter(find.text('1917'));
      final stepControl = tester.getCenter(find.text('1 год'));
      final country = tester.getCenter(find.text('Все страны'));
      final events = tester.getCenter(find.text('События · 2'));
      expect(century.dx, lessThan(date.dx));
      expect(date.dx, lessThan(stepControl.dx));
      expect(country.dy, greaterThan(date.dy));
      expect(events.dy, closeTo(country.dy, 1));
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byTooltip('Следующий период'));
        await tester.pump();
      }
      expect(year, 1919);
      expect(tester.getRect(find.byType(HistoryTimeline)), timeline);
      await tester.tap(find.text('События · 0'));
      expect(opened, isTrue);
      await tester.tap(find.byTooltip('Выбрать век'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('XVIII век · 1701–1800'));
      await tester.pumpAndSettle();
      expect(year, 1701);
      await tester.tap(find.byTooltip('Шаг перелистывания'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('10 лет'));
      await tester.pumpAndSettle();
      expect(find.text('1701–1710'), findsOneWidget);
      await tester.tap(find.byTooltip('Следующий период'));
      await tester.pump();
      expect(year, 1711);
    },
  );

  testWidgets(
    'nearby marks open every member, the caption opens just the focus, and zoom separates them',
    (tester) async {
      const a = (
        longitude: 0.0,
        latitude: 0.0,
        title: 'Island',
        kind: 'culture',
      );
      const b = (
        longitude: 1.0,
        latitude: 0.0,
        title: 'Harbour',
        kind: 'event',
      );
      List<HistoryEventPin>? chosen;
      Widget frame(double separation, {bool focused = true}) => MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 220,
            child: HistoryMapPins(
              size: const Size(320, 220),
              pins: const [a, b],
              focus: focused ? a : null,
              caption: '1700 · Island',
              russian: true,
              project: (p) => Offset(90 + separation * p.longitude, 90),
              onOpen: (pins) => chosen = pins,
            ),
          ),
        ),
      );
      await tester.pumpWidget(frame(8, focused: false));
      expect(find.text('Island'), findsOneWidget);
      await tester.tap(find.text('Harbour'));
      expect(chosen, [a, b]);
      await tester.pumpWidget(frame(8));
      await tester.tap(find.byTooltip('События рядом · 2\nIsland\nHarbour'));
      expect(chosen, [a, b]);
      await tester.tap(find.text('1700 · Island'));
      expect(chosen, [a]);
      await tester.pumpWidget(frame(90));
      expect(
        find.byTooltip('События рядом · 2\nIsland\nHarbour'),
        findsNothing,
      );
      await tester.tap(find.byTooltip('Harbour'));
      expect(chosen, [b]);
    },
  );

  testWidgets('crowded groups show names outside the occupied band', (
    tester,
  ) async {
    const pins = [
      (longitude: 0.0, latitude: 0.0, title: 'Treaty of Riga', kind: 'treaty'),
      (
        longitude: 1.0,
        latitude: 0.0,
        title: 'Founding of the city',
        kind: 'culture',
      ),
    ];
    List<HistoryEventPin>? chosen;
    const band = Rect.fromLTWH(0, 95, 320, 120);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 310,
            child: HistoryMapPins(
              size: const Size(320, 310),
              pins: pins,
              project: (p) => Offset(155 + p.longitude, 155),
              focus: null,
              caption: null,
              russian: false,
              obstacles: const [band],
              onOpen: (v) => chosen = v,
            ),
          ),
        ),
      ),
    );
    final caption = find.text('Treaty of Riga');
    expect(tester.getRect(caption).overlaps(band), isFalse);
    await tester.tap(caption);
    expect(chosen, pins);
  });

  testWidgets(
    'edge captions stay inside the map and clear nearby tap targets',
    (tester) async {
      final pins = [
        for (final (x, y, title) in [
          (12.0, 8.0, 'Harbour'),
          (18.0, 70.0, 'Bridge'),
          (112.0, 8.0, 'Fort'),
        ])
          (longitude: x, latitude: y, title: title, kind: 'event'),
      ];
      List<HistoryEventPin>? chosen;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 290,
              height: 180,
              child: HistoryMapPins(
                size: const Size(290, 180),
                pins: pins,
                focus: pins.first,
                caption: '1700 · Harbour',
                russian: true,
                project: (p) => Offset(p.longitude, p.latitude),
                onOpen: (v) => chosen = v,
              ),
            ),
          ),
        ),
      );
      final bounds = tester.getRect(find.byType(HistoryMapPins));
      final targets = [
        for (final p in pins) tester.getRect(find.byTooltip(p.title)),
      ];
      final labels = <Rect>[];
      for (final title in ['1700 · Harbour', 'Bridge', 'Fort']) {
        final label = tester.getRect(find.text(title));
        expect(bounds.intersect(label), label);
        expect([...targets, ...labels].any(label.overlaps), isFalse);
        labels.add(label);
      }
      for (final p in pins) {
        await tester.tap(find.byTooltip(p.title));
        expect(chosen, [p]);
      }
    },
  );

  group('history map period helpers', () {
    test('maps years to their historical century', () {
      expect(historyCentury(1600), 16);
      expect(historyCentury(1601), 17);
      expect(historyCentury(1900), 19);
      expect(historyCentury(1901), 20);
    });

    final events = <Map>[
      {
        'start': 1598,
        'end': 1602,
        'countries': ['PL', 'SE'],
      },
      {
        'start': 1601,
        'end': 1601,
        'countries': ['SE'],
      },
      {
        'start': 1603,
        'end': 1610,
        'countries': ['FR'],
      },
    ];

    test('filters a year and preserves overlapping events', () {
      final result = historyEventsFor(events, 1601, 1601, null);
      expect(result, hasLength(2));
      expect(result.map((event) => event['start']), [1598, 1601]);
    });

    test('filters the selected country while retaining its overlaps', () {
      final result = historyEventsFor(events, 1601, 1601, 'SE');
      expect(result, hasLength(2));
      expect(
        result.every((event) => (event['countries'] as List).contains('SE')),
        isTrue,
      );
      expect(historyEventsFor(events, 1601, 1601, 'FR'), isEmpty);
    });

    test('event categories share one predicate for the map and list', () {
      final categorized = [
        {...events[0], 'kind': 'war'},
        {...events[1], 'kind': 'culture'},
        {...events[2], 'kind': 'treaty'},
        {...events[2], 'kind': 'unexpected'},
      ];
      expect(historyEventCategoryForKind('war'), 'conflict');
      expect(historyEventCategoryForKind('culture'), 'science');
      expect(historyEventCategoryForKind('unexpected'), 'other');
      expect(historyEventsFor(categorized, 1601, 1700, null, 'conflict'), [
        categorized[0],
        categorized[2],
      ]);
      expect(historyEventsFor(categorized, 1601, 1700, null, 'science'), [
        categorized[1],
      ]);
      expect(historyEventsFor(categorized, 1601, 1700, null, 'other'), [
        categorized[3],
      ]);
    });

    test('whole century uses the selected century range', () {
      expect(historyEventsFor(events, 1601, 1700, null), hasLength(3));
      expect(historyEventsFor(events, 1601, 1700, 'FR'), hasLength(1));
    });

    test(
      'windows include both ends, stop at 2000 and preserve ongoing events',
      () {
        expect(historyPeriod(1733, 10), (1733, 1742));
        expect(historyPeriod(1999, 50), (1999, 2000));
        expect(historyEventsFor(events, 1602, 1603, null), [
          events[0],
          events[2],
        ]);
      },
    );
  });
}
