import 'package:flutter/material.dart';

import 'glass.dart';
import 'topic_essay.dart';
import 'ui_text.dart';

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
          LessonNavigation(reference: ru && article != null),
          const SizedBox(height: 8),
          Expanded(
            child: _LearningPanes(
              builders: [
                theory,
                if (ru && article != null)
                  (_) => TopicEssay(article!, page: true),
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

class LessonNavigation extends StatelessWidget {
  const LessonNavigation({super.key, required this.reference, this.onTap});
  final bool reference;
  final ValueChanged<int>? onTap;
  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final colors = Theme.of(context).colorScheme;
    Tab tab(String label, IconData icon, String id) => Tab(
      key: Key(id),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (MediaQuery.sizeOf(context).width >= 410 || !reference) ...[
              Icon(icon, size: 19),
              const SizedBox(width: 7),
            ],
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
    return Material(
      color: Glass.of(context).core,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: TabBar(
            onTap: onTap,
            labelPadding: const EdgeInsets.symmetric(horizontal: 6),
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: colors.primary,
            indicatorWeight: 3,
            labelColor: colors.primary,
            unselectedLabelColor: colors.onSurfaceVariant,
            dividerColor: colors.outlineVariant.withValues(alpha: .38),
            tabs: [
              tab(
                ru ? 'Теория' : 'Theory'.tr,
                Icons.menu_book_rounded,
                'fact-lesson',
              ),
              if (reference)
                tab(
                  ru ? 'Обзор' : 'Overview'.tr,
                  Icons.library_books_outlined,
                  'fact-reference',
                ),
              tab(
                ru ? 'Практика' : 'Practice'.tr,
                Icons.quiz_outlined,
                'fact-practice',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
