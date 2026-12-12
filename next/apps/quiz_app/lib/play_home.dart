part of 'main.dart';

typedef _GameLink = ({
  String title,
  String topic,
  String path,
  String keywords,
  int questionCount,
});

// Use the same eligibility rule as the photo round: a comparison group needs
// four photographed entries to supply three plausible alternatives.
final _sportsDirectory = FutureProvider((ref) async {
  final sections = <String, String>{};
  final photos = <String, String>{};
  final english = <String, String>{};
  final rounds = <({String id, String group, int count, String photo})>[];
  for (final (id, file) in [
    ('athletes', 'sports_athletes'),
    ('sportsTeams', 'sports_teams'),
  ]) {
    final rows = jsonDecode(
      await rootBundle.loadString('assets/quizipedia/$file.json'),
    ) as List;
    final members = <String, List<Map>>{};
    for (final row in rows.cast<Map>()) {
      final article = row['article_id'] as String;
      final group = row['comparison_group'] as String;
      final discipline = group.split(' · ').first;
      final caption = (row['caption_en'] as String).split(' · ');
      if (caption.length > 1) english[discipline] = caption[1];
      sections[article] = discipline;
      photos[article] = row['thumbnail_asset'] as String;
      if (row['photo_quiz'] != false)
        members.putIfAbsent(group, () => []).add(row);
    }
    for (final MapEntry(key: group, value: rows) in members.entries) {
      if (rows.length >= 4)
        rounds.add((
          id: id,
          group: group,
          count: rows.map((r) => r['name_ru']).toSet().length,
          photo: rows.first['thumbnail_asset'] as String,
        ));
    }
  }
  return (sections: sections, photos: photos, english: english, rounds: rounds);
});

final _articleCover = RegExp(r'^!\[[^\]]*\]\(resource:(assets/[^)]+)\)');
const _gameCovers = {
  '/play/athletes': 'sport-athlete-pele-thumb.webp',
  '/play/sportsTeams': 'sport-team-ajax-thumb.webp',
  '/play/pasta': 'quiz-pasta-12638661.webp',
  '/play/dumplings': 'quiz-dumplings-1134713.webp',
  '/play/salads': 'quiz-salads-10563741.webp',
  '/play/bread': 'quiz-bread-1080035.webp',
  '/play/worldDishes': 'world-dish-lamington-thumb.webp',
  '/play/cocktails': 'drink-mojito-thumb.webp',
  '/play/paintings': 'picture-art-436535.webp',
  '/play/painters': 'picture-art-nga-42441.webp',
  '/play/cars': 'quiz-cars-417851.webp',
  '/play/landmarks': 'quiz-landmarks-1659910.webp',
  '/play/rarePlants': 'rare-plant-wollemia-thumb.webp',
  '/play/plants': 'picture-plant-maple.webp',
  '/play/birds': 'rare-animal-akikiki-thumb.webp',
  '/play/rareAnimals': 'rare-animal-anoa-thumb.webp',
  '/play/notablePeople': 'notable-person-q100948-thumb.webp',
  '/play/ariaWorks': 'opera-magic-flute-schinkel.webp',
};
const _pictureSections = {
  'Домашние животные': ['cats', 'dogs'],
  'Дикая природа': ['birds', 'animals', 'rareAnimals'],
  'Растения': ['plants', 'rarePlants'],
  'Блюда и продукты': [
    'worldDishes',
    'pasta',
    'dumplings',
    'salads',
    'bread',
    'fact-food',
  ],
  'Напитки': ['cocktails'],
  'Классическая музыка': ['works', 'composers', 'performers', 'classicalTest'],
  'Музыкальный театр': ['ariaWorks', 'operaTest', 'balletTest'],
  'Песни': ['songTitles', 'songPerformers', 'hits'],
  'Люди': ['presenters', 'notablePeople', 'childhoodPhotos'],
  'Живопись': ['paintings', 'painters'],
  'Страны': ['flags', 'fact-countries'],
  'Достопримечательности': ['landmarks', 'fact-landmarks'],
  'Анатомия': [
    'organs',
    'bones',
    'fact-organs',
    'fact-vascular',
    'fact-endocrine',
  ],
  'Химия': ['elements', 'name-element'],
};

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

