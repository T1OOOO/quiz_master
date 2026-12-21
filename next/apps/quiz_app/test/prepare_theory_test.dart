import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';

List<Map<String, dynamic>> _materials(String quizId) => [
  for (final round
      in jsonDecode(
            File('assets/study/round-materials.json').readAsStringSync(),
          )['rounds']
          as List)
    if (round['quiz_id'] == quizId)
      ...(round['materials'] as List).cast<Map<String, dynamic>>(),
];

Future<void> _open(WidgetTester tester, String quizId) async {
  await tester.binding.setSurfaceSize(const Size(1000, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    ProviderScope(
      child: QuizApp(
        initialLocation: '/quiz/$quizId/prepare?read=1',
        defaultLocale: const Locale('ru'),
      ),
    ),
  );
}

/// Bundled JSON loads outside the fake animation clock.
Future<void> _waitFor(WidgetTester tester, Finder finder) async {
  for (var frame = 0; frame < 300 && finder.evaluate().isEmpty; frame++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 16));
  }
  expect(finder, findsWidgets);
}

Finder _asset(String name) => find.byWidgetPredicate((widget) {
  if (widget is! Image) return false;
  final image = widget.image;
  final provider = image is ResizeImage ? image.imageProvider : image;
  return provider is AssetImage && provider.assetName == name;
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The catalog is cached per bundle. Load it outside any test's fake-async
  // zone, or the second test would wait on a future owned by the first.
  setUpAll(() => loadQuizRoundMaterials(rootBundle));

  testWidgets('preparation theory shows every question article expanded', (
    tester,
  ) async {
    await _open(tester, 'tf-toys');
    await _waitFor(tester, find.byKey(const Key('prepare-lead-0')));

    final materials = _materials('tf-toys');
    expect(materials, hasLength(50));
    // Nothing is folded away: the article list has no expansion tiles.
    expect(
      find.ancestor(
        of: find.byKey(const Key('prepare-lead-1')),
        matching: find.byType(ExpansionTile),
      ),
      findsNothing,
    );
    for (final (i, item) in materials.indexed) {
      final reading = item['reading'] as Map<String, dynamic>;
      final card = find.byKey(ValueKey(i));
      Finder inCard(String text) =>
          find.descendant(of: card, matching: find.text(text));
      final lines = (item['explanation'] as String).split('\n');
      // The card leads with the fact; the question is the line under it.
      expect(
        tester.widget<Text>(find.byKey(Key('prepare-lead-$i'))).data,
        '${i + 1}. ${reading['title']}',
      );
      expect(inCard(lines.first), findsOneWidget, reason: '$i question');
      expect(inCard(lines[1]), findsOneWidget, reason: '$i answer');
      expect(inCard(reading['body'] as String), findsWidgets, reason: '$i');
      expect(inCard(reading['fact'] as String), findsOneWidget, reason: '$i');
      expect(
        find.descendant(of: card, matching: find.text('Источник')),
        reading['source'] == null ? findsNothing : findsOneWidget,
      );
    }
    expect(find.text('Дополнительный факт'), findsNWidgets(50));
    expect(find.byTooltip('Открыть статью'), findsNWidgets(50));

    // Each round opens with its chapter artwork.
    expect(find.text('Японское продолжение G1'), findsOneWidget);
    expect(find.text('Вопросы 1–20'), findsOneWidget);
    expect(find.text('Вопросы 21–50'), findsOneWidget);
    expect(_asset('assets/quizipedia/topic-robots-15.webp'), findsOneWidget);
    expect(_asset('assets/quizipedia/topic-robots-16.webp'), findsOneWidget);

    // The illustrated topic essay gives the wider context.
    await _waitFor(
      tester,
      find.text('Игрушка-трансформер как инженерная головоломка'),
    );
    expect(_asset('assets/study/essays/scene-d-5.webp'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Открыть статью').first);
    await tester.tap(find.byTooltip('Открыть статью').first);
    await tester.pumpAndSettle();
    expect(find.text('Вопрос 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('geography articles carry the flag of their country', (
    tester,
  ) async {
    await _open(tester, 'prep-capitals-europe');
    await _waitFor(tester, find.byKey(const Key('prepare-lead-0')));

    final materials = _materials('prep-capitals-europe');
    for (final (i, item) in materials.indexed) {
      final code = (item['reading']['country'] as String).toLowerCase();
      final flag = tester.widget<Image>(find.byKey(Key('prepare-flag-$i')));
      expect(
        (flag.image as AssetImage).assetName,
        'assets/quizipedia/flag-$code.png',
      );
      expect(File('assets/quizipedia/flag-$code.png').existsSync(), isTrue);
    }
    expect(tester.takeException(), isNull);
  });
}
