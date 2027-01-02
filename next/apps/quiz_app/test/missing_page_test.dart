import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';

void main() {
  testWidgets('an unknown address offers a way back instead of an error', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: QuizApp(
          initialLocation: '/no-such-page',
          defaultLocale: Locale('ru'),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Такой страницы нет'), findsOneWidget);
    expect(find.textContaining('GoException'), findsNothing);
    expect(find.byKey(const Key('missing-page-home')), findsOneWidget);
  });
}
