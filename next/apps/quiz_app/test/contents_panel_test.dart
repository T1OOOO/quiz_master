import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/contents_layout.dart';

void main() {
  Widget subject({Widget? detailPane}) => MaterialApp(
        home: ContentsLayout(
          title: 'Contents',
          body: const ColoredBox(color: Colors.white),
          entries: (_) => const Text('TOC'),
          detailPane: detailPane,
        ),
      );

  testWidgets('wide contents panel can be collapsed and reopened', (tester) async {
    await tester.pumpWidget(subject());
    await tester.binding.setSurfaceSize(const Size(900, 700));
    await tester.pump();
    expect(find.byKey(const Key('contents-side')), findsOneWidget);
    await tester.tap(find.byKey(const Key('contents-collapse')));
    await tester.pump();
    expect(find.byKey(const Key('contents-reopen')), findsOneWidget);
    await tester.tap(find.byKey(const Key('contents-reopen')));
    await tester.pump();
    expect(find.byKey(const Key('contents-side')), findsOneWidget);
  });

  testWidgets('detail pane replaces TOC on wide screens', (tester) async {
    await tester.pumpWidget(subject(detailPane: const Text('Details')));
    await tester.binding.setSurfaceSize(const Size(900, 700));
    await tester.pump();
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('TOC'), findsNothing);
  });
}
