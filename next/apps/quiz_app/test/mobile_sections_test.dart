import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/belief_atlas.dart';
import 'package:quiz_app/body_atlas.dart';
import 'package:quiz_app/brand_atlas.dart';
import 'package:quiz_app/food_atlas.dart';
import 'package:quiz_app/knowledge_atlas.dart';
import 'package:quiz_app/music_learning.dart';
import 'package:quiz_app/organ_atlas.dart';
import 'package:quiz_app/periodic_table.dart';
import 'package:quiz_app/quizipedia.dart';
import 'package:quiz_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets(
    'global feedback stays in the title bar outside learning content',
    (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() async {
        await tester.pumpWidget(
          const ProviderScope(
            child: QuizApp(
              initialLocation: '/quizipedia',
              defaultLocale: Locale('ru'),
            ),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 250));
      });
      await tester.pumpAndSettle();
      // The home button sits in the title bar, clear of the cards below it.
      final feedback = tester.getRect(find.byTooltip('Отправить отзыв'));
      final title = tester.getRect(find.byType(AppBar).first);
      expect(feedback.top, greaterThanOrEqualTo(title.top));
      expect(feedback.bottom, lessThanOrEqualTo(title.bottom));
      expect(feedback.shortestSide, greaterThanOrEqualTo(40));
    },
  );
  final pages = <String, Widget Function()>{
    'index': () => const QuizipediaPage(),
    'food': () => const FoodAtlasPage(),
    'brands': () => const BrandAtlasPage(),
    'music': () => const MusicLearningPage(),
    'organs': () => const OrganAtlasPage(),
    'body': () => const BodyAtlasPage(),
    'greek': () => const BeliefAtlasPage(),
    'religions': () => const BeliefAtlasPage(initialSection: 'religions'),
    'history': () => const KnowledgeAtlasPage(section: 'history'),
    'works': () => const KnowledgeAtlasPage(section: 'works'),
    'people': () => const KnowledgeAtlasPage(section: 'people'),
    'periodic': () => const PeriodicTablePage(),
    'periodic-training': () => const ElementTrainingPage(seed: 1),
  };
  for (final entry in pages.entries) {
    testWidgets('${entry.key} fits a narrow phone with enlarged Russian text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 680);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ru'),
            supportedLocales: const [Locale('ru'), Locale('en')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            home: entry.value(),
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 250));
      });
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.takeException(), isNull);
      for (var i = 0; i < 3; i++) {
        final scrolls = find.byType(Scrollable).hitTestable();
        // The body diagram fills the phone screen and needs no scrolling.
        if (scrolls.evaluate().isEmpty) break;
        await tester.drag(scrolls.first, const Offset(0, -350));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
