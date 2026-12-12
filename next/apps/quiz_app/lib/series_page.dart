part of 'main.dart';

int _packLevel(CatalogPack pack) {
  int sum = 0, total = 0;
  for (final band in DifficultyBand.values) {
    final n = pack.count(band) ?? 0;
    sum += (band.index + 1) * n;
    total += n;
  }
  return total * 2 >= pack.questions && total > 0
      ? (sum / total).round()
      : pack.id.contains('trivia') || pack.id.contains('science')
      ? 3
      : 2;
}

String? _seriesLink(_GameLink game) {
  if (game.questionCount <= 30) return null;
  final uri = Uri.parse(game.path);
  if (uri.queryParameters.isNotEmpty) return null;
  final path = uri.pathSegments;
  if (path.length < 2) return null;
  final id = path[1];
  if (path.first == 'play' &&
          !{'bones', 'organs'}.contains(id) &&
          _validGameId(id) ||
      path.first == 'study' && path.last == 'practice' ||
      path.first == 'quiz' && game.questionCount >= 40) {
    return '/series/${path.first}/${Uri.encodeComponent(id)}';
  }
  return null;
}

class _ChapterPage extends ConsumerStatefulWidget {
  const _ChapterPage({
    super.key,
    required this.kind,
    required this.id,
    required this.part,
  });
  final String kind, id;
  final int? part;
  @override
  ConsumerState<_ChapterPage> createState() => _ChapterPageState();
}

typedef _Plan = ({
  String title,
  String topic,
  String original,
  List<QuizChapter> parts,
});

