part of 'main.dart';

String _atlasQuizLabel(BuildContext context, String en, String ru) =>
    Localizations.localeOf(context).languageCode == 'ru' ? ru : en.tr;

class _LibraryTopic {
  const _LibraryTopic(
    this.id,
    this.folder,
    this.title,
    this.open, {
    this.questionCount,
    this.countLabel,
  });
  final String id, folder, title;
  final WidgetBuilder open;
  final Future<int> Function(BuildContext)? questionCount;
  final String Function(BuildContext, int)? countLabel;
}

String _libraryTopicPath(String id) => switch (id) {
  'map-1' => '/atlas/map-preview?practice=find',
  'map-2' => '/atlas/map-preview?practice=outline',
  'organs' ||
  'skeleton' => '/play/${id == 'skeleton' ? 'bones' : 'organs'}?read=1',
  'screen-films' => '/play/films?read=1',
  'screen-actors' => '/play/actors?read=1',
  'popular-music' => '/play/hits?read=1',
  _ when _validGameId(id) => '/play/$id?read=1',
  _ => '/library/topic/${Uri.encodeComponent(id)}',
};

List<_LibraryTopic> _libraryTopics(BuildContext context) => [
  for (final (id, folder, en, ru) in [
    ('artTest', 'Искусство', 'Painting', 'Живопись'),
    ('paintings', 'Искусство', 'Famous paintings', 'Известные картины'),
    ('painters', 'Искусство', 'Painters', 'Художники'),
    ('balletTest', 'Искусство', 'Ballet', 'Балет'),
    ('classicalTest', 'Музыка', 'Classical music', 'Классическая музыка'),
    ('operaTest', 'Музыка/Опера', 'Opera quiz', 'Квиз по опере'),
    (
      'works',
      'Музыка',
      'Identify a classical work',
      'Угадай классическое произведение',
    ),
    ('composers', 'Музыка', 'Identify the composer', 'Угадай композитора'),
    (
      'performers',
      'Музыка',
      'Identify the classical performer',
      'Угадай исполнителя классики',
    ),
    ('ariaWorks', 'Музыка/Опера', 'Identify the aria', 'Угадай арию'),
    ('songTitles', 'Музыка/Песни', 'Identify the song', 'Угадай песню'),
    (
      'songPerformers',
      'Музыка/Песни',
      'Identify the singer',
      'Угадай исполнителя песни',
    ),
    ('cats', 'Природа', 'Cat breeds', 'Породы кошек'),
    ('dogs', 'Природа', 'Dog breeds', 'Породы собак'),
    ('birds', 'Природа', 'Birds', 'Птицы'),
  ])
    _LibraryTopic(
      id,
      folder,
      _atlasQuizLabel(context, en, ru),
      (context) => PictureQuizPage.namedRound(context, id),
      questionCount: (context) =>
          PictureQuizPage.questionCount(context, id, fullPool: true),
    ),
  _LibraryTopic(
    'popular-music',
    'Музыка/Песни',
    _atlasQuizLabel(context, 'Popular songs since the 1960s', 'Хиты с 1960-х'),
    (_) => const _PopularMusicPage(),
    questionCount: (_) async => (await _loadPopularSongs()).length,
    countLabel: _popularMusicCount,
  ),
  _LibraryTopic(
    'music-groups',
    'Музыка',
    _atlasQuizLabel(context, 'Bands and lead singers', 'Группы и солисты'),
    (_) => const _BandCatalogPage(),
  ),
  _LibraryTopic(
    'screen-films',
    'Кино',
    _atlasQuizLabel(context, 'Films and posters', 'Фильмы и афиши'),
    (_) => const ScreenCatalogPage(actors: false),
  ),
  _LibraryTopic(
    'screen-actors',
    'Кино',
    _atlasQuizLabel(context, 'Actors and roles', 'Актёры и роли'),
    (_) => const ScreenCatalogPage(actors: true),
  ),
  for (final (id, folder, en, ru) in [
    ('presenters', 'Кино', 'TV presenters', 'Телеведущие'),
    ('notable-people', 'История', 'Notable people', 'Известные люди'),
    (
      'childhood-photos',
      'История',
      'Childhood and adult portraits',
      'В детстве и взрослыми',
    ),
    ('pasta', 'Кулинария', 'Pasta shapes', 'Виды пасты'),
    (
      'dumplings',
      'Кулинария',
      'Dumplings of the world',
      'Пельмени и вареники мира',
    ),
    ('salad-varieties', 'Кулинария', 'Salads', 'Виды салатов'),
    ('bread', 'Кулинария', 'Breads and flatbreads', 'Хлеб и лепёшки'),
    ('cocktails', 'Кулинария', 'Cocktails', 'Коктейли'),
  ])
    _LibraryTopic(
      id,
      folder,
      _atlasQuizLabel(context, en, ru),
      (_) => TopicCollections(collection: id),
    ),
  for (final (mode, en, ru) in [
    (0, 'Find a country on the map', 'Найди страну на карте'),
    (2, 'Name the outlined country', 'Угадай страну по контуру'),
  ])
    _LibraryTopic(
      'map-$mode',
      'География',
      _atlasQuizLabel(context, en, ru),
      (context) => LearningTopicPage(
        title: _atlasQuizLabel(context, en, ru),
        theory: (_) => const KnowledgeMapPage(),
        practice: (_) => KnowledgeMapPage(initialPracticeMode: mode),
      ),
    ),
  for (final (layer, en, ru) in [
    (BodyLayer.organs, 'Find the organ', 'Найди орган'),
    (BodyLayer.skeleton, 'Find the bones', 'Найди кости'),
  ])
    _LibraryTopic(
      layer.name,
      'Биология/Анатомия',
      _atlasQuizLabel(context, en, ru),
      (context) => LearningTopicPage(
        title: _atlasQuizLabel(context, en, ru),
        theory: (_) => BodyAtlasPage(embedded: true, initialLayers: {layer}),
        practice: (_) => supportsAnatomy3D
            ? OrganAtlasPage(
                embedded: true,
                startIn3D: true,
                practice3D: layer == BodyLayer.organs
                    ? AnatomyPractice.organs
                    : AnatomyPractice.skeleton,
              )
            : BodyQuizPage(layer: layer, embedded: true),
      ),
    ),
];

