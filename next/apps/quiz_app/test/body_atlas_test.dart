import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/body_atlas.dart';
import 'package:quiz_app/body_quiz.dart';
import 'package:quiz_app/body_scene_geometry.dart';
import 'package:quiz_app/organ_atlas.dart';

Future<void> _mount(
  WidgetTester tester, {
  Size size = const Size(375, 812),
  double textScale = 1,
  Locale locale = const Locale('en'),
  Set<BodyLayer> layers = const {BodyLayer.organs, BodyLayer.endocrine},
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.runAsync(() async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        supportedLocales: const [Locale('en'), Locale('ru')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: BodyAtlasPage(initialLayers: layers),
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 300));
  });
  await tester.pumpAndSettle();
  expect(find.byType(CircularProgressIndicator), findsNothing);
}

/// Screen position of a scene-space point inside the mounted body scene.
Offset _screen(WidgetTester tester, Offset scenePoint) {
  final rect = tester.getRect(find.byKey(const Key('body-scene')));
  final fit = (rect.width / bodySceneSize.width).clamp(
    0.0,
    rect.height / bodySceneSize.height,
  );
  final origin = Offset(
    (rect.width - bodySceneSize.width * fit) / 2,
    (rect.height - bodySceneSize.height * fit) / 2,
  );
  return rect.topLeft + origin + scenePoint * fit;
}

