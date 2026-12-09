import 'package:flutter/material.dart';

import 'ui_theme.dart';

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
    final palette = QmPalette.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: startInPractice ? 1 : 0,
      child: Column(
        children: [
          Align(
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: palette.rim,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.rimBorder),
                  ),
                  padding: const EdgeInsets.all(3),
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.core,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: palette.coreBorder),
                    ),
                    padding: const EdgeInsets.all(3),
                    child: TabBar(
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: palette.action,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      dividerColor: Colors.transparent,
                      labelColor: palette.onAction,
                      unselectedLabelColor: palette.muted,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                      tabs: [
                        Tab(
                          height: 40,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const QmMiniArt(
                                'assets/categories/cat-atlas/literature.webp',
                                size: 20,
                                radius: 6,
                                fallbackIcon: Icons.menu_book_rounded,
                              ),
                              const SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  ru ? 'Теория' : 'Theory',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Tab(
                          height: 40,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const QmMiniArt(
                                'assets/quizipedia/home-quizzes.webp',
                                size: 20,
                                radius: 6,
                                fallbackIcon: Icons.play_arrow_rounded,
                              ),
                              const SizedBox(width: 7),
                              Flexible(
                                child: Text(
                                  ru ? 'Практика' : 'Practice',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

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