String _folderSummary(BuildContext context, (int, int) inventory) {
  final (topics, questions) = inventory;
  final topicCount = _atlasQuizLabel(
    context,
    'Topics: $topics',
    'Тем: $topics',
  );
  return questions == 0
      ? topicCount
      : '$topicCount · ${AppLocalizations.of(context)!.questionsCount(questions)}';
}

int questionRoundCount(int questions) {
  if (questions < 20) return 0;
  final fullRounds = questions ~/ 20;
  return fullRounds == 0 ? 1 : fullRounds;
}

int questionCountInRound(int questions, int round) {
  final count = questionRoundCount(questions);
  if (round < 0 || round >= count) return 0;
  return round == count - 1 ? questions - round * 20 : 20;
}

class CatalogPack {
  const CatalogPack(
    this.id,
    this.title,
    this.description,
    this.category,
    this.questions, [
    this.difficultyCounts,
    this.contextSearchTerms = const [],
  ]);
  final String id, title, description, category;
  final int questions;
  final Map<DifficultyBand, int>? difficultyCounts;
  final List<String> contextSearchTerms;

  int? count(DifficultyBand band) => difficultyCounts?[band];

  int questionsFor(DifficultyBand? band) =>
      band == null ? questions : count(band) ?? questions;

  String get displayTitle => switch (id) {
    'prep-flags-americas' => 'Флаги Северной и Южной Америки',
    'prep-capitals-americas' => 'Столицы Северной и Южной Америки',
    'gastronomy-animal-products' => 'Сыры, мясо и рыба',
    'new-year-cinema-intl' => 'Зарубежное новогоднее кино',
    'philias-lifestyle-part-1' ||
    'philias-lifestyle-part-2' => _quizPreparations[id]!.title,
    _ => title,
  };

  String get searchableText =>
      '$title $description $category ${contextSearchTerms.join(' ')}';