void main() {
  testWidgets('embedded anatomy quiz leaves its host app bar intact', (
    tester,
  ) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        const MaterialApp(
          home: BodyQuizPage(layer: BodyLayer.organs, embedded: true),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.byKey(const Key('body-quiz-prompt')), findsOneWidget);
  });

  for (final layer in [BodyLayer.organs, BodyLayer.skeleton]) {
    testWidgets('anatomy quiz grades every unlabelled structure in $layer', (
      tester,
    ) async {
      final atlas = await tester.runAsync(loadOrganAtlas);
      await tester.runAsync(() async {
        await tester.pumpWidget(MaterialApp(home: BodyQuizPage(layer: layer)));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pumpAndSettle();
      for (var i = 0; i < 6; i++) {
        final prompt = tester
            .widget<Text>(find.byKey(const Key('body-quiz-prompt')))
            .data!;
        final target = atlas!.organs.firstWhere(
          (organ) => prompt == 'Find on the diagram: ${organ.nameEn}',
        );
        expect(tester.widget<BodyScene>(find.byType(BodyScene)).names, isEmpty);
        await tester.tapAt(
          _screen(tester, bodyStructureById[target.id]!.anchor),
        );
        await tester.pumpAndSettle();
        expect(find.text('Correct'), findsOneWidget, reason: target.id);
        expect(
          tester.widget<BodyScene>(find.byType(BodyScene)).selectedId,
          target.id,
        );
        await tester.tap(find.text('Next'));
        await tester.pumpAndSettle();
      }
      expect(find.text('6 / 6'), findsOneWidget);
    });
  }

  test('every drawn structure has a card in the shipped atlases', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final organs =
        jsonDecode(
              await rootBundle.loadString('assets/quizipedia/organ_atlas.json'),
            )['organs']
            as List;
    final vessels =
        jsonDecode(
              await rootBundle.loadString(
                'assets/quizipedia/vascular_atlas.json',
              ),
            )['organs']
            as List;
    final ids = {
      for (final row in [...organs, ...vessels]) (row as Map)['id'] as String,
    };
    for (final structure in bodyStructures) {
      expect(ids, contains(structure.id), reason: structure.id);
      expect(structure.bounds.isEmpty, isFalse, reason: structure.id);
      expect(
        (Offset.zero & bodySceneSize).inflate(1).contains(structure.anchor),
        isTrue,
        reason: structure.id,
      );
    }
    expect(
      bodyStructures.map((s) => s.id).toSet().length,
      bodyStructures.length,
    );
  });

  testWidgets('a single tap selects an organ at once and opens its card', (
    tester,
  ) async {
    await _mount(tester);
    final heart = bodyStructureById['heart']!;
    await tester.tapAt(_screen(tester, heart.anchor));
    // No double-tap delay: the card is there on the very next frame.
    await tester.pump();
    expect(find.byKey(const Key('body-sheet')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('body-panel-title'))).data,
      'Heart',
    );
    await tester.pumpAndSettle();
    // Closing clears the selection.
    await tester.tap(find.byKey(const Key('body-panel-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('body-sheet')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small glands win over the organ behind them', (tester) async {
    await _mount(tester);
    await tester.tapAt(_screen(tester, bodyStructureById['adrenals']!.anchor));
    await tester.pumpAndSettle();
    expect(find.text('Adrenal glands'), findsWidgets);
    await tester.tapAt(_screen(tester, bodyStructureById['pituitary']!.anchor));
    await tester.pumpAndSettle();
    expect(find.text('Pituitary gland'), findsWidgets);
  });

  testWidgets('layers toggle and a vessel is selectable over the heart', (
    tester,
  ) async {
    await _mount(tester, layers: const {BodyLayer.organs});
    final aorta = bodyStructureById['aorta']!;
    // Hidden layer: the tap lands on the heart underneath.
    await tester.tapAt(_screen(tester, const Offset(232, 262)));
    await tester.pumpAndSettle();
    expect(find.text('Heart'), findsWidgets);
    final layers = find.byKey(const Key('body-layers'));
    expect(layers.hitTestable(), findsOneWidget);
    await tester.tap(layers);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('body-layer-vascular')));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    await tester.tapAt(_screen(tester, aorta.anchor));
    await tester.pumpAndSettle();
    expect(find.text('Aorta'), findsWidgets);
    await tester.tap(layers);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('body-layer-organs')));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(BottomSheet))).pop();
    await tester.pumpAndSettle();
    await tester.tapAt(_screen(tester, bodyStructureById['liver']!.anchor));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('body-sheet')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('double tap zooms in and arrow keys step through structures', (
    tester,
  ) async {
    await _mount(tester, layers: const {BodyLayer.skeleton});
    final scene = find.byKey(const Key('body-scene'));
    final viewer = tester.widget<InteractiveViewer>(scene);
    final controller = viewer.transformationController!;
    expect(controller.value.getMaxScaleOnAxis(), 1);
    final at = _screen(tester, const Offset(200, 300));
    await tester.tapAt(at);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(at);
    await tester.pumpAndSettle();
    expect(controller.value.getMaxScaleOnAxis(), closeTo(2, .01));
    // The first tap selected a bone group; Escape clears it, then arrows
    // walk the visible structures from the top of the body.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('body-sheet')), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Skull'), findsWidgets);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Skull'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('body-sheet')), findsNothing);
  });

  test('anatomical outlines and details remain aligned with selection', () {
    final kidney = bodyStructureById['kidneys']!;
    const hilum = Offset(135, 450);
    expect(kidney.bounds.contains(hilum), isTrue);
    expect(kidney.hitScore(hilum, 0), isNull);
    expect(kidney.hitScore(hilum, 8), greaterThan(0));
    expect(kidney.hitScore(kidney.anchor, 0), 0);
    for (final id in bodySurfaceDetails.keys) {
      final structure = bodyStructureById[id]!;
      expect(
        structure.bounds.overlaps(bodySurfaceDetails[id]!.getBounds()),
        isTrue,
      );
    }
  });

  testWidgets('a pinch takes over an in-progress camera move', (tester) async {
    await _mount(tester);
    final scene = find.byKey(const Key('body-scene'));
    final camera = tester
        .widget<InteractiveViewer>(scene)
        .transformationController!;
    await tester.tap(find.byKey(const Key('body-zoom-in')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final before = camera.value.getMaxScaleOnAxis();
    final center = tester.getRect(scene).center;
    final left = await tester.startGesture(
      center - const Offset(24, 0),
      pointer: 21,
    );
    final right = await tester.startGesture(
      center + const Offset(24, 0),
      pointer: 22,
    );
    await left.moveBy(const Offset(-20, 0));
    await right.moveBy(const Offset(20, 0));
    await left.moveBy(const Offset(-16, 0));
    await right.moveBy(const Offset(16, 0));
    await tester.pump();
    final duringPinch = camera.value.clone();
    expect(duringPinch.getMaxScaleOnAxis(), greaterThan(before));
    await tester.pump(const Duration(milliseconds: 300));
    expect(camera.value.storage, orderedEquals(duringPinch.storage));
    await left.up();
    await right.up();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('zoom out keeps a selected organ above its card', (tester) async {
    await _mount(tester);
    final scene = find.byKey(const Key('body-scene'));
    final ovaries = bodyStructureById['ovaries']!;
    await tester.tapAt(_screen(tester, ovaries.anchor));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('body-sheet')), findsOneWidget);
    tester.state<BodySceneState>(find.byType(BodyScene)).focusOn('ovaries');
    await tester.pumpAndSettle();
    final camera = tester
        .widget<InteractiveViewer>(scene)
        .transformationController!;
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const Key('body-zoom-out')));
      await tester.pumpAndSettle();
    }
    expect(camera.value.getMaxScaleOnAxis(), 1);
    final rect = tester.getRect(scene);
    final anchor = MatrixUtils.transformPoint(
      camera.value,
      _screen(tester, ovaries.anchor) - rect.topLeft,
    );
    expect(anchor.dy, lessThan(rect.height * .58));
    await tester.tap(find.byKey(const Key('body-fit')));
    await tester.pumpAndSettle();
    expect(camera.value.isIdentity(), isTrue);
    expect(find.byKey(const Key('body-sheet')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('search focuses the camera on the result', (tester) async {
    await _mount(tester, locale: const Locale('ru'));
    await tester.tap(find.byKey(const Key('body-search-action')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('body-search')), 'щитов');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('body-result-thyroid')));
    await tester.pumpAndSettle();
    final controller = tester
        .widget<InteractiveViewer>(find.byKey(const Key('body-scene')))
        .transformationController!;
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1.5));
    expect(find.text('Щитовидная железа'), findsWidgets);
    expect(find.byKey(const Key('body-practice')), findsOneWidget);
    // Catalogue-only entries still open a card.
    await tester.tap(find.byKey(const Key('body-search-action')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('body-search')), 'кожа');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('body-result-skin')));
    await tester.pumpAndSettle();
    expect(find.text('Кожа'), findsWidgets);
    final show = tester.widget<OutlinedButton>(
      find.byKey(const Key('body-show-on-scene')),
    );
    expect(show.onPressed, isNull);
  });

  testWidgets('structures are exposed to screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await _mount(tester);
    expect(find.semantics.byLabel('Heart'), findsOne);
    expect(find.semantics.byLabel('Liver'), findsOne);
    handle.dispose();
  });

  testWidgets('wide screens put the card beside the scene', (tester) async {
    await _mount(tester, size: const Size(1100, 760));
    expect(find.byKey(const Key('body-search')), findsOneWidget);
    await tester.tapAt(_screen(tester, bodyStructureById['liver']!.anchor));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('body-sheet')), findsNothing);
    final panel = tester.getRect(find.byKey(const Key('body-panel')));
    final scene = tester.getRect(find.byKey(const Key('body-scene')));
    expect(panel.left, greaterThanOrEqualTo(scene.right));
    expect(find.text('Liver'), findsWidgets);
  });

  testWidgets('wide contents focuses and visibly selects a chosen structure', (
    tester,
  ) async {
    await _mount(
      tester,
      size: const Size(1100, 760),
      locale: const Locale('ru'),
    );
    final row = find.byKey(const Key('body-contents-heart'));
    await tester.scrollUntilVisible(
      row,
      220,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('body-contents')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(row, findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('body-panel-title')), findsOneWidget);
    expect(find.text('Сердце'), findsWidgets);
    expect(
      tester
          .widget<InteractiveViewer>(find.byKey(const Key('body-scene')))
          .transformationController!
          .value
          .getMaxScaleOnAxis(),
      greaterThan(1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a resized viewport keeps the focused structure in view', (
    tester,
  ) async {
    await _mount(tester, size: const Size(1100, 760));
    tester.state<BodySceneState>(find.byType(BodyScene)).focusOn('heart');
    await tester.pumpAndSettle();
    tester.view.physicalSize = const Size(375, 812);
    await tester.pumpAndSettle();
    final scene = tester.getRect(find.byKey(const Key('body-scene')));
    final controller = tester
        .widget<InteractiveViewer>(find.byKey(const Key('body-scene')))
        .transformationController!;
    expect(controller.value.getMaxScaleOnAxis(), greaterThan(1.5));
    // The heart's screen position is derived from the new fit and camera.
    final heart = MatrixUtils.transformPoint(
      controller.value,
      _screen(tester, bodyStructureById['heart']!.anchor) - scene.topLeft,
    );
    expect(scene.contains(scene.topLeft + heart), isTrue);
  });

  testWidgets('fits a narrow phone with enlarged Russian text', (tester) async {
    await _mount(
      tester,
      size: const Size(320, 680),
      textScale: 1.5,
      locale: const Locale('ru'),
    );
    expect(tester.takeException(), isNull);
    await tester.tapAt(_screen(tester, bodyStructureById['lungs']!.anchor));
    await tester.pumpAndSettle();
    expect(find.text('Лёгкие'), findsWidgets);
    await tester.tap(find.byKey(const Key('body-zoom-in')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
