import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/picture_quiz.dart';
import 'package:quiz_app/topic_collections.dart';

void main() {
  testWidgets('topic directory exposes supported visual and audio media', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(locale: Locale('ru'), home: TopicCollections()),
    );

    expect(find.byKey(const Key('topic-audio-preview')), findsOneWidget);
    expect(find.byType(AudioExcerptPlayer), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('topic-cover-world-dishes')),
      240,
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('topic-cover-rare-plants')),
      240,
    );
    expect(find.byKey(const Key('topic-cover-rare-plants')), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('topic-cover-paintings')),
      240,
    );
    expect(find.byKey(const Key('topic-cover-paintings')), findsOneWidget);
  });

  testWidgets('leaving the top-level collection disposes its audio player', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigator, home: const TopicCollections()),
    );
    expect(find.byType(AudioExcerptPlayer), findsOneWidget);

    navigator.currentState!.push<void>(
      MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Topic'))),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AudioExcerptPlayer, skipOffstage: false), findsNothing);

    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(find.byType(AudioExcerptPlayer), findsOneWidget);
  });
}
