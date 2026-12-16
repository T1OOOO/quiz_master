import 'package:flutter/material.dart';

import 'topic_essay.dart';

class LearningTopicPage extends StatelessWidget {
  const LearningTopicPage({
    super.key,
    required this.title,
    this.article,
    required this.theory,
    required this.practice,
    this.startInPractice = false,
  });

  final String title;
  final String? article;
  final WidgetBuilder theory, practice;
  final bool startInPractice;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      top: false,
      child: LearningTopicTabs(
        article: article,
        theory: theory,
        practice: practice,
        startInPractice: startInPractice,
      ),
    ),
  );
}

class LearningTopicTabs extends StatelessWidget {
  const LearningTopicTabs({
    this.article,
    super.key,
    required this.theory,
    required this.practice,
    this.startInPractice = false,
  });

  final WidgetBuilder theory, practice;
  final bool startInPractice;

  final String? article;
  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return DefaultTabController(
      length: ru && article != null ? 3 : 2,
      initialIndex: startInPractice ? (ru && article != null ? 2 : 1) : 0,
      child: Column(
        children: [
          Align(
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TabBar(
                    labelPadding: const EdgeInsets.symmetric(horizontal: 3),
                    indicatorSize: TabBarIndicatorSize.tab,
                    indicator: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    dividerColor: Colors.transparent,
                    labelColor: Theme.of(context).colorScheme.onPrimary,
                    tabs: [
                      Tab(text: ru ? 'Теория' : 'Theory'),
                      if (ru && article != null)
                        const Tab(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Справочник'),
                          ),
                        ),
                      Tab(text: ru ? 'Практика' : 'Practice'),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: _LearningPanes(
              builders: [
                if (ru && article != null)
                  (_) => TopicEssay(article!, page: true),
                theory,
                practice,
              ],
            ),
          ),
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
