import 'package:flutter/material.dart';

class LearningTopicPage extends StatelessWidget {
  const LearningTopicPage({
    super.key,
    required this.title,
    required this.theory,
    required this.practice,
    this.startInPractice = false,
  });

  final String title;
  final WidgetBuilder theory, practice;
  final bool startInPractice;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      top: false,
      child: LearningTopicTabs(
        theory: theory,
        practice: practice,
        startInPractice: startInPractice,
      ),
    ),
  );
}

class LearningTopicTabs extends StatelessWidget {
  const LearningTopicTabs({
    super.key,
    required this.theory,
    required this.practice,
    this.startInPractice = false,
  });

  final WidgetBuilder theory, practice;
  final bool startInPractice;

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return DefaultTabController(
      length: 2,
      initialIndex: startInPractice ? 1 : 0,
      child: Column(
        children: [
          Align(
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: TabBar(
                tabs: [
                  Tab(text: ru ? 'Теория' : 'Theory'),
                  Tab(text: ru ? 'Практика' : 'Practice'),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(child: _LearningPanes(builders: [theory, practice])),
        ],
      ),
    );
  }
}

class _LearningPanes extends StatefulWidget {
  const _LearningPanes({required this.builders});
  final List<WidgetBuilder> builders;

  @override
  State<_LearningPanes> createState() => _LearningPanesState();
}

class _LearningPanesState extends State<_LearningPanes> {
  final _visited = <int>{};

  @override
  Widget build(BuildContext context) {
    final tabs = DefaultTabController.of(context);
    return AnimatedBuilder(
      animation: tabs,
      builder: (context, _) {
        _visited.add(tabs.index);
        return IndexedStack(
          index: tabs.index,
          sizing: StackFit.expand,
          children: [
            for (var i = 0; i < widget.builders.length; i++)
              if (_visited.contains(i))
                TickerMode(
                  enabled: tabs.index == i,
                  child: ExcludeFocus(
                    excluding: tabs.index != i,
                    child: Builder(builder: widget.builders[i]),
                  ),
                )
              else
                const SizedBox.shrink(),
          ],
        );
      },
    );
  }
}
