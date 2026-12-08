part of 'main.dart';

typedef _GameLink = ({
  String title,
  String topic,
  String path,
  String keywords,
});

const _specialGames = [
  ('elements', 'Наука', 'Найди элемент в таблице', 'Find the chemical element'),
  (
    'name-element',
    'Наука',
    'Назови выделенный элемент',
    'Name the highlighted element',
  ),
  ('films', 'Кино', 'Фильмы и афиши', 'Films and posters'),
  ('actors', 'Кино', 'Актёры и роли', 'Actors and roles'),
  ('hits', 'Музыка', 'Хиты с 1960-х', 'Popular songs since the 1960s'),
  ('organs', 'Биология', 'Найди орган', 'Find the organ'),
  ('bones', 'Биология', 'Найди кости', 'Find the bones'),
];

bool _validGameId(String id) =>
    _specialGames.any((g) => g.$1 == id) ||
    PictureQuizPage.games(false).any((g) => g.id == id) ||
    id.startsWith('fact-') && factPracticeSections.containsKey(id.substring(5));

String _factTopic(String scope) => switch (scope) {
  'vascular' || 'organs' || 'endocrine' => 'Биология',
  'animals' => 'Природа',
  'countries' || 'landmarks' => 'География',
  'food' => 'Гастрономия',
  'sky' => 'Наука',
  'music' => 'Музыка',
  'works' => 'Искусство',
  'people' => 'Люди',
  'greek' => 'Мифология',
  'brands' => 'Техника',
  _ => 'История',
};

Widget? _directGame(BuildContext context, String id) {
  return switch (id) {
    'elements' => const ElementTrainingPage(),
    'name-element' => const ElementTrainingPage(
      initialMode: ElementTrainingMode.name,
    ),
    _
        when id.startsWith('fact-') &&
            factPracticeSections.containsKey(id.substring(5)) =>
      FactPracticePage(scope: id.substring(5), startImmediately: true),
    'films' || 'actors' => ScreenCatalogPage(
      actors: id == 'actors',
      startInPractice: true,
    ),
    'hits' => const _PopularMusicPage(startInPractice: true),
    'organs' || 'bones' =>
      supportsAnatomy3D
          ? OrganAtlasPage(
              startIn3D: true,
              practice3D: id == 'organs'
                  ? AnatomyPractice.organs
                  : AnatomyPractice.skeleton,
            )
          : BodyQuizPage(
              layer: id == 'organs' ? BodyLayer.organs : BodyLayer.skeleton,
            ),
    _ => PictureQuizPage.play(context, id),
  };
}

class _PlayHome extends ConsumerStatefulWidget {
  const _PlayHome({super.key, this.topic});
  final String? topic;
  @override
  ConsumerState<_PlayHome> createState() => _PlayHomeState();
}

