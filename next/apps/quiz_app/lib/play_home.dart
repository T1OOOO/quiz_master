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

const _gameCovers = {
  '/play/fact-food': 'cover-food.webp',
  '/play/organs': 'preview-anatomy-orientation.webp',
  '/play/bones': 'preview-skeleton-display.png',
  '/play/fact-organs': 'preview-brain-display.png',
  '/play/fact-vascular': 'preview-anatomy-orientation.webp',
  '/play/fact-endocrine': 'preview-endocrine.webp',
  '/play/athletes': 'sport-athlete-pele-thumb.webp',
  '/play/sportsTeams': 'sport-team-ajax-thumb.webp',
  '/play/pasta': 'cover-pasta.webp',
  '/play/dumplings': 'cover-dumplings.webp',
  '/play/salads': 'cover-salads.webp',
  '/play/bread': 'cover-bread.webp',
  '/play/worldDishes': 'cover-worldDishes.webp',
  '/play/cocktails': 'cover-cocktails.webp',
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
  'Кошки': ['cats'],
  'Собаки': ['dogs'],
  'Птицы': ['birds'],
  'Дикие животные': ['animals', 'rareAnimals', 'fact-animals'],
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
  // Keep the complementary country and flag rounds together.  Previously
  // they were separated between a generic "Countries" shelf, theory and the
  // map, so a learner had to know their individual route to continue.
  'Страны и флаги': ['flags', 'fact-countries'],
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
  (
    'greek-family',
    'Мифология',
    'Родословная древнегреческих богов',
    'Ancient Greek gods family tree',
  ),
  (
    'royal-family',
    'История',
    'Династии Англии и Британии',
    'English and British monarchs',
  ),
  ('elements', 'Наука', 'Химия вокруг нас', 'Everyday chemistry'),
  (
    'name-element',
    'Наука',
    'Узнай элемент по свойствам',
    'Identify elements by properties',
  ),
  ('films', 'Кино', 'Фильмы и афиши', 'Films and posters'),
  ('actors', 'Кино', 'Актёры и роли', 'Actors and roles'),
  ('hits', 'Музыка', 'Хиты с 1960-х', 'Popular songs since the 1960s'),
  ('organs', 'Биология', 'Найди орган', 'Find the organ'),
  ('bones', 'Биология', 'Найди кости', 'Find the bones'),
];

String? _varietyTopic(String section) => switch (section) {
  'Животные' || 'Растения' || 'Природа' => 'Природа',
  'Еда' || 'Мясо' || 'Напитки' || 'Выпечка и десерты' => 'Гастрономия',
  'Техника' => 'Техника',
  'Стиль' => 'Люди',
  'Культура и досуг' || 'Искусство' => 'Искусство',
  'История и вещи' => 'История',
  'Наука и логика' => 'Наука',
  'Люди' => 'Люди',
  _ => null,
};

const _varietySectionEnglish = {
  'Животные': 'Animals',
  'Растения': 'Plants',
  'Природа': 'Nature',
  'Еда': 'Food',
  'Мясо': 'Meat',
  'Напитки': 'Drinks',
  'Выпечка и десерты': 'Baking and desserts',
  'Техника': 'Technology',
  'Стиль': 'Style',
  'Культура и досуг': 'Culture and leisure',
  'Искусство': 'Art',
  'История и вещи': 'History and objects',
  'Наука и логика': 'Science and logic',
  'Люди': 'People',
};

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
  'works' || 'notions' => 'Искусство',
  'people' => 'Люди',
  'greek' ||
  'norse' ||
  'egypt' ||
  'mesopotamia' ||
  'slavic' ||
  'celtic' ||
  'japan' ||
  'india' ||
  'mesoamerica' => 'Мифология',
  'brands' => 'Техника',
  _ => 'История',
};

