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

    expect(find.byKey(const Key('topic-cover-world-dishes')), findsOneWidget);
    expect(find.byKey(const Key('topic-audio-preview')), findsOneWidget);
    expect(find.byType(AudioExcerptPlayer), findsOneWidget);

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
}