Widget? _directGame(
  BuildContext context,
  String id, {
  bool read = false,
  String? group,
}) {
  if (read) {
    if (PictureQuizPage.games(false).any((game) => game.id == id)) {
      return PictureQuizPage.namedRound(context, id, group: group);
    }
    if (id == 'films' || id == 'actors')
      return ScreenCatalogPage(actors: id == 'actors');
    if (id == 'hits') return const _PopularMusicPage();
    if (id == 'elements' || id == 'name-element')
      return const PeriodicTablePage();
    if (id == 'organs' || id == 'bones')
      return const OrganAtlasPage(startIn3D: true);
  }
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
    _ => PictureQuizPage.play(context, id, group: group),
  };
}

class _PlayHome extends ConsumerStatefulWidget {
  const _PlayHome({super.key, this.topic, this.mode, this.section});
  final String? topic, section;
  final String? mode;
  @override
  ConsumerState<_PlayHome> createState() => _PlayHomeState();
}

class _PlayHomeState extends ConsumerState<_PlayHome> {
  final _search = TextEditingController();
  String _query = '';
  bool get _theory => widget.mode == 'theory';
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
    final current = widget.topic;
    final sports = current == 'Спорт' || _query.trim().isNotEmpty
        ? ref.watch(_sportsDirectory).value
        : null;
    final groupSections = <String, String>{};
    final groupPhotos = <String, String>{};
    final sportGames = <_GameLink>[];
    for (final r in sports?.rounds ?? []) {
      final path = Uri(
        path: '/play/${r.id}',
        queryParameters: {'group': r.group},
      ).toString();
      final discipline = r.group.split(' · ').first as String;
      final sport = ru ? discipline : sports!.english[discipline] ?? discipline;
      final kind = r.id == 'athletes'
          ? t('Спортсмены', 'Athletes')
          : r.group.endsWith('Сборная')
          ? t('Сборные', 'National teams')
          : t('Клубы и арены', 'Clubs and venues');
      groupPhotos[path] = r.photo;
      groupSections[path] = discipline;
      sportGames.add((
        title: '$sport · $kind',
        topic: 'Спорт',
        path: path,
        keywords: r.group,
        questionCount: r.count,
      ));
    }
    final games = <_GameLink>[
      for (final item in PictureQuizPage.games(ru))
        (
          title: item.title,
          topic: item.topic,
          path: '/play/${item.id}',
          keywords: item.id == 'childhoodPhotos'
              ? 'в детстве и взрослыми знаменитости childhood'
              : '',
          questionCount: playableQuestionCount(item.id),
        ),
      for (final (id, category, russian, english) in _specialGames)
        (
          title: t(russian, english),
          topic: category,
          path: '/play/$id',
          keywords: '',
          questionCount: playableQuestionCount(id),
        ),
      for (final entry in factPracticeSections.entries)
        (
          title: t('Факты: ${entry.value.$1}', 'Facts: ${entry.value.$2}'),
          topic: _factTopic(entry.key),
          path: '/play/fact-${entry.key}',
          keywords: '',
          questionCount: playableQuestionCount('fact-${entry.key}'),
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
          questionCount: playableQuestionCount(mode),
        ),
      for (final pack in packs.value ?? const <CatalogPack>[])
        if (pack.questions >= 20)
          (
            title: pack.displayTitle,
            topic: pack.category.split('/').first,
            path: _quizLocation(
              playableQuizId(pack.id),
              null,
              null,
              play: true,
            ),
            keywords: pack.searchableText,
            questionCount: pack.questions,
          ),
      for (final module in modules.value ?? const <StudyModule>[])
        if (module.questions.isNotEmpty)
          (
            title: module.title,
            topic: _studyLibraryFolder(module.category).split('/').first,
            path: '/study/${Uri.encodeComponent(module.id)}/practice',
            keywords: '${module.category} ${module.description}',
            questionCount: module.questions.length,
          ),
    ];
    final packLevels = {
      for (final pack in packs.value ?? const <CatalogPack>[])
        playableQuizId(pack.id): _packLevel(pack),
    };
    final groups = <String, List<_GameLink>>{};
    for (final game in games) {
      groups.putIfAbsent(game.topic, () => []).add(game);
    }
    final readOnly = <String, int>{};
    for (final module in modules.value ?? const <StudyModule>[]) {
      if (module.questions.isNotEmpty) continue;
      final topic = _studyLibraryFolder(module.category).split('/').first;
      readOnly.update(topic, (n) => n + 1, ifAbsent: () => 1);
    }
    final categories = {...groups.keys, ...readOnly.keys}.toList()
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
    final overview = current == null && _query.trim().isEmpty;
    final theory = _theory || (current != null && !groups.containsKey(current));
    final theoryResults = <_GameLink>[
      for (final game in [...games, ...sportGames])
        if (game.topic == current &&
            game.path.startsWith('/play/') &&
            !game.path.startsWith('/play/fact-') &&
            !{'/play/bones', '/play/name-element'}.contains(game.path))
          (
            title: game.title,
            topic: game.topic,
            keywords: game.keywords,
            path: game.path.contains('?')
                ? '${game.path}&read=1'
                : '${game.path}?read=1',
            questionCount: game.questionCount,
          ),
      ...(modules.value ?? const <StudyModule>[])
          .where(
            (module) =>
                current == null ||
                _studyLibraryFolder(module.category).split('/').first ==
                    current,
          )
          .map(
            (module) => (
              title: module.title,
              topic:
                  current ??
                  _studyLibraryFolder(module.category).split('/').first,
              path: '/study/${Uri.encodeComponent(module.id)}',
              keywords: '${module.category} ${module.description}',
              questionCount: module.questions.length,
            ),
          ),
      ...(packs.value ?? const <CatalogPack>[])
          .where(
            (pack) =>
                (current == null ||
                    pack.category.split('/').first == current) &&
                _quizPreparations.containsKey(playableQuizId(pack.id)),
          )
          .map(
            (pack) => (
              title: pack.displayTitle,
              topic: current ?? pack.category.split('/').first,
              path:
                  '/quiz/${Uri.encodeComponent(playableQuizId(pack.id))}/prepare?read=1',
              keywords: pack.searchableText,
              questionCount: pack.questions,
            ),
          ),
    ]..sort((a, b) => a.title.compareTo(b.title));
    final references = <_GameLink>[
      for (final item in _libraryTopics(context))
        if (_libraryTopicPath(item.id).startsWith('/library/topic/'))
          (
            title: item.title,
            topic: item.folder.split('/').first,
            keywords: item.folder,
            path: _libraryTopicPath(item.id),
            questionCount: 0,
          ),

      for (final item in TopicCollections.groups)
        (
          title: ru ? item.$3 : item.$4,
          topic: t('Подборки', 'Collections'),
          path: '/topics/${item.$1}',
          keywords: '${item.$3} ${item.$4} ${item.$5} ${item.$6}',
          questionCount: 0,
        ),
      for (final entry in [
        (
          '/atlas/map-preview',
          'Карта мира',
          'World map',
          'география страны столицы атлас',
        ),
        (
          '/atlas/history-map',
          'Историческая карта',
          'Historical map',
          'история границы события атлас',
        ),
        (
          '/play/organs?read=1',
          'Атлас человека',
          'Human anatomy atlas',
          'анатомия органы кости скелет 3d',
        ),
        (
          '/play/elements?read=1',
          'Таблица Менделеева',
          'Periodic table',
          'элементы химия наука',
        ),
        ('/atlases', 'Все атласы', 'All atlases', 'интерактивные атласы'),
      ])
        (
          title: t(entry.$2, entry.$3),
          topic: t('Атласы', 'Atlases'),
          path: entry.$1,
          keywords: entry.$4,
          questionCount: 0,
        ),
    ];
    String normalize(String value) => value.toLowerCase().replaceAll('ё', 'е');
    final sectionByPath = <String, String>{
      for (final e in _pictureSections.entries)
        for (final id in e.value) '/play/$id': e.key,
      for (final e in _pictureSections.entries)
        for (final id in e.value) '/play/$id?read=1': e.key,
      ...groupSections,
      for (final e in groupSections.entries) '${e.key}&read=1': e.value,
    };
    final articleArt = <String, String>{};