class _PlayHomeState extends ConsumerState<_PlayHome> {
  final _search = TextEditingController();
  String _query = '';
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    String t(String russian, String english) => ru ? russian : english;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final packs = ref.watch(discoveryCatalogProvider);
    final modules = ref.watch(studyModulesProvider);
    final games = <_GameLink>[
      for (final item in PictureQuizPage.games(ru))
        (
          title: item.title,
          topic: item.topic,
          path: '/play/${item.id}',
          keywords: item.id == 'childhoodPhotos'
              ? 'в детстве и взрослыми знаменитости childhood'
              : '',
        ),
      for (final (id, category, russian, english) in _specialGames)
        (
          title: t(russian, english),
          topic: category,
          path: '/play/$id',
          keywords: '',
        ),
      for (final entry in factPracticeSections.entries)
        (
          title: t('Факты: ${entry.value.$1}', 'Facts: ${entry.value.$2}'),
          topic: _factTopic(entry.key),
          path: '/play/fact-${entry.key}',
          keywords: '',
        ),
      for (final (mode, russian, english) in [
        ('find', 'Найди страну на карте', 'Find a country on the map'),
        ('outline', 'Угадай страну по контуру', 'Name the outlined country'),
      ])
        (
          title: t(russian, english),
          topic: 'География',
          path: '/atlas/map-preview?practice=$mode',
          keywords: 'атлас atlas',
        ),
      for (final pack in packs.value ?? const <CatalogPack>[])
        if (pack.questions >= 20)
          (
            title: pack.title,
            topic: pack.category.split('/').first,
            path: _quizLocation(
              playableQuizId(pack.id),
              null,
              null,
              play: true,
            ),
            keywords: pack.searchableText,
          ),
      for (final module in modules.value ?? const <StudyModule>[])
        if (module.questions.isNotEmpty)
          (
            title: module.title,
            topic: _studyLibraryFolder(module.category).split('/').first,
            path: '/study/${Uri.encodeComponent(module.id)}/practice',
            keywords: '${module.category} ${module.description}',
          ),
    ];
    final groups = <String, List<_GameLink>>{};
    for (final game in games) {
      groups.putIfAbsent(game.topic, () => []).add(game);
    }
    final categories = groups.keys.toList()
      ..sort((a, b) {
        const order = [
          'География',
          'Природа',
          'Кино',
          'Музыка',
          'История',
          'Люди',
          'Гастрономия',
          'Искусство',
          'Биология',
          'Спорт',
          'Наука',
          'Техника',
        ];
        int rank(String key) =>
            order.contains(key) ? order.indexOf(key) : order.length;
        final difference = rank(a).compareTo(rank(b));
        return difference == 0 ? a.compareTo(b) : difference;
      });
    String label(String topic) => ru
        ? topic
        : const {
                'География': 'Geography',
                'Природа': 'Nature',
                'Кино': 'Cinema',
                'Музыка': 'Music',
                'История': 'History',
                'Люди': 'People',
                'Гастрономия': 'Food and drink',
                'Искусство': 'Art',
                'Биология': 'Biology',
                'Спорт': 'Sport',
                'Наука': 'Science',
                'Техника': 'Technology',
                'Мифология': 'Mythology',
                'Литература': 'Literature',
                'Игры': 'Games',
                'Новый Год': 'New Year',
                'Филология': 'Philology',
                'Подготовка': 'Preparation',
                'Психология': 'Psychology',
                'Филии': 'Philias',
              }[topic] ??
              topic;
    final current = widget.topic;
    final overview = current == null && _query.trim().isEmpty;
    final words = _query.toLowerCase().trim().split(RegExp(r'\s+'));
    final results = overview
        ? const <_GameLink>[]
        : (current == null ? games : groups[current] ?? const <_GameLink>[])
              .where((g) {
                final text =
                    '${g.title} ${g.topic} ${label(g.topic)} ${g.keywords}'
                        .toLowerCase();
                return words.every(text.contains);
              })
              .toList();
    final header = Text(
      overview
          ? t('Во что сыграем?', 'What would you like to play?')
          : current == null
          ? t('Найти квиз', 'Find a quiz')
          : label(current),
      style: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.2,
      ),
    );
    void open(String path) {
      FocusManager.instance.primaryFocus?.unfocus();
      context.push(path);
    }

    return LayoutBuilder(
      builder: (context, box) {
        final margin = max(16.0, (box.maxWidth - 1000) / 2);
        final width = box.maxWidth - 2 * margin;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final short =
            MediaQuery.sizeOf(context).height < 480 && width >= 520 * scale;
        final cols = (width / ((short ? 185 : 142) * scale)).floor().clamp(
          1,
          4,
        );
        final tileWidth = (width - (cols - 1) * 10) / cols;
        final searchBox = TextField(
          controller: _search,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: current == null
                ? t(
                    'Найти игру по названию или теме',
                    'Search games and topics',
                  )
                : t('Поиск в теме', 'Search this topic'),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: t('Очистить', 'Clear'),
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _search.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        );
        return CustomScrollView(
          key: PageStorageKey('play-home-${current ?? "all"}'),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(margin, 12, margin, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (current != null)
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          icon: const Icon(Icons.arrow_back_rounded),
                          label: Text(t('Все темы', 'All topics')),
                          onPressed: () => context.canPop()
                              ? context.pop()
                              : context.go('/quizipedia'),
                        ),
                      ),
                    if (short)
                      Row(
                        children: [
                          Flexible(child: header),
                          const SizedBox(width: 16),
                          Expanded(flex: 2, child: searchBox),
                        ],
                      )
                    else ...[
                      header,
                      const SizedBox(height: 12),
                      searchBox,
                    ],
                    if (overview) ...[
                      if (!short) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            for (final id in [
                              'flags',
                              'songTitles',
                              'childhoodPhotos',
                            ])
                              OutlinedButton.icon(
                                icon: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 16,
                                ),
                                label: Text(
                                  games
                                      .firstWhere((g) => g.path == '/play/$id')
                                      .title,
                                ),
                                onPressed: () => open('/play/$id'),
                              ),
                          ],
                        ),
                      ],
                      SizedBox(height: short ? 4 : 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t('Темы квизов', 'Quiz topics'),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => open('/atlases'),
                            child: Text(t('Атласы', 'Atlases')),
                          ),
                          TextButton.icon(
                            key: const Key('world-atlas-preview'),
                            onPressed: () => open('/atlas/map-preview'),
                            icon: const Icon(Icons.public, size: 18),
                            label: Text(t('Карта', 'Map')),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          for (final topic in categories)
                            SizedBox(
                              width: tileWidth,
                              child: _TopicCover(
                                compact: short,
                                title: label(topic),
                                topic: topic,
                                examples: groups[topic]!
                                    .take(2)
                                    .map((game) => game.title)
                                    .join(' · '),
                                onTap: () => open(
                                  Uri(
                                    path: '/quizipedia',
                                    queryParameters: {'topic': topic},
                                  ).toString(),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (packs.isLoading || modules.isLoading)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          t(
                            'Загружаем остальные темы…',
                            'Loading more topics…',
                          ),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    if (packs.hasError || modules.hasError)
                      TextButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: Text(
                          t(
                            'Загрузить остальные квизы',
                            'Retry loading more quizzes',
                          ),
                        ),
                        onPressed: () {
                          if (packs.hasError)
                            ref.invalidate(discoveryCatalogProvider);
                          if (modules.hasError)
                            ref.invalidate(studyModulesProvider);
                        },
                      ),
                    if (!overview &&
                        results.isEmpty &&
                        !packs.isLoading &&
                        !modules.isLoading)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          t(
                            'По вашему запросу игр не найдено',
                            'No games match your search',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!overview)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                sliver: SliverList.builder(
                  itemCount: results.length,
                  itemBuilder: (context, i) {
                    final game = results[i];
                    return ListTile(
                      key: ValueKey(game.path),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      shape: Border(
                        bottom: BorderSide(color: colors.outlineVariant),
                      ),
                      title: Text(game.title),
                      subtitle: Text(label(game.topic)),
                      trailing: Icon(
                        Icons.play_circle_fill_rounded,
                        color: colors.primary,
                      ),
                      onTap: () => open(game.path),
                    );
                  },
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 72)),
          ],
        );
      },
    );
  }
}

