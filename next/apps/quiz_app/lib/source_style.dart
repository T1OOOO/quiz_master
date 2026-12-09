part of 'main.dart';

class SourceScaffold extends ConsumerWidget {
  const SourceScaffold({
    super.key,
    required this.body,
    this.compact = false,
    this.backLocation,
    this.title,
    this.titleCover,
  });
  final Widget body;
  final bool compact;
  final String? backLocation, title, titleCover;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Stack(
      children: [
        Theme(
          data: Theme.of(context),
          child: Scaffold(
            drawer: Drawer(
              child: SafeArea(
                child: ListView(
                  children: [
                    const ListTile(
                      title: Text(
                        'Quiz Master',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const QmMiniArt(
                        'assets/quizipedia/home-quizzes.webp',
                        size: 28,
                        radius: 7,
                        fallbackIcon: Icons.home,
                      ),
                      title: Text(l10n.browseQuizzes),
                      onTap: () {
                        Navigator.pop(context);
                        context.go('/library');
                      },
                    ),
                    ListTile(
                      leading: const QmMiniArt(
                        'assets/categories/cat-atlas/literature.webp',
                        size: 28,
                        radius: 7,
                        fallbackIcon: Icons.menu_book_outlined,
                      ),
                      title: Text(l10n.studyLibrary),
                      onTap: () {
                        Navigator.pop(context);
                        context.go('/study');
                      },
                    ),
                    ListTile(
                      leading: const QmMiniArt(
                        'assets/quizipedia/home-earth.webp',
                        size: 28,
                        radius: 7,
                        fallbackIcon: Icons.public,
                      ),
                      title: Text(
                        Localizations.localeOf(context).languageCode == 'ru'
                            ? 'Квизипедия'
                            : 'Quizipedia',
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        context.go('/quizipedia');
                      },
                    ),
                    ListTile(
                      leading: const QmMiniArt(
                        'assets/categories/cat-atlas/history.webp',
                        size: 28,
                        radius: 7,
                        fallbackIcon: Icons.history,
                      ),
                      title: Text(l10n.history),
                      onTap: () {
                        Navigator.pop(context);
                        context.push('/history');
                      },
                    ),
                    ListTile(
                      leading: const QmMiniArt(
                        'assets/categories/cat-atlas/preparation.webp',
                        size: 28,
                        radius: 7,
                        fallbackIcon: Icons.tune_rounded,
                      ),
                      title: Text(
                        _atlasQuizLabel(
                          context,
                          'Session and settings',
                          'Сеанс и настройки',
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        context.push('/session');
                      },
                    ),
                    for (final locale in [
                      const Locale('ru'),
                      const Locale('en'),
                    ])
                      ListTile(
                        leading: const Icon(Icons.language),
                        title: Text(
                          locale.languageCode == 'ru'
                              ? l10n.russian
                              : l10n.english,
                        ),
                        onTap: () {
                          ref.read(localeProvider.notifier).select(locale);
                          Navigator.pop(context);
                        },
                      ),
                  ],
                ),
              ),
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1032),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          20,
                          compact ? 4 : 16,
                          20,
                          compact ? 4 : 12,
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              key: const Key('nav-back'),
                              tooltip: MaterialLocalizations.of(context)
                                  .backButtonTooltip,
                              onPressed: () {
                                if (context.canPop()) {
                                  context.pop();
                                  return;
                                }
                                if (backLocation != null) {
                                  context.go(backLocation!);
                                  return;
                                }
                                final uri = GoRouterState.of(context).uri;
                                final folder =
                                    uri.queryParameters['folder'] ?? '';
                                final parent = folder
                                    .split('/')
                                    .take(folder.split('/').length - 1)
                                    .join('/');
                                context.go(
                                  Uri(
                                    path: '/library',
                                    queryParameters: parent.isEmpty
                                        ? null
                                        : {'folder': parent},
                                  ).toString(),
                                );
                              },
                              icon: Icon(
                                Icons.arrow_back,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            IconButton(
                              key: const Key('nav-home'),
                              tooltip:
                                  Localizations.localeOf(context)
                                          .languageCode ==
                                      'ru'
                                  ? 'Домой'
                                  : 'Home',
                              onPressed: () => context.go('/quizipedia'),
                              icon: Icon(
                                Icons.home_outlined,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            if (titleCover case final asset?) ...[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(
                                  asset,
                                  key: const Key('quiz-cover'),
                                  width: 34,
                                  height: 34,
                                  fit: BoxFit.cover,
                                  cacheWidth: 90,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    title ?? 'Quizipedia',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        (compact
                                                ? Theme.of(context)
                                                      .textTheme
                                                      .titleMedium
                                                : Theme.of(context)
                                                      .textTheme
                                                      .titleLarge)
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                  ),
                                ],
                              ),
                            ),
                            Builder(
                              builder: (context) => IconButton(
                                tooltip: MaterialLocalizations.of(context)
                                    .openAppDrawerTooltip,
                                onPressed: () =>
                                    Scaffold.of(context).openDrawer(),
                                icon: Icon(
                                  Icons.menu,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: DefaultTextStyle.merge(
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      child: body,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SourceCover extends StatelessWidget {
  const _SourceCover({
    required this.imageKey,
    required this.asset,
    required this.title,
    this.subtitle,
  });

  final Key imageKey;
  final String asset, title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 560;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            border: Border.all(color: theme.colorScheme.outlineVariant),
            borderRadius: BorderRadius.circular(16),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: wide ? 20 : 14,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: wide
                              ? theme.textTheme.headlineSmall
                              : theme.textTheme.titleMedium,
                        ),
                        if (subtitle case final description?) ...[
                          const SizedBox(height: 4),
                          Text(
                            description,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                Image.asset(
                  asset,
                  key: imageKey,
                  width: wide ? min(320, constraints.maxWidth * .38) : 88,
                  height: wide ? 104 : 72,
                  fit: BoxFit.cover,
                  cacheWidth: wide ? 600 : 160,
                  excludeFromSemantics: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class SourceFolderCard extends StatelessWidget {
  const SourceFolderCard({
    super.key,
    required this.title,
    required this.category,
    required this.onTap,
    this.coverHeight = 112,
    this.coverAsset,
    this.summary,
  });
  final String title, category;
  final VoidCallback onTap;
  final double coverHeight;
  final String? coverAsset;
  final String? summary;
  @override
  Widget build(BuildContext context) {
    final compact = coverHeight < 112;
    final titleStyle = TextStyle(
      color: Theme.of(context).colorScheme.onSurface,
      fontSize: compact ? 14 : 16,
      height: 1.25,
      fontWeight: FontWeight.w600,
    );
    final titleText = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: titleStyle,
    );
    final meta = summary;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('folder-$title'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  coverAsset ?? categoryCoverAsset(category),
                  height: compact ? 44 : 58,
                  width: compact ? 40 : 54,
                  fit: BoxFit.cover,
                  cacheWidth: 176,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.auto_stories_outlined),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height:
                          MediaQuery.textScalerOf(context)
                              .scale(titleStyle.fontSize!) *
                          2.5,
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: titleText,
                      ),
                    ),
                    if (meta != null)
                      Text(
                        meta,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String categoryCoverAsset(String category) {
  if (catThemeCovers[category] case final cover?) return cover;
  switch (category.split('/').first) {
    case 'Искусство':
      return 'assets/categories/history-art-cover.webp';
    case 'Биология':
      return 'assets/quizipedia/home-anatomy.webp';
  }
  const topicCovers = {
    'География/Столицы': 'assets/categories/geography-capitals-cover.webp',
    'География/Флаги': 'assets/categories/geography-flags-cover.webp',
    'Мифология/Греция': 'assets/categories/mythology-greece-cover.webp',
    'История/Искусство': 'assets/categories/history-art-cover.webp',
  };
  for (final entry in topicCovers.entries) {
    if (category == entry.key || category.startsWith('${entry.key}/')) {
      return entry.value;
    }
  }
  final cover = switch (category.split('/').first) {
    'Гастрономия' => 'food',
    'Кино' => 'cinema',
    'Новый Год' => 'holiday',
    'Природа' => 'nature',
    'Психология' => 'psychology',
    'Филии' => 'philias',
    'Филология' || 'Литература' => 'philology',
    'География' => 'geography',
    'Музыка' => 'music',
    'История' => 'history',
    'Мифология' => 'mythology',
    _ => 'nature',
  };
  return 'assets/categories/$cover.jpg';
}