Widget? _directGame(
  BuildContext context,
  String id, {
  bool read = false,
  String? group,
  String? fields,
}) {
  if (id == 'greek-family' || id == 'royal-family') {
    final item = _specialGames.firstWhere((g) => g.$1 == id);
    return Scaffold(
      appBar: AppBar(
        actions: const [_VarietyFeedback()],
        title: Text(
          id == 'greek-family'
              ? (Localizations.localeOf(context).languageCode == 'ru'
                    ? 'Боги Древней Греции'
                    : 'Ancient Greek gods'.tr)
              : (Localizations.localeOf(context).languageCode == 'ru'
                    ? item.$3
                    : item.$4),
          maxLines: 2,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      body: SafeArea(
        child: SizedBox.expand(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: FamilyExplorer(
              royal: id == 'royal-family',
              showTitle: false,
            ),
          ),
        ),
      ),
    );
  }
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
    'elements' => const ElementTrainingPage(
      clues: everydayElements,
      initialMode: ElementTrainingMode.name,
    ),
    'name-element' => const ElementTrainingPage(
      clues: propertyElements,
      initialMode: ElementTrainingMode.name,
    ),
    _
        when id.startsWith('fact-') &&
            factPracticeSections.containsKey(id.substring(5)) =>
      FactPracticePage(
        scope: id.substring(5),
        title:
            homeChapterIndex['play/$id']
                    ?.where((r) => r[4] == (fields ?? ''))
                    .firstOrNull?[Localizations.localeOf(context)
                            .languageCode ==
                        'ru'
                    ? 0
                    : 1]
                as String?,
        fields: fields?.split(",").toSet(),
        startImmediately: !read,
      ),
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
  const _PlayHome({
    super.key,
    required this.atlasCards,
    this.topic,
    this.mode,
    this.section,
  });
  final List<Widget> atlasCards;
  final String? topic, section;
  final String? mode;
  @override
  ConsumerState<_PlayHome> createState() => _PlayHomeState();
}

class _PlayHomeState extends ConsumerState<_PlayHome> {
  final _searchKey = GlobalKey();
  String? _branch;
  final _tocSearch = TextEditingController();
  void _showBranch(String? key) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _tocSearch.clear();
      _branch = key == _branch ? null : key;
    });
  }

  final _catalogScroll = ScrollController();
  final _search = TextEditingController();
  String _query = '';
  String? _countryFilter;
  @override
  void didUpdateWidget(_PlayHome oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.topic != widget.topic || oldWidget.mode != widget.mode) {
      _branch = null;
      _countryFilter = null;
      _tocSearch.clear();
    }
  }

  bool get _theory => widget.mode == 'theory';
  @override
  void dispose() {
    _catalogScroll.dispose();
    _tocSearch.dispose();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final strings = AppLocalizations.of(context)!;
    String t(String russian, String english) => ru ? russian : english.tr;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final packs = ref.watch(discoveryCatalogProvider);

    final compact = widget.topic == null && _query.trim().isEmpty && !_theory;
    final modules = compact
        ? const AsyncData<List<StudyModule>>([])
        : ref.watch(studyModulesProvider);
    final current = widget.topic;
    final sports = current == 'Спорт' || _query.trim().isNotEmpty
        ? ref.watch(_sportsDirectory).value
        : null;
    final groupSections = <String, String>{};
    final sportGames = <_GameLink>[];
    for (final r in sports?.rounds ?? []) {
      final path = Uri(
        path: '/play/${r.id}',
        queryParameters: {'group': r.group},
      ).toString();
      final discipline = r.group.split(' · ').first as String;
      final sport = ru ? discipline : sports!.english[discipline] ?? discipline;
      final kind = r.id == 'athletes'
          ? strings.uiAthletes
          : r.group.endsWith('Сборная')
          ? strings.uiNationalTeams
          : strings.uiClubsAndVenues;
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
              : ''.tr,
          questionCount: playableQuestionCount(item.id),
        ),
      for (final (id, category, russian, english) in _specialGames)
        (
          title: t(russian, english),
          topic: category,
          path: '/play/$id',
          keywords: '',
          questionCount: {'organs', 'bones'}.contains(id)
              ? 6
              : id.endsWith('-family')
              ? 0
              : playableQuestionCount(id),
        ),
      for (final entry in factPracticeSections.entries)
        (
          title: ru
              ? 'Факты: ${entry.value.$1}'
              : uiText('Facts: {0}', [entry.value.$2.tr]),
          topic: _factTopic(entry.key),
          path: '/play/fact-${entry.key}',
          keywords: '',
          questionCount: playableQuestionCount('fact-${entry.key}'),
        ),
      // Every illustrated collection has its own round; listing them here
      // keeps the catalogue from being dominated by a few large families.
      for (final item in _varietyItems)
        if (item.kind != null || item.guideOnly)
          if (_varietyTopic(item.section) case final topic?)
            (
              title: item.label(ru),
              topic: topic,
              path: item.game,
              keywords: '${item.title} ${item.description}',
              questionCount: int.parse(item.countLabel(ru)),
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
      if (compact)
        for (final row in _studySummaries)
          (
            title: ru
                ? row[1] as String
                : (studyTitlesEn[row[0]] ?? row[1] as String).tr,
            topic: _studyLibraryFolder(row[2] as String).split('/').first,
            path: '/study/${row[0]}/practice',
            keywords: row[2] as String,
            questionCount: row[3] as int,
          ),
      for (final module in modules.value ?? const <StudyModule>[])
        if (module.questions.length >= 20)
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
    final leaves = <String, List<_Leaf>>{
      for (final game in games) game.path: _leaves(game, homeChapterIndex, ru),
    };
    for (final game in games) {
      groups.putIfAbsent(game.topic, () => []).add(game);
    }
    // Short self-checks belong to the article, not to the quiz catalogue.
    final readOnly = <String, int>{};
    final referencesByCategory = <String, List<StudyModule>>{};
    final articleLabels = <String, String>{};
    final referenceCategories = <String, String>{};
    for (final module in modules.value ?? const <StudyModule>[]) {
      if (module.questions.length >= 20) continue;
      (referencesByCategory[module.category] ??= []).add(module);
      articleLabels['/study/${Uri.encodeComponent(module.id)}'] =
          _referenceKind(module.category, ru);
    }
    final directories = <_GameLink>[];
    for (final entry in referencesByCategory.entries) {
      final category = entry.key;
      final entries = entry.value;
      final topic = _studyLibraryFolder(category).split('/').first;
      readOnly.update(topic, (n) => n + 1, ifAbsent: () => 1);
      if (entries.length == 1) continue;
      final path = Uri(
        path: '/study',
        queryParameters: {'category': category},
      ).toString();
      referenceCategories[path] = category;
      articleLabels[path] = t(
        'Статей: ${entries.length}',
        'Articles: ${entries.length}',
      );
      directories.add((
        title: switch (category) {
          'Известные спортсмены' => t(
            'Биографии спортсменов',
            'Athlete biographies',
          ),
          'Команды и клубы' => t('Справочник команд', 'Team directory'),
          _ =>
            ru
                ? 'Справочник «$category»'
                : uiText('{0} · Reference', [categoryLabel(context, category)]),
        },
        topic: topic,
        path: path,
        keywords: category,
        questionCount: 0,
      ));
    }
    final categories = {...groups.keys, ...readOnly.keys}.toList()
      ..sort((a, b) {
        const order = [
          'Новый Год',
          'Миксы',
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
        // Countries, flags and capitals form one large family of rounds; it
        // closes the list so the general topics are met first.
        int rank(String key) => key == 'География'
            ? order.length + 1
            : order.contains(key)
            ? order.indexOf(key)
            : order.length;
        final difference = rank(a).compareTo(rank(b));
        return difference == 0 ? a.compareTo(b) : difference;
      });
    String label(String topic) => topic == 'Новый Год'
        ? t('Новый год', 'New Year')
        : categoryLabel(context, topic);
    final overview = current == null && _query.trim().isEmpty;
    final theory = _theory || (current != null && !groups.containsKey(current));
    final theoryResults = <_GameLink>[
      for (final game in [...games, ...sportGames])
        if ((current == null || game.topic == current) &&
            game.path.startsWith('/play/') &&
            !game.path.startsWith('/play/fact-') &&
            game.path != '/play/name-element')
          (
            title: game.title,
            topic: game.topic,
            keywords: game.keywords,
            path: game.path.contains('?')
                ? '${game.path}&read=1'
                : '${game.path}?read=1',
            questionCount: game.questionCount,
          ),
      if (_query.trim().isEmpty)
        ...directories.where((g) => g.topic == current),
      ...(modules.value ?? const <StudyModule>[])
          .where(
            (module) =>
                (current == null ||
                    _studyLibraryFolder(module.category).split('/').first ==
                        current) &&
                (module.questions.length >= 20 ||
                    _query.trim().isNotEmpty ||
                    referencesByCategory[module.category]!.length == 1),
          )
          .map(
            (module) => (
              title: module.title,
              topic:
                  current ??
                  _studyLibraryFolder(module.category).split('/').first,
              path: '/study/${Uri.encodeComponent(module.id)}',
              keywords: '${module.category} ${module.description}',
              questionCount: module.questions.length < 20
                  ? 0
                  : module.questions.length,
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
    // A quiz and its reading share a row, even when the quiz opens a series.
    final readingByGame = <String, String>{
      for (final item in theoryResults)
        if (item.path.endsWith('read=1') && item.path.startsWith('/play/'))
          item.path.substring(0, item.path.length - 7): item.path
        else if (item.path.startsWith('/study/') && item.questionCount > 0)
          '${item.path}/practice': item.path
        else if (item.path.startsWith('/quiz/'))
          item.path.replaceFirst('/prepare?read=1', '?play=1'): item.path,
    };
    final studySeries = <String, String>{};
    for (final game in games) {
      final reading = readingByGame[game.path];
      final path = _seriesLink(game);
      if (reading == null || path == null) continue;
      if (path.startsWith('/series/play/') &&
          _specialGames.any((e) => e.$1 == path.split('/').last))
        continue;
      studySeries[reading] = '$path?read=1';
    }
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
          topic: strings.uiCollections,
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
          topic: strings.uiAtlases,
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
      for (final item in _varietyItems)
        if (item.kind != null || item.guideOnly) item.game: item.section,
    };
    for (final m in modules.value ?? const <StudyModule>[]) {
      final path = '/study/${Uri.encodeComponent(m.id)}';
      sectionByPath[path] = sectionByPath['$path/practice'] = switch (m.id) {
        'guinea-pigs' => 'Морские свинки',
        'nature' || 'nature-evolution' => 'Эволюция и природа',
        'geography-countries' => 'Страны и флаги',
        _ => sports?.sections[m.id] ?? m.category,
      };
    }
    for (final entry in referenceCategories.entries) {
      sectionByPath[entry.key] = entry.value;
    }
    for (final p in packs.value ?? const <CatalogPack>[]) {
      final id = playableQuizId(p.id);
      final section =
          id.startsWith('prep-flags-') || id.startsWith('prep-capitals-')
          ? 'Страны и флаги'
          : id.startsWith('cats-')
          ? 'Кошки'
          : id.startsWith('dogs-')
          ? 'Собаки'
          : id.startsWith('nature-raccoons-')
          ? 'Еноты'
          : p.category.split('/').last;
      sectionByPath[_quizLocation(id, null, null, play: true)] = section;
      sectionByPath['/quiz/${Uri.encodeComponent(id)}/prepare?read=1'] =
          section;
    }
    // Picture/fact rounds, packs and map exercises use different routes, but
    // are one country-learning cluster in the catalogue.
    for (final path in const [
      '/play/flags',
      '/play/flags?read=1',
      '/play/flags?play=1',
      '/play/fact-countries',
      '/play/fact-countries?read=1',
      '/study/geography-countries',
      '/study/geography-countries/practice',
      '/atlas/map-preview',
      '/atlas/map-preview?practice=outline',
      '/atlas/map-preview?practice=find',
    ]) {
      sectionByPath[path] = 'Страны и флаги';
    }
    for (final g in [...games, ...theoryResults]) {
      if (g.topic == 'Природа')
        sectionByPath.putIfAbsent(g.path, () => 'Дикие животные');
    }
    final topicGames = [
      ...?groups[current],
      if (current == 'Спорт') ...sportGames,
    ];
    final paired = {for (final game in topicGames) readingByGame[game.path]};
    final topicItems = [
      ...topicGames,
      ...theoryResults.where(
        (item) =>
            !paired.contains(item.path) &&
            !topicGames.any((g) => g.path == item.path),
      ),
    ];
    final sections =
        (theory ? theoryResults : topicItems)
            .map((g) => sectionByPath[g.path])
            .whereType<String>()
            .toSet()
            .toList()
          ..sort();
    final selectedSection = sections.contains(widget.section)
        ? widget.section
        : null;
    final natureDirectory =
        theory &&
        current == 'Природа' &&
        selectedSection == null &&
        _query.trim().isEmpty &&
        sections.isNotEmpty;
    String sectionName(String key) => ru
        ? key
        : key == 'Страны и флаги'
        ? 'Countries and flags'
        : _natureEnglish[key] ??
              sports?.english[key] ??
              _varietySectionEnglish[key]?.tr ??
              key;
    void setSection(String? value) {
      context.push(
        Uri(
          path: '/quizipedia',
          queryParameters: {
            if (current != null) 'topic': current,
            if (theory) 'mode': 'theory',
            if (value != null) 'section': value,
          },
        ).toString(),
      );
    }

    List<_GameLink> itemsIn(String section) =>
        (theory ? theoryResults : topicItems)
            .where((item) => sectionByPath[item.path] == section)
            .toList();
    void enterTopic(_GameLink game) {
      final series = _seriesLink(game);
      final reading = readingByGame[game.path];
      final target = theory
          ? studySeries[game.path] ?? series ?? game.path
          : (reading == null
                ? series ?? game.path
                : studySeries[reading] ?? reading);
      context.push(target);
    }

    final words = normalize(_query).trim().split(RegExp(r'\s+'));
    final countryFilters =
        current == 'География' &&
            !theory &&
            (selectedSection == null || selectedSection == 'Страны и флаги') &&
            _query.trim().isEmpty
        ? [
            for (final title in [
              t('Флаги мира', 'World flags'),
              t('Столицы мира', 'World capitals'),
              t('Страны на карте', 'Countries on the map'),
              t('Страноведение', 'Country profiles'),
            ])
              if (topicItems.any(
                (g) => leaves[g.path]?.any((l) => l.shelf == title) == true,
              ))
                title,
          ]
        : const <String>[];
    final filter = countryFilters.contains(_countryFilter)
        ? _countryFilter
        : null;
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
                        : topicItems))
              .where((g) {
                if (filter != null &&
                    !(leaves[g.path]?.any((l) => l.shelf == filter) ?? false))
                  return false;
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
                  '${g.title} ${g.topic} ${label(g.topic)} ${g.keywords} ${leaves[g.path]?.map((e) => "${e.title} ${e.shelf}").join(" ") ?? ""}',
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
          ? strings.uiQuickPlay
          : current == null
          ? strings.uiSearchResults
          : label(current),
      style: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -.45,
        fontSize: overview ? 18 : 24,
      ),
    );
    void open(String path) {
      FocusManager.instance.primaryFocus?.unfocus();
      context.push(path);
    }

    return LayoutBuilder(
      builder: (context, box) {
        final hasContents =
            current == null || sections.isNotEmpty || topicItems.isNotEmpty;
        final side = hasContents && box.maxWidth >= 660;
        final available = box.maxWidth - (side ? 270 : 0);
        final margin = max(16.0, (available - (overview ? 1240 : 1580)) / 2);
        final width = available - 2 * margin;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final short =
            MediaQuery.sizeOf(context).height < 480 && width >= 520 * scale;
        final shelves = [
          (
            t('Мир вокруг нас', 'Our world'),
            Icons.public_rounded,
            const ['Новый Год', 'Миксы', 'Природа', 'История'],
          ),
          (
            t('Наука и техника', 'Science and technology'),
            Icons.science_outlined,
            const ['Наука', 'Биология', 'Техника', 'Психология'],
          ),
          (
            t('Культура', 'Culture'),
            Icons.palette_outlined,
            const [
              'Кино',
              'Музыка',
              'Искусство',
              'Литература',
              'Мифология',
              'Филология',
              'Игры',
            ],
          ),
        ];
        final other = categories
            .where(
              (topic) =>
                  topic != 'География' &&
                  !shelves.any((entry) => entry.$3.contains(topic)),
            )
            .toList();
        shelves.add((
          t('Люди и увлечения', 'People and interests'),
          Icons.interests_outlined,
          other,
        ));
        shelves.add((
          t('Страны, флаги и карты', 'Countries, flags and maps'),
          Icons.flag_outlined,
          const ['География'],
        ));
        final offsets = <String, double>{};
        double preceding = 0;
        Widget shortcut(String topic, VoidCallback close) {
          final n =
              groups[topic]?.fold<int>(
                0,
                (n, g) => n + (leaves[g.path]?.length ?? 1),
              ) ??
              readOnly[topic]!;
          final plural = n % 100 >= 11 && n % 100 <= 14
              ? 'тем'
              : switch (n % 10) {
                  1 => 'тема',
                  2 || 3 || 4 => 'темы',
                  _ => 'тем',
                };
          void choose() {
            if (!overview || !offsets.containsKey(topic)) {
              _showBranch(topic);
              return;
            }
            close();
            if (_catalogScroll.hasClients) {
              final dest = (preceding + offsets[topic]!).clamp(
                0.0,
                _catalogScroll.position.maxScrollExtent,
              );
              _catalogScroll.jumpTo(dest);
            }
          }

          return Semantics(
            label:
                '${label(topic)}, $n ${ru
                    ? plural
                    : n == 1
                    ? "topic"
                    : "topics"}',
            button: true,
            expanded: overview ? null : _branch == topic,
            onTap: choose,
            excludeSemantics: true,
            child: _ContentsRow(
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: ColoredBox(
                    color: const Color(0xff12243b),
                    child: Image.asset(
                      catThemeArtAsset(topic),
                      width: 36,
                      height: 36,
                      fit: BoxFit.contain,
                      cacheWidth: 108,
                    ),
                  ),
                ),
                title: Text(
                  label(topic),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$n'),
                    Icon(
                      overview
                          ? Icons.arrow_downward_rounded
                          : _branch == topic
                          ? Icons.expand_less
                          : Icons.expand_more,
                      size: 18,
                      color: colors.primary,
                    ),
                  ],
                ),
                onTap: choose,
              ),
            ),
          );
        }

        final searchBox = TextField(
          key: _searchKey,
          controller: _search,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            hintText: current == null
                ? strings.uiSearchTopicsAtlasesAndGames
                : strings.uiSearchThisTopic,
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: strings.uiClear,
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _search.clear();
                      setState(() => _query = '');
                    },
                  ),
            filled: true,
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
        final heading = t('Оглавление', 'Contents');
        final all = current == 'Спорт'
            ? strings.uiAllDisciplines
            : strings.uiAllSubtopics;
        Widget sectionArt(String? section, double size) {
          final file = switch (section) {
            'География' => 'navigation',
            'География и страны' => 'coordinates',
            'Достопримечательности' => 'geo-landmarks',
            'Столицы' => 'geo-capitals-world',
            'Страны' || 'Страны и флаги' => 'globe',
            'Флаги' => 'flags-world',
            _ => null,
          };
          final animalArt = switch (section) {
            'Кошки' => 'assets/quizipedia/media-animals-maine_coon.jpg',
            'Собаки' => 'assets/quizipedia/media-animals-border_collie.jpg',
            'Птицы' => 'assets/quizipedia/media-thumb-animals-macaw.jpg',
            _ => null,
          };
          final asset =
              animalArt ??
              (file == null
                  ? catThemeArtAsset(current ?? 'География')
                  : 'assets/quizipedia/lesson-cat-$file.webp');
          return ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              asset,
              width: size,
              height: size,
              fit: BoxFit.contain,
              cacheWidth: 112,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => SizedBox.square(
                dimension: size,
                child: const Icon(Icons.collections_bookmark_outlined),
              ),
            ),
          );
        }

        Widget contents(VoidCallback close) => StatefulBuilder(
          builder: (context, update) {
            final isRoot = current == null;
            final branch = _branch;
            final query = normalize(_tocSearch.text).trim();
            final searchTerms = query.split(RegExp(r'\s+'));
            final showList =
                branch != null ||
                query.isNotEmpty ||
                (!isRoot && sections.isEmpty);
            final sectionOnly = !isRoot && branch != null;
            final gamesHere = !showList
                ? const <_GameLink>[]
                : isRoot
                ? (branch == null
                      ? (theory ? theoryResults : games)
                      : (!theory ? groups[branch] : null) ??
                            theoryResults
                                .where((g) => g.topic == branch)
                                .toList())
                : sectionOnly
                ? itemsIn(branch)
                : theory
                ? theoryResults
                : topicItems;
            final links = <Widget>[];
            final seen = <String>{};
            void append(_GameLink game, _Leaf? card) {
              final title = card?.title ?? game.title;
              final subject = card?.subject ?? label(game.topic);
              final path = card?.path ?? game.path;
              if (query.isNotEmpty &&
                  !searchTerms.every(
                    normalize('$title $subject ${label(game.topic)}').contains,
                  ))
                return;
              if (!seen.add(path)) return;
              void choose() {
                FocusManager.instance.primaryFocus?.unfocus();
                close();
                if (card != null) {
                  open(card.reading ?? card.path);
                } else {
                  enterTopic(game);
                }
              }

              links.add(
                ListTile(
                  key: ValueKey('toc:$path'),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  dense: true,
                  title: Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: subject == title
                      ? null
                      : Text(
                          subject,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                  trailing: Icon(
                    card == null && (theory || game.questionCount == 0)
                        ? Icons.menu_book_rounded
                        : Icons.play_circle_outline_rounded,
                    size: 20,
                    color: colors.primary,
                  ),
                  onTap: choose,
                ),
              );
            }

            for (final game in gamesHere) {
              final parts = leaves[game.path];
              if (parts != null && parts.isNotEmpty && !theory) {
                for (final part in parts) {
                  append(game, part);
                }
              } else {
                append(game, null);
              }
            }
            void browse() {
              close();
              if (isRoot) {
                open(
                  Uri(
                    path: '/quizipedia',
                    queryParameters: {
                      'topic': branch!,
                      if (theory || !groups.containsKey(branch))
                        'mode': 'theory',
                    },
                  ).toString(),
                );
              } else if (selectedSection != branch) {
                setSection(branch);
              }
            }

            final inline = <Widget>[
              if (branch != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    key: const Key('toc-browse'),
                    onPressed: browse,
                    icon: const Icon(Icons.grid_view_rounded, size: 17),
                    label: Text(strings.uiAllTopics),
                  ),
                ),
              if (links.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(strings.uiNoGamesMatchYourSearch),
                ),
              for (final link in links)
                Padding(
                  padding: const EdgeInsets.only(left: 14, bottom: 4),
                  child: Material(
                    color: colors.surfaceContainerHighest.withValues(
                      alpha: .46,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: link,
                  ),
                ),
            ];
            return Column(
              children: [
                if (box.maxHeight >= 126)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                    child: TextField(
                      key: const Key('toc-search'),
                      controller: _tocSearch,
                      onChanged: (_) => update(() {}),
                      style: theme.textTheme.bodyMedium,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: branch == null
                            ? strings.uiFindAChapter
                            : strings.uiSearchThisTopic,
                        hintMaxLines: 1,
                        prefixIcon: const Icon(Icons.search, size: 19),
                        suffixIcon: _tocSearch.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: strings.uiClear,
                                icon: const Icon(Icons.close, size: 18),
                                onPressed: () => update(_tocSearch.clear),
                              ),
                        filled: true,
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: KeyedSubtree(
                    key: ValueKey(query),
                    child: ListView(
                      key: const Key('catalogue-contents'),
                      primary: false,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
                      children: [
                        if (showList && branch == null)
                          ...inline
                        else ...[
                          if (current == null)
                            for (final (name, _, items) in shelves)
                              if (items.any(categories.contains)) ...[
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    8,
                                    12,
                                    6,
                                    4,
                                  ),
                                  child: Text(
                                    name,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: colors.primary,
                                    ),
                                  ),
                                ),
                                for (final topic in items)
                                  if (categories.contains(topic)) ...[
                                    shortcut(topic, close),
                                    if (branch == topic) ...inline,
                                  ],
                              ],
                          if (current != null)
                            for (final section in <String?>[
                              null,
                              ...sections,
                            ]) ...[
                              ListTile(
                                selected: selectedSection == section,
                                selectedTileColor: colors.primaryContainer,
                                selectedColor: colors.onPrimaryContainer,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                dense: true,
                                leading: sectionArt(section, 32),
                                title: Text(
                                  section == null ? all : sectionName(section),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                trailing: section == null
                                    ? null
                                    : Icon(
                                        branch == section
                                            ? Icons.expand_less
                                            : Icons.expand_more,
                                      ),
                                onTap: () {
                                  if (section != null) {
                                    _showBranch(section);
                                    return;
                                  }
                                  close();
                                  if (selectedSection != null) setSection(null);
                                },
                              ),
                              if (section != null && branch == section)
                                ...inline,
                            ],
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );

        Widget leafTile(
          _Leaf card,
          double w,
          double height,
          bool showSubject,
        ) => SizedBox(
          width: w,
          height: height,
          child: _TopicTile(
            key: ValueKey(card.path),
            title: card.title,
            visitKey: _visitKeys(Uri.parse(card.path)).lastOrNull,
            art: _chapterCover(card),
            details: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showSubject && card.title != card.subject)
                  Text(
                    card.subject,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        card.path.endsWith('-family')
                            ? t('Интерактивная схема', 'Interactive tree')
                            : card.path.startsWith('/play/fact-') ||
                                  card.path.startsWith('/varieties/')
                            ? t(
                                'В базе · ${card.count}',
                                'Bank · ${card.count}',
                              )
                            : strings.uiQuestionsCount(card.count),
                        style: theme.textTheme.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (card.reading != null)
                      IconButton(
                        tooltip: t('Сразу к практике', 'Start practice'),
                        key: ValueKey('practice:${card.path}'),
                        onPressed: () => open(card.path),
                        constraints: const BoxConstraints.tightFor(
                          width: 40,
                          height: 40,
                        ),
                        icon: const Icon(
                          Icons.play_circle_outline_rounded,
                          size: 24,
                        ),
                      ),
                  ],
                ),
              ],
            ),
            onTap: () => open(card.reading ?? card.path),
          ),
        );

        Widget catalogue() {
          final layout = _topicGrid(
            context,
            width,
          ) as SliverGridDelegateWithFixedCrossAxisCount;
          final columns = layout.crossAxisCount;
          final w = (width - 24 - 12 * (columns - 1)) / columns;
          final h = layout.mainAxisExtent!;
          final headings = <int, (String, int)>{};
          final firstHeaders = <int>{};
          final rows = <({String topic, List<_Leaf> cards})>[];
          final seen = <String>{};
          final bar = 48.0 * max(scale, 1.0);
          final headingHeight = 30 + bar;
          var offset = 0.0;
          for (final topic in categories) {
            final cards = <_Leaf>[];
            for (final game in groups[topic] ?? const <_GameLink>[]) {
              final parts = leaves[game.path] ?? const <_Leaf>[];
              if (parts.isEmpty) {
                if (seen.add(game.path))
                  cards.add((
                    path: game.path,
                    title: game.title,
                    subject: game.title,
                    topic: topic,
                    shelf: label(topic),
                    art: (_gameCovers[game.path] == null
                        ? catThemeArtAsset(topic)
                        : 'assets/quizipedia/${_gameCovers[game.path]}'),
                    count: game.questionCount,
                    reading: readingByGame[game.path],
                  ));
              } else {
                for (final card in parts) {
                  if (seen.add(card.path)) cards.add(card);
                }
              }
            }
            if (cards.isEmpty) continue;
            offsets[topic] = offset;
            firstHeaders.add(rows.length);
            final shelvesOfCards = _shelvesOfTen(cards);
            for (final batch in shelvesOfCards) {
              headings[rows.length] = (
                firstHeaders.contains(rows.length) &&
                        label(topic) != batch.first.shelf
                    ? '${label(topic)} · ${batch.first.shelf}'
                    : batch.first.shelf,
                batch.length,
              );
              rows.add((topic: topic, cards: const <_Leaf>[]));
              offset += headingHeight;
              for (var i = 0; i < batch.length; i += columns) {
                rows.add((
                  topic: topic,
                  cards: batch.sublist(i, min(i + columns, batch.length)),
                ));
                offset += h + 12;
              }
            }
          }
          return SliverLayoutBuilder(
            builder: (context, constraints) {
              preceding = constraints.precedingScrollExtent;
              return SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                sliver: SliverVariedExtentList.builder(
                  itemCount: rows.length,
                  itemExtentBuilder: (i, _) => i >= rows.length
                      ? null
                      : rows[i].cards.isEmpty
                      ? headingHeight
                      : h + 12,
                  itemBuilder: (context, i) {
                    final row = rows[i];
                    if (row.cards.isEmpty) {
                      final (heading, count) = headings[i]!;
                      return Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: GlassSlice(
                          first: true,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              height: bar,
                              child: GlassHeader(
                                title: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(9),
                                      child: ColoredBox(
                                        color: const Color(0xff12243b),
                                        child: Image.asset(
                                          catThemeArtAsset(row.topic),
                                          width: 34,
                                          height: 34,
                                          cacheWidth: 102,
                                          excludeFromSemantics: true,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Semantics(
                                        header: true,
                                        child: Text(
                                          heading,
                                          key: ValueKey(
                                            firstHeaders.contains(i)
                                                ? 'shelf-${row.topic}'
                                                : 'shelf-${row.topic}-$i',
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(height: 1.1),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                ),
                                trailing: GlassCount('$count'),
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    return GlassSlice(
                      last: i + 1 == rows.length || rows[i + 1].cards.isEmpty,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final (index, card) in row.cards.indexed) ...[
                              if (index != 0) const SizedBox(width: 12),
                              leafTile(card, w, h, true),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        }

        Widget flatTiles(List<_GameLink> rows) {
          final byTopic = <String, List<_Leaf>>{};
          for (final game in rows) {
            final list = leaves[game.path] ?? const <_Leaf>[];
            for (final leaf in list) {
              if (_query.isNotEmpty &&
                  !words.every(
                    normalize(
                      '${leaf.shelf} ${leaf.title} ${leaf.topic} ${label(leaf.topic)} ${leaf.subject} ${game.keywords}',
                    ).contains,
                  ))
                continue;
              (byTopic[game.topic] ??= []).add(leaf);
            }
          }
          final batches = [
            for (final list in byTopic.values) ..._shelvesOfTen(list),
          ];
          return SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: margin),
            sliver: SliverList.builder(
              itemCount: batches.length,
              itemBuilder: (context, i) {
                final cards = batches[i];
                final layout = _topicGrid(
                  context,
                  width,
                ) as SliverGridDelegateWithFixedCrossAxisCount;
                final columns = layout.crossAxisCount;
                final w = (width - 24 - 12 * (columns - 1)) / columns;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: GlassPanel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GlassHeader(
                          title: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              cards.first.shelf,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          trailing: GlassCount('${cards.length}'),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              for (final card in cards)
                                leafTile(card, w, layout.mainAxisExtent!, true),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }

        Widget tiles(List<_GameLink> rows) => SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: margin),
          sliver: SliverGrid.builder(
            gridDelegate: _topicGrid(context, width),
            itemCount: rows.length,
            itemBuilder: (context, i) {
              final game = rows[i];
              final uri = Uri.parse(game.path);
              final id = uri.pathSegments.length > 1 ? uri.pathSegments[1] : '';
              final isQuiz =
                  !theory &&
                  game.questionCount > 0 &&
                  (uri.path.startsWith('/play/') ||
                      uri.path.endsWith('/practice') ||
                      uri.path.startsWith('/quiz/'));
              final level = packLevels[id] ?? topicLevel(id);
              final cat = switch (game.path.split('?').first) {
                '/play/worldDishes' => 'food',
                '/play/fact-food' => 'ramen',
                _ when id == 'gastronomy-animal-products' => 'cheese',
                _ when id == 'gastronomy-cooking-techniques' => 'pan',
                _ when id == 'gastronomy-drinks-and-alcohol' => 'punch',
                _ when id == 'gastronomy-fruits-and-vegetables' => 'garden',
                _ when id == 'gastronomy-1' => 'dining',
                _ when id == 'gastronomy-spices-and-ingredients' => 'spice',
                _ when id == 'gastronomy-sweets-and-desserts' => 'dessert',
                _ when id == 'gastronomy-traditions-and-etiquette' =>
                  'etiquette',
                '/play/pasta' => 'pasta',
                '/play/dumplings' => 'dumplings',
                '/play/bread' => 'bread',
                '/play/cocktails' => 'cocktails',
                '/play/salads' => 'salads',
                '/play/flags' => 'flags-world',
                '/study/geography-countries' => 'coordinates',
                '/study/geography-maps' => 'navigation',
                '/play/landmarks' => 'geo-landmarks',
                '/play/fact-landmarks' => 'cities',
                '/play/fact-countries' => 'globe',
                '/atlas/map-preview'
                    when uri.queryParameters['practice'] == 'outline' =>
                  'geo-outline',
                '/atlas/map-preview' => 'map',
                '/play/athletes'
                    when !uri.queryParameters.containsKey('group') =>
                  'sport',
                '/play/sportsTeams'
                    when !uri.queryParameters.containsKey('group') =>
                  'football',
                '/study' => switch (referenceCategories[game.path]) {
                  'Напитки' => 'drinks',
                  'Редкие фрукты' => 'fruit',
                  'Известные спортсмены' => 'people',
                  'Команды и клубы' => 'sport',
                  'Блюда мира' => 'food',
                  'Виды салатов' => 'salads',
                  'Коктейли' => 'cocktails',
                  _ => 'book',
                },
                _ when id == 'prep-capitals-1' => 'geo-capitals-compare',
                _ when id == 'prep-capitals-world' => 'geo-capitals-world',
                _ when id.startsWith('prep-capitals-') => id.substring(
                  'prep-'.length,
                ),
                _ when id == 'prep-flags-world' => 'flags',
                _
                    when const {
                      'prep-flags-africa',
                      'prep-flags-americas',
                      'prep-flags-asia-oceania',
                      'prep-flags-europe',
                    }.contains(id) =>
                  'geo-${id.substring('prep-'.length)}',
                _ when id.startsWith('prep-flags-') => 'flags',
                _ => null,
              };
              return _TopicTile(
                key: ValueKey(game.path),
                title: game.title,
                visitKey: isQuiz ? '/${uri.pathSegments.first}/$id' : null,
                art: cat == null
                    ? _categoryCat(game.topic, game.path, game.title)
                    : Image.asset(
                        'assets/quizipedia/lesson-cat-$cat.webp',
                        fit: BoxFit.contain,
                      ),
                details: isQuiz && game.questionCount > 1
                    ? _QuizMeta(
                        count: game.questionCount,
                        topicCount:
                            _seriesLink(game) != null &&
                                uri.path.startsWith('/play/') &&
                                !id.startsWith('fact-')
                            ? topicChapterCount(id, game.questionCount)
                            : null,
                        overview: true,
                        level: level,
                        ru: ru,
                      )
                    : Text(
                        articleLabels[game.path] ??
                            (uri.path.startsWith('/atlas/')
                                ? t('На карте', 'On the map')
                                : label(game.topic)),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                onTap: () => enterTopic(game),
              );
            },
          ),
        );
        final grid = CustomScrollView(
          controller: _catalogScroll,
          key: PageStorageKey('play-home-${current ?? "all"}'),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(margin, 18, margin, 12),
              sliver: SliverToBoxAdapter(
                child: GlassPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (packs.isLoading || modules.isLoading)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                strings.uiLoadingMoreTopics,
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 6),
                              LinearProgressIndicator(
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(12),
                                value: packs.hasValue || modules.hasValue
                                    ? .5
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      if (current != null)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              tooltip: strings.uiAllTopics,
                              icon: const Icon(Icons.arrow_back_rounded),
                              onPressed: () => context.canPop()
                                  ? context.pop()
                                  : context.go('/quizipedia'),
                            ),
                            Expanded(child: header),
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
                                label: Text(strings.uiTags),
                                onPressed: () =>
                                    open(catalogTagsRoute(collection)),
                              ),
                          ],
                        ),
                      if (current != null) const SizedBox(height: 6),
                      if (current != null &&
                          widget.atlasCards.isNotEmpty &&
                          _query.trim().isEmpty &&
                          selectedSection == null)
                        _TopicAtlases(
                          cards: widget.atlasCards,

                          width: width,
                          scale: scale,
                        ),
                      if (!overview && current == null) ...[
                        header,
                        const SizedBox(height: 8),
                      ],
                      if (current != null) const SizedBox(height: 10),
                      if (!short || current != null) searchBox,
                      if (compact && !short) const MidnightBanner(),
                      if (countryFilters.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final option in countryFilters)
                              FilterChip(
                                key: ValueKey('country-filter/$option'),
                                label: Text(option),
                                selected: option == filter,
                                onSelected: (v) => setState(
                                  () => _countryFilter = v ? option : null,
                                ),
                              ),
                          ],
                        ),
                      ],
                      if (!overview) const SizedBox(height: 12),
                      if (overview || (short && current == null)) ...[
                        SizedBox(height: short ? 4 : 8),
                        Row(
                          children: [
                            Expanded(
                              child: short
                                  ? searchBox
                                  : Text(
                                      strings.uiChooseATopic,
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                            ),
                            if (overview && kIsWeb)
                              TextButton.icon(
                                key: const Key('vr-quiz'),
                                onPressed: () => launchUrl(
                                  Uri.base.resolve(
                                    'vr.html?lang=${ru ? 'ru' : 'en'}',
                                  ),
                                  webOnlyWindowName: '_self',
                                ),
                                icon: const Icon(Icons.view_in_ar_rounded),
                                label: const Text('VR'),
                              ),
                            if (overview)
                              IconButton(
                                key: const Key('world-atlas-preview'),
                                tooltip: t('Карта мира', 'World map'),
                                onPressed: () => open('/atlas/map-preview'),
                                icon: const Icon(Icons.public_rounded),
                              ),
                            PopupMenuButton<String>(
                              tooltip: t('Меню', 'Menu'),
                              icon: const Icon(Icons.menu_rounded),
                              onSelected: (path) {
                                if (path == 'updates') {
                                  WebUpdateGate.showVersion(context);
                                } else if (path == 'appearance') {
                                  showAppearanceSheet(context);
                                } else {
                                  open(path);
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: '/downloads',
                                  child: Text(
                                    t('Скачать приложение', 'Download app'),
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'updates',
                                  child: Text(
                                    t(
                                      'Версия и обновления',
                                      'Version and updates',
                                    ),
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'appearance',
                                  child: Text(strings.uiLanguageAndTheme),
                                ),
                                PopupMenuItem(
                                  value: '/quizipedia/tags',
                                  child: Text(strings.uiQuizByTags),
                                ),
                                PopupMenuItem(
                                  value: '/library?browse=1',
                                  child: Text(strings.uiCatalogFilters),
                                ),
                                PopupMenuItem(
                                  value: '/session',
                                  child: Text(strings.uiSessionAndSettings),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (natureDirectory)
                        _NatureDirectory(
                          sections: sections,
                          label: sectionName,
                          summary: (s) {
                            final rows = itemsIn(s);
                            final n = rows.fold<int>(
                              0,
                              (sum, item) => sum + item.questionCount,
                            );
                            return [
                              if (rows.length > 1)
                                t(
                                  'Тем: ${rows.length}',
                                  'Topics: ${rows.length}',
                                ),
                              if (n > 0) strings.uiQuestionsCount(n),
                              if (rows.length == 1 &&
                                  articleLabels.containsKey(rows.first.path))
                                articleLabels[rows.first.path]!,
                            ].join(' · ');
                          },
                          onSelect: (s) {
                            final items = itemsIn(s);
                            if (items.length == 1) {
                              enterTopic(items.single);
                            } else {
                              setSection(s);
                            }
                          },
                        ),

                      if (packs.hasError || modules.hasError)
                        TextButton.icon(
                          icon: const Icon(Icons.refresh),
                          label: Text(strings.uiRetryLoadingMoreQuizzes),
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
                          child: Text(strings.uiNoGamesMatchYourSearch),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            if (!overview && !natureDirectory) ...[
              if (!theory) flatTiles(results),
              tiles(
                results
                    .where(
                      (g) => theory || (leaves[g.path]?.isNotEmpty != true),
                    )
                    .toList(),
              ),
            ],
            if (overview) catalogue(),
            const SliverToBoxAdapter(child: SizedBox(height: 72)),
          ],
        );
        final content = !hasContents
            ? grid
            : _ContentsLayout(title: heading, entries: contents, body: grid);
        return content;
      },
    );
  }
}

SliverGridDelegate _topicGrid(
  BuildContext context,
  double width, {
  bool practice = false,
}) {
  final scale = max(1.0, MediaQuery.textScalerOf(context).scale(16) / 16);
  final inner = width - 24;
  final columns = ((inner + 12) / (164 * scale)).floor().clamp(1, 6);
  final tile = (inner - (columns - 1) * 12) / columns;
  return SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: columns,
    crossAxisSpacing: 12,
    mainAxisSpacing: 12,
    mainAxisExtent:
        scale * 126 + (tile * .74).clamp(104.0, 168.0) + (practice ? 40 : 0),
  );
}

/// A tile of the catalogue: blue title bar, picture, facts under it.
class _TopicTile extends StatelessWidget {
  const _TopicTile({
    super.key,
    required this.title,
    required this.art,
    required this.details,
    required this.onTap,
    this.actions,
    this.visitKey,
  });
  final String? visitKey;

  final String title;
  final Widget art, details;
  final VoidCallback onTap;
  final Widget? actions;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = Glass.of(context);
    final scale = max(1.0, MediaQuery.textScalerOf(context).scale(16) / 16);
    final long = title.length > 32;
    return Material(
      color: glass.tile,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: glass.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Ink(
              height: 46 * scale,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              color: glass.title,
              child: Center(
                child: Text(
                  title,
                  maxLines: long ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: long ? 12.5 : 15,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Ink(
                // The covers are painted on this night blue.
                color: const Color(0xff12243b),
                child: SizedBox.expand(child: art),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 4, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  details,
                  if (visitKey != null) _VisitLine(visitKey!),
                  ?actions,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A framed row of the contents panel.
class _ContentsRow extends StatelessWidget {
  const _ContentsRow({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final glass = Glass.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: glass.tile,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: glass.border),
        ),
        child: child,
      ),
    );
  }
}

class _TopicAtlases extends StatelessWidget {
  const _TopicAtlases({
    required this.cards,
    required this.width,
    required this.scale,
  });
  final List<Widget> cards;
  final double width, scale;
  @override
  Widget build(BuildContext context) {
    final columns = min(
      cards.length,
      (width / (94 * scale)).floor().clamp(1, 3),
    );
    final cardWidth = min(280.0, (width - 10 * (columns - 1)) / columns);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        key: const Key('topic-atlases'),
        spacing: 10,
        runSpacing: 8,
        children: [
          for (final card in cards) SizedBox(width: cardWidth, child: card),
        ],
      ),
    );
  }
}

typedef _ContentsLayout = ContentsLayout;

// The same bank can supply several distinct lessons. Match the field set,
// rather than the translated chapter title or the parent category.
const _geographyCovers = <String, String>{
  'fact-countries/capital,languages,official_languages':
      'assets/quizipedia/var-pack-26.bin#358550,45612',
  'fact-countries/neighbors': 'assets/quizipedia/var-pack-26.bin#404162,45392',
  'fact-countries/waters': 'assets/quizipedia/var-pack-26.bin#449554,48080',
  'fact-countries/area_km2,population':
      'assets/quizipedia/var-pack-26.bin#497634,41574',
  'fact-countries/region,subregion':
      'assets/quizipedia/var-pack-26.bin#539208,47492',
  'fact-countries/currencies': 'assets/quizipedia/var-pack-26.bin#586700,45454',
  'fact-countries/religion_shares,culture':
      'assets/quizipedia/var-pack-26.bin#632154,48770',
  'fact-countries/links,president':
      'assets/quizipedia/var-pack-26.bin#680924,45858',
  'fact-landmarks/country,city':
      'assets/quizipedia/var-pack-26.bin#726782,46228',
  'fact-landmarks/explanation':
      'assets/quizipedia/var-pack-26.bin#773010,48360',
  'geography-maps/0': 'assets/quizipedia/var-pack-26.bin#821370,46426',
  'geography-maps/1': 'assets/quizipedia/var-pack-26.bin#867796,46088',
};

Widget _chapterCover(_Leaf card) {
  final uri = Uri.parse(card.path);
  final parts = uri.pathSegments;
  final id = parts.length > 1 && parts.first == 'series'
      ? parts.last
      : parts.length > 1
      ? parts[1]
      : '';
  final field = uri.queryParameters['fields'] ?? uri.queryParameters['part'];
  final custom = _geographyCovers['$id/$field'];
  if (custom != null) return _PackedPhoto(custom);
  if (parts.firstOrNull == 'varieties') {
    final item = _varietyItems.where((i) => i.game == card.path).firstOrNull;
    if (item != null) {
      // Collections without drawn cover art show their first credited photo.
      return Image.asset(
        item.cover,
        cacheWidth: 288,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        // Photos are fitted whole; a 4:3 frame enlarged by a third fills the
        // square tile like the drawn covers do.
        errorBuilder: (_, _, _) => item.guideOnly
            ? ClipRect(
                child: Transform.scale(
                  scale: 1.34,
                  child: _GuideCollectionCover(item.slug, fallback: item.icon),
                ),
              )
            : packedCollectionCover(item.id) != null
            ? ClipRect(
                child: Transform.scale(
                  scale: 1.34,
                  child: _PackedPhoto(packedCollectionCover(item.id)!),
                ),
              )
            : _categoryCat(card.topic, card.path, card.title),
      );
    }
  }
  final asset = _chapterCoverAsset(card);
  return Image.asset(
    asset,
    cacheWidth: 400,
    fit: BoxFit.cover,
    // Faces sit in the upper half of these square pictures.
    alignment: const Alignment(0, -.4),
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => _categoryCat(card.topic, card.path, card.title),
  );
}

// The generated home catalogue used decorative images for two travel lessons
// that described something else (a trumpeter and a theatre scene).  Keep the
// catalogue data immutable here and correct the presentation at the shared
// cover boundary instead.
String _chapterCoverAsset(_Leaf card) => switch (card.title) {
  'Что у нас в чашке?' => 'assets/quizipedia/art-drink-masala-chai-thumb.webp',
  'Как решения меняли историю' =>
    'assets/quizipedia/media-thumb-countries-acropolis-of-athens.jpg',
  _ => card.art,
};

Widget _categoryCat(String topic, String path, String title) {
  final subject = '$path $title'.toLowerCase();
  bool has(String pattern) => RegExp(pattern).hasMatch(subject);
  final index = switch (topic) {
    _ when has('anatom|organs|bones|анатом|скелет') => 21,
    _ when has('astronom|sky|космос|звёзд') => 9,
    _ when has('insect|насеком') => 5,
    _ when has('cats|dogs|кошк|собак') => 26,
    _ when has('флаг|flag') => 14,
    _ when has('фараон|египет|пирамид') => 25,
    _ when has('скрип|оркестр|инструмент') => 31,
    _ when has('балет|танц') => 27,
    _ when has('cars|автомоб') => 18,
    _ when has('самолёт|авиа') => 28,
    _ when has('royal-family|монарх') => 7,
    'Мифология' => 6,
    'История' => 16,
    'Наука' => has('хими|element') ? 8 : 24,
    'Биология' => 24,
    'Искусство' => 10,
    'Кино' => 11,
    'Литература' => 12,
    'Музыка' => 13,
    'География' => 22,
    'Спорт' => 15,
    'Природа' => 17,
    'Гастрономия' => 23,
    'Техника' => 19,
    'Психология' => 30,
    'Люди' => 29,
    'Миксы' =>
      has('кино|сцен')
          ? 11
          : has('клетк|наук')
          ? 24
          : has('запись')
          ? 13
          : has('мир')
          ? 22
          : 20,
    _ => null,
  };
  return index == null
      ? Image.asset(catThemeArtAsset(topic), fit: BoxFit.contain)
      : _PackedPhoto(_quizArt[index]!);
}

class _TopicThumb extends StatelessWidget {
  const _TopicThumb({required this.topic, required this.id, this.image});
  final String topic, id;
  final String? image;
  @override
  Widget build(BuildContext context) {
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
    final icon = _subjectIcons[id] ?? badge;
    final seed = id.codeUnits.fold(0, (v, c) => (v * 31 + c) % 360);
    final dark = Theme.of(context).brightness == Brightness.dark;
    Widget symbol() => DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            for (final hue in [seed, (seed + 34) % 360])
              HSLColor.fromAHSL(
                1,
                hue.toDouble(),
                .54,
                dark ? .26 : .88,
              ).toColor(),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 31,
          color: dark ? Colors.white : const Color(0xff302827),
        ),
      ),
    );
    return SizedBox.square(
      dimension: 56,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: image == null
            ? symbol()
            : Image.asset(
                image!,
                cacheWidth: 288,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
                alignment: topic == 'Спорт'
                    ? Alignment.topCenter
                    : Alignment.center,
                errorBuilder: (_, _, _) => symbol(),
              ),
      ),
    );
  }
}
