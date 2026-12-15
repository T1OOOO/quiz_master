import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/web_update.dart';

void main() {
  testWidgets('keeps the current screen visible while no update is offered', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: WebUpdateGate(buildId: 'test-build', child: Text('Current quiz')),
      ),
    );

    expect(find.text('Current quiz'), findsOneWidget);
    expect(find.text('Обновить'), findsNothing);
    expect(find.text('Update'), findsNothing);
  });
  testWidgets('update appears above the current round until explicit refresh', (
    tester,
  ) async {
    var taps = 0;
    Future<void> show(String id) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const Scaffold(body: Text('Round 7')),
          builder: (_, child) => WebUpdateGate(
            key: ValueKey(id),
            buildId: 'old',
            fetchBuildId: () async => id,
            reload: () async {
              taps++;
            },
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    await show('new');
    expect(find.text('Round 7'), findsOneWidget);
    expect(
      tester.getBottomLeft(find.text('Update')).dy,
      lessThan(tester.getTopLeft(find.text('Round 7')).dy),
    );
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byIcon(Icons.close), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(minutes: 2));
    expect(find.text('Update'), findsOneWidget);
    expect(taps, 0);
    await show('newer');
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(taps, 1);
    await tester.pumpWidget(const SizedBox());
  });
}
