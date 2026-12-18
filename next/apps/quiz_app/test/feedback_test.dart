import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quiz_app/main.dart';
import 'package:quiz_app/quizipedia.dart';
import 'package:quiz_app/country_learning.dart';

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

class _CountryAssets extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      File(key).readAsStringSync();
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(File(key).readAsBytesSync());
}

void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('map footer stays clear of feedback at ${scale}x text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(361, 738);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(right: 24, bottom: 24);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      late QuizipediaCatalog catalog;
      await tester.runAsync(() async {
        catalog = QuizipediaCatalog.fromJson(
          jsonDecode(
            await rootBundle.loadString('assets/quizipedia/catalog.json'),
          ) as Map<String, dynamic>,
        );
      });
      await tester.pumpWidget(
        const ProviderScope(
          child: QuizApp(
            initialLocation: '/study',
            defaultLocale: Locale('ru'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 400));
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).last,
      );
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) =>
              CountryAtlasPage(catalog: catalog, bundle: _CountryAssets()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(QuizipediaWorldMap), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 400));
      const name = 'Французские Южные и Антарктические территории';
      await tester.enterText(find.byType(TextField), name);
      await tester.pump();
      await tester.tap(find.widgetWithText(ActionChip, name));
      await tester.pump(const Duration(milliseconds: 400));
      final footerName = find.descendant(
        of: find.byKey(const Key('country-selected-details')),
        matching: find.text(name),
      );
      await tester.ensureVisible(footerName);
      await tester.pump(const Duration(milliseconds: 400));
      final feedback = find.byType(FloatingActionButton);
      expect(feedback, findsOneWidget);
      expect(
        tester.getRect(footerName).overlaps(tester.getRect(feedback)),
        isFalse,
        reason: 'The selected country must remain readable beside feedback.',
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('global feedback button is available on the library route', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [discoveryCatalogProvider.overrideWith((ref) async => [])],
        child: const QuizApp(
          initialLocation: '/library',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Send feedback'), findsOneWidget);
    // Root-builder overlays can trigger Web focus traversal before layout.
    expect(
      tester
          .element(find.byTooltip('Send feedback'))
          .findAncestorWidgetOfExactType<Navigator>(),
      isNotNull,
    );
    await tester.tap(find.byTooltip('Send feedback'));
    // Exercise the bounded screenshot timeout in the test clock.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Feedback'), findsOneWidget);
    expect(
      tester.widget<AlertDialog>(find.byType(AlertDialog)).scrollable,
      isTrue,
    );
    expect(find.byType(CheckboxListTile), findsNothing);
    expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Send'))
          .onPressed,
      isNull,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byTooltip('Close'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Feedback'), findsNothing);
  });

  testWidgets('operator page has no feedback capture button', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: QuizApp(
          initialLocation: '/feedback',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Send feedback'), findsNothing);
    expect(find.text('Operator token'), findsOneWidget);
  });

  for (final route in ['/atlas/map-preview', '/atlas/history-map']) {
    testWidgets('feedback opens on the full-screen $route route', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        ProviderScope(
          child: QuizApp(
            initialLocation: route,
            defaultLocale: const Locale('en'),
          ),
        ),
      );
      final feedback = find.byTooltip('Send feedback');
      expect(feedback.hitTestable(), findsOneWidget);
      await tester.tap(feedback);
      await tester.pump(const Duration(seconds: 3));
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Feedback'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(Image),
        ),
        findsNothing,
      );
      expect(find.byType(NavigationBar), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byTooltip('Close'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Feedback'), findsNothing);
      await tester.tap(find.byTooltip('Home'));
      await tester.pump(const Duration(milliseconds: 300));
      final router = GoRouter.of(
        tester.element(find.byTooltip('Send feedback')),
      );
      expect(router.routeInformationProvider.value.uri.path, '/quizipedia');
      // The map asset loader owns up to three 12 s attempts. Flush the
      // fake clock after leaving the page so no retry crosses test cases.
      await tester.pumpWidget(const SizedBox.shrink());
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(seconds: 13));
        await tester.pump(const Duration(seconds: 2));
      }
    });
  }

  testWidgets('atlas feedback records the active map without a URL query', (
    tester,
  ) async {
    final api = _RetryFeedbackApi();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [quizApiProvider.overrideWithValue(api)],
        child: const QuizApp(
          initialLocation: '/atlas/history-map?year=1800&country=private',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Send feedback'));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.enterText(find.byType(TextField).last, 'Map feedback');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pump();
    final payload = api.payloads.single;
    expect((payload['context'] as Map)['route'], '/atlas/history-map');
    expect(
      payload['item_ids'],
      containsAll(['atlas:history', 'projection:2d', 'year:1800']),
    );
    expect(payload.toString(), isNot(contains('private')));
  });

  testWidgets('failed send keeps text and reuses request id on retry', (
    tester,
  ) async {
    final api = _RetryFeedbackApi();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quizApiProvider.overrideWithValue(api),
          discoveryCatalogProvider.overrideWith((ref) async => []),
        ],
        child: const QuizApp(
          initialLocation: '/library?secret=hidden',
          defaultLocale: Locale('en'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Send feedback'));
    // Exercise the bounded screenshot timeout in the test clock.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    final field = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(field, 'A question has a typo');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not send'), findsOneWidget);
    expect(
      tester.widget<TextField>(field).controller!.text,
      'A question has a typo',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Send'));
    await tester.pumpAndSettle();
    expect(api.payloads.length, 2);
    expect(api.payloads[0]['request_id'], api.payloads[1]['request_id']);
    expect((api.payloads[0]['context'] as Map)['route'], '/library');
    expect(api.payloads[0]['type'], 'ui');
    expect(api.payloads[0].containsKey('screenshot'), isFalse);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Thank you for your feedback'), findsOneWidget);
  });

  test('web API client defaults to current origin instead of loopback', () {
    expect(
      resolveQuizApiBaseUri(
        configured: '',
        isWeb: true,
        base: Uri.parse('https://quiz.kotopedia.org/quizipedia'),
      ),
      Uri.parse('https://quiz.kotopedia.org'),
    );
    expect(
      resolveQuizApiBaseUri(
        configured: 'https://api.example.org',
        isWeb: true,
        base: Uri.parse('https://quiz.kotopedia.org/quizipedia'),
      ),
      Uri.parse('https://api.example.org'),
    );
  });
}

class _RetryFeedbackApi extends QuizApiClient {
  _RetryFeedbackApi() : super(baseUri: Uri.parse('http://127.0.0.1:8080'));
  final payloads = <Map<String, Object>>[];
  @override
  Future<void> submitReport(Map<String, Object> payload) async {
    payloads.add(Map.of(payload));
    if (payloads.length == 1) {
      throw const ApiClientException('network', retryable: true);
    }
  }
}