    for (final m in modules.value ?? const <StudyModule>[]) {
      final path = '/study/${Uri.encodeComponent(m.id)}';
      sectionByPath[path] = sectionByPath['$path/practice'] =
          sports?.sections[m.id] ?? m.category;
      final photo =
          sports?.photos[m.id] ??
          (overview ? null : _articleCover.firstMatch(m.articleMarkdown))
              ?.group(1);
      if (photo != null)
        articleArt[path] = articleArt['$path/practice'] = photo;
    }
    for (final p in packs.value ?? const <CatalogPack>[]) {
      final id = playableQuizId(p.id);
      final section = p.category.split('/').last;
      sectionByPath[_quizLocation(id, null, null, play: true)] = section;
      sectionByPath['/quiz/${Uri.encodeComponent(id)}/prepare?read=1'] =
          section;
    }
    final sections =
        (theory
                ? theoryResults
                : [...?groups[current], if (current == 'Спорт') ...sportGames])
            .map((g) => sectionByPath[g.path])
            .whereType<String>()
            .toSet()
            .toList()
          ..sort();
    final selectedSection = sections.contains(widget.section)
        ? widget.section
        : null;
    void setSection(String? value) => context.push(
      Uri(
        path: '/quizipedia',
        queryParameters: {
          if (current != null) 'topic': current,
          if (theory) 'mode': 'theory',
          if (value != null) 'section': value,
        },
      ).toString(),
    );
    final words = normalize(_query).trim().split(RegExp(r'\s+'));
    final results = overview
        ? const <_GameLink>[]
        : (theory
                  ? theoryResults
                  : (current == null
                        ? [
                            ...games,
                            ...sportGames,
                            ...references,
                            ...theoryResults.where((g) => g.questionCount == 0),
                          ]
                        : [
                            ...?groups[current],
                            if (current == 'Спорт') ...sportGames,
                          ]))
              .where((g) {
                if (current != null &&
                    selectedSection != null &&
                    sectionByPath[g.path] != selectedSection)
                  return false;
                if (current == 'Спорт' &&
                    _query.trim().isEmpty &&
                    selectedSection == null &&
                    groupSections.containsKey(
                      g.path.replaceFirst('&read=1', ''),
                    ))
                  return false;
                final text = normalize(
                  '${g.title} ${g.topic} ${label(g.topic)} ${g.keywords}',
                );
                return words.every(text.contains);
              })
              .toList();
    if (words.first.isNotEmpty) {
      final query = normalize(_query.trim());
      int rank(_GameLink link) {
        final title = normalize(link.title);
        if (title == query) return 0;
        if (title.startsWith(query)) return 1;
        if (words.every(title.contains)) return 2;
        return 3;
      }

      results.sort((a, b) {
        final order = rank(a).compareTo(rank(b));
        return order != 0 ? order : a.title.compareTo(b.title);
      });
    }
    final header = Text(
      overview
          ? t('Быстрый старт', 'Quick play')
          : current == null
          ? t('Результаты поиска', 'Search results')
          : label(current),
      style: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -.45,
        fontSize: 26,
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
                    'Найти тему, атлас или квиз',
                    'Search topics, atlases and games',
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
            filled: true,
            fillColor: colors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: colors.primary, width: 1.5),
            ),
          ),
        );
        final disciplineMenu = DropdownButtonFormField<String>(
          key: ValueKey((current, theory, selectedSection)),
          initialValue: selectedSection ?? '',
          isExpanded: true,
          decoration: InputDecoration(
            labelText: t('Вид спорта', 'Sport discipline'),
            isDense: true,
            filled: true,
            fillColor: colors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
          items: [
            DropdownMenuItem(
              value: '',
              child: Text(t('Все дисциплины', 'All disciplines')),
            ),
            for (final section in sections)
              DropdownMenuItem(
                value: section,
                child: Text(
                  ru ? section : sports?.english[section] ?? section,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (value) => setSection(value == '' ? null : value),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.arrow_back_rounded),
                            label: Text(t('Все темы', 'All topics')),
                            onPressed: () => context.canPop()
                                ? context.pop()
                                : context.go('/quizipedia'),
                          ),
                          if (switch (current) {
                                'Спорт' => 'athletes',
                                'Кино' => 'films',
                                'Люди' => 'notablePeople',
                                'Еда' || 'Гастрономия' => 'worldDishes',
                                _ => null,
                              }
                              case final collection?)
                            TextButton.icon(
                              icon: const Icon(Icons.tune_rounded),
                              label: Text(t('Теги', 'Tags')),
                              onPressed: () =>
                                  open(catalogTagsRoute(collection)),
                            ),
                        ],
                      ),
                    if (current != null)
                      SegmentedButton<bool>(
                        key: const Key('topic-mode-toggle'),
                        segments: [
                          ButtonSegment(
                            value: false,
                            label: Text(t('Практика', 'Practice')),
                            icon: const Icon(Icons.play_arrow_rounded),
                          ),
                          ButtonSegment(
                            value: true,
                            label: Text(t('Теория', 'Theory')),
                            icon: const Icon(Icons.menu_book_outlined),
                          ),
                        ],
                        selected: {theory},
                        onSelectionChanged: (selection) => context.replace(
                          Uri(
                            path: '/quizipedia',
                            queryParameters: {
                              'topic': current,
                              if (selection.first) 'mode': 'theory',
                              if (selectedSection != null)
                                'section': selectedSection,
                            },
                          ).toString(),
                        ),
                      ),
                    if (!overview) ...[header, const SizedBox(height: 8)],
                    searchBox,
                    if (current != null && sections.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: current == 'Спорт'
                            ? width >= 560
                                  ? Row(
                                      children: [
                                        SizedBox(
                                          width: min(270, width * .42),
                                          child: disciplineMenu,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: _query.trim().isEmpty
                                              ? _SportQuickFilters(
                                                  sections: sections,
                                                  selectedSection:
                                                      selectedSection,
                                                  english:
                                                      sports?.english ??
                                                      const {},
                                                  ru: ru,
                                                  onSelect: setSection,
                                                )
                                              : const SizedBox.shrink(),
                                        ),
                                      ],
                                    )
                                  : Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        disciplineMenu,
                                        const SizedBox(height: 6),
                                        if (_query.trim().isEmpty)
                                          _SportQuickFilters(
                                            sections: sections,
                                            selectedSection: selectedSection,
                                            english:
                                                sports?.english ?? const {},
                                            ru: ru,
                                            onSelect: setSection,
                                          ),
                                      ],
                                    )
                            : DropdownButtonFormField<String>(
                                key: ValueKey((
                                  current,
                                  theory,
                                  selectedSection,
                                )),
                                initialValue: selectedSection ?? '',
                                isExpanded: true,
                                decoration: InputDecoration(
                                  labelText: t('Подтема', 'Subtopic'),
                                  isDense: true,
                                ),
                                items: [
                                  DropdownMenuItem(
                                    value: '',
                                    child: Text(
                                      t('Все подтемы', 'All subtopics'),
                                    ),
                                  ),
                                  for (final section in sections)
                                    DropdownMenuItem(
                                      value: section,
                                      child: Text(
                                        ru
                                            ? section
                                            : sports?.english[section] ??
                                                  section,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (value) =>
                                    setSection(value == '' ? null : value),
                              ),
                      ),
                    if (overview) ...[
                      if (!short) ...[
                        const SizedBox(height: 16),
                        header,
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final (id, topic, caption) in [
                              ('flags', 'География', t('Флаги', 'Flags')),
                              ('songTitles', 'Музыка', t('Песни', 'Songs')),
                              (
                                'childhoodPhotos',
                                'Люди',
                                t('Детство', 'Childhood'),
                              ),
                            ]) ...[
                              if (id != 'flags') const SizedBox(width: 8),
                              Expanded(
                                child: _QuickQuiz(
                                  label: games
                                      .firstWhere((g) => g.path == '/play/$id')
                                      .title,
                                  caption: caption,
                                  topic: topic,
                                  narrow: width < 640 * scale,
                                  onTap: () => open('/play/$id'),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                      SizedBox(height: short ? 4 : 16),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t('Выбрать тему', 'Choose a topic'),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (width >= 540 * scale)
                            TextButton.icon(
                              onPressed: () => open('/quizipedia/tags'),
                              icon: const Icon(Icons.tune_rounded),
                              label: Text(t('Квиз по тегам', 'Quiz by tags')),
                            )
                          else
                            IconButton(
                              tooltip: t('Квиз по тегам', 'Quiz by tags'),
                              icon: const Icon(Icons.tune_rounded),
                              onPressed: () => open('/quizipedia/tags'),
                            ),
                          PopupMenuButton<String>(
                            tooltip: t('Ещё', 'More'),
                            icon: const Icon(Icons.more_horiz_rounded),
                            onSelected: open,
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: '/quizipedia/tags',
                                child: Text(t('Квиз по тегам', 'Quiz by tags')),
                              ),
                              PopupMenuItem(
                                value: '/library?browse=1',
                                child: Text(
                                  t('Фильтры каталога', 'Catalog filters'),
                                ),
                              ),
                              PopupMenuItem(
                                value: '/session',
                                child: Text(
                                  t(
                                    'Сеанс и настройки',
                                    'Session and settings',
                                  ),
                                ),
                              ),
                            ],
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
                                quizCount:
                                    (groups[topic]?.length ?? 0) +
                                    (readOnly[topic] ?? 0),
                                questionCount:
                                    (groups[topic] ?? const <_GameLink>[]).fold(
                                      0,
                                      (sum, game) => sum + game.questionCount,
                                    ),
                                onTap: () => open(
                                  Uri(
                                    path: '/quizipedia',
                                    queryParameters: {
                                      'topic': topic,
                                      if (!groups.containsKey(topic))
                                        'mode': 'theory',
                                    },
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
                    final uri = Uri.parse(game.path);
                    final id = uri.pathSegments.length > 1
                        ? uri.pathSegments[1]
                        : '';
                    final series = theory ? null : _seriesLink(game);
                    final isQuiz =
                        !theory &&
                        game.questionCount > 0 &&
                        (uri.path.startsWith('/play/') ||
                            uri.path.endsWith('/practice') ||
                            uri.path.startsWith('/quiz/'));
                    final level = packLevels[id] ?? topicLevel(id);
                    final coverFile = _gameCovers[game.path.split('?').first];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        key: ValueKey(game.path),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),

                        leading: _TopicThumb(
                          topic: game.topic,
                          id: id,
                          practice: isQuiz,
                          image:
                              groupPhotos[game.path.replaceFirst(
                                '&read=1',
                                '',
                              )] ??
                              articleArt[game.path] ??
                              (coverFile == null
                                  ? null
                                  : 'assets/quizipedia/$coverFile'),
                        ),
                        title: Text(game.title),
                        subtitle: isQuiz
                            ? _QuizMeta(
                                count: game.questionCount,
                                level: level,
                                ru: ru,
                                series: series == null
                                    ? 0
                                    : uri.path.startsWith('/quiz/')
                                    ? questionRoundCount(game.questionCount)
                                    : chapterCount(game.questionCount),
                              )
                            : Text(label(game.topic)),
                        trailing: Icon(
                          theory || game.questionCount == 0
                              ? Icons.menu_book_rounded
                              : series != null
                              ? Icons.view_list_rounded
                              : Icons.play_circle_fill_rounded,
                          color: colors.primary,
                        ),
                        onTap: () => open(series ?? game.path),
                      ),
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

class _SportQuickFilters extends StatelessWidget {
  const _SportQuickFilters({
    required this.sections,
    required this.selectedSection,
    required this.english,
    required this.ru,
    required this.onSelect,
  });

  final List<String> sections;
  final String? selectedSection;
  final Map<String, String> english;
  final bool ru;
  final ValueChanged<String?> onSelect;

  @override
  Widget build(BuildContext context) {
    final quick = const ['Футбол', 'Хоккей', 'Баскетбол', 'Теннис'];
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final sport in quick)
          if (sections.contains(sport))
            ChoiceChip(
              label: Text(ru ? sport : english[sport] ?? sport),
              selected: selectedSection == sport,
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              onSelected: (on) => onSelect(on ? sport : null),
            ),
      ],
    );
  }
}

class _TopicCover extends StatelessWidget {
  const _TopicCover({
    required this.compact,
    required this.title,
    required this.topic,
    required this.quizCount,
    required this.questionCount,
    required this.onTap,
  });

  final bool compact;
  final String title, topic;
  final int quizCount, questionCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    String quantity(int n, List<String> forms, String singular, String plural) {
      final last = n % 10;
      final index = n % 100 >= 11 && n % 100 <= 14
          ? 2
          : last == 1
          ? 0
          : last >= 2 && last <= 4
          ? 1
          : 2;
      final word = ru
          ? forms[index]
          : n == 1
          ? singular
          : plural;
      final formatted = n.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => ru ? ' ' : ',',
      );
      return '$formatted $word';
    }

    final topics = quantity(
      quizCount,
      ['подтема', 'подтемы', 'подтем'],
      'subtopic',
      'subtopics',
    );
    final questions = quantity(
      questionCount,
      ['вопрос', 'вопроса', 'вопросов'],
      'question',
      'questions',
    );
    final art = Image.asset(
      catThemeArtAsset(topic),
      cacheWidth: compact ? 160 : 490,
      fit: BoxFit.cover,
      alignment: const Alignment(0, -.32),
      excludeFromSemantics: true,
    );
    final titleStyle = theme.textTheme.titleMedium!.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: -.3,
    );
    final meta = theme.textTheme.labelMedium!.copyWith(
      color: colors.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    return Semantics(
      button: true,
      label: '$title, $topics, $questions',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: colors.surfaceContainerLow,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colors.outlineVariant),
          ),
          child: InkWell(
            onTap: onTap,
            child: compact
                ? Row(
                    children: [
                      SizedBox(width: 76, height: 92, child: art),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: titleStyle,
                              ),
                              Text(topics, style: meta),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AspectRatio(aspectRatio: 2.05, child: art),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 9, 12, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: titleStyle),
                            const SizedBox(height: 3),
                            Text(topics, style: meta),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _QuickQuiz extends StatelessWidget {
  const _QuickQuiz({
    required this.label,
    required this.caption,
    required this.topic,
    required this.narrow,
    required this.onTap,
  });
  final String label, caption, topic;
  final bool narrow;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final art = ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.asset(
        catThemeArtAsset(topic),
        width: narrow ? 42 : 58,
        height: narrow ? 42 : 58,
        cacheWidth: 152,
        fit: BoxFit.cover,
      ),
    );
    final play = Icon(
      Icons.play_circle_fill_rounded,
      size: 24,
      color: colors.primary,
    );
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: colors.surfaceContainerLow,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(narrow ? 6 : 10),
            child: narrow
                ? Column(
                    children: [
                      Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: art,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 12,
                              backgroundColor: colors.surfaceContainerLow,
                              child: play,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        caption,
                        style: theme.textTheme.labelMedium!.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  )
                : Row(
                    children: [
                      art,
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(label, style: theme.textTheme.labelLarge),
                      ),
                      play,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _TopicThumb extends StatelessWidget {
  const _TopicThumb({
    required this.topic,
    required this.id,
    required this.practice,
    this.image,
  });
  final String topic, id;
  final bool practice;
  final String? image;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final badge = switch (id) {
      'flags' => Icons.flag_rounded,
      'films' => Icons.movie_creation_rounded,
      'actors' => Icons.theater_comedy_rounded,
      'athletes' => Icons.emoji_events_rounded,
      'sportsTeams' => Icons.stadium_rounded,
      'hits' || 'songTitles' => Icons.headphones_rounded,
      'presenters' => Icons.live_tv_rounded,
      'childhoodPhotos' => Icons.child_care_rounded,
      'notablePeople' => Icons.groups_rounded,
      'painters' || 'paintings' => Icons.palette_rounded,
      'elements' || 'name-element' => Icons.science_rounded,
      'fact-sky' => Icons.bedtime_rounded,
      'fact-countries' => Icons.public_rounded,
      'fact-landmarks' => Icons.account_balance_rounded,
      'bones' || 'organs' => Icons.accessibility_new_rounded,
      _ when id.contains('capital') => Icons.location_city_rounded,
      _ when id.contains('flag') => Icons.flag_rounded,
      _ when id.contains('music') => Icons.music_note_rounded,
      _ when id.contains('film') => Icons.movie_rounded,
      _ when id.startsWith('fact-') => Icons.lightbulb_rounded,
      _ => Icons.quiz_rounded,
    };
    final fallback = catThemeArtAsset(topic);
    return SizedBox.square(
      dimension: 56,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Image.asset(
              practice ? fallback : image ?? fallback,
              cacheWidth: 168,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              alignment: topic == 'Спорт'
                  ? Alignment.topCenter
                  : Alignment.center,
              errorBuilder: (_, _, _) => Icon(badge),
            ),
          ),
          if (practice)
            Align(
              alignment: Alignment.bottomRight,
              child: Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.surfaceContainerLow,
                    width: 1.5,
                  ),
                ),
                child: image == null
                    ? Icon(badge, size: 16, color: colors.onPrimaryContainer)
                    : ClipOval(
                        child: Image.asset(
                          image!,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          cacheWidth: 78,
                          excludeFromSemantics: true,
                          errorBuilder: (_, _, _) => Icon(badge, size: 16),
                        ),
                      ),
              ),
            ),
        ],
      ),
    );
  }
}
