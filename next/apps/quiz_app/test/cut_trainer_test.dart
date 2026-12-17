import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';

void main() {
  testWidgets('cut trainer switches between locating and naming a cut', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: buildCutTrainerForTest(kind: 'steaks', ru: true),
      ),
    );

    expect(find.text('Карта говядины'), findsOneWidget);
    await tester.tap(find.byKey(const Key('cut-region-rib')));
    await tester.pump();
    expect(find.text('Рибай'), findsOneWidget);

    final start = find.byKey(const Key('cut-trainer-start'));
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pump();
    expect(find.textContaining('Где находится'), findsOneWidget);
    final wrongOption = find.byKey(const Key('cut-option-chuck'));
    await tester.ensureVisible(wrongOption);
    await tester.tap(wrongOption);
    await tester.pump();
    expect(find.textContaining('Правильный ответ'), findsOneWidget);
    final next = find.byKey(const Key('cut-trainer-next'));
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pump();
    expect(find.textContaining('Что получают'), findsOneWidget);
  });
}