class _ChapterPageState extends ConsumerState<_ChapterPage> {
  String query = '';
  int? level;
  late Future<_Plan> future;
  late bool ru;
  bool initialized = false;
  QuizChapter? active;
  Widget? practice;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final russian = Localizations.localeOf(context).languageCode == 'ru';
    if (initialized && ru == russian) return;
    initialized = true;
    ru = russian;
    future = _load();
  }

  Future<_Plan> _load() async {
    final id = widget.id;
    final bundle = DefaultAssetBundle.of(context);
    if (widget.kind == 'quiz') {
      final pack = (await ref.read(discoveryCatalogProvider.future))
          .firstWhere((e) => playableQuizId(e.id) == id);
      final n = questionRoundCount(pack.questions);
      return (
        title: pack.displayTitle,
        topic: pack.category.split('/').first,
        original: _quizLocation(id, null, null, play: true),
        parts: [
          for (var i = 0; i < n; i++)
            QuizChapter(
              _packChapterName(id, i, ru),
              questionCountInRound(pack.questions, i),
              _roundLevel(pack, i),
              null,
              location: _quizLocation(id, i, null, play: true),
            ),
        ],
      );
    }
    if (widget.kind == 'study') {
      final m = (await ref.read(studyModulesProvider.future))
          .firstWhere((m) => m.id == id);
      final groups = chapterGroups(
        m.questions,
        (q) => q.sourceRefs.firstOrNull ?? '',
      );
      return (
        title: m.title,
        topic: _studyLibraryFolder(m.category).split('/').first,
        original: '/study/$id/practice',
        parts: [
          for (final (i, rows) in groups.indexed)
            QuizChapter(
              m.objectives.length == groups.length
                  ? m.objectives[i]
                  : _studyChapterName(m.id, i, ru),
              rows.length,
              rows.where((q) => q.options.length >= 5).length > rows.length ~/ 2
                  ? 3
                  : 2,
              (_) => StudyPracticePage(
                moduleId: m.id,
                localModule: m,
                topicQuestions: rows,
                wholeChapter: true,
              ),
              art: rows
                  .map((q) => q.illustrationAsset)
                  .whereType<String>()
                  .firstOrNull,
            ),
        ],
      );
    }
    if (widget.kind != 'play' || !_validGameId(id))
      throw const FormatException('Unknown topic');
    final original = '/play/$id';
    if (id.startsWith('fact-')) {
      final scope = id.substring(5);
      final section = factPracticeSections[scope]!;
      final facts = await loadStudyFacts(scope, bundle: bundle);
      final questions = buildFactQuestions(facts).toList();
      String subject(FactQuestion q) =>
          (ru ? q.fact.fieldRu : q.fact.fieldEn).split(':').first.trim();
      String name(FactQuestion q) => ru ? q.fact.nameRu : q.fact.nameEn;
      questions.sort((a, b) {
        final d = subject(a).compareTo(subject(b));
        return d != 0 ? d : name(a).compareTo(name(b));
      });
      return (
        original: original,
        title: ru ? section.$1 : section.$2,
        topic: _factTopic(scope),
        parts: [
          for (final rows in chapterGroups(questions, subject))
            QuizChapter(
              '${chapterSubjects(rows.map(subject), ru ? section.$1 : section.$2)} · ${chapterRange(name(rows.first), name(rows.last))}',
              rows.length,
              const {
                    'capital',
                    'flag',
                    'country',
                  }.contains(rows.first.fact.fieldPath)
                  ? 1
                  : topicLevel(id),
              (_) => FactPracticePage(
                scope: scope,
                chapter: rows,
                startImmediately: true,
              ),
            ),
        ],
      );
    }
    final special = _specialGames.where((g) => g.$1 == id).firstOrNull;
    if (special != null) {
      final title = ru ? special.$3 : special.$4;
      final parts = switch (id) {
        'actors' || 'films' => await screenChapters(bundle, id == 'actors', ru),
        'hits' => await _musicChapters(ru, title),
        'elements' || 'name-element' => [
          for (final rows in chapterGroups(
            periodicElements,
            (e) => '${e.period}',
          ))
            QuizChapter(
              '${ru ? "Элементы" : "Elements"} ${rows.first.number}–${rows.last.number} · ${rows.first.symbol}–${rows.last.symbol}',
              rows.length,
              rows.first.number < 25
                  ? 1
                  : rows.first.number < 75
                  ? 2
                  : 3,
              (_) => ElementTrainingPage(
                chapter: rows,
                initialMode: id == 'elements'
                    ? ElementTrainingMode.find
                    : ElementTrainingMode.name,
              ),
            ),
        ],
        _ => throw const FormatException('No series'),
      };
      return (
        title: title,
        topic: special.$2,
        original: original,
        parts: parts,
      );
    }
    final game = PictureQuizPage.games(ru).firstWhere((g) => g.id == id);
    return (
      title: game.title,
      topic: game.topic,
      original: original,
      parts: await pictureChapters(bundle, id, ru),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<_Plan>(
    future: future,
    builder: (context, snapshot) {
      final plan = snapshot.data;
      if (plan == null)
        return Scaffold(
          appBar: AppBar(),
          body: Center(
            child: snapshot.hasError
                ? TextButton.icon(
                    onPressed: () => setState(() => future = _load()),
                    icon: const Icon(Icons.refresh),
                    label: Text(ru ? 'Попробовать снова' : 'Retry'),
                  )
                : const CircularProgressIndicator(),
          ),
        );
      final part = widget.part;
      if (part != null &&
          part >= 0 &&
          part < plan.parts.length &&
          plan.parts[part].play != null) {
        final chapter = plan.parts[part];
        if (active != chapter) {
          active = chapter;
          practice = KeyedSubtree(
            key: ObjectKey(chapter),
            child: chapter.play!(context),
          );
        }
        return practice!;
      }
      final matches = plan.parts.indexed
          .where(
            (item) =>
                (level == null || item.$2.level == level) &&
                item.$2.name.toLowerCase().contains(query.trim().toLowerCase()),
          )
          .toList();
      final levels = plan.parts.map((e) => e.level).toSet().toList()..sort();
      return Scaffold(
        appBar: AppBar(title: Text(plan.title)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 98),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                itemCount: matches.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0)
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                ru ? 'Выбери часть' : 'Choose a chapter',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => context.push(plan.original),
                              icon: const Icon(Icons.shuffle_rounded),
                              label: Text(
                                ru
                                    ? (widget.kind == 'quiz'
                                          ? 'Весь квиз'
                                          : 'Вперемешку')
                                    : (widget.kind == 'quiz'
                                          ? 'Full quiz'
                                          : 'Shuffle'),
                              ),
                            ),
                          ],
                        ),
                        if (plan.parts.length > 8) ...[
                          const SizedBox(height: 8),
                          TextField(
                            onChanged: (v) => setState(() => query = v),
                            decoration: InputDecoration(
                              hintText: ru
                                  ? 'Найти часть по названию'
                                  : 'Find a chapter',
                              prefixIcon: const Icon(Icons.search),
                            ),
                          ),
                        ],
                        if (levels.length > 1)
                          Wrap(
                            spacing: 6,
                            children: [
                              for (final value in levels)
                                FilterChip(
                                  label: Text(levelText(value, ru)),
                                  selected: level == value,
                                  onSelected: (v) =>
                                      setState(() => level = v ? value : null),
                                ),
                            ],
                          ),
                        if (matches.isEmpty)
                          Text(ru ? 'Ничего не найдено' : 'No matches'),
                        const SizedBox(height: 8),
                      ],
                    );
                  final (i, chapter) = matches[index - 1];
                  return Card(
                    clipBehavior: Clip.antiAlias,
                    margin: const EdgeInsets.only(bottom: 9),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      leading: _ChapterArt(
                        topic: plan.topic,
                        number: i + 1,
                        preview: chapter.art,
                      ),
                      title: Text(
                        chapter.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: _QuizMeta(
                        count: chapter.count,
                        level: chapter.level,
                        ru: ru,
                      ),
                      trailing: Icon(
                        Icons.play_circle_fill_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      onTap: () => context.push(
                        chapter.location ??
                            '/series/${widget.kind}/${Uri.encodeComponent(widget.id)}?part=$i',
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _ChapterArt extends StatelessWidget {
  const _ChapterArt({required this.topic, required this.number, this.preview});
  final String? preview;
  final String topic;
  final int number;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 56,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Image.asset(
            preview ?? catThemeArtAsset(topic),
            errorBuilder: (_, _, _) =>
                Image.asset(catThemeArtAsset(topic), fit: BoxFit.cover),
            fit: BoxFit.cover,
            cacheWidth: 164,
            alignment: preview == null ? Alignment.center : Alignment.topCenter,
            excludeFromSemantics: true,
          ),
        ),
        Align(
          alignment: Alignment.bottomRight,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              child: Text(
                '$number',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _QuizMeta extends StatelessWidget {
  const _QuizMeta({
    required this.count,
    required this.level,
    required this.ru,
    this.series = 0,
  });
  final int count, level, series;
  final bool ru;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            series > 0
                ? (ru ? 'Частей: $series' : '$series chapters')
                : (ru ? 'Вопросов: $count' : '$count questions'),
            style: theme.textTheme.bodySmall,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 1; i <= max(3, level); i++)
                    Container(
                      width: 4,
                      height: 4.0 + i * 3,
                      margin: const EdgeInsets.only(right: 2),
                      decoration: BoxDecoration(
                        color: i <= level
                            ? ink
                            : theme.colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 4),
              Text(
                levelText(level, ru),
                style: theme.textTheme.labelMedium!.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<List<QuizChapter>> _musicChapters(bool ru, String title) async {
  final songs = await _loadPopularSongs();
  return [
    for (final rows in chapterGroups(songs, (e) => '${e.year ~/ 10}'))
      QuizChapter(
        '${ru ? "Хиты" : "Hits"} · ${chapterRange('${rows.first.year}', '${rows.last.year}')}',
        rows.length,
        rows.last.year < 1980
            ? 3
            : rows.last.year < 2000
            ? 2
            : 1,
        (context) {
          final module = StudyModule(
            id: 'popular-music',
            title: title,
            description: '',
            category: 'Музыка',
            readingMinutesEstimate: 0,
            articleMarkdown: '',
            objectives: const [],
            sourceQuizIds: const [],
            sources: const [],
            questions: [
              for (final song in rows)
                _popularSongQuestion(context, song, songs),
            ],
          );
          return StudyPracticePage(
            moduleId: module.id,
            localModule: module,
            wholeChapter: true,
          );
        },
      ),
  ];
}

String _studyChapterName(String id, int i, bool ru) {
  const titles = {
    'geography-countries': ['Широта и долгота', 'Города по координатам'],
    'geography-maps': ['Рельеф и условные знаки', 'Масштаб и расстояния'],
    'greek-mythology': ['Боги и герои', 'Сотворение мира и родословные'],
    'history': ['Как читать хронологию', 'Даты и века'],
    'nature': ['Наблюдения и связи в природе', 'Группы животных'],
    'nature-evolution': ['Гены и естественный отбор', 'Частоты аллелей'],
    'science-biology': ['Строение ДНК', 'Генетический код'],
    'science-chemistry': ['Строение атома', 'Протоны и электроны'],
    'science-physics': ['Силы и движение', 'Задачи на ускорение'],
    'science-astronomy': ['Движение Луны', 'Лунные фазы'],
    'science-geology': ['Горные породы', 'Строение Земли'],
    'science-ecology': ['Пищевые цепи', 'Популяции и среда'],
    'terms-phoneme': ['Звуки и смысл', 'Различия согласных'],
    'terms-morpheme': ['Состав слова', 'Разбор на примерах'],
    'terms-homonyms': ['Значение слова', 'Омонимы в контексте'],
    'terms-idiom': ['Устойчивые выражения', 'Значение в контексте'],
    'opera-carmen': ['Партии и арии', 'Действующие лица'],
    'mission-apollo11': ['Экипаж и полёт', 'На поверхности Луны'],
    'mission-voyager': ['Маршруты аппаратов', 'Встречи с планетами'],
    'mission-cassini': ['Миссия и посадка', 'Сатурн и Титан'],
    'mission-osiris': ['Цель экспедиции', 'Приборы и образцы'],
  };
  final names = titles[id];
  return ru && names != null && i < names.length
      ? names[i]
      : '${ru ? "Часть" : "Part"} ${i + 1}';
}

String _packChapterName(String id, int i, bool ru) {
  const names = {
    'cinema-people-20261011': [
      'Кинопремии и съёмочная группа',
      'Актёры и роли',
    ],
    'cats-breeds': ['Особенности пород', 'Происхождение и внешность'],
    'cats-history-culture': [
      'Древние обычаи',
      'Коты на экране',
      'Мифы и легенды',
    ],
    'cats-trivia-records': [
      'Сигналы и повадки',
      'Строение тела',
      'Кошки на службе',
      'Награды и рекорды',
    ],
    'dogs-breeds': [
      'Знаменитые собаки',
      'Прозвища пород',
      'Названия и происхождение',
    ],
    'dogs-history-culture': [
      'Предания',
      'Собаки в древности',
      'Названия и традиции',
    ],
    'home-alone-2': ['Вылет и отель', 'Подарки и ловушки', 'Актёры и съёмки'],
    'lotr-trilogy': [
      'Братство Кольца',
      'Лориэн и эльфы',
      'Языки Средиземья',
      'Гондор и его герои',
      'Берен и Лютиэн',
      'Оружие и реликвии',
      'Валар и сотворение мира',
      'Герои Первой эпохи',
      'Путь Фродо',
      'Арагорн и следопыты',
      'Музыка и экранизации',
      'Короли и сражения',
    ],
    'gastronomy-cooking-techniques': [
      'Продукты и приёмы',
      'Ножи и инструменты',
    ],
    'gastronomy-1': ['Специи и блюда', 'История кухни', 'Пищевые традиции'],
    'music-people-20261011': ['Музыканты и награды', 'Певцы и альбомы'],
    'nature-raccoons-anatomy': ['Лапы и движения', 'Зрение и органы чувств'],
    'nature-raccoons-behavior': [
      'Повседневные привычки',
      'Ловкость и передвижение',
    ],
    'nature-raccoons-culture': ['Еноты на экране', 'Легенды и поверья'],
    'nature-raccoons-habitat': [
      'География ареала',
      'Соседство с другими видами',
    ],
    'nature-raccoons-science': ['Виды и классификация', 'Особенности строения'],
    'nature-raccoons-trivia': [
      'Исследования и интеллект',
      'Способности и выживание',
    ],
    'new-year-arts-literature': ['Музыка и балет', 'Книги и авторы'],
    'new-year-cinema-intl': ['Места действия', 'Персонажи и актёры'],
    'new-year-cinema-ru': [
      'Семейные истории',
      'Герои праздника',
      'Чародеи и другие комедии',
      'Подарки и желания',
      'Зимняя анимация',
    ],
    'new-year-food-drinks': ['Праздничные угощения', 'Рождественский стол'],
    'new-year-history-science-1': [
      'Зимние символы',
      'Встреча Нового года',
      'Ночные обычаи',
      'Праздник в кино',
      'Зимний спорт',
    ],
    'new-year-history-science-2': [
      'Зимние праздники',
      'Наука и человек',
      'Новогодние фильмы',
      'Физика зимы',
      'Животные и традиции',
    ],
    'new-year-mythology': [
      'Европейские предания',
      'Духи зимы',
      'Северные традиции',
      'Санта в кино',
      'Образы Рождества',
    ],
    'new-year-traditions-1': [
      'Праздники Европы',
      'Зимние сцены в кино',
      'Спортивный инвентарь',
      'Зимние состязания',
    ],
    'new-year-traditions-2': [
      'Зимняя география',
      'Города в кино',
      'Мультфильмы и сказки',
    ],
    'preparation-books-modern': ['Романы XX века', 'Книги и их авторы'],
    'prep-film-actors-2': ['Классика Голливуда', 'Роли в культовых фильмах'],
    'prep-film-directors-1': ['Авторское кино', 'Классика мирового кино'],
    'phobias-animals': ['Животные', 'Внешность', 'Порядок', 'Цвета'],
    'phobias-general': ['Повседневные страхи', 'Эмоции', 'Предметы и образы'],
  };
  final values = names[id];
  if (ru && values != null && i < values.length) return values[i];
  final start = 20 * i + 1;
  return '${ru ? "Часть" : "Part"} ${i + 1} · ${ru ? "с вопроса" : "from question"} $start';
}

// Mean of the public difficulty bands in each existing server round.
// Zero means fewer than half the questions had a published band.
int _roundLevel(CatalogPack pack, int i) {
  const bands = <String, List<int>>{
    'cinema-people-20261011': [2, 2],
    'cats-breeds': [2, 2],
    'cats-history-culture': [2, 2, 2],
    'cats-trivia-records': [2, 2, 2, 2],
    'dogs-breeds': [2, 2, 2],
    'dogs-history-culture': [2, 2, 2],
    'home-alone-2': [2, 2, 2],
    'gastronomy-cooking-techniques': [2, 2],
    'gastronomy-1': [2, 2, 2],
    'music-people-20261011': [2, 2],
    'new-year-arts-literature': [2, 2],
    'new-year-cinema-intl': [2, 3],
    'new-year-cinema-ru': [2, 2, 2, 3, 3],
    'new-year-food-drinks': [1, 2],
    'new-year-history-science-1': [2, 2, 3, 3, 3],
    'new-year-history-science-2': [2, 2, 3, 3, 3],
    'new-year-mythology': [2, 2, 2, 3, 3],
    'new-year-traditions-1': [2, 2, 2, 2],
    'new-year-traditions-2': [2, 2, 2],
    'prep-capitals-africa': [2, 2],
    'prep-capitals-asia-oceania': [2, 2, 2],
    'prep-capitals-europe': [2, 2],
    'prep-flags-africa': [2, 2],
    'prep-flags-asia-oceania': [2, 2, 2],
    'prep-flags-europe': [1, 2],
    'preparation-books-modern': [1, 2],
    'prep-capitals-world': [2, 2, 2, 2, 2, 2, 2, 2, 2],
    'prep-film-directors-1': [2, 2],
    'prep-flags-world': [1, 2, 2, 2, 2, 2, 2, 2, 2],
    'phobias-animals': [2, 2, 2, 2],
    'phobias-general': [2, 2, 2],
  };
  final values = bands[pack.id];
  if (values != null && i < values.length && values[i] != 0) return values[i];
  return _packLevel(pack);
}
