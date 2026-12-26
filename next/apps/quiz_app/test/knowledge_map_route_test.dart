import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiz_app/knowledge_map/knowledge_map_page.dart';
import 'package:quiz_app/quizipedia.dart';
import 'package:quiz_app/main.dart' as app;
import 'package:go_router/go_router.dart';
import 'package:quiz_app/main.dart';

void main() {
  testWidgets('Android opens the map from Quizipedia and returns home', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.pumpWidget(const ProviderScope(child: app.QuizApp()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('world-atlas-preview')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(KnowledgeMapPage), findsOneWidget);
    await tester.tap(find.byTooltip('На главную'));
    await tester.pumpAndSettle();
    expect(find.byType(QuizipediaPage), findsOneWidget);
    // Let the bounded map reads end after the page is gone.
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(seconds: 13));
    }
    debugDefaultTargetPlatformOverride = null;
  });

  test('atlas routes use their own shell outside the global navigation', () {
    final router = createRouter(initialLocation: '/atlas/map-preview');
    addTearDown(router.dispose);
    final shells = router.configuration.routes.whereType<ShellRoute>();
    Iterable<String> paths(ShellRoute shell) =>
        shell.routes.whereType<GoRoute>().map((route) => route.path);
    final atlas = shells.singleWhere(
      (shell) => paths(shell).contains('/atlas/map-preview'),
    );
    final main = shells.singleWhere(
      (shell) => paths(shell).contains('/quizipedia'),
    );
    expect(atlas, isNot(same(main)));
    expect(
      paths(atlas),
      unorderedEquals(['/atlas/map-preview', '/atlas/history-map']),
    );
  });
}
