import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/quizipedia.dart';

void main() {
  for (final training in [false, true]) {
    testWidgets(
      'organ atlas opens shipped data from ${training ? 'training' : 'explore'} menu',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.runAsync(() async {
          final bundle = _Bundle({
            for (final key in [
              'assets/quizipedia/catalog.json',
              'assets/quizipedia/organ_atlas.json',
            ])
              key: await rootBundle.loadString(key),
          });
          await tester.pumpWidget(
            MaterialApp(home: QuizipediaPage(bundle: bundle, simpleHome: true)),
          );
          await tester.pump();
          expect(find.byType(FutureBuilder<QuizipediaCatalog>), findsNothing);
        });
        await tester.pumpAndSettle();
        final hub = find.byKey(const Key('home-body-atlas'));
        await tester.ensureVisible(hub);
        await tester.tap(hub);
        await tester.pumpAndSettle();
        final entry = training
            ? find.byKey(const Key('practice-organs'))
            : find.text('Human organs and glands');
        await tester.ensureVisible(entry);
        await tester.tap(entry);
        await tester.pumpAndSettle();
        expect(find.text('Retry'), findsNothing);
        if (training) {
          expect(find.text('Check'), findsOneWidget);
        } else {
          expect(find.byKey(const Key('body-scene')), findsOneWidget);
          expect(find.byKey(const Key('body-search-action')), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('Quizipedia exposes a unified organ atlas', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        const MaterialApp(home: QuizipediaPage(simpleHome: true)),
      );
      await tester.pump();
      expect(find.byType(FutureBuilder<QuizipediaCatalog>), findsNothing);
    });
    await tester.pumpAndSettle();
    final hub = find.byKey(const Key('home-body-atlas'));
    await tester.ensureVisible(hub);
    await tester.tap(hub);
    await tester.pumpAndSettle();
    expect(find.text('Human organs and glands'), findsOneWidget);
    expect(find.text('Endocrine system'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

class _Bundle extends CachingAssetBundle {
  _Bundle(this.assets);
  final Map<String, String> assets;
  @override
  Future<String> loadString(String key, {bool cache = true}) =>
      SynchronousFuture(assets[key] ?? (throw FlutterError('Missing $key')));
  @override
  Future<ByteData> load(String key) =>
      throw UnsupportedError('Text assets only');
}
