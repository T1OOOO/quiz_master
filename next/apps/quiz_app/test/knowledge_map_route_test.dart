import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';
import 'package:quiz_app/knowledge_map/knowledge_map_page.dart';
import 'package:quiz_app/quizipedia.dart';
import 'package:quiz_app/main.dart' as app;
import 'package:go_router/go_router.dart';
import 'package:quiz_app/main.dart';

void main() {
  testWidgets('Android launches the map and its home button opens Quizipedia', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    app.main();
    await tester.pump();
    await tester.pump();
    expect(find.byType(KnowledgeMapPage), findsOneWidget);
    await tester.tap(find.byTooltip('На главную'));
    await tester.pumpAndSettle();
    expect(find.byType(QuizipediaPage), findsOneWidget);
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
