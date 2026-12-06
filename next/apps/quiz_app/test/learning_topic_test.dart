import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/learning_topic.dart';

void main() {
  testWidgets('theory opens first and visiting it preserves the practice', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LearningTopicPage(
          title: 'Paintings',
          theory: (_) => const Center(child: Text('About the paintings')),
          practice: (_) => TextButton(
            onPressed: () {},
            child: const TextField(key: Key('practice-progress')),
          ),
        ),
      ),
    );
    expect(find.text('About the paintings'), findsOneWidget);
    expect(
      find.byKey(const Key('practice-progress'), skipOffstage: false),
      findsNothing,
    );
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    final field = find.byKey(const Key('practice-progress'));
    await tester.enterText(field, 'Answer in progress');
    await tester.tap(find.text('Theory'));
    await tester.pumpAndSettle();
    expect(find.text('About the paintings'), findsOneWidget);
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Answer in progress'), findsOneWidget);
  });
}