  factory CatalogPack.fromJson(Map<String, dynamic> json) {
    _closed(json, {
      'quiz_id',
      'title',
      'description',
      'category',
      'questions_count',
      'difficulty_counts',
      'context_search_terms',
    });
    for (final key in ['quiz_id', 'title', 'description', 'category']) {
      if (json[key] is! String || (json[key] as String).trim().isEmpty) {
        throw const FormatException('catalog metadata');
      }
    }
    if (!_validId(json['quiz_id'] as String) ||
        json['questions_count'] is! int ||
        (json['questions_count'] as int) < 1) {
      throw const FormatException('catalog metadata');
    }
    final rawCounts = json['difficulty_counts'];
    Map<DifficultyBand, int>? difficultyCounts;
    if (rawCounts != null) {
      if (rawCounts is! Map ||
          rawCounts.keys.any((key) => key is! String) ||
          rawCounts.entries.any(
            (entry) => entry.value is! int || entry.value < 0,
          )) {
        throw const FormatException('difficulty counts');
      }
      final names = rawCounts.keys.cast<String>().toSet();
      const required = {'easy', 'medium', 'hard', 'nightmare'};
      if (!names.containsAll(required) ||
          names.difference({...required, 'unknown'}).isNotEmpty ||
          rawCounts.values.cast<int>().fold(0, (sum, value) => sum + value) >
              (json['questions_count'] as int)) {
        throw const FormatException('difficulty counts');
      }
      difficultyCounts = {
        for (final band in DifficultyBand.values)
          band: rawCounts[band.wireName] as int,
      };
    }
    final rawTerms = json['context_search_terms'];
    if (rawTerms != null &&
        (rawTerms is! List ||
            rawTerms.any((term) => term is! String || term.trim().isEmpty) ||
            rawTerms.toSet().length != rawTerms.length)) {
      throw const FormatException('context search terms');
    }
    return CatalogPack(
      json['quiz_id'] as String,
      json['title'] as String,
      json['description'] as String,
      (json['category'] as String).replaceAll('\\', '/'),
      json['questions_count'] as int,
      difficultyCounts,
      rawTerms == null
          ? const []
          : List<String>.unmodifiable(rawTerms.cast<String>()),
    );
  }
}

/// Keep the bundled catalog usable on older servers and when offline.
Future<List<QuizRoundInfo>> loadQuizRounds(
  QuizApiClient api,
  CatalogPack pack,
) async {
  try {
    final rounds = await api.rounds(playableQuizId(pack.id));
    if (rounds.isNotEmpty) return rounds;
  } on DioException {
    // The previous server version has no round endpoint.
  } on FormatException {
    // An offline cache can contain an HTML shell instead of metadata.
  }
  return [
    for (var i = 0; i < questionRoundCount(pack.questions); i++)
      QuizRoundInfo(
        i,
        questionCountInRound(pack.questions, i),
        _packLevel(pack),
      ),
  ];
}

final discoveryCatalogProvider = FutureProvider<List<CatalogPack>>((ref) async {
  final value = jsonDecode(await rootBundle.loadString('assets/catalog.json'));
  if (value is! List) throw const FormatException('catalog collection');
  final packs = value.map((item) => CatalogPack.fromJson(_map(item))).toList();
  if (packs.map((pack) => pack.id).toSet().length != packs.length) {
    throw const FormatException('duplicate catalog ID');
  }
  return packs;
});

class DiscoveryPage extends ConsumerStatefulWidget {
  const DiscoveryPage({
    super.key,
    required this.folder,
    required this.query,
    this.difficulty,
  });
  final String folder, query;
  final DifficultyBand? difficulty;

  @override
  ConsumerState<DiscoveryPage> createState() => _DiscoveryPageState();
}

