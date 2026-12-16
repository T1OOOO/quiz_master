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
  final path = uri.pathSegments;
  if (path.length < 2) return null;
  final id = path[1];
  // Topic cards use `?play=1` to bypass a preparation landing page.  It is
  // still the same multi-part quiz and therefore needs its chapter chooser.
  if (uri.queryParameters.isNotEmpty &&
      !(path.first == 'quiz' &&
          uri.queryParameters.keys.every((key) => key == 'play'))) {
    return null;
  }
  if (path.first == 'play' &&
          !{'bones', 'organs'}.contains(id) &&
          _validGameId(id) ||
      path.first == 'study' && path.last == 'practice' ||
      path.first == 'quiz' && game.questionCount > 30) {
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
    this.readMode = false,
  });
  final String kind, id;
  final int? part;
  final bool readMode;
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
  List<_QuizRoundMaterial> reading = [];
  String? fullArticle;
  bool showReading = false;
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
      final api = ref.read(quizApiProvider);
      final rounds = await loadQuizRounds(api, pack);
      // Reader-only material is additive. A stale browser cache or a focused
      // widget-test bundle must not prevent a quiz from opening.
      _QuizRoundMaterials materials;
      try {
        materials = await loadQuizRoundMaterials(bundle);
      } catch (_) {
        materials = const _QuizRoundMaterials([]);
      }
      reading = [
        for (final round in rounds)
          if (materials.forRound(id, round.index) case final m?) m,
      ];
      if (_quizPreparations.containsKey(id))
        fullArticle = '/quiz/${Uri.encodeComponent(id)}/prepare?read=1';
      return (
        title: pack.displayTitle,
        topic: pack.category.split('/').first,
        original: _quizLocation(id, null, null, play: true),
        parts: rounds.map((round) {
          final material = materials.forRound(id, round.index);
          final flag = _geographyExamples[id]?.elementAtOrNull(round.index)?.$3;
          return QuizChapter(
            _packChapterName(
              id,
              round.index,
              ru,
              rounds
                  .take(round.index)
                  .fold<int>(
                    1,
                    (start, previous) => start + previous.questionCount,
                  ),
            ),
            round.questionCount,
            round.level,
            null,
            art: flag != null
                ? 'assets/quizipedia/flag-$flag.png'
                : _subjectPhotos[id] == null
                ? null
                : 'assets/quizipedia/${_subjectPhotos[id]}',
            location: _quizLocation(id, round.index, null, play: true),
            read: material == null
                ? null
                : (_) => QuizRoundMaterialsPage(material: material),
            // Preparation is deliberately kept whole: article headings are
            // not a reliable mapping to questions in a playable round.
            readLocation: material == null && _quizPreparations.containsKey(id)
                ? Uri(
                    path: '/quiz/$id/prepare',
                    queryParameters: {'read': '1'},
                  ).toString()
                : null,
          );
        }).toList(),
      );
    }
    if (widget.kind == 'study') {
      final modules = await ref.read(studyModulesProvider.future);
      final m = modules.firstWhere((m) => m.id == id).practiceIn(modules);
      fullArticle = '/study/${Uri.encodeComponent(id)}';
      final groups = shortQuizGroups(m.questions);
      return (
        title: m.title,
        topic: _studyLibraryFolder(m.category).split('/').first,
        original: '/study/$id/practice',
        parts: [
          for (final (i, rows) in groups.indexed)
            QuizChapter(
              groups.length == 1
                  ? m.title
                  : m.chapterTitles.elementAtOrNull(i) ??
                        _studyChapterName(m.id, i, ru),
              rows.length,
              rows.where((q) => q.options.length >= 5).length > rows.length ~/ 2
                  ? 3
                  : 2,
              (_) => StudyArticlePage(
                moduleId: id,
                startInPractice: true,
                chapterQuestions: rows,
              ),
              read: (_) =>
                  StudyArticlePage(moduleId: id, chapterQuestions: rows),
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
    if (!id.startsWith('fact-')) fullArticle = '$original?read=1';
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
          for (final rows in shortQuizGroups(questions))
            QuizChapter(
              '${rows.map(subject).where((s) => s.isNotEmpty).toSet().take(2).join(ru ? ' и ' : ' and ')} · ${chapterRange(name(rows.first), name(rows.last))}',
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
          for (final rows in shortQuizGroups(periodicElements))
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
      final strings = AppLocalizations.of(context)!;
      final plan = snapshot.data;
      if (plan == null)
        return Scaffold(
          appBar: AppBar(),
          body: Center(
            child: snapshot.hasError
                ? TextButton.icon(
                    onPressed: () => setState(() => future = _load()),
                    icon: const Icon(Icons.refresh),
                    label: Text(strings.retry),
                  )
                : const _QuizLoading(),
          ),
        );
      final part = widget.part;
      if (!widget.readMode &&
          part != null &&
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
      if (widget.readMode &&
          part != null &&
          part >= 0 &&
          part < plan.parts.length &&
          plan.parts[part].read != null) {
        return plan.parts[part].read!(context);
      }
      if (showReading && reading.isNotEmpty) {
        return Scaffold(
          appBar: AppBar(
            title: Text(plan.title),
            leading: BackButton(
              onPressed: () => setState(() => showReading = false),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.icon(
                onPressed: () => setState(() => showReading = false),
                icon: const Icon(Icons.quiz_outlined),
                label: Text(ru ? 'К вопросам' : 'Go to questions'),
              ),
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  if (ru && homeChapterIndex.containsKey('quiz/${widget.id}'))
                    TopicEssay('quiz/${widget.id}')
                  else
                    for (final m in reading) ...[
                      Text(
                        plan.parts[m.round].name,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      for (final text in m.explanations)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            text,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                      const Divider(height: 36),
                    ],
                ],
              ),
            ),
          ),
        );
      }
      final editorial = homeChapterIndex['${widget.kind}/${widget.id}'];
      List<Object>? metadata(int i) =>
          editorial?.length == plan.parts.length ? editorial![i] : null;
      String chapterTitle(int i, QuizChapter chapter) =>
          ru && metadata(i) != null ? metadata(i)![0] as String : chapter.name;
      final matches = plan.parts.indexed
          .where(
            (item) =>
                (level == null || item.$2.level == level) &&
                chapterTitle(
                  item.$1,
                  item.$2,
                ).toLowerCase().contains(query.trim().toLowerCase()),
          )
          .toList();
      final levels = plan.parts.map((e) => e.level).toSet().toList()..sort();
      return Scaffold(
        appBar: AppBar(title: Text(plan.title)),
        floatingActionButton: FloatingActionButton.small(
          heroTag: null,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/quizipedia'),
          child: const Icon(Icons.arrow_back_rounded),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1032),
              child: LayoutBuilder(
                builder: (context, box) => CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (fullArticle != null || reading.isNotEmpty)
                              FilledButton.tonalIcon(
                                key: const Key('topic-full-theory'),
                                icon: const Icon(Icons.auto_stories_outlined),
                                label: Text(
                                  ru
                                      ? 'Теория по всей теме'
                                      : 'Read the full topic',
                                ),
                                onPressed: () {
                                  if (fullArticle != null) {
                                    context.push(fullArticle!);
                                  } else {
                                    setState(() => showReading = true);
                                  }
                                },
                              ),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    ru ? 'Выберите тему' : 'Choose a topic',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: () => context.push(plan.original),
                                  icon: const Icon(Icons.shuffle_rounded),
                                  label: Text(
                                    widget.kind == 'quiz'
                                        ? strings.uiFullQuiz
                                        : strings.uiShuffle,
                                  ),
                                ),
                              ],
                            ),
                            if (plan.parts.length > 8) ...[
                              const SizedBox(height: 8),
                              TextField(
                                onChanged: (v) => setState(() => query = v),
                                decoration: InputDecoration(
                                  hintText: strings.uiFindAChapter,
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
                                      label: Text(_levelLabel(strings, value)),
                                      selected: level == value,
                                      onSelected: (v) => setState(
                                        () => level = v ? value : null,
                                      ),
                                    ),
                                ],
                              ),
                            if (matches.isEmpty) Text(strings.uiNoMatches),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 98),
                      sliver: SliverGrid.builder(
                        gridDelegate: _topicGrid(
                          context,
                          box.maxWidth - 32,
                          practice: true,
                        ),
                        itemCount: matches.length,
                        itemBuilder: (context, index) {
                          final (i, chapter) = matches[index];
                          return _TopicTile(
                            visitKey: '/${widget.kind}/${widget.id}/$i',
                            art: _ChapterArt(
                              topic: plan.topic,
                              number: i + 1,
                              preview: metadata(i) == null
                                  ? chapter.art
                                  : 'assets/quizipedia/${metadata(i)![5]}',
                            ),
                            title: chapterTitle(i, chapter),
                            details: _QuizMeta(
                              count: widget.kind == 'play' && chapter.count > 30
                                  ? 25
                                  : chapter.count,
                              level: chapter.level,
                              ru: ru,
                            ),
                            actions: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (!widget.readMode &&
                                    (chapter.readLocation != null ||
                                        chapter.read != null))
                                  IconButton.filledTonal(
                                    key: Key('chapter-read-$i'),
                                    tooltip: ru
                                        ? 'Читать: ${chapterTitle(i, chapter)}'
                                        : 'Read: ${chapter.name}',
                                    onPressed: () =>
                                        _openReader(context, chapter, i),
                                    icon: const Icon(Icons.menu_book_rounded),
                                  ),
                                IconButton(
                                  key: Key('chapter-play-$i'),
                                  tooltip: ru ? 'Играть' : 'Play',
                                  onPressed: () =>
                                      _openPlay(context, chapter, i),
                                  icon: Icon(
                                    Icons.play_circle_fill_rounded,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                ),
                              ],
                            ),
                            onTap: () => widget.readMode
                                ? _openReader(context, chapter, i)
                                : _openPlay(context, chapter, i),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  void _openReader(BuildContext context, QuizChapter chapter, int index) {
    if (chapter.read != null) {
      context.push(
        '/series/${widget.kind}/${Uri.encodeComponent(widget.id)}'
        '?part=$index&read=1',
      );
      return;
    }
    if (chapter.readLocation case final route?) {
      context.push(route);
      return;
    }
    _openPlay(context, chapter, index);
  }

  void _openPlay(
    BuildContext context,
    QuizChapter chapter,
    int index,
  ) => context.push(
    chapter.location ??
        '/series/${widget.kind}/${Uri.encodeComponent(widget.id)}?part=$index',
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
            fit: preview?.startsWith('assets/quizipedia/flag-') == true
                ? BoxFit.contain
                : BoxFit.cover,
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
    this.topicCount,
    this.overview = false,
  });
  final int? topicCount;
  final bool overview;
  final int count, level;
  final bool ru;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context)!;
    final ink = theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            overview
                ? (topicCount == null
                      ? (ru ? 'Квиз' : 'Quiz')
                      : (ru ? 'Тем: $topicCount' : 'Topics: $topicCount'))
                : strings.uiQuestionsCount(count),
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
                _levelLabel(strings, level),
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
    for (final rows in shortQuizGroups(songs))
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
    'guinea-pigs': ['Шерсть, хохолки и розетки', 'Окрасы и отметины'],
    'chess-practice': ['Фигуры и правила игры', 'Позиции и тактика'],
    'logic-practice': ['Условия и выводы', 'Логические задачи'],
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

// Each title names three examples in the server's fixed question slice.
const _geographyExamples = <String, List<(String, String, String)>>{
  'prep-flags-asia-oceania': [
    ('Япония, Китай и Индия', 'Japan, China and India', 'jp'),
    ('Иордания, Шри-Ланка и Малайзия', 'Jordan, Sri Lanka and Malaysia', 'jo'),
    ('Филиппины, Таиланд и Самоа', 'The Philippines, Thailand and Samoa', 'ph'),
  ],
  'prep-capitals-asia-oceania': [
    ('ОАЭ, Бангладеш и Индия', 'UAE, Bangladesh and India', 'ae'),
    ('Кыргызстан, Кувейт и Непал', 'Kyrgyzstan, Kuwait and Nepal', 'kg'),
    (
      'Филиппины, Таджикистан и Тувалу',
      'The Philippines, Tajikistan and Tuvalu',
      'ph',
    ),
  ],
  'prep-flags-europe': [
    ('Швеция, Швейцария и Эстония', 'Sweden, Switzerland and Estonia', 'se'),
    ('Болгария, Испания и Португалия', 'Bulgaria, Spain and Portugal', 'bg'),
  ],
  'prep-capitals-europe': [
    ('Андорра, Германия и Франция', 'Andorra, Germany and France', 'ad'),
    (
      'Ирландия, Люксембург и Португалия',
      'Ireland, Luxembourg and Portugal',
      'ie',
    ),
  ],
  'prep-flags-africa': [
    ('Ангола, Кабо-Верде и Эфиопия', 'Angola, Cabo Verde and Ethiopia', 'ao'),
    ('Лесото, Мавритания и Нигер', 'Lesotho, Mauritania and Niger', 'ls'),
  ],
  'prep-capitals-africa': [
    ('Ангола, Кабо-Верде и Эфиопия', 'Angola, Cabo Verde and Ethiopia', 'ao'),
    ('Лесото, Мавритания и Нигер', 'Lesotho, Mauritania and Niger', 'ls'),
  ],
  'prep-flags-world': [
    ('Япония, Исландия и Греция', 'Japan, Iceland and Greece', 'jp'),
    ('Андорра, Армения и Азербайджан', 'Andorra, Armenia and Azerbaijan', 'ad'),
    ('Бруней, Беларусь и Коста-Рика', 'Brunei, Belarus and Costa Rica', 'bn'),
    ('Джибути, Египет и Гана', 'Djibouti, Egypt and Ghana', 'dj'),
    ('Венгрия, Иран и Камбоджа', 'Hungary, Iran and Cambodia', 'hu'),
    (
      'Южная Корея, Люксембург и Черногория',
      'South Korea, Luxembourg and Montenegro',
      'kr',
    ),
    ('Мьянма, Намибия и Непал', 'Myanmar, Namibia and Nepal', 'mm'),
    ('Перу, Португалия и Сербия', 'Peru, Portugal and Serbia', 'pe'),
    (
      'Сьерра-Леоне, Чад и Туркменистан',
      'Sierra Leone, Chad and Turkmenistan',
      'sl',
    ),
  ],
  'prep-capitals-world': [
    ('Андорра, Армения и Азербайджан', 'Andorra, Armenia and Azerbaijan', 'ad'),
    ('Бруней, Ботсвана и Камерун', 'Brunei, Botswana and Cameroon', 'bn'),
    ('Дания, Эстония и Финляндия', 'Denmark, Estonia and Finland', 'dk'),
    ('Великобритания, Гвинея и Гайана', 'UK, Guinea and Guyana', 'gb'),
    ('Иран, Япония и Казахстан', 'Iran, Japan and Kazakhstan', 'ir'),
    ('Латвия, Черногория и Мьянма', 'Latvia, Montenegro and Myanmar', 'lv'),
    ('Намибия, Норвегия и Панама', 'Namibia, Norway and Panama', 'na'),
    ('Польша, Катар и Сингапур', 'Poland, Qatar and Singapore', 'pl'),
    ('Сенегал, Таиланд и Тонга', 'Senegal, Thailand and Tonga', 'sn'),
  ],
};

String _packChapterName(String id, int i, bool ru, int start) {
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
  final example = _geographyExamples[id]?.elementAtOrNull(i);
  if (example != null) return ru ? example.$1 : example.$2;
  final values = names[id];
  if (ru && values != null && i < values.length) return values[i];
  if (ru) {
    final name = _roundHeadings[id]?.elementAtOrNull(i);
    if (name != null) return name;
  }
  return '${ru ? "Вопросы с №" : "Questions from #"}$start';
}

String _levelLabel(AppLocalizations strings, int level) => switch (level) {
  1 => strings.difficultyEasy,
  2 => strings.difficultyMedium,
  3 => strings.difficultyHard,
  4 => strings.uiExpert,
  _ => strings.uiUnrated,
};

const _roundHeadings = <String, List<String>>{
  "home-alone-1-part-1": ["Семья перед вылетом", "Рейс и подвальные ловушки"],
  "home-alone-1-part-2": ["Вещи в доме Маккалистеров", "Кухня и семейный ужин"],
  "home-alone-1-part-3": ["Покупки и мелкие детали", "Создатели и съёмки"],
  "home-alone-1-part-4": ["Марли и дом в пригороде", "Фуллер, ужин и бандиты"],
  "home-alone-1-part-5": ["Кевин без родителей", "Большая семья и сборы"],
  "cinema-people-20261011": ["Оскары и голоса", "Лица классического экрана"],
  "theme-game-worlds": [
    "Герои Nintendo и их приёмы",
    "Марио, Zelda и создатели",
  ],
  "theme-harry-potter": [
    "Карта, тайники и Хогвартс",
    "Совы, проходы и школьные тайны",
  ],
  "theme-tv-series": ["Хокинс и Изнанка", "Напарники и расследования"],
  "tf-animation-series": ["Зверороботы и Прайм", "Армада и кибертронские мифы"],
  "tf-animation-unicron-tech": [
    "Мини-коны и Юникрон",
    "Искра, технологии и героини",
  ],
  "tf-general": ["Легенды экрана и Кибертрон", "Гештальты и земные следы"],
  "tf-hardcore": [
    "Редкие облики и ошибки анимации",
    "Старейшины и необычные сериалы",
  ],
  "tf-lore": ["IDW: перемены и трибуналы", "Хедмастеры и оружие героев"],
  "tf-movies-bayverse": [
    "Машины, наставники и древние войны",
    "Голоса и воздушные десептиконы",
  ],
  "tf-movies-modern": ["Новые люди и автоботы", "Дрифт, акценты и легенды"],
  "tf-toys": ["Японское продолжение G1", "Звери, Праймы и артефакты"],
  "animation-studios-pixar-dreamworks": [
    "Игрушки, Базз и Вуди",
    "Коллекционеры и большая сцена",
  ],
  "cats-biology-anatomy": [
    "Хвосты, кости и гибкость",
    "Уши, слух и равновесие",
  ],
  "cats-breeds": [
    "Короткие лапы и редкие гены",
    "Рекорды и необычная внешность",
  ],
  "cats-history-culture": [
    "Египетские боги и траур",
    "Коты на экране и в Белом доме",
    "Фрейя и северные легенды",
  ],
  "cats-trivia-records": [
    "Общение и взросление",
    "Позвоночник, кожа и органы",
    "Эрмитажные коты",
    "Награды и знаменитые хвосты",
  ],
  "cinema-science-fiction-worlds": [
    "Люк, Татуин и начало пути",
    "Лея, «Сокол» и семейные тайны",
  ],
  "dogs-biology-anatomy": [
    "Необычные лапы и собачьи феномены",
    "Эмоции, запахи и здоровье",
  ],
  "dogs-breeds": [
    "Породы, вдохновившие изобретения",
    "Собаки-няньки и работа в воде",
    "Имена пород и маленькие рекордсмены",
  ],
  "dogs-history-culture": [
    "Гончие богов и призраков",
    "Собаки древних городов",
    "Британские легенды и служба",
  ],
  "gastronomy-animal-products": [
    "Сыры, молоко и деликатесы",
    "Рыба, суеверия и безопасность",
  ],
  "home-alone-2": [
    "Плаза, песни и потерянный Кевин",
    "Подарки мистера Дункана и кирпичи",
    "Актёры, роли и Нью-Йорк",
  ],
  "lotr-trilogy": [
    "Братство и Шир",
    "Лориэн, дары и эльфы",
    "Языки и народы Средиземья",
    "Гондор, Рохан и герои войны",
    "Берен, Лютиэн и истории любви",
    "Клинки, кольчуги и реликвии",
    "Валары и музыка мироздания",
    "Первая эпоха и древние дома",
    "Дорога Фродо к Ородруину",
    "Арагорн, следопыты и наследие",
    "Песни, актёры и экранизации",
    "Короны, битвы и возвращение короля",
  ],
  "philias-abstract-other": [
    "Любовь к идеям и искусству",
    "Корни необычных понятий",
  ],
  "philias-animals": [
    "Животные в греческих корнях",
    "От насекомых до крупных зверей",
  ],
  "philias-people": [
    "Слова о людях и заботе",
    "Руки, лица и человеческие связи",
  ],
  "vocabulary-art-intellectual": [
    "Сцена, музей и книжные знаки",
    "Точные слова для мысли и спора",
  ],
  "vocabulary-historical": [
    "Быт, одежда и старые ремёсла",
    "Летопись, тело и забытая речь",
  ],
  "gastronomy-cooking-techniques": [
    "Тепло, текстура и вкус",
    "Инструменты уверенного повара",
  ],
  "gastronomy-drinks-and-alcohol": [
    "Кофе, чай и барная карта",
    "Терруар, брожение и названия",
  ],
  "gastronomy-fruits-and-vegetables": [
    "Съедобные части растений",
    "Огородные истории и блюда",
  ],
  "gastronomy-1": [
    "Блюда, продукты и неожиданные факты",
    "Кухни мира и привычки за столом",
    "Истории вкуса и пищевые открытия",
  ],
  "gastronomy-spices-and-ingredients": [
    "Кора, семена и ароматные корни",
    "Соусы, смеси и кухонная география",
  ],
  "gastronomy-sweets-and-desserts": [
    "Карамель, тесто и хруст",
    "Десерты с биографией",
  ],
  "gastronomy-traditions-and-etiquette": [
    "Ритуалы кофе и общего стола",
    "Поэзия, поезд и национальные ужины",
  ],
  "music-people-20261011": [
    "Голоса, премии и сцена",
    "Студии, записи и альбомы",
  ],
  "cats-behavior-and-psychology": [
    "Сигналы, привычки и выбор",
    "Кошка в лаборатории",
  ],
  "cats-biology-senses-part-1": [
    "Зрение и ночная охота",
    "Слух, усы и ориентиры",
  ],
  "cats-biology-senses-part-2": [
    "Нос, вкус и кошачьи сигналы",
    "Равновесие и реакция на мир",
  ],
  "cats-biology-senses-part-3": [
    "Тихие звуки и точный прыжок",
    "Ощущения в движении",
  ],
  "cats-biology-senses-part-4": [
    "Чувства большой кошки",
    "Наблюдательность и адаптация",
  ],
  "dogs-biology-senses-part-1": [
    "Нос, слух и цветовой мир",
    "Собачье зрение и язык тела",
  ],
  "dogs-biology-senses-part-2": [
    "Запахи как карта",
    "Сигналы, память и внимание",
  ],
  "dogs-biology-senses-part-3": [
    "Как собака читает ситуацию",
    "Осторожность в интерпретации",
  ],
  "dogs-science-and-experiments": [
    "Собаки как участники исследований",
    "Как измерять выбор и обучение",
  ],
  "dogs-trivia-records-and-sports-part-1": [
    "Барьер, слалом и команда",
    "Рекорды на четырёх лапах",
  ],
  "dogs-trivia-records-and-sports-part-2": [
    "Поиск запахов и эстафеты",
    "Спорт, проводник и доверие",
  ],
  "dogs-trivia-records-and-sports-part-3": [
    "Упряжки, каюры и Аляска",
    "Знаменитые собаки и финиш",
  ],
  "nature-raccoons-anatomy": [
    "Лапы, зубы и ловкие пальцы",
    "Ночное зрение и чувства",
  ],
  "nature-raccoons-behavior": [
    "Городские привычки енота",
    "Лазание, вода и поиск еды",
  ],
  "nature-raccoons-culture": [
    "Еноты в мультфильмах и играх",
    "Поверья, маски и символы",
  ],
  "nature-raccoons-habitat": [
    "Леса, берега и городской двор",
    "Соседи, убежища и границы ареала",
  ],
  "nature-raccoons-science": [
    "Родственники и научные имена",
    "Строение и эволюционные подсказки",
  ],
  "nature-raccoons-trivia": [
    "Задачи на сообразительность",
    "Выживание и неожиданные умения",
  ],
  "new-year-arts-literature": [
    "Зимняя музыка и балет",
    "Книги, стихи и праздничные сюжеты",
  ],
  "new-year-cinema-intl": [
    "Города и дома в праздничном кадре",
    "Герои, актёры и экранные традиции",
  ],
  "new-year-cinema-ru": [
    "Семьи, встречи и январские чудеса",
    "Любимые герои советского экрана",
    "Комедии, магия и профессии",
    "Подарки, письма и желания",
    "Снег, мультфильмы и сказки",
  ],
  "new-year-food-drinks": [
    "Сладости, специи и зимние напитки",
    "Рождественский стол разных стран",
  ],
  "new-year-history-science-1": [
    "Ёлка, часы и праздничные символы",
    "Как страны встречают новый год",
    "Ночь, календарь и старые обычаи",
    "Зима на большом экране",
    "Лёд, снег и сезонный спорт",
  ],
  "new-year-history-science-2": [
    "Даты, ритуалы и зимние торжества",
    "Научные истории праздника",
    "Фильмы, песни и телевизионный вечер",
    "Мороз, свет и физика зимы",
    "Животные, растения и обряды",
  ],
  "new-year-mythology": [
    "Европейские зимние персонажи",
    "Духи холода и ночные гости",
    "Северные легенды и старые обряды",
    "Санта-Клаус в кино",
    "Рождественские образы и символы",
  ],
  "new-year-traditions-1": [
    "Европейский праздничный маршрут",
    "Зима в кино и на экране",
    "Лыжи, коньки и зимние вещи",
    "Игры, старты и снежные рекорды",
  ],
  "new-year-traditions-2": [
    "Праздник на карте мира",
    "Города, отели и киноистории",
    "Сказки, мультфильмы и зимний свет",
  ],
  "philias-lifestyle-part-1": [
    "Коллекции, мастерские и хобби",
    "Звук, огонь и увлечённый взгляд",
  ],
  "philias-lifestyle-part-2": [
    "Путешествия, тайники и дороги",
    "Культурные симпатии и привычки",
  ],
  "philias-nature": [
    "Вода, камень, ветер и огонь",
    "Растения, снег и природные корни",
  ],
  "vocabulary-foreign": [
    "Театр, редакция и заимствованные слова",
    "Точные термины для современной речи",
  ],
  "vocabulary-society": [
    "Собрания, голоса и решения",
    "Переговоры, этикет и публичная речь",
  ],
  "prep-capitals-africa": [
    "Север и запад Африки",
    "Восток, центр и юг континента",
  ],
  "prep-capitals-americas": [
    "Север, Карибы и Центральная Америка",
    "Анды, Амазония и южные столицы",
  ],
  "prep-capitals-asia-oceania": [
    "Западная и Южная Азия",
    "Восточная Азия и островные страны",
    "Океания, Малайский мир и Тихий океан",
  ],
  "prep-capitals-europe": [
    "Альпы, Балканы и Средиземноморье",
    "Север, запад и восток Европы",
  ],
  "prep-flags-africa": [
    "Панафриканские цвета и гербы",
    "Полосы, звёзды и знаки Африки",
  ],
  "prep-flags-americas": [
    "Карибские звёзды и треугольники",
    "Континентальные цвета и щиты",
  ],
  "prep-flags-asia-oceania": [
    "Драконы, солнца и полумесяцы",
    "Островные знаки Тихого океана",
    "Азия: поля, символы и орнаменты",
  ],
  "prep-flags-europe": [
    "Кресты, триколоры и короны",
    "Гербы, звёзды и северные мотивы",
  ],
  "prep-ballet": [
    "Партитуры великих балетов",
    "Герои сцены и театральные премьеры",
  ],
  "preparation-books-classic": [
    "Романы, герои и авторские голоса",
    "Классика от Тома Сойера до Карениной",
  ],
  "preparation-books-modern": [
    "Антиутопии и книги XX века",
    "Современные романы и их авторы",
  ],
  "prep-capitals-1": [
    "Знакомые города, неожиданные столицы",
    "Столичные пары со всего света",
  ],
  "prep-capitals-world": [
    "Города от Андорры до Брунея",
    "Столицы Южной Америки и Азии",
    "Островные страны и Средиземноморье",
    "Карибский маршрут и Европа",
    "Ближний Восток и северные города",
    "Южная Азия и Африка",
    "Тихоокеанские и восточноафриканские столицы",
    "Европа, Палестина и сложные статусы",
    "Западная Африка и страны Рога",
  ],
  "prep-compositions": [
    "Концерты, циклы и музыкальные сезоны",
    "Вариации, симфонии и авторский почерк",
  ],
  "prep-film-actors-1": [
    "Звёзды мирового классического кино",
    "Роли, песни и частные детективы",
  ],
  "prep-film-actors-2": [
    "Дороти, Рик и герои золотой эпохи",
    "Триллеры, нуар и знаменитые лица",
  ],
  "prep-film-directors-1": [
    "Режиссёры советской и авторской классики",
    "Голливудские мастера и большие саги",
  ],
  "prep-flags-world": [
    "Флаги Европы и Ближнего Востока",
    "Цвета Африки и Азии",
    "Америка: звёзды, полосы и гербы",
    "Океания и островные символы",
    "Скандинавские кресты и европейские поля",
    "Южная Азия и тихоокеанские знаки",
    "Карибы, Анды и Центральная Америка",
    "Африка: орнаменты и независимость",
    "Смешанная мировая галерея",
  ],
  "prep-folklore": [
    "Кощей, Баба-яга и трудные поручения",
    "Василиса, волшебные помощники и свет",
  ],
  "prep-greek-mythology": [
    "Олимпийцы, молнии и море",
    "Тесей, лабиринт и нить возвращения",
  ],
  "prep-history-events": [
    "Декларации, уставы и поворотные даты",
    "Города, перенесённые столицы и память мест",
  ],
  "prep-musicals": [
    "Бродвейские хиты и их авторы",
    "Роджерс, Хаммерстайн и сцена",
  ],
  "prep-norse-mythology": [
    "Один, Тор и вестники неба",
    "Локи, Свадильфари и рождение Слейпнира",
  ],
  "prep-opera": [
    "Кармен, Отелло и большая драма",
    "Верди, Бойто и роковой сюжет",
  ],
  "prep-wave20-paintings": [
    "Портреты, зеркала и музейные загадки",
    "Философы, интерьеры и детали полотна",
  ],
  "pub-connections-20261014": [
    "Логические мостики между искусствами",
    "Книги, музыка и общая нить",
  ],
  "phobias-animals": [
    "Пауки, змеи и страх животных",
    "Внешность, болезни и высота",
    "Порядок, пространство и телесные реакции",
    "Цвета, предметы и необычные названия",
  ],
  "phobias-celebrities": [
    "Сцена, тревога и биографии актёров",
    "Страхи персонажей на экране",
  ],
  "phobias-general": [
    "Повседневные страхи и их имена",
    "Радость, темнота и тревожные образы",
    "Зеркала, духи и оттенки страха",
  ],
  "phobias-medical": [
    "Иглы, глаза и врачебная тревога",
    "Смерть, родственники и сложные термины",
  ],
  "planet-paradoxes-20261010": [
    "Венера, Меркурий и странные сутки",
    "Орбиты, облака и соседние миры",
  ],
};
