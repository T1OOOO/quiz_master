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
    final palette = QmPalette.of(context);
    final header = Text(
      overview
          ? t('Что исследуем?', 'What will you explore?')
          : current == null
          ? t('Результаты поиска', 'Search results')
          : label(current),
      style: theme.textTheme.headlineMedium?.copyWith(
        color: palette.text,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
      ),
    );
    void open(String path) {
      FocusManager.instance.primaryFocus?.unfocus();
      context.push(path);
    }

    Widget itemCard(_GameLink game) {
      final coverFile = _gameCovers[game.path.split('?').first];
      final isRead = theory || game.questionCount == 0;
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Material(
          key: ValueKey(game.path),
          color: palette.tile,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: palette.tileBorder),
          ),
          child: InkWell(
            onTap: () => open(game.path),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      groupPhotos[game.path.replaceFirst('&read=1', '')] ??
                          articleArt[game.path] ??
                          (coverFile == null
                              ? catThemeArtAsset(game.topic)
                              : 'assets/quizipedia/$coverFile'),
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      alignment: current == 'Спорт'
                          ? Alignment.topCenter
                          : Alignment.center,
                      cacheWidth: 144,
                      errorBuilder: (context, error, stackTrace) => ColoredBox(
                        color: palette.core,
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(
                            Icons.collections_bookmark_outlined,
                            color: palette.muted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          game.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: palette.text,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              label(game.topic),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: palette.muted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (game.questionCount > 0)
                              QmBadge(
                                icon: Icons.quiz_outlined,
                                text:
                                    '${ru ? "Вопросов" : "Questions"}: ${game.questionCount}',
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.sizeOf(context).width >= 520
                          ? 12
                          : 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isRead ? palette.softAccent : palette.action,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isRead
                              ? Icons.menu_book_rounded
                              : Icons.play_arrow_rounded,
                          size: 18,
                          color: isRead ? palette.accent : palette.onAction,
                        ),
                        if (MediaQuery.sizeOf(context).width >= 520) ...[
                          const SizedBox(width: 5),
                          Text(
                            isRead
                                ? t('Читать', 'Read')
                                : t('Играть', 'Play'),
                            style: TextStyle(
                              color: isRead
                                  ? palette.accent
                                  : palette.onAction,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ],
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

    return LayoutBuilder(
      builder: (context, box) {
        final margin = max(16.0, (box.maxWidth - 1000) / 2);
        final width = box.maxWidth - 2 * margin;
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final short =
            MediaQuery.sizeOf(context).height < 480 && width >= 520 * scale;
        final innerWidth = short ? width : max(200.0, width - 38);
        final cols = (innerWidth / ((short ? 185 : 152) * scale)).floor().clamp(
          1,
          4,
        );
        final tileWidth = (innerWidth - (cols - 1) * 10) / cols;
        final searchBox = TextField(
          controller: _search,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.search_rounded, color: palette.muted),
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
          ),
        );
        final disciplineMenu = DropdownButtonFormField<String>(
          key: ValueKey((current, theory, selectedSection)),
          initialValue: selectedSection ?? '',
          isExpanded: true,
          decoration: InputDecoration(
            labelText: t('Вид спорта', 'Sport discipline'),
            isDense: true,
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

        Widget topicGrid(List<String> items) => Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final topic in items)
              SizedBox(
                width: tileWidth,
                child: _TopicCover(
                  compact: short,
                  title: label(topic),
                  topic: topic,
                  examples: (groups[topic] ?? const <_GameLink>[])
                      .take(2)
                      .map((game) => game.title)
                      .join(' · '),
                  quizCount:
                      (groups[topic]?.length ?? 0) + (readOnly[topic] ?? 0),
                  questionCount: (groups[topic] ?? const <_GameLink>[]).fold(
                    0,
                    (sum, game) => sum + game.questionCount,
                  ),
                  onTap: () => open(
                    Uri(
                      path: '/quizipedia',
                      queryParameters: {
                        'topic': topic,
                        if (_theory || !groups.containsKey(topic))
                          'mode': 'theory',
                      },
                    ).toString(),
                  ),
                ),
              ),
          ],
        );

        final macroDefinitions = [
          (
            title: t('Мир и природа', 'World & Nature'),
            icon: Icons.public_rounded,
            color: palette.headerMint,
            topics: const ['География', 'Природа', 'Биология', 'Наука'],
          ),
          (
            title: t('Культура и искусство', 'Culture & Art'),
            icon: Icons.palette_rounded,
            color: palette.headerPeach,
            topics: const [
              'Кино',
              'Музыка',
              'Литература',
              'Искусство',
              'Мифология',
            ],
          ),
          (
            title: t('История и общество', 'History & Society'),
            icon: Icons.auto_stories_rounded,
            color: palette.headerAmber,
            topics: const ['История', 'Люди', 'Гастрономия', 'Спорт'],
          ),
        ];
        final assignedTopics = {
          for (final m in macroDefinitions) ...m.topics,
        };
        final remainingTopics = [
          for (final c in categories)
            if (!assignedTopics.contains(c)) c,
        ];
        final macroGroups = [
          for (final m in macroDefinitions)
            (
              title: m.title,
              icon: m.icon,
              color: m.color,
              topics: [
                for (final tName in m.topics)
                  if (categories.contains(tName)) tName,
              ],
            ),
          if (remainingTopics.isNotEmpty)
            (
              title: t('Язык, логика и досуг', 'Language, Logic & Leisure'),
              icon: Icons.extension_rounded,
              color: palette.sectionHeaderWarm,
              topics: remainingTopics,
            ),
        ].where((m) => m.topics.isNotEmpty).toList();

        final shouldGroupSubtopics =
            current != null &&
            selectedSection == null &&
            _query.trim().isEmpty &&
            sections.length > 1 &&
            results.length > 4;
        final groupedEntries = <MapEntry<String, List<_GameLink>>>[];
        if (shouldGroupSubtopics) {
          final bySection = <String, List<_GameLink>>{};
          for (final game in results) {
            final key = sectionByPath[game.path] ?? t('Общее', 'General');
            bySection.putIfAbsent(key, () => []).add(game);
          }
          groupedEntries.addAll(bySection.entries);
        }

        final quickCols = innerWidth >= 520 ? 4 : (innerWidth >= 280 ? 2 : 1);
        final quickTileWidth =
            (innerWidth - (quickCols - 1) * 8 - 1) / quickCols;
        final quickItems = [
          (
            key: const Key('world-atlas-preview'),
            title: t('Карта мира', 'World map'),
            subtitle: t('Страны и столицы', 'Countries & capitals'),
            image: 'assets/quizipedia/home-earth.webp',
            path: '/atlas/map-preview',
          ),
          (
            key: const Key('home-quick-theory'),
            title: t('Библиотека теории', 'Study library'),
            subtitle: t('Статьи и справочник', 'Articles & study guide'),
            image: 'assets/categories/cat-atlas/literature.webp',
            path: '/study',
          ),
          (
            key: const Key('home-all-atlases-quick'),
            title: t('Все атласы', 'All atlases'),
            subtitle: t('Анатомия, химия, мир', 'Anatomy, chemistry, world'),
            image: 'assets/quizipedia/home-anatomy.webp',
            path: '/atlases',
          ),
          _theory
              ? (
                  key: const Key('home-quick-body'),
                  title: t('Атлас человека', 'Human atlas'),
                  subtitle: t('Органы и скелет', 'Organs & skeleton'),
                  image: 'assets/quizipedia/preview-endocrine.webp',
                  path: '/play/organs?read=1',
                )
              : (
                  key: const Key('home-quick-flags'),
                  title: t('Страны по флагам', 'Countries by flag'),
                  subtitle: t('Угадай флаг страны', 'Flag practice'),
                  image: 'assets/quizipedia/preview-geography-countries-hero.webp',
                  path: '/play/flags',
                ),
        ];

        return CustomScrollView(
          key: PageStorageKey('play-home-${current ?? "all"}'),
          cacheExtent: 600,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(margin, 12, margin, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (current != null) ...[
                      Row(
                        children: [
                          QmButton.tonal(
                            compact: true,
                            imageAsset:
                                'assets/categories/cat-atlas/preparation.webp',
                            icon: Icons.arrow_back_rounded,
                            label: t('Все темы', 'All topics'),
                            onPressed: () => context.canPop()
                                ? context.pop()
                                : context.go('/quizipedia'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: header),
                        ],
                      ),
                      const SizedBox(height: 8),
                      QmModeSwitcher(
                        key: const Key('topic-mode-toggle'),
                        theorySelected: theory,
                        theoryLabel: t('Теория', 'Theory'),
                        practiceLabel: t('Практика', 'Practice'),
                        theoryImage:
                            'assets/categories/cat-atlas/literature.webp',
                        practiceImage: 'assets/quizipedia/home-quizzes.webp',
                        onChanged: (isTheory) => context.replace(
                          Uri(
                            path: '/quizipedia',
                            queryParameters: {
                              'topic': current,
                              if (isTheory) 'mode': 'theory',
                              if (selectedSection != null)
                                'section': selectedSection,
                            },
                          ).toString(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      searchBox,
                    ] else if (short)
                      Row(
                        children: [
                          Flexible(child: header),
                          const SizedBox(width: 16),
                          Expanded(flex: 2, child: searchBox),
                        ],
                      )
                    else ...[
                      if (overview && width >= 520)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(child: header),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: min(320, width * 0.48),
                              child: QmModeSwitcher(
                                key: const Key('home-mode-toggle'),
                                theorySelected: _theory,
                                theoryLabel: t('Теория', 'Theory'),
                                practiceLabel: t('Практика', 'Practice'),
                                theoryImage:
                                    'assets/categories/cat-atlas/literature.webp',
                                practiceImage:
                                    'assets/quizipedia/home-quizzes.webp',
                                onChanged: (isTheory) => context.replace(
                                  Uri(
                                    path: '/quizipedia',
                                    queryParameters: {
                                      if (isTheory) 'mode': 'theory',
                                    },
                                  ).toString(),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        header,
                      const SizedBox(height: 10),
                      searchBox,
                      if (overview && width < 520) ...[
                        const SizedBox(height: 10),
                        QmModeSwitcher(
                          key: const Key('home-mode-toggle'),
                          theorySelected: _theory,
                          theoryLabel: t('Теория', 'Theory'),
                          practiceLabel: t('Практика', 'Practice'),
                          theoryImage:
                              'assets/categories/cat-atlas/literature.webp',
                          practiceImage: 'assets/quizipedia/home-quizzes.webp',
                          onChanged: (isTheory) => context.replace(
                            Uri(
                              path: '/quizipedia',
                              queryParameters: {
                                if (isTheory) 'mode': 'theory',
                              },
                            ).toString(),
                          ),
                        ),
                      ],
                    ],
                    if (current != null && sections.length > 1)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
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
                            : Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  ChoiceChip(
                                    label: Text(
                                      t('Все подтемы', 'All subtopics'),
                                    ),
                                    selected: selectedSection == null,
                                    visualDensity: VisualDensity.compact,
                                    onSelected: (_) => setSection(null),
                                  ),
                                  for (final section in sections)
                                    ChoiceChip(
                                      label: Text(
                                        ru
                                            ? section
                                            : sports?.english[section] ??
                                                  section,
                                      ),
                                      selected: selectedSection == section,
                                      visualDensity: VisualDensity.compact,
                                      onSelected: (on) =>
                                          setSection(on ? section : null),
                                    ),
                                ],
                              ),
                      ),
                    if (overview) ...[
                      if (!short) ...[
                        const SizedBox(height: 14),
                        QmSectionFrame(
                          title: t(
                            'Быстрый старт и атласы',
                            'Quick start & atlases',
                          ),
                          icon: Icons.explore_rounded,
                          headerColor: palette.headerAmber,
                          compact: true,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final item in quickItems)
                                SizedBox(
                                  width: quickTileWidth,
                                  child: Material(
                                    key: item.key,
                                    color: palette.tile,
                                    clipBehavior: Clip.antiAlias,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      side: BorderSide(
                                        color: palette.tileBorder,
                                      ),
                                    ),
                                    child: InkWell(
                                      onTap: () => open(item.path),
                                      child: Padding(
                                        padding: const EdgeInsets.all(6),
                                        child: Row(
                                          children: [
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Image.asset(
                                                item.image,
                                                width: 36,
                                                height: 36,
                                                fit: BoxFit.cover,
                                                cacheWidth: 108,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.title,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: theme
                                                        .textTheme
                                                        .labelLarge
                                                        ?.copyWith(
                                                          color: palette.text,
                                                          fontWeight:
                                                              FontWeight.w800,
                                                        ),
                                                  ),
                                                  Text(
                                                    item.subtitle,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: theme
                                                        .textTheme
                                                        .labelSmall
                                                        ?.copyWith(
                                                          color: palette.muted,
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
                            ],
                          ),
                        ),
                      ],
                      SizedBox(height: short ? 8 : 16),
                      if (short)
                        topicGrid(categories)
                      else
                        for (final macro in macroGroups) ...[
                          QmSectionFrame(
                            title: macro.title,
                            icon: macro.icon,
                            headerColor: macro.color,
                            trailing: QmBadge(text: '${macro.topics.length}'),
                            child: topicGrid(macro.topics),
                          ),
                          const SizedBox(height: 14),
                        ],
                    ],
                    if (packs.isLoading || modules.isLoading)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: QmPanel(
                          useTile: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: palette.accent,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  t(
                                    'Загружаем остальные темы…',
                                    'Loading more topics…',
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: palette.text,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (packs.hasError || modules.hasError)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: QmButton.secondary(
                            compact: true,
                            icon: Icons.refresh,
                            label: t(
                              'Загрузить остальные квизы',
                              'Retry loading more quizzes',
                            ),
                            onPressed: () {
                              if (packs.hasError)
                                ref.invalidate(discoveryCatalogProvider);
                              if (modules.hasError)
                                ref.invalidate(studyModulesProvider);
                            },
                          ),
                        ),
                      ),
                    if (!overview &&
                        results.isEmpty &&
                        !packs.isLoading &&
                        !modules.isLoading)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: QmPanel(
                          child: Text(
                            t(
                              'По вашему запросу игр не найдено',
                              'No games match your search',
                            ),
                            style: TextStyle(color: palette.text),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!overview && shouldGroupSubtopics)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                sliver: SliverList.builder(
                  itemCount: groupedEntries.fold<int>(
                    0,
                    (sum, g) => sum + 1 + g.value.length,
                  ),
                  itemBuilder: (context, idx) {
                    var cursor = idx;
                    for (var gIdx = 0; gIdx < groupedEntries.length; gIdx++) {
                      final group = groupedEntries[gIdx];
                      if (cursor == 0) {
                        final tint = gIdx.isEven
                            ? palette.headerPeach
                            : palette.headerAmber;
                        return Padding(
                          padding: EdgeInsets.only(
                            top: gIdx == 0 ? 2 : 10,
                            bottom: 6,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: tint,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: palette.coreBorder),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    color: palette.core.withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(7),
                                    border: Border.all(
                                      color: palette.tileBorder,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.folder_open_rounded,
                                    size: 15,
                                    color: palette.accent,
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Text(
                                    ru
                                        ? group.key
                                        : sports?.english[group.key] ??
                                              group.key,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: palette.text,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                QmBadge(text: '${group.value.length}'),
                              ],
                            ),
                          ),
                        );
                      }
                      cursor--;
                      if (cursor < group.value.length) {
                        return itemCard(group.value[cursor]);
                      }
                      cursor -= group.value.length;
                    }
                    return const SizedBox.shrink();
                  },
                ),
              )
            else if (!overview)
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: margin),
                sliver: SliverList.builder(
                  itemCount: results.length,
                  itemBuilder: (context, i) => itemCard(results[i]),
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
    required this.examples,
    required this.quizCount,
    required this.questionCount,
    required this.onTap,
  });

  final bool compact;
  final String title, topic, examples;
  final int quizCount, questionCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final theme = Theme.of(context);
    final palette = QmPalette.of(context);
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
      color: palette.text,
      fontWeight: FontWeight.w800,
      letterSpacing: -.3,
    );
    final meta = theme.textTheme.labelMedium!.copyWith(
      color: palette.muted,
      fontWeight: FontWeight.w600,
    );
    final stacked = !compact && quizCount > 1;
    final cardBody = Material(
      color: palette.tile,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: palette.tileBorder),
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
                          Text(questions, style: meta),
                        ],
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 1.62,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        art,
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Color(0xD90B1324),
                              ],
                              stops: [.38, 1],
                            ),
                          ),
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: QmBadge(
                            icon: Icons.layers_rounded,
                            text: topics,
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(
                              15,
                              8,
                              12,
                              12,
                            ),
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: titleStyle.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(13, 10, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (examples.isNotEmpty) ...[
                          Text(
                            examples,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: palette.muted,
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        QmBadge(
                          icon: Icons.quiz_outlined,
                          text: questions,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );

    Widget buildStackEdge(double offset) => Positioned.fill(
      left: offset,
      top: offset,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: palette.core,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.tileBorder),
        ),
      ),
    );

    return Semantics(
      button: true,
      label: '$title, $topics, $questions',
      onTap: onTap,
      child: ExcludeSemantics(
        child: stacked
            ? Stack(
                clipBehavior: Clip.none,
                children: [
                  buildStackEdge(6),
                  buildStackEdge(3),
                  Padding(
                    padding: const EdgeInsets.only(right: 6, bottom: 6),
                    child: cardBody,
                  ),
                ],
              )
            : cardBody,
      ),
    );
  }
}