class _DiscoveryPageState extends ConsumerState<DiscoveryPage> {
  String _location(
    String folder, [
    String query = '',
    DifficultyBand? difficulty,
  ]) => Uri(
    path: '/library',
    queryParameters: {
      if (folder.isEmpty && query.isEmpty && difficulty == null) 'browse': '1',
      if (folder.isNotEmpty) 'folder': folder,
      if (query.isNotEmpty) 'q': query,
      if (difficulty != null) 'difficulty': difficulty.wireName,
    },
  ).toString();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final catalog = ref.watch(discoveryCatalogProvider);
    final study =
        ref.watch(studyModulesProvider).value ?? const <StudyModule>[];
    final compact = MediaQuery.sizeOf(context).height < 720;
    return SourceScaffold(
      compact: compact,
      title: l10n.browseQuizzes,
      body: catalog.when(
        loading: () => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const _LibraryLoadingPlaceholder(),
              const SizedBox(height: 16),
              Text(l10n.loading),
            ],
          ),
        ),
        error: (_, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.catalogLoadError),
              TextButton(
                onPressed: () => ref.invalidate(discoveryCatalogProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
        data: (packs) {
          final query = widget.query.trim().toLowerCase();
          final folders = <String, (int, int)>{};
          void addFolder(String folder, int questions) {
            // Keep food sub-collections visible at the root instead of
            // collapsing dishes, drinks and cocktails into one bucket.
            final name = folder.startsWith('Гастрономия/')
                ? folder
                : folder.split('/').first;
            final (topics, count) = folders[name] ?? (0, 0);
            folders[name] = (topics + 1, count + questions);
          }

          final visible = <CatalogPack>[];
          final articles = <StudyModule>[];
          for (final pack in packs) {
            if (pack.questions < 20) continue;
            if (widget.difficulty != null &&
                (pack.count(widget.difficulty!) ?? 0) < 20) {
              continue;
            }
            if (query.isNotEmpty) {
              if (pack.searchableText.toLowerCase().contains(query)) {
                visible.add(pack);
              }
            } else if (pack.category == widget.folder ||
                (widget.folder.isEmpty &&
                    ['Разное', 'General', ''].contains(pack.category))) {
              visible.add(pack);
            } else if (widget.folder.isEmpty ||
                pack.category.startsWith('${widget.folder}/')) {
              final rest = widget.folder.isEmpty
                  ? pack.category
                  : pack.category.substring(widget.folder.length + 1);
              addFolder(rest, pack.questionsFor(widget.difficulty));
            }
          }
          final topics = <_LibraryTopic>[];
          if (widget.difficulty == null) {
            for (final module in study) {
              final folder = _studyLibraryFolder(module.category);
              if (query.isNotEmpty) {
                if ('${module.title} ${module.description} $folder'
                    .toLowerCase()
                    .contains(query)) {
                  articles.add(module);
                }
              } else if (folder == widget.folder) {
                articles.add(module);
              } else if (widget.folder.isEmpty ||
                  folder.startsWith('${widget.folder}/')) {
                final rest = widget.folder.isEmpty
                    ? folder
                    : folder.substring(widget.folder.length + 1);
                addFolder(rest, module.questions.length);
              }
            }
            for (final topic in _libraryTopics(context)) {
              if (query.isNotEmpty) {
                if ('${topic.title} ${topic.folder}'.toLowerCase().contains(
                  query,
                )) {
                  topics.add(topic);
                }
              } else if (topic.folder == widget.folder) {
                topics.add(topic);
              } else if (widget.folder.isEmpty ||
                  topic.folder.startsWith('${widget.folder}/')) {
                final rest = widget.folder.isEmpty
                    ? topic.folder
                    : topic.folder.substring(widget.folder.length + 1);
                addFolder(rest, 0);
              }
            }
          }
          topics.sort((a, b) => a.title.compareTo(b.title));
          visible.sort((a, b) => a.title.compareTo(b.title));
          articles.sort((a, b) => a.title.compareTo(b.title));
          final sortedFolders = folders.keys.toList()..sort();
          final segments = widget.folder.isEmpty
              ? <String>[]
              : widget.folder.split('/');
          final viewport = MediaQuery.sizeOf(context);
          final showCover = viewport.height >= 620 || viewport.width >= 760;
          return ListView(
            padding: EdgeInsets.all(compact ? 12 : 20),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 992),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        key: ValueKey('catalog-search-${widget.query}'),
                        initialValue: widget.query,
                        textInputAction: TextInputAction.search,
                        onFieldSubmitted: (value) => context.push(
                          _location('', value.trim(), widget.difficulty),
                        ),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search_rounded),
                          hintText: _atlasQuizLabel(
                            context,
                            'Search quizzes and topics',
                            'Поиск квизов и тем',
                          ),
                          suffixIcon: query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: MaterialLocalizations.of(context)
                                      .deleteButtonTooltip,
                                  onPressed: () => context.go(
                                    _location('', '', widget.difficulty),
                                  ),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (showCover &&
                          segments.isNotEmpty &&
                          query.isEmpty) ...[
                        _SourceCover(
                          imageKey: const Key('category-hub-cover'),
                          asset: _discoveryCoverAsset(widget.folder),
                          title: segments.last,
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        l10n.catalogInventory(
                          packs.where((pack) => pack.questions >= 20).length,
                          packs
                              .where((pack) => pack.questions >= 20)
                              .fold(0, (total, pack) => total + pack.questions),
                        ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (query.isEmpty &&
                          widget.difficulty == null &&
                          [
                            '',
                            'Кино',
                            'Музыка',
                            'Музыка/Песни',
                          ].contains(widget.folder))
                        TextButton.icon(
                          onPressed: () =>
                              context.push('/library/cinema-music'),
                          icon: const Icon(Icons.video_library_outlined),
                          label: Text(
                            _atlasQuizLabel(
                              context,
                              'Cinema and music',
                              'Кино и музыка',
                            ),
                          ),
                        ),
                      if (query.isEmpty &&
                          widget.difficulty == null &&
                          (widget.folder.isEmpty ||
                              widget.folder.startsWith('Филология') ||
                              widget.folder.startsWith('Литература')))
                        TextButton.icon(
                          onPressed: () => context.push('/library/literature'),
                          icon: const Icon(Icons.menu_book_outlined),
                          label: Text(
                            _atlasQuizLabel(
                              context,
                              'Literature',
                              'Литература',
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      if (packs.any((pack) => pack.difficultyCounts != null))
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final band in DifficultyBand.values)
                              ChoiceChip(
                                key: Key('difficulty-${band.wireName}'),
                                label: Text(_difficultyLabel(l10n, band)),
                                selected: widget.difficulty == band,
                                onSelected:
                                    packs.any(
                                      (pack) => (pack.count(band) ?? 0) >= 20,
                                    )
                                    ? (_) => context.go(
                                        _location(
                                          widget.folder,
                                          widget.query,
                                          widget.difficulty == band
                                              ? null
                                              : band,
                                        ),
                                      )
                                    : null,
                              ),
                          ],
                        ),
                      if (segments.isNotEmpty || query.isNotEmpty)
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            TextButton(
                              key: const Key('catalog-root'),
                              onPressed: () => context.go(
                                _location('', '', widget.difficulty),
                              ),
                              child: Text(l10n.catalogRoot),
                            ),
                            for (var i = 0; i < segments.length; i++) ...[
                              const Icon(Icons.chevron_right, size: 18),
                              TextButton(
                                onPressed: () => context.go(
                                  _location(
                                    segments.take(i + 1).join('/'),
                                    '',
                                    widget.difficulty,
                                  ),
                                ),
                                child: Text(
                                  categoryLabel(context, segments[i]),
                                ),
                              ),
                            ],
                          ],
                        ),
                      if (sortedFolders.isNotEmpty) ...[
                        Text(
                          l10n.categories,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final scale =
                                MediaQuery.textScalerOf(context).scale(14) / 14;
                            final columns = constraints.maxWidth < 300 * scale
                                ? 1
                                : constraints.maxWidth < 600 * scale
                                ? 2
                                : constraints.maxWidth >= 880
                                ? 5
                                : 4;
                            final width =
                                (constraints.maxWidth - 12 * (columns - 1)) /
                                columns;
                            return Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                for (final folder in sortedFolders)
                                  SizedBox(
                                    width: width,
                                    height:
                                        (compact ? 82.0 : 116.0) *
                                        scale.clamp(1.0, double.infinity),
                                    child: SourceFolderCard(
                                      title: folder.split('/').last,
                                      summary: _folderSummary(
                                        context,
                                        folders[folder]!,
                                      ),
                                      coverHeight: compact ? 64 : 92,
                                      category: _childFolderPath(
                                        widget.folder,
                                        folder,
                                      ),
                                      onTap: () => context.push(
                                        _location(
                                          _childFolderPath(
                                            widget.folder,
                                            folder,
                                          ),
                                          '',
                                          widget.difficulty,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                      for (final topic in topics)
                        _libraryCard(
                          key: Key('learning-topic-${topic.id}'),
                          title: topic.title,
                          category: topic.folder,
                          details: topic.questionCount == null
                              ? null
                              : FutureBuilder<int>(
                                  future: topic.questionCount!(context),
                                  builder: (context, count) =>
                                      (count.data ?? 0) > 0
                                      ? Text(
                                          topic.countLabel?.call(
                                                context,
                                                count.data!,
                                              ) ??
                                              l10n.questionsCount(count.data!),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                          onTap: () =>
                              context.push(_libraryTopicPath(topic.id)),
                        ),
                      for (final pack in visible)
                        _libraryCard(
                          key: Key('pack-${pack.id}'),
                          title: pack.displayTitle,
                          category: pack.category,
                          details: Text(
                            l10n.questionsCount(
                              widget.difficulty == null
                                  ? pack.questions
                                  : pack.count(widget.difficulty!)!,
                            ),
                          ),
                          onTap: () => context.push(
                            _quizLocation(pack.id, null, widget.difficulty),
                          ),
                        ),
                      for (final article in articles)
                        _libraryCard(
                          key: Key('study-module-${article.id}'),
                          title: article.title,
                          category: _studyLibraryFolder(article.category),
                          cover: _studyCover(article),
                          details: Text(
                            _atlasQuizLabel(context, 'Article', 'Статья'),
                          ),
                          onTap: () => context.push(
                            '/study/${Uri.encodeComponent(article.id)}',
                          ),
                        ),
                      if (sortedFolders.isEmpty &&
                          visible.isEmpty &&
                          topics.isEmpty &&
                          articles.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            query.isEmpty
                                ? l10n.catalogEmpty
                                : l10n.noSearchResults,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _libraryCard({
    required Key key,
    required String title,
    required String category,
    required VoidCallback onTap,
    String? cover,
    Widget? details,
  }) => Card(
    margin: const EdgeInsets.symmetric(vertical: 4),
    child: ListTile(
      key: key,
      minVerticalPadding: 8,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.asset(
          cover ?? _discoveryCoverAsset(category),
          width: 64,
          height: 64,
          fit: BoxFit.contain,
          cacheWidth: 160,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => ColoredBox(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: const Icon(Icons.auto_stories_outlined),
          ),
        ),
      ),
      title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: details,
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}

String _discoveryCoverAsset(String category) {
  final normalized = category.toLowerCase();
  const photos = <String, String>{
    'блюда мира': 'media-thumb-countries-swiss-cheese-fondue.jpg',
    'напитки': 'drink-moroccan-tea-thumb.webp',
    'коктейли': 'drink-alexander-thumb.webp',
    'виды салатов': 'quiz-salads-10563741.webp',
    'паста': 'quiz-pasta-12638661.webp',
    'пельмени': 'quiz-dumplings-1134713.webp',
    'хлеб': 'quiz-bread-1080035.webp',
    'известные спортсмены': 'sport-athlete-abdulrashid-sadulaev-thumb.webp',
    'команды и клубы': 'sport-team-ajax-thumb.webp',
    'живопись': 'picture-art-nga-1119.webp',
  };
  final file = photos[normalized.split('/').last];
  if (file != null) return 'assets/quizipedia/$file';
  if (normalized.contains('спорт')) {
    return 'assets/categories/cat-atlas/sport.webp';
  }
  if (normalized.startsWith('гастрономия') ||
      normalized.contains('блюд') ||
      normalized.contains('напит') ||
      normalized.contains('коктейл')) {
    return 'assets/categories/cat-atlas/food.webp';
  }
  if (normalized.startsWith('искусство') ||
      normalized.contains('картин') ||
      normalized.contains('живопис')) {
    return 'assets/categories/cat-atlas/art.webp';
  }
  if (normalized.startsWith('музыка')) {
    return 'assets/categories/cat-atlas/music.webp';
  }
  return categoryCoverAsset(category);
}

String _childFolderPath(String parent, String child) => child.contains('/')
    ? child
    : [if (parent.isNotEmpty) parent, child].join('/');

class _LibraryLoadingPlaceholder extends StatefulWidget {
  const _LibraryLoadingPlaceholder();

  @override
  State<_LibraryLoadingPlaceholder> createState() =>
      _LibraryLoadingPlaceholderState();
}

class _LibraryLoadingPlaceholderState extends State<_LibraryLoadingPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween<double>(begin: .45, end: 1).animate(_controller),
    child: Container(
      width: 180,
      height: 72,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Center(child: Icon(Icons.auto_stories_outlined)),
    ),
  );
}

String _quizLocation(
  String quizId,
  int? round,
  DifficultyBand? difficulty, {
  bool play = false,
}) => Uri(
  path: '/quiz/$quizId',
  queryParameters: {
    if (round != null) 'round': '$round',
    if (difficulty != null) 'difficulty': difficulty.wireName,
    if (play && _quizPreparations.containsKey(quizId)) 'play': '1',
  },
).toString();

String _difficultyLabel(AppLocalizations l10n, DifficultyBand band) =>
    switch (band) {
      DifficultyBand.easy => l10n.difficultyEasy,
      DifficultyBand.medium => l10n.difficultyMedium,
      DifficultyBand.hard => l10n.difficultyHard,
      DifficultyBand.nightmare => l10n.difficultyNightmare,
    };
