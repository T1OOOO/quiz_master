part of 'main.dart';

String _atlasQuizLabel(BuildContext context, String en, String ru) =>
    Localizations.localeOf(context).languageCode == 'ru' ? ru : en;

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

// Temporary public metadata only. Stage 2 replaces this loader with the API.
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
      if (folder.isNotEmpty) 'folder': folder,
      if (query.isNotEmpty) 'q': query,
      if (difficulty != null) 'difficulty': difficulty.wireName,
    },
  ).toString();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final catalog = ref.watch(discoveryCatalogProvider);
    final compact = MediaQuery.sizeOf(context).height < 720;
    return SourceScaffold(
      compact: compact,
      title: l10n.browseQuizzes,
      body: catalog.when(
        loading: () => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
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
          final folders = <String>{};
          final visible = <CatalogPack>[];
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
              folders.add(rest.split('/').first);
            }
          }
          visible.sort((a, b) => a.title.compareTo(b.title));
          final sortedFolders = folders.toList()..sort();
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
                      if (showCover &&
                          segments.isNotEmpty &&
                          query.isEmpty) ...[
                        _SourceCover(
                          imageKey: const Key('category-hub-cover'),
                          asset: categoryCoverAsset(widget.folder),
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
                      const SizedBox(height: 12),
                      if (widget.folder.isEmpty &&
                          query.isEmpty &&
                          widget.difficulty == null)
                        ListTile(
                          key: const Key('culture-text-quizzes'),
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.quiz_outlined),
                          title: Text(
                            Localizations.localeOf(context).languageCode == 'ru'
                                ? 'Тесты по искусству и музыке'
                                : 'Art and music quizzes',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const PictureQuizPage(textTests: true),
                            ),
                          ),
                        ),
                      if (widget.folder.isEmpty &&
                          query.isEmpty &&
                          widget.difficulty == null)
                        ExpansionTile(
                          key: const Key('interactive-atlas-quizzes'),
                          tilePadding: EdgeInsets.zero,
                          leading: const Icon(Icons.touch_app_outlined),
                          title: Text(
                            _atlasQuizLabel(
                              context,
                              'Interactive atlas quizzes',
                              'Интерактивные тесты по атласам',
                            ),
                          ),
                          children: [
                            for (final (mode, en, ru) in [
                              (
                                'find',
                                'Find a country on the map',
                                'Найди страну на карте',
                              ),
                              (
                                'outline',
                                'Name the outlined country',
                                'Угадай страну по контуру',
                              ),
                            ])
                              ListTile(
                                leading: const Icon(Icons.public),
                                title: Text(_atlasQuizLabel(context, en, ru)),
                                onTap: () => context.push(
                                  '/atlas/map-preview?practice=$mode',
                                ),
                              ),
                            for (final (layer, en, ru) in [
                              (
                                BodyLayer.organs,
                                'Find the organ',
                                'Найди орган',
                              ),
                              (
                                BodyLayer.skeleton,
                                'Find the bones',
                                'Найди кости',
                              ),
                            ])
                              ListTile(
                                leading: const Icon(Icons.accessibility_new),
                                title: Text(_atlasQuizLabel(context, en, ru)),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => supportsAnatomy3D
                                        ? OrganAtlasPage(
                                            startIn3D: true,
                                            practice3D:
                                                layer == BodyLayer.organs
                                                ? AnatomyPractice.organs
                                                : AnatomyPractice.skeleton,
                                          )
                                        : BodyQuizPage(layer: layer),
                                  ),
                                ),
                              ),
                          ],
                        ),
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
                                child: Text(segments[i]),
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
                            final columns = constraints.maxWidth < 600 ? 2 : 4;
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
                                    child: SourceFolderCard(
                                      title: folder,
                                      coverHeight: compact
                                          ? (columns == 2 ||
                                                    sortedFolders.length > 8
                                                ? 40
                                                : 72)
                                          : (sortedFolders.length > 8
                                                ? 72
                                                : 112),
                                      category: [
                                        if (widget.folder.isNotEmpty)
                                          widget.folder,
                                        folder,
                                      ].join('/'),
                                      onTap: () => context.go(
                                        _location(
                                          [
                                            if (widget.folder.isNotEmpty)
                                              widget.folder,
                                            folder,
                                          ].join('/'),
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
                      for (final pack in visible) _packCard(pack, l10n),
                      if (sortedFolders.isEmpty && visible.isEmpty)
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

  Widget _packCard(CatalogPack pack, AppLocalizations l10n) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ListTile(
        key: Key('pack-${pack.id}'),
        minVerticalPadding: 8,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            categoryCoverAsset(pack.category),
            width: 64,
            height: 64,
            fit: BoxFit.cover,
            cacheWidth: 160,
            excludeFromSemantics: true,
          ),
        ),
        title: Text(pack.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(l10n.questionsCount(pack.questions)),
        trailing: const Icon(Icons.play_arrow),
        // One round needs no picker.
        onTap: () =>
            context.go(_quizLocation(pack.id, null, widget.difficulty)),
      ),
    );
  }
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
    if (play && _quizPreparationTitles.containsKey(quizId)) 'play': '1',
  },
).toString();

String _difficultyLabel(AppLocalizations l10n, DifficultyBand band) =>
    switch (band) {
      DifficultyBand.easy => l10n.difficultyEasy,
      DifficultyBand.medium => l10n.difficultyMedium,
      DifficultyBand.hard => l10n.difficultyHard,
      DifficultyBand.nightmare => l10n.difficultyNightmare,
    };