class _TopicCover extends StatelessWidget {
  const _TopicCover({
    required this.compact,
    required this.title,
    required this.topic,
    required this.examples,
    required this.onTap,
  });
  final bool compact;
  final String title, topic, examples;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final art = switch (topic) {
      'Люди' =>
        'assets/quizipedia/media-thumb-countries-carl-sagan-astronomer.jpg',
      'Спорт' => 'assets/quizipedia/sport-athlete-aliya-mustafina-thumb.webp',
      'Игры' => 'assets/quizipedia/sport-athlete-anatoly-karpov-thumb.webp',
      'Техника' || 'Наука' => 'assets/quizipedia/home-chemistry.webp',
      'Подготовка' => null,
      _ => categoryCoverAsset(topic),
    };
    final cover = art == null
        ? Icon(Icons.school_outlined, color: theme.colorScheme.primary)
        : Image.asset(
            art,
            cacheWidth: 400,
            fit: BoxFit.cover,
            alignment: topic == 'Люди' ? Alignment.topCenter : Alignment.center,
            excludeFromSemantics: true,
          );
    final caption = Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            examples,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
    return Material(
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        child: compact
            ? Row(
                children: [
                  SizedBox(width: 48, height: 56, child: cover),
                  Expanded(child: caption),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 64, child: cover),
                  caption,
                ],
              ),
      ),
    );
  }
}
