import 'package:flutter/widgets.dart';

class QuizOutcomeScope extends InheritedWidget {
  const QuizOutcomeScope({super.key, required super.child, required this.save});
  final void Function(int, int) save;
  static void report(BuildContext context, int correct, int total) {
    if (total > 0 && correct >= 0 && correct <= total)
      context.getInheritedWidgetOfExactType<QuizOutcomeScope>()?.save(
        correct,
        total,
      );
  }

  @override
  bool updateShouldNotify(QuizOutcomeScope oldWidget) => false;
}
