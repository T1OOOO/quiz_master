import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/quizipedia.dart';

const country = QuizipediaFeature(
  id: 'test',
  nameRu: 'Тест',
  nameEn: 'Test',
  polygons: [
    [
      [
        QuizipediaPoint(.2, .2),
        QuizipediaPoint(.6, .2),
        QuizipediaPoint(.6, .8),
        QuizipediaPoint(.2, .8),
      ],
    ],
  ],
);

void main() {
  testWidgets('map fact labels are visible without changing the camera', (
    tester,
  ) async {
    final controller = TransformationController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizipediaWorldMap(
            features: const [country],
            controller: controller,
            selected: 'test',
            overlayLabels: const {'test': 'Capital: Example'},
            onSelect: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Capital: Example'), findsOneWidget);
    expect(controller.value, Matrix4.identity());
  });

  testWidgets('map selection uses the app color scheme', (tester) async {
    const scheme = ColorScheme.light(
      primaryContainer: Color(0xff123456),
      onPrimaryContainer: Color(0xfffedcba),
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorScheme: scheme),
        home: Scaffold(
          body: QuizipediaWorldMap(
            features: const [country],
            controller: TransformationController(),
            selected: 'test',
            onSelect: (_) {},
          ),
        ),
      ),
    );
    final label = tester.widget<Text>(
      find.byKey(const Key('map-selection-label')),
    );
    expect(label.style?.color, scheme.onPrimaryContainer);
    final material = tester.widget<Material>(
      find
          .ancestor(
            of: find.byKey(const Key('map-selection-label')),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(material.color, scheme.primaryContainer);
  });

  testWidgets(
    'selected capital label stays anchored to its capital, not flag',
    (tester) async {
      final controller = TransformationController();
      addTearDown(controller.dispose);
      const wideCountry = QuizipediaFeature(
        id: 'RU',
        nameRu: 'Россия',
        nameEn: 'Russia',
        polygons: [
          [
            [
              QuizipediaPoint(.1, .2),
              QuizipediaPoint(.9, .2),
              QuizipediaPoint(.9, .8),
              QuizipediaPoint(.1, .8),
            ],
          ],
        ],
      );
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 320,
              height: 180,
              child: QuizipediaWorldMap(
                features: const [wideCountry],
                controller: controller,
                selected: 'RU',
                showFlags: true,
                capitalPoints: const {'RU': Offset(.2, .5)},
                capitalLabels: const {'RU': 'Москва'},
                overlayLabels: const {'RU': 'Россия'},
                onSelect: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final dot = tester.getRect(
        find.byKey(const Key('map-selected-capital-dot')),
      );
      final label = tester.getRect(
        find.byKey(const Key('map-selected-capital-label')),
      );
      expect(
        (label.center.dx - dot.center.dx).abs(),
        lessThan(8),
        reason: 'The capital caption must remain beside its geographic dot.',
      );
      expect(controller.value, Matrix4.identity());
    },
  );

  Future<TransformationController> mount(WidgetTester tester) async {
    final controller = TransformationController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizipediaWorldMap(
            features: const [country],
            controller: controller,
            selected: 'test',
            onSelect: (_) {},
            showLabels: false,
          ),
        ),
      ),
    );
    return controller;
  }

  testWidgets('selected border stays thin at high zoom', (tester) async {
    final controller = await mount(tester);
    controller.value = Matrix4.diagonal3Values(8, 8, 1);
    await tester.pump();
    final finder = find.byKey(const Key('quizipedia-map'));
    final paint = tester.widget<CustomPaint>(finder);
    final size = tester.getSize(finder);
    final pixels = await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder)
        ..translate(60, 40)
        ..scale(8)
        ..translate(-size.width * .6, -size.height * .5);
      paint.painter!.paint(canvas, size);
      final picture = recorder.endRecording();
      final image = await picture.toImage(120, 80);
      final data = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      var dark = 0;
      for (var i = 0; i < data.lengthInBytes; i += 4) {
        if (data.getUint8(i) < 130 &&
            data.getUint8(i + 1) < 130 &&
            data.getUint8(i + 2) < 130) {
          dark++;
        }
      }
      image.dispose();
      picture.dispose();
      return dark;
    });
    expect(
      pixels,
      lessThanOrEqualTo(160),
      reason: 'A selected border must stay under two screen pixels.',
    );
  });

  testWidgets('compact map keeps every zoom control within its bounds', (
    tester,
  ) async {
    final controller = TransformationController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(
            width: 361,
            height: 180,
            child: QuizipediaWorldMap(
              features: const [country],
              controller: controller,
              onSelect: (_) {},
              showLabels: false,
            ),
          ),
        ),
      ),
    );
    final mapBounds = tester.getRect(find.byKey(const Key('quizipedia-map')));
    for (final tooltip in [
      'Zoom in',
      'Zoom out',
      'Reset view',
      'Show selected country',
    ]) {
      final bounds = tester.getRect(find.byTooltip(tooltip));
      expect(bounds.top, greaterThanOrEqualTo(mapBounds.top));
      expect(bounds.bottom, lessThanOrEqualTo(mapBounds.bottom));
      expect(bounds.left, greaterThanOrEqualTo(mapBounds.left));
      expect(bounds.right, lessThanOrEqualTo(mapBounds.right));
    }
  });

  testWidgets('double tap zooms around tapped point', (tester) async {
    final controller = await mount(tester);
    final at =
        tester.getCenter(find.byKey(const Key('quizipedia-map'))) +
        const Offset(-70, 0);
    final before = controller.toScene(at);
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 70));
    await tester.tapAt(at);
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1));
    expect((controller.toScene(at) - before).distance, lessThan(1));
  });

  testWidgets('a mobile tap selects the country under the finger', (
    tester,
  ) async {
    final controller = TransformationController();
    addTearDown(controller.dispose);
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 360,
            height: 240,
            child: QuizipediaWorldMap(
              features: const [country],
              controller: controller,
              onSelect: (id) => selected = id,
            ),
          ),
        ),
      ),
    );
    await tester.tapAt(
      tester.getCenter(find.byKey(const Key('quizipedia-map'))),
    );
    await tester.pump();
    expect(selected, 'test');
  });

  testWidgets('focus requests center a selected map object again', (
    tester,
  ) async {
    final controller = TransformationController();
    addTearDown(controller.dispose);
    const small = QuizipediaFeature(
      id: 'small',
      nameRu: 'Малый',
      nameEn: 'Small',
      polygons: [
        [
          [
            QuizipediaPoint(.2, .2),
            QuizipediaPoint(.22, .2),
            QuizipediaPoint(.22, .22),
            QuizipediaPoint(.2, .22),
          ],
        ],
      ],
    );
    Widget map(int request) => MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 360,
          height: 240,
          child: QuizipediaWorldMap(
            features: const [small],
            controller: controller,
            focusTarget: 'small',
            focusRequest: request,
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpWidget(map(0));
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1));
    controller.value = Matrix4.identity();
    await tester.pumpWidget(map(1));
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1));
  });

  testWidgets('zoom reaches small countries and reset returns world', (
    tester,
  ) async {
    final controller = await mount(tester);
    for (var i = 0; i < 12; i++) {
      await tester.tap(find.byTooltip('Zoom in'));
      await tester.pumpAndSettle();
    }
    expect(controller.value.getMaxScaleOnAxis(), 16);
    await tester.tap(find.byTooltip('Reset view'));
    await tester.pumpAndSettle();
    expect(controller.value, Matrix4.identity());
  });

  testWidgets('pinch scales around fingers without selecting a country', (
    tester,
  ) async {
    final controller = TransformationController();
    addTearDown(controller.dispose);
    var selections = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: QuizipediaWorldMap(
            features: const [country],
            controller: controller,
            onSelect: (_) => selections++,
          ),
        ),
      ),
    );
    final center = tester.getCenter(find.byKey(const Key('quizipedia-map')));
    final a = await tester.startGesture(
      center - const Offset(30, 0),
      pointer: 1,
    );
    final b = await tester.startGesture(
      center + const Offset(30, 0),
      pointer: 2,
    );
    await a.moveBy(const Offset(-20, 0));
    await b.moveBy(const Offset(20, 0));
    await tester.pump();
    await a.moveBy(const Offset(-30, 0));
    await b.moveBy(const Offset(30, 0));
    await tester.pump();
    await a.up();
    await b.up();
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1.5));
    expect(selections, 0);
  });

  testWidgets('keyboard zooms and pans the map after a tap focuses it', (
    tester,
  ) async {
    final controller = TransformationController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 320,
            height: 300,
            child: QuizipediaWorldMap(
              features: const [country],
              controller: controller,
              onSelect: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(InteractiveViewer));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.equal);
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), closeTo(1.5, .01));
    final before = controller.value.storage[12];
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(controller.value.storage[12], lessThan(before));
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(controller.value, Matrix4.identity());
  });
}
