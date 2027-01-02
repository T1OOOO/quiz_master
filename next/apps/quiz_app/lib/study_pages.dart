part of 'main.dart';

MarkdownStyleSheet _studyMarkdownStyle(BuildContext context) {
  final theme = Theme.of(context);
  final colors = theme.colorScheme;
  final base = MarkdownStyleSheet.fromTheme(theme);
  final body = base.p!.copyWith(color: colors.onSurface, height: 1.55);
  return base.copyWith(
    p: body,
    a: body.copyWith(
      color: colors.primary,
      decoration: TextDecoration.underline,
      decorationColor: colors.primary,
    ),
    h1: base.h1!.copyWith(color: colors.onSurface),
    h2: base.h2!.copyWith(color: colors.onSurface),
    h3: base.h3!.copyWith(color: colors.onSurface),
    h4: base.h4!.copyWith(color: colors.onSurface),
    h5: base.h5!.copyWith(color: colors.onSurface),
    h6: base.h6!.copyWith(color: colors.onSurface),
    listBullet: body,
    code: body.copyWith(backgroundColor: colors.surfaceContainerHighest),
    blockquote: body,
    blockquoteDecoration: BoxDecoration(
      color: colors.surfaceContainerHighest,
      border: Border(left: BorderSide(color: colors.primary, width: 3)),
    ),
    tableHead: body.copyWith(fontWeight: FontWeight.w700),
    tableBody: body,
    tableBorder: TableBorder.all(color: colors.outlineVariant),
    tableColumnWidth: const FlexColumnWidth(),
    tableCellsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    tableHeadCellsPadding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 10,
    ),
    tableCellsDecoration: BoxDecoration(color: colors.surfaceContainer),
    tableHeadCellsDecoration: BoxDecoration(
      color: colors.surfaceContainerHighest,
    ),
  );
}

class _StudyArticleCard extends StatelessWidget {
  const _StudyArticleCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Card(
    color: Theme.of(context).colorScheme.surfaceContainerLow,
    child: child,
  );
}

const _studyCaseStudies = <String, String>{
  'science-physics':
      '''## Разбор на примере: почему тележки ускоряются по-разному

Пусть на две тележки действует одна и та же равнодействующая сила — 6 Н вправо. Пустая тележка начнёт менять скорость заметнее, чем тележка с грузом: при одинаковой силе большая масса означает меньшее ускорение. Это не «сила кончилась», а следствие связи **F = ma**.

Если санки толкают вперёд с силой 20 Н, а трение тянет назад с силой 20 Н, равнодействующая равна нулю. Санки не получают ускорения, хотя силы никуда не исчезли. Такой разбор отделяет причину изменения движения от просто наличия силы.''',
  'science-astronomy': '''## Разбор на примере: почему первая четверть выглядит наполовину освещённой

Возьмите лампу и мяч. Лампа всё время освещает половину мяча; меняется только положение наблюдателя. Когда мяч прошёл примерно четверть пути от положения новолуния, наблюдатель видит около половины освещённой стороны — отсюда название «первая четверть» относится к пути по циклу, а не к доле светлого диска.

Земная тень нужна для лунного затмения, когда тела выстроились особенно точно. Обычная смена фаз происходит каждый месяц без попадания Луны в тень Земли.''',
  'science-geology': '''## Разбор на примере: три камня — три истории

Песчинки, которые река отложила слоями, могут уплотниться и скрепиться минералами: получится песчаник. Гранит рассказывает другую историю — расплав медленно остывал в глубине и кристаллы успели вырасти. Мрамор начинается как известняк, но меняется от давления и температуры без превращения в расплав.

В разрезе тёмная магматическая жила, пересекающая слои, появилась после них: магма заполнила трещину в уже существующих породах. Так относительную последовательность событий можно установить и без даты в годах.''',
  'science-ecology':
      '''## Разбор на примере: что меняется, когда исчезает один участник сети

В бухте фитопланктон кормит зоопланктон, а зоопланктон — мелкую рыбу; птица может питаться этой рыбой. Если мелкой рыбы стало меньше, птицам может не хватить добычи, а зоопланктона станет больше. Но это не автоматический приговор экосистеме: температура воды, сезон, промысел и другие хищники тоже меняют картину.

Именно поэтому сеть полезнее одной стрелки. Один организм часто ест несколько видов и сам служит пищей нескольким потребителям.''',
};

class _StudySubjectCaseStudy extends StatelessWidget {
  const _StudySubjectCaseStudy({required this.markdown});
  final String markdown;

  @override
  Widget build(BuildContext context) => _StudyArticleCard(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: MarkdownBody(
        data: markdown,
        styleSheet: _studyMarkdownStyle(context),
        onTapLink: (_, href, _) => _openStudyUrl(href),
      ),
    ),
  );
}

/// Gives short catalogue articles a repeatable learning move before readers
/// meet a bank of names, dates, or terms.  The examples deliberately model a
/// method rather than disclose a question from the practice round.
sealed class _StudyArticleBlock {
  const _StudyArticleBlock();
}

class _StudyMarkdownBlock extends _StudyArticleBlock {
  const _StudyMarkdownBlock(this.markdown);
  final String markdown;
}

class _StudyTableBlock extends _StudyArticleBlock {
  const _StudyTableBlock(this.headers, this.rows);
  final List<String> headers;
  final List<List<String>> rows;
}

List<_StudyArticleBlock> _studyMobileBlocks(String markdown) {
  final lines = markdown.split('\n');
  final blocks = <_StudyArticleBlock>[];
  final prose = <String>[];
  var inFence = false;

  void flushProse() {
    if (prose.isNotEmpty) {
      blocks.add(_StudyMarkdownBlock(prose.join('\n')));
      prose.clear();
    }
  }

  for (var i = 0; i < lines.length;) {
    if (RegExp(r'^\s*(```|~~~)').hasMatch(lines[i])) {
      inFence = !inFence;
    }
    final headers = inFence ? null : _studyTableCells(lines[i]);
    final divider = i + 1 < lines.length && !inFence
        ? _studyTableCells(lines[i + 1])
        : null;
    if (headers != null &&
        divider != null &&
        headers.isNotEmpty &&
        headers.length == divider.length &&
        divider.every((cell) => RegExp(r'^:?-{3,}:?$').hasMatch(cell))) {
      final rows = <List<String>>[];
      var next = i + 2;
      while (next < lines.length) {
        final row = _studyTableCells(lines[next]);
        if (row == null || row.length != headers.length) break;
        rows.add(row);
        next++;
      }
      if (rows.isNotEmpty &&
          headers.every(_isPlainStudyTableCell) &&
          rows.expand((row) => row).every(_isPlainStudyTableCell)) {
        flushProse();
        blocks.add(_StudyTableBlock(headers, rows));
        i = next;
        continue;
      }
    }
    prose.add(lines[i]);
    i++;
  }
  flushProse();
  return blocks;
}

bool _isPlainStudyTableCell(String value) =>
    !RegExp(r'[\[\]`*_<>~]').hasMatch(value);

List<String>? _studyTableCells(String line) {
  if (!line.contains('|')) return null;
  final cells = <String>[];
  final buffer = StringBuffer();
  var escaped = false;
  for (final rune in line.runes) {
    final character = String.fromCharCode(rune);
    if (escaped) {
      if (character == '|' || character == '\\') {
        buffer.write(character);
      } else {
        buffer.write('\\');
        buffer.write(character);
      }
      escaped = false;
    } else if (character == '\\') {
      escaped = true;
    } else if (character == '|') {
      cells.add(buffer.toString().trim());
      buffer.clear();
    } else {
      buffer.write(character);
    }
  }
  if (escaped) buffer.write('\\');
  cells.add(buffer.toString().trim());
  if (line.trimLeft().startsWith('|')) cells.removeAt(0);
  if (line.trimRight().endsWith('|')) cells.removeLast();
  return cells;
}

int _studyImageCacheWidth(BuildContext context) {
  final logicalWidth = min(
    920.0,
    max(1.0, MediaQuery.sizeOf(context).width - 40),
  );
  return (logicalWidth * MediaQuery.devicePixelRatioOf(context)).round();
}

class _StudyMobileTable extends StatelessWidget {
  const _StudyMobileTable({
    required this.headers,
    required this.rows,
    this.flags = const {},
  });
  final Map<String, String> flags;
  final List<String> headers;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      key: const Key('study-mobile-table'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var rowIndex = 0; rowIndex < rows.length; rowIndex++)
          Container(
            key: Key('study-mobile-table-row-$rowIndex'),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              border: Border.all(color: colors.outlineVariant),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (flags[rows[rowIndex].first] case final path?) ...[
                  Image.asset(
                    path,
                    width: 156,
                    height: 98,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                    semanticLabel: rows[rowIndex].first,
                  ),
                  if (path.endsWith('/flag-af.png'))
                    const Text(
                      'На фото исторический триколор Афганистана. Ниже описан современный флаг де-факто властей.',
                    ),
                  const SizedBox(height: 8),
                ],
                for (
                  var cellIndex = 0;
                  cellIndex < headers.length;
                  cellIndex++
                ) ...[
                  if (cellIndex > 0) Divider(color: colors.outlineVariant),
                  Text(
                    headers[cellIndex],
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 3),
                  Text(rows[rowIndex][cellIndex]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _StudyImageFallback extends StatelessWidget {
  const _StudyImageFallback({required this.label, this.loading = false});
  final String? label;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final visibleLabel = label?.trim().isNotEmpty == true
        ? label!
        : loading
        ? 'Загрузка иллюстрации'
        : 'Иллюстрация недоступна';
    return Semantics(
      label: visibleLabel,
      child: Container(
        key: const Key('study-image-fallback'),
        constraints: const BoxConstraints(minHeight: 96, maxHeight: 220),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (loading)
              const Icon(Icons.image_outlined)
            else
              Icon(Icons.broken_image_outlined, color: colors.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(
              visibleLabel,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class StudySource {
  const StudySource({required this.id, required this.title, required this.url});
  final String id, title, url;
}

class StudyQuestion {
  const StudyQuestion({
    required this.id,
    required this.text,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    required this.sourceRefs,
    this.illustrationAsset,
    this.secondIllustrationAsset,
    this.citedSources,
    this.additionalFact,
  });
  final String id, text, explanation;
  final List<String> options;
  final int correctAnswer;
  final List<String> sourceRefs;
  final String? illustrationAsset, secondIllustrationAsset;
  final List<StudySource>? citedSources;

  /// A short, source-backed fact that extends (rather than repeats) the answer.
  final String? additionalFact;

  /// [row] is the translated text, options, explanation and fact.
  StudyQuestion translated(List<dynamic> row) => StudyQuestion(
    id: id,
    text: row[0] as String,
    options: List<String>.from(row[1] as List),
    correctAnswer: correctAnswer,
    explanation: row[2] as String,
    sourceRefs: sourceRefs,
    illustrationAsset: illustrationAsset,
    secondIllustrationAsset: secondIllustrationAsset,
    citedSources: citedSources,
    additionalFact: row[3] as String?,
  );
}

class StudyModule {
  const StudyModule({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.readingMinutesEstimate,
    required this.articleMarkdown,
    required this.objectives,
    required this.sourceQuizIds,
    required this.sources,
    required this.questions,
    this.chapterTitles = const [],
    this.practiceId,
    this.relatedIds = const [],
    this.review = const [],
  });
  final List<String> chapterTitles;
  final String? practiceId;
  final List<String> relatedIds;
  final List<StudyQuestion> review;

  StudyModule practiceIn(List<StudyModule> modules) {
    if (practiceId == null) return this;
    return modules.firstWhere((item) => item.id == practiceId);
  }

  final String id, title, description, category, articleMarkdown;
  final int readingMinutesEstimate;
  final List<String> objectives, sourceQuizIds;
  final List<StudySource> sources;
  final List<StudyQuestion> questions;

  factory StudyModule.fromJson(Map<String, dynamic> json) => StudyModule(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    category: json['category'] as String,
    readingMinutesEstimate: json['reading_minutes_estimate'] as int,
    articleMarkdown: json['article_markdown'] as String,
    objectives: List<String>.from(json['objectives'] as List),
    sourceQuizIds: List<String>.from(json['source_quiz_ids'] as List),
    sources: (json['sources'] as List)
        .map(
          (v) => StudySource(
            id: v['id'] as String,
            title: v['title'] as String,
            url: v['url'] as String,
          ),
        )
        .toList(growable: false),
    questions: _questions(json['questions'] as List),
    chapterTitles: List<String>.from(
      json['chapter_titles'] as List? ?? const [],
    ),
    practiceId: json['practice_id'] as String?,
    relatedIds: List<String>.from(json['related_ids'] as List? ?? const []),
    review: _questions(json['review_questions'] as List? ?? const []),
  );

  static List<StudyQuestion> _questions(List rows) => rows
      .map(
        (v) => StudyQuestion(
          id: v['id'] as String,
          text: v['text'] as String,
          options: List<String>.from(v['options'] as List),
          correctAnswer: v['correct_answer'] as int,
          explanation: v['explanation'] as String,
          sourceRefs: List<String>.from(v['source_refs'] as List),
          // Older banks predate the separate fact field. Preserve their
          // second explanatory sentence as a study fact so every practice
          // question still has a useful follow-up detail in the theory view.
          additionalFact: v['additional_fact'] as String?,
          illustrationAsset: v['illustration_asset'] as String?,
          secondIllustrationAsset: v['second_illustration_asset'] as String?,
        ),
      )
      .toList(growable: false);

  /// This topic for a reader of [language], who does not read Russian.
  /// [english] holds the translated texts; a topic without them keeps its
  /// Russian ones under a translated name.
  StudyModule translated(Map<String, dynamic>? english, String language) {
    String localized(String text) =>
        language == 'tr' ? turkishText[text] ?? text : text;
    final title = studyTitlesEn[id] ?? english?['title'] as String?;
    if (title == null) return this;
    final rows = english?['questions'] as Map<String, dynamic>?;
    final reviews = english?['review'] as Map<String, dynamic>?;
    List<StudyQuestion> read(
      List<StudyQuestion> all,
      Map<String, dynamic>? by,
    ) => [
      for (final question in all)
        switch (by?[question.id]) {
          final List row => question.translated(row),
          _ => question,
        },
    ];
    return StudyModule(
      id: id,
      title: localized(title),
      description: english?['description'] as String? ?? description,
      category: category,
      readingMinutesEstimate: readingMinutesEstimate,
      articleMarkdown: english?['article'] as String? ?? articleMarkdown,
      objectives: List<String>.from(
        english?['objectives'] as List? ?? objectives,
      ),
      sourceQuizIds: sourceQuizIds,
      sources: sources,
      questions: read(questions, rows),
      chapterTitles: [
        for (final row in homeChapterIndex['study/$id'] ?? const <List>[])
          localized(row[1] as String),
      ],
      practiceId: practiceId,
      relatedIds: relatedIds,
      review: read(review, reviews),
    );
  }
}

final studyModulesProvider = FutureProvider<List<StudyModule>>((ref) async {
  final language = ref.watch(localeProvider)?.languageCode ?? uiLanguage;
  final files = await Future.wait(
    [
      'catalog',
      'chess-practice',
      'logic-practice',
      'guinea-pigs',
    ].map((name) => rootBundle.loadString('assets/study/$name.json')),
  );
  final catalog = jsonDecode(files.first) as Map<String, dynamic>;
  final modules = [
    for (final item in catalog['modules'] as List)
      StudyModule.fromJson(item as Map<String, dynamic>),
    for (final file in files.skip(1))
      StudyModule.fromJson(jsonDecode(file) as Map<String, dynamic>),
  ];
  if (modules.map((m) => m.id).toSet().length != modules.length) {
    throw const FormatException('duplicate study module id');
  }
  final byId = {for (final m in modules) m.id: m};
  for (final article in modules.where((m) => m.practiceId != null)) {
    final bank = byId[article.practiceId];
    if (bank == null ||
        bank.questions.length < 50 ||
        bank.practiceId != null ||
        bank.category != article.category) {
      throw FormatException('Invalid practice link for ${article.id}');
    }
  }
  if (language == 'ru') return modules;
  final english = jsonDecode(
    await rootBundle.loadString('assets/study/english.json'),
  ) as Map<String, dynamic>;
  return [
    for (final m in modules)
      m.translated(english[m.id] as Map<String, dynamic>?, language),
  ];
});

String _studyLibraryFolder(String category) => switch (category) {
  'Арии' || 'Номера в операх' => 'Музыка/Опера',
  'Культовые песни' => 'Музыка/Песни/Культовые песни',
  'Классическая музыка' || 'Мюзиклы' || 'Танцы' => 'Музыка/$category',
  'Блюда мира' ||
  'Напитки' ||
  'Коктейли' ||
  'Редкие фрукты' ||
  'Виды салатов' => 'Гастрономия/$category',
  'Языковые термины' ||
  'Поговорки и крылатые фразы' ||
  'Популярные стихи' ||
  'Происхождение слов' ||
  'Шифры и знаки' ||
  'Жизнь книги' ||
  'Чудовища и приметы' => 'Филология/$category',
  'Видеоигры' || 'Игры и игрушки' => 'Игры/$category',
  'Мультфильмы' ||
  'Аниме' ||
  'Культовые фильмы' ||
  'Культовые сериалы' ||
  'Телепередачи' => 'Кино/$category',
  'История техники' ||
  'Исторические судебные процессы' ||
  'Политические деятели прошлого' ||
  'Деньги и торговля' ||
  'История вещей' ||
  'Мода' ||
  'Праздники' ||
  'Почта и связь' ||
  'Пираты и мореплавание' ||
  'Рыцари и замки' ||
  'Древний Египет' ||
  'Древний Рим' ||
  'Викинги' ||
  'Железные дороги' => 'История/$category',
  'Редкие растения' ||
  'Экология' ||
  'Океан' ||
  'Погода' ||
  'Ум животных' ||
  'Динозавры и ископаемые' ||
  'Вулканы и землетрясения' ||
  'Пещеры, горы, полюса' ||
  'Насекомые и пауки' => 'Природа/$category',
  'Известные спортсмены' || 'Команды и клубы' => 'Спорт/$category',
  'Астрономия' ||
  'Космические миссии' ||
  'Космонавты и астронавты' => 'Наука/Астрономия',
  'Физика' ||
  'Химия' ||
  'Геология' ||
  'Математика' ||
  'Меры и единицы' ||
  'Законы и парадоксы' ||
  'Человек и тело' ||
  'Авиация' ||
  'История медицины' ||
  'Криминалистика' ||
  'Компьютеры и роботы' ||
  'Сны и иллюзии' => 'Наука/$category',
  'Живопись' ||
  'Театр и цирк' ||
  'Архитектура' ||
  'Фотография' ||
  'Цвет и краски' => 'Искусство/$category',
  'География и страны' => 'География/Страны и флаги',
  _ => category,
};

String? _studyIllustration(StudyModule module) => RegExp(
  r'!\[[^\]]*\]\(resource:(assets/(?:study|quizipedia)/[\w./-]+\.(?:webp|png|jpe?g))\)',
).firstMatch(module.articleMarkdown)?.group(1);

String _studyCover(StudyModule module) {
  if (module.id == 'geography-countries') {
    return 'assets/quizipedia/lesson-cat-coordinates.webp';
  }
  if (module.id == 'geography-maps') {
    return 'assets/quizipedia/lesson-cat-navigation.webp';
  }
  if (const {
    'greek-mythology',
    'history',
    'nature',
    'nature-evolution',
  }.contains(module.id)) {
    return 'assets/study/${module.id}-hero.webp';
  }
  return _studyIllustration(module) ??
      switch (module.category) {
        'Химия' => 'assets/quizipedia/home-chemistry.webp',
        'Астрономия' ||
        'Космические миссии' ||
        'Космонавты и астронавты' => 'assets/categories/cat-atlas/science.webp',
        'Языковые термины' ||
        'Поговорки и крылатые фразы' ||
        'Популярные стихи' => categoryCoverAsset('Филология'),
        'Танцы' ||
        'Арии' ||
        'Номера в операх' ||
        'Мюзиклы' ||
        'Классическая музыка' ||
        'Культовые песни' => categoryCoverAsset('Музыка'),
        'Редкие фрукты' || 'Виды салатов' => categoryCoverAsset('Гастрономия'),
        'Телепередачи' ||
        'Культовые фильмы' ||
        'Культовые сериалы' => categoryCoverAsset('Кино'),
        'Исторические судебные процессы' ||
        'Политические деятели прошлого' => categoryCoverAsset('История'),
        _ => categoryCoverAsset(_studyLibraryFolder(module.category)),
      };
}

String _referenceKind(String category, bool ru) => switch (category) {
  'Известные спортсмены' ||
  'Политические деятели прошлого' ||
  'Космонавты и астронавты' => ru ? 'Биография' : 'Biography'.tr,
  'Команды и клубы' => ru ? 'Профиль команды' : 'Team profile'.tr,
  _ => ru ? 'Статья' : 'Article'.tr,
};

String _studyLibraryGroup(StudyModule module) {
  if (module.category != 'Известные спортсмены') return module.category;
  final parts = module.description.split('·');
  final sport = parts.length < 2 ? '' : parts.last.trim();
  return sport.isEmpty ? module.category : sport;
}

final _studyExcerpts = Expando<String>();

/// The first prose paragraph of an article, shown on its library card.
/// Images, headings, tables, lists and caption-like bold lines are skipped.
String _studyExcerpt(StudyModule module) => _studyExcerpts[module] ??= module
    .articleMarkdown
    .split('\n')
    .map((line) => line.trim())
    .where(
      (line) =>
          line.isNotEmpty &&
          !RegExp(r'^(!\[|#|\||>|```|[-*+] |\d+[.)] )').hasMatch(line) &&
          !RegExp(r'^\*\*[^*]+\*\*$').hasMatch(line),
    )
    .map(
      (line) => line
          .replaceAllMapped(
            RegExp(r'!?\[([^\]]*)\]\([^)]*\)'),
            (match) => match[1]!,
          )
          .replaceAll(RegExp(r'[*`]'), '')
          .trim(),
    )
    .firstWhere((line) => line.isNotEmpty, orElse: () => '');

/// A library card whose picture fills one side and whose text uses the rest:
/// title, the catalogue tagline, the article's opening lines and reading time.
class _StudyLibraryCard extends StatelessWidget {
  const _StudyLibraryCard({
    super.key,
    required this.module,
    required this.art,
    required this.minutes,
    required this.visitKey,
    required this.onTap,
  });
  final StudyModule module;
  final Widget art;
  final String minutes, visitKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final excerpt = _studyExcerpt(module);
    final excerptStyle = (theme.textTheme.bodySmall ?? const TextStyle())
        .copyWith(height: 1.3, color: colors.onSurfaceVariant);
    final excerptLine =
        MediaQuery.textScalerOf(context).scale(excerptStyle.fontSize ?? 12) *
        1.3;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, box) => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: min(box.maxHeight, box.maxWidth * .4),
                child: art,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 9, 10, 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        module.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          height: 1.14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (module.description.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            module.description,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                        ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, text) {
                            final lines = (text.maxHeight / excerptLine)
                                .floor();
                            if (excerpt.isEmpty || lines < 1) {
                              return const SizedBox.shrink();
                            }
                            return Text(
                              excerpt,
                              key: const Key('study-library-excerpt'),
                              maxLines: lines,
                              overflow: TextOverflow.ellipsis,
                              style: excerptStyle,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        minutes,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall,
                      ),
                      _VisitLine(visitKey),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

ScrollbarThemeData _studyLibraryScrollbarTheme(BuildContext context) {
  final colors = Theme.of(context).colorScheme;
  return ScrollbarTheme.of(context).copyWith(
    thumbColor: WidgetStatePropertyAll(colors.primary),
    trackColor: WidgetStatePropertyAll(
      colors.primaryContainer.withValues(alpha: .48),
    ),
    trackBorderColor: WidgetStatePropertyAll(colors.outlineVariant),
    thickness: const WidgetStatePropertyAll(8),
    radius: const Radius.circular(12),
  );
}

class StudyLibraryPage extends ConsumerStatefulWidget {
  const StudyLibraryPage({super.key, this.category});
  final String? category;

  @override
  ConsumerState<StudyLibraryPage> createState() => _StudyLibraryPageState();
}

class _StudyLibraryPageState extends ConsumerState<StudyLibraryPage> {
  final _feed = ScrollController();
  final _contents = ScrollController();
  String? _selectedModuleId;
  int _selection = 0;
  @override
  void dispose() {
    _feed.dispose();
    _contents.dispose();
    super.dispose();
  }

  late final _previewIndex = _loadPreviews();
  final _thumbs = <String, Future<Uint8List>>{};

  Future<Map<String, dynamic>> _loadPreviews() async {
    try {
      return jsonDecode(
        await rootBundle.loadString('assets/quizipedia/study-thumbs.json'),
      ) as Map<String, dynamic>;
    } catch (_) {
      return const {};
    }
  }

  Widget _preview(StudyModule m) {
    final path = _libraryArt(m);
    Widget fallback() => ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.auto_stories_outlined)),
    );
    Widget full() => Image.asset(
      path,
      cacheWidth: 248,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Image.asset(
        catThemeArtAsset(_studyLibraryFolder(m.category)),
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback(),
      ),
      frameBuilder: (_, child, frame, _) => frame == null ? fallback() : child,
    );
    return FutureBuilder<Map<String, dynamic>>(
      key: ValueKey('study-preview/$path'),
      future: _previewIndex,
      builder: (_, snapshot) {
        if (!snapshot.hasData) return fallback();
        if (snapshot.data![path] case [int offset, int size]) {
          // The card's image fills its whole side, so the thumbnail is
          // drawn here with a cover fit instead of the letterboxed
          // [_PackedPhoto].
          return FutureBuilder<Uint8List>(
            future: _thumbs[path] ??= _PackedPhotoState.read(
              'assets/quizipedia/study-thumbs.bin#$offset,$size',
            ),
            builder: (_, bytes) {
              if (bytes.hasError) return full();
              if (!bytes.hasData) return fallback();
              return Image.memory(
                bytes.requireData,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => full(),
                frameBuilder: (_, child, frame, _) =>
                    frame == null ? fallback() : child,
              );
            },
          );
        }
        return full();
      },
    );
  }

  String _libraryArt(StudyModule m) {
    final illustration = _studyIllustration(m);
    if (illustration != null &&
        (m.questions.isEmpty || m.id.startsWith('sport-athlete-'))) {
      return illustration;
    }
    final cover = homeChapterIndex['study/${m.id}']?.firstOrNull;
    if (cover != null) return 'assets/quizipedia/${cover[5]}';
    final folder = _studyLibraryFolder(m.category).split('/').first;
    final themed = homeChapterIndex.entries
        .where(
          (row) =>
              row.key.startsWith('study/') &&
              row.value.isNotEmpty &&
              row.key.endsWith('/${m.id.replaceFirst('-practice', '')}'),
        )
        .firstOrNull;
    if (themed != null) return 'assets/quizipedia/${themed.value.first[5]}';
    return catThemeArtAsset(folder);
  }

  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final category = widget.category;
    return SourceScaffold(
      title: category == null
          ? l10n.studyLibrary
          : categoryLabel(context, category),
      backLocation: category == null ? '/quizipedia' : '/study',
      body: ref
          .watch(studyModulesProvider)
          .when(
            loading: () => const _QuizLoading(),
            error: (_, _) => _StudyMessage(
              text: l10n.studyLoadError,
              action: FilledButton(
                onPressed: () => ref.invalidate(studyModulesProvider),
                child: Text(l10n.retry),
              ),
            ),
            data: (modules) {
              final selected = _selectedModuleId == null
                  ? null
                  : _studyFind(modules, _selectedModuleId!);
              final groups = <String, List<StudyModule>>{};
              for (final m in modules) {
                if (category != null && category != m.category) continue;
                if (!'${m.title} ${m.category} ${categoryLabel(context, m.category)} ${m.description}'
                    .toLowerCase()
                    .replaceAll('ё', 'е')
                    .contains(_query))
                  continue;
                (groups[_studyLibraryGroup(m)] ??= []).add(m);
              }
              final names = groups.keys.toList()
                ..sort((a, b) {
                  final byCategory =
                      categoryLabel(
                        context,
                        groups[a]!.first.category,
                      ).compareTo(
                        categoryLabel(context, groups[b]!.first.category),
                      );
                  return byCategory == 0 ? a.compareTo(b) : byCategory;
                });
              for (final group in groups.values) {
                group.sort((a, b) => a.title.compareTo(b.title));
              }
              final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
              return LayoutBuilder(
                builder: (context, box) {
                  // An article needs enough room for both reading and the
                  // catalogue.  Below this width the existing full-page
                  // route remains the more usable mobile layout.
                  final showSideArticle = box.maxWidth >= 1000;
                  final detailWidth = (box.maxWidth * .4).clamp(355.0, 570.0);
                  final width =
                      box.maxWidth -
                      (showSideArticle ? detailWidth + 16 : 0) -
                      32;
                  final cols = (width / (310 * scale.clamp(1, 1.6)))
                      .floor()
                      .clamp(1, 5);
                  final height = 64 + 104 * scale;
                  final header = 34 + 26 * scale;
                  final offsets = <String, double>{};
                  final visual =
                      [
                            (
                              'Страны и флаги',
                              'Countries and flags',
                              '/play/fact-countries?read=1',
                              Icons.public_outlined,
                            ),
                            (
                              'Флаги: тренировка',
                              'Flags: practice',
                              '/play/flags?play=1',
                              Icons.flag_outlined,
                            ),
                            (
                              'Картины',
                              'Paintings',
                              '/play/paintings?read=1',
                              Icons.palette_outlined,
                            ),
                            (
                              'Художники',
                              'Painters',
                              '/play/painters?read=1',
                              Icons.brush_outlined,
                            ),
                            (
                              'Фильмы',
                              'Films',
                              '/play/films?read=1',
                              Icons.movie_outlined,
                            ),
                            (
                              'Сериалы',
                              'TV series',
                              Uri(
                                path: '/study',
                                queryParameters: {
                                  'category': 'Культовые сериалы',
                                },
                              ).toString(),
                              Icons.tv_outlined,
                            ),
                            (
                              'Актёры',
                              'Actors',
                              '/play/actors?read=1',
                              Icons.theater_comedy_outlined,
                            ),
                            (
                              'Музыкальные хиты',
                              'Popular songs',
                              '/play/hits?read=1',
                              Icons.music_note_outlined,
                            ),
                            (
                              'Древнегреческие боги',
                              'Greek gods',
                              '/play/greek-family',
                              Icons.account_tree_outlined,
                            ),
                            (
                              'Монархи Англии и Британии',
                              'English and British monarchs',
                              '/play/royal-family',
                              Icons.account_tree_outlined,
                            ),
                            (
                              'Виды и подборки',
                              'Visual collections',
                              '/varieties',
                              Icons.collections_outlined,
                            ),
                          ]
                          .where(
                            (v) =>
                                category == null &&
                                '${v.$1} ${v.$2}'
                                    .toLowerCase()
                                    .replaceAll('ё', 'е')
                                    .contains(_query),
                          )
                          .toList();
                  final visualCols = (width / (164 * scale.clamp(1, 1.6)))
                      .floor()
                      .clamp(1, 5);
                  final linkHeight = 40.0 + 30 * scale;
                  double offset =
                      (visual.length / visualCols).ceil() * linkHeight;
                  for (final name in names) {
                    offsets[name] = offset;
                    offset +=
                        header +
                        (groups[name]!.length / cols).ceil() * (height + 10);
                  }
                  final layout = _ContentsLayout(
                    title: !showSideArticle || selected == null
                        ? l10n.studyContents
                        : (ru ? 'Статья' : 'Article'.tr),
                    breakpoint: 1000,
                    showContentsLabel: true,
                    onShowContents: () =>
                        setState(() => _selectedModuleId = null),
                    detailPane: !showSideArticle || selected == null
                        ? null
                        : _StudyLibraryDetail(
                            key: ValueKey(_selection),
                            module: selected,
                          ),
                    entries: (close) => ScrollbarTheme(
                      data: _studyLibraryScrollbarTheme(context),
                      child: Scrollbar(
                        key: const Key('study-library-contents-scrollbar'),
                        controller: _contents,
                        thumbVisibility: true,
                        trackVisibility: true,
                        interactive: true,
                        child: ListView(
                          controller: _contents,
                          primary: false,
                          padding: const EdgeInsets.all(6),
                          children: [
                            for (final item in visual)
                              ListTile(
                                dense: true,
                                leading: Icon(item.$4, size: 18),
                                title: Text(ru ? item.$1 : item.$2.tr),
                                onTap: () {
                                  close();
                                  context.push(item.$3);
                                },
                              ),
                            for (final name in names)
                              ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                title: Text(
                                  categoryLabel(context, name),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                trailing: Text('${groups[name]!.length}'),
                                onTap: () {
                                  close();
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  if (_feed.hasClients)
                                    _feed.animateTo(
                                      min(
                                        _feed.position.maxScrollExtent,
                                        offsets[name]!,
                                      ),
                                      duration: const Duration(
                                        milliseconds: 280,
                                      ),
                                      curve: Curves.easeOut,
                                    );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                    body: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                          child: TextField(
                            onChanged: (text) {
                              if (_feed.hasClients) _feed.jumpTo(0);
                              setState(
                                () => _query = text
                                    .toLowerCase()
                                    .trim()
                                    .replaceAll('ё', 'е'),
                              );
                            },
                            decoration: InputDecoration(
                              hintText: ru
                                  ? 'Найти статью'
                                  : 'Find an article'.tr,
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: ScrollbarTheme(
                            data: _studyLibraryScrollbarTheme(context),
                            child: Scrollbar(
                              key: const Key('study-library-feed-scrollbar'),
                              controller: _feed,
                              thumbVisibility: true,
                              trackVisibility: true,
                              interactive: true,
                              child: CustomScrollView(
                                controller: _feed,
                                slivers: [
                                  if (visual.isNotEmpty)
                                    SliverPadding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      sliver: SliverGrid.builder(
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: visualCols,
                                              mainAxisExtent: linkHeight,
                                              crossAxisSpacing: 8,
                                            ),
                                        itemCount: visual.length,
                                        itemBuilder: (context, i) {
                                          final item = visual[i];
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 5,
                                            ),
                                            child: OutlinedButton.icon(
                                              style: OutlinedButton.styleFrom(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                    ),
                                                alignment: Alignment.centerLeft,
                                              ),
                                              onPressed: () =>
                                                  context.push(item.$3),
                                              icon: Icon(item.$4),
                                              label: Text(
                                                ru ? item.$1 : item.$2.tr,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  if (names.isEmpty && visual.isEmpty)
                                    SliverToBoxAdapter(
                                      child: Center(
                                        child: Text(
                                          l10n.uiNoGamesMatchYourSearch,
                                        ),
                                      ),
                                    ),
                                  for (final name in names) ...[
                                    SliverToBoxAdapter(
                                      child: SizedBox(
                                        height: header,
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 4,
                                                height: 20,
                                                margin: const EdgeInsets.only(
                                                  right: 10,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .primary,
                                                  borderRadius:
                                                      BorderRadius.circular(2),
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  categoryLabel(context, name),
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w800,
                                                      ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    SliverLayoutBuilder(
                                      builder: (context, constraints) {
                                        // Each grid otherwise creates its first child to estimate its extent,
                                        // fetching a photo from every sport when the library first opens.
                                        final extent =
                                            (groups[name]!.length / cols)
                                                .ceil() *
                                            (height + 10);
                                        if (constraints.remainingCacheExtent <=
                                                0 ||
                                            constraints.scrollOffset +
                                                    constraints.cacheOrigin >=
                                                extent) {
                                          return SliverToBoxAdapter(
                                            child: SizedBox(height: extent),
                                          );
                                        }
                                        return SliverPadding(
                                          padding: const EdgeInsets.fromLTRB(
                                            16,
                                            0,
                                            16,
                                            10,
                                          ),
                                          sliver: SliverGrid.builder(
                                            gridDelegate:
                                                SliverGridDelegateWithFixedCrossAxisCount(
                                                  crossAxisCount: cols,
                                                  mainAxisExtent: height,
                                                  crossAxisSpacing: 10,
                                                  mainAxisSpacing: 10,
                                                ),
                                            itemCount: groups[name]!.length,
                                            itemBuilder: (context, index) {
                                              final m = groups[name]![index];
                                              final route =
                                                  '/study/${Uri.encodeComponent(m.id)}';
                                              return _StudyLibraryCard(
                                                key: ValueKey(route),
                                                module: m,
                                                visitKey: route,
                                                art: _preview(m),
                                                minutes: l10n
                                                    .studyReadingMinutes(
                                                      m.readingMinutesEstimate,
                                                    ),
                                                onTap: () {
                                                  if (showSideArticle) {
                                                    setState(() {
                                                      _selectedModuleId = m.id;
                                                      _selection++;
                                                    });
                                                  } else {
                                                    context.push(route);
                                                  }
                                                },
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                  const SliverToBoxAdapter(
                                    child: SizedBox(height: 80),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                  // The same painted backdrop as the topic shelves on the
                  // home screen.
                  return DecoratedBox(
                    key: const Key('study-library-backdrop'),
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: const AssetImage(
                          'assets/quizipedia/scene-studio.webp',
                        ),
                        fit: BoxFit.cover,
                        opacity: Theme.of(context).brightness == Brightness.dark
                            ? .26
                            : .16,
                      ),
                    ),
                    child: layout,
                  );
                },
              );
            },
          ),
    );
  }
}

class StudyArticlePage extends ConsumerWidget {
  const StudyArticlePage({
    super.key,
    required this.moduleId,
    this.startInPractice = false,
    this.chapterQuestions,
  });
  final String moduleId;
  final bool startInPractice;
  final List<StudyQuestion>? chapterQuestions;
  @override
  Widget build(BuildContext context, WidgetRef ref) => SourceScaffold(
    compact: true,
    title: ref
        .watch(studyModulesProvider)
        .whenOrNull(data: (modules) => _studyFind(modules, moduleId)?.title),
    backLocation: startInPractice ? '/quizipedia' : '/study',
    body: ref
        .watch(studyModulesProvider)
        .when(
          loading: () => const _QuizLoading(),
          error: (_, _) => _StudyMessage(
            text: AppLocalizations.of(context)!.studyLoadError,
            action: FilledButton(
              onPressed: () => ref.invalidate(studyModulesProvider),
              child: Text(AppLocalizations.of(context)!.retry),
            ),
          ),
          data: (modules) {
            final module = _studyFind(modules, moduleId);
            if (module == null) {
              return Center(
                child: Text(AppLocalizations.of(context)!.studyMissing),
              );
            }
            final bank = module.practiceIn(modules);
            final linked = bank != module;
            final practice = chapterQuestions ?? bank.questions;
            final fullRound = practice.length >= _studyPracticeRoundLimit;
            final wholeSet = chapterQuestions != null || practice.length <= 30;
            final l10n = AppLocalizations.of(context)!;
            final count = l10n.questionsCount(
              wholeSet
                  ? practice.length
                  : fullRound
                  ? _studyPracticeRoundLimit
                  : practice.length,
            );
            final neighbors = _studyNeighbors(modules, module);
            final previous = neighbors.$1;
            final next = neighbors.$2;
            return LearningTopicTabs(
              startInPractice: startInPractice,
              theory: (context) => _StudyArticleContent(
                module: module,
                wrap: (article) => Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 920),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 80),
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _StudyArticleCard(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (module.id.startsWith('sport-team-') &&
                                        Localizations.localeOf(context)
                                                .languageCode ==
                                            'ru')
                                      TeamProfile(module.id)
                                    else
                                      Text(module.description),
                                    CatalogCardTags(id: module.id),
                                    const SizedBox(height: 12),
                                    Text(
                                      AppLocalizations.of(context)!
                                          .studyReadingMinutes(
                                            module.readingMinutesEstimate,
                                          ),
                                    ),
                                    if (practice.isNotEmpty) ...[
                                      const SizedBox(height: 16),
                                      if (linked) ...[
                                        Text(
                                          bank.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 6),
                                      ],
                                      Text(
                                        '${Localizations.localeOf(context).languageCode == "ru" ? "Практика" : "Practice".tr} · $count',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                            ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                            if (_ariaClips[module.id] case final String code)
                              _StudyArticleCard(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: AudioExcerptPlayer(
                                    key: ValueKey(module.id),
                                    asset:
                                        'assets/quizipedia/classical-clip-loc-$code.mp3',
                                    ru:
                                        Localizations.localeOf(context)
                                            .languageCode ==
                                        'ru',
                                    recording: recordingPage(
                                      'https://citizen-dj.labs.loc.gov/loc-jukebox-opera/remix/?itemId=jukebox-$code',
                                    ),
                                  ),
                                ),
                              ),
                            if (module.articleMarkdown.trim().isNotEmpty)
                              article,
                            if (practice.isNotEmpty)
                              _StudyPracticeGuide(
                                questions: practice,
                                russian:
                                    Localizations.localeOf(context)
                                        .languageCode ==
                                    'ru',
                              ),
                            if (_studyCaseStudies[module.id]
                                case final String caseStudy)
                              _StudySubjectCaseStudy(markdown: caseStudy),
                            _RelatedReadings(modules: modules, article: module),
                            if (module.objectives.isNotEmpty)
                              _StudyArticleCard(
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)!
                                            .studyObjectives,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge,
                                      ),
                                      for (final objective in module.objectives)
                                        ListTile(
                                          dense: true,
                                          leading: const Icon(
                                            Icons.check_circle_outline,
                                          ),
                                          title: Text(objective),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            if (module.sources.isNotEmpty)
                              _StudyArticleCard(
                                child: ExpansionTile(
                                  leading: const Icon(Icons.link),
                                  title: Text(
                                    '${l10n.studySources} (${module.sources.length})',
                                  ),
                                  children: [
                                    for (final source in module.sources)
                                      ListTile(
                                        textColor: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        iconColor: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        leading: const Icon(Icons.open_in_new),
                                        title: Text(source.title),
                                        onTap: () => _openStudyUrl(source.url),
                                      ),
                                  ],
                                ),
                              ),
                            if (module.sourceQuizIds.isNotEmpty)
                              const _StudyArticleCard(
                                child: Padding(
                                  padding: EdgeInsets.all(20),
                                  child: Text(
                                    'Викторины по материалу',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            for (final quizId in module.sourceQuizIds)
                              _StudyQuizLink(quizId: quizId),
                            const SizedBox(height: 8),
                            _StudyArticleNavigation(
                              category: module.category,
                              previous: previous,
                              next: next,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              practice: (_) => StudyPracticePage(
                moduleId: bank.id,
                localModule: linked ? bank : null,
                embedded: true,
                wholeChapter: wholeSet,
                topicQuestions: practice,
              ),
            );
          },
        ),
  );
}

/// A lesson must prepare the learner for every question that follows it.
/// Keep the full, source-backed answer guide in the same scrollable theory
/// flow instead of hiding it behind another tab or after an attempt.
class _StudyPracticeGuide extends StatefulWidget {
  const _StudyPracticeGuide({required this.questions, required this.russian});

  final List<StudyQuestion> questions;
  final bool russian;

  @override
  State<_StudyPracticeGuide> createState() => _StudyPracticeGuideState();
}

class _StudyPracticeGuideState extends State<_StudyPracticeGuide> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final visible = widget.questions
        .where(
          (question) =>
              query.isEmpty ||
              [
                question.text,
                question.explanation,
                question.additionalFact ?? '',
                question.options[question.correctAnswer],
              ].join(' ').toLowerCase().contains(query),
        )
        .toList();
    return _StudyArticleCard(
      child: ExpansionTile(
        initiallyExpanded: true,
        leading: const Icon(Icons.fact_check_outlined),
        title: Text(
          widget.russian
              ? 'Полный разбор практики · ${widget.questions.length}'
              : uiText('Complete practice guide · {0}', [
                  widget.questions.length,
                ]),
        ),
        subtitle: Text(
          widget.russian
              ? 'Факты и подробности к вопросам практики'
              : 'Facts and details behind the practice questions'.tr,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                labelText: widget.russian
                    ? 'Найти в разборе'
                    : 'Search the guide'.tr,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                widget.russian ? 'Ничего не найдено' : 'No matches'.tr,
              ),
            ),
          for (final question in visible)
            Card(
              key: ValueKey(question.id),
              margin: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              // The guide already has a frame of its own.
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // The card states the fact: the subject in large type, then
                    // the explanation and the extra detail. The practice
                    // question is a quiet line below it, since many answers
                    // make little sense alone. The picture takes a third of a wide
                    // card or the full width of a narrow one.
                    FutureBuilder<_StudyArtIndex>(
                      future: _StudyArtIndex.instance,
                      builder: (context, art) => LayoutBuilder(
                        builder: (context, box) {
                          final theme = Theme.of(context);
                          final text = Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                question.options[question.correctAnswer],
                                key: ValueKey(
                                  'study-fact-heading-${question.id}',
                                ),
                                style: theme.textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${widget.russian ? 'Вопрос' : 'Question'.tr}: ${question.text}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                question.explanation,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  height: 1.45,
                                ),
                              ),
                              _StudyExtraFact(question.additionalFact),
                            ],
                          );
                          if (art.data?.rows[question.id] == null) return text;
                          final picture = KeyedSubtree(
                            key: ValueKey('study-fact-art-${question.id}'),
                            child: _QuestionArt(question: question),
                          );
                          return box.maxWidth >= 560
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 2, child: text),
                                    const SizedBox(width: 16),
                                    Expanded(child: picture),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    picture,
                                    const SizedBox(height: 12),
                                    text,
                                  ],
                                );
                        },
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        icon: const Icon(Icons.open_in_new_rounded),
                        label: Text(
                          widget.russian ? 'Открыть статью' : 'Open article'.tr,
                        ),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => Scaffold(
                              appBar: AppBar(
                                title: Text(
                                  question.options[question.correctAnswer],
                                ),
                              ),
                              body: SafeArea(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 800,
                                    ),
                                    child: ListView(
                                      padding: const EdgeInsets.all(20),
                                      children: [
                                        _QuestionArt(question: question),
                                        if (question.secondIllustrationAsset
                                            case final path?)
                                          _ReadingImage(path: path),
                                        const SizedBox(height: 12),
                                        Text(
                                          question.options[question
                                              .correctAnswer],
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          question.explanation,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(height: 1.55),
                                        ),
                                        _StudyExtraFact(
                                          question.additionalFact,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          '${widget.russian ? 'Вопрос' : 'Question'.tr}: ${question.text}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _StudyExtraFact extends StatelessWidget {
  const _StudyExtraFact(this.text);
  final String? text;

  @override
  Widget build(BuildContext context) {
    final fact = text?.trim();
    if (fact == null || fact.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            size: 20,
            color: accent,
            semanticLabel: Localizations.localeOf(context).languageCode == 'ru'
                ? 'Дополнительный факт'
                : 'Related fact'.tr,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(fact, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

/// Returns adjacent articles in a stable, reader-friendly order.
/// Athlete articles include `country · sport` in their description; sorting
/// by that prefix keeps sports together instead of mixing the catalogue's
/// insertion order.
(StudyModule?, StudyModule?) _studyNeighbors(
  List<StudyModule> modules,
  StudyModule current,
) {
  final siblings =
      modules.where((module) => module.category == current.category).toList()
        ..sort((a, b) {
          if (current.category == 'Известные спортсмены') {
            final sportA = a.description.split('·').last.trim();
            final sportB = b.description.split('·').last.trim();
            final bySport = sportA.compareTo(sportB);
            if (bySport != 0) return bySport;
          }
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        });
  final index = siblings.indexWhere((module) => module.id == current.id);
  if (index < 0) return (null, null);
  return (
    index == 0 ? null : siblings[index - 1],
    index + 1 >= siblings.length ? null : siblings[index + 1],
  );
}

/// The wide study library keeps its catalogue visible while a selected article
/// is read in the side pane.  Full-page article routes remain available for
/// shared links and for the practice tab.
class _StudyLibraryDetail extends StatefulWidget {
  const _StudyLibraryDetail({super.key, required this.module});

  final StudyModule module;

  @override
  State<_StudyLibraryDetail> createState() => _StudyLibraryDetailState();
}

class _StudyLibraryDetailState extends State<_StudyLibraryDetail> {
  final _scroll = ScrollController();
  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final module = widget.module;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final route = '/study/${Uri.encodeComponent(module.id)}';
    return _StudyArticleContent(
      module: module,
      showContents: false,
      wrap: (article) => ScrollbarTheme(
        data: _studyLibraryScrollbarTheme(context),
        child: Scrollbar(
          key: const Key('study-article-scrollbar'),
          thumbVisibility: true,
          trackVisibility: true,
          interactive: true,
          controller: _scroll,
          child: ListView(
            controller: _scroll,
            primary: false,
            key: const Key('study-library-detail'),
            padding: const EdgeInsets.fromLTRB(12, 10, 21, 20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      module.title,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              if (module.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(module.description),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const Key('study-library-open-page'),
                    onPressed: () => context.push(route),
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: Text(
                      ru ? 'Открыть целиком' : 'Open full article'.tr,
                    ),
                  ),
                  if (module.questions.isNotEmpty ||
                      module.review.isNotEmpty ||
                      module.practiceId != null)
                    FilledButton.tonalIcon(
                      key: const Key('study-library-open-practice'),
                      onPressed: () => context.push('$route/practice'),
                      icon: const Icon(Icons.quiz_outlined),
                      label: Text(ru ? 'Практика' : 'Practice'.tr),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (module.questions.isNotEmpty)
                _StudyPracticeGuide(questions: module.questions, russian: ru),
              article,
            ],
          ),
        ),
      ),
    );
  }
}

class _StudyArticleNavigation extends StatelessWidget {
  const _StudyArticleNavigation({
    required this.category,
    required this.previous,
    required this.next,
  });
  final String category;
  final StudyModule? previous, next;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: OutlinedButton.icon(
          key: const Key('study-back-to-library'),
          onPressed: () => context.canPop()
              ? context.pop()
              : context.go(
                  Uri(
                    path: '/quizipedia',
                    queryParameters: {
                      'topic': _studyLibraryFolder(category).split('/').first,
                      'mode': 'theory',
                      'section': category,
                    },
                  ).toString(),
                ),
          icon: const BackGlyph(icon: Icons.arrow_back_rounded),
          label: Text(_atlasQuizLabel(context, 'Back', 'Назад')),
        ),
      ),
      if (previous != null)
        IconButton(
          tooltip: _atlasQuizLabel(
            context,
            'Previous article',
            'Предыдущая статья',
          ),
          onPressed: () =>
              context.replace('/study/${Uri.encodeComponent(previous!.id)}'),
          icon: const Icon(Icons.chevron_left),
        ),
      if (next != null) ...[
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            key: const Key('study-next-article'),
            onPressed: next == null
                ? null
                : () => context.replace(
                    '/study/${Uri.encodeComponent(next!.id)}',
                  ),
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(_atlasQuizLabel(context, 'Next', 'Далее')),
          ),
        ),
      ],
    ],
  );
}

class _StudyArticleContent extends StatefulWidget {
  const _StudyArticleContent({
    required this.module,
    this.wrap,
    this.showContents = true,
  });
  final Widget Function(Widget article)? wrap;
  final StudyModule module;
  final bool showContents;
  @override
  State<_StudyArticleContent> createState() => _StudyArticleContentState();
}

class _StudyArticleContentState extends State<_StudyArticleContent> {
  late List<String> sections;
  late List<GlobalKey> sectionKeys;
  @override
  void initState() {
    super.initState();
    _parse();
  }

  @override
  void didUpdateWidget(_StudyArticleContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.module.id != widget.module.id ||
        oldWidget.module.articleMarkdown != widget.module.articleMarkdown) {
      _parse();
    }
  }

  void _parse() {
    sections = widget.module.articleMarkdown
        .split(RegExp(r'(?=^#{1,6}\s)', multiLine: true))
        .where((section) => section.trim().isNotEmpty)
        .toList();
    sectionKeys = List.generate(sections.length, (_) => GlobalKey());
    active = sections.indexWhere(
      (s) => _headingLevel(s) >= 2 && _contentsHeading(s).isNotEmpty,
    );
  }

  String _heading(String section) =>
      section.split('\n').first.replaceFirst(RegExp(r'^#{1,6}\s*'), '').trim();

  String _contentsHeading(String section) =>
      _heading(section).replaceFirst(RegExp(r'^\d+[.)]\s*'), '');

  int _headingLevel(String section) =>
      RegExp(r'^#+').firstMatch(section)?.group(0)?.length ?? 0;

  String _illustratedHeading(String markdown) {
    if (!markdown.startsWith('## ')) return markdown;
    final heading = _heading(markdown).toLowerCase();
    final symbol = switch (heading) {
      _ when heading.contains('ингредиент') => '🧺',
      _ when heading.contains('приготовлен') => '🥣',
      _ when heading.contains('подача') => '🍽️',
      _ when heading.startsWith('эволюция') => '🧬',
      _ when heading.startsWith('экосистема') => '🌳',
      _ when heading.startsWith('круговорот воды') => '💧',
      _ when heading.startsWith('риф') => '🐠',
      _ when heading.startsWith('земля движется') => '🌋',
      _ when heading.startsWith('когда вид') => '🐚',
      _ when heading.contains('путаниц') => '💡',
      _ when heading.contains('простыми словами') => '📖',
      _ when heading.contains('проверьте') => '✅',
      _ => null,
    };
    return symbol == null
        ? markdown
        : markdown.replaceFirst('## ', '## $symbol ');
  }

  Widget _markdownBody(BuildContext context, String markdown) => MarkdownBody(
    data: _illustratedHeading(markdown),
    styleSheet: _studyMarkdownStyle(context),
    onTapLink: (_, href, _) => _openStudyUrl(href),
    imageBuilder: (uri, title, alt) =>
        uri.scheme == 'resource' &&
            (uri.path.startsWith('assets/study/') ||
                uri.path.startsWith('assets/quizipedia/'))
        ? _ReadingImage(
            path: uri.path,
            caption: alt,
            compact: !widget.showContents,
          )
        : const SizedBox.shrink(),
  );

  int? active;
  bool pending = false;
  bool track(ScrollNotification event) {
    if (event.depth != 0 || pending) return false;
    pending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      pending = false;
      if (!mounted) return;
      int? next;
      final atEnd = event.metrics.extentAfter < 1 && event.metrics.pixels > 0;
      for (var i = 0; i < sectionKeys.length; i++) {
        final ctx = sectionKeys[i].currentContext;
        if (ctx == null || _headingLevel(sections[i]) < 2) continue;
        final render = ctx.findRenderObject() as RenderBox?;
        final scroll = Scrollable.of(ctx).context.findRenderObject();
        if (render == null || scroll == null || !render.attached) continue;
        next ??= i;
        if (atEnd ||
            render.localToGlobal(Offset.zero, ancestor: scroll).dy <= 60) {
          next = i;
        }
      }
      if (next != active) setState(() => active = next);
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final article = LayoutBuilder(
      builder: (context, box) => _StudyArticleCard(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < sections.length; i++)
                Container(
                  key: sectionKeys[i],
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (widget.module.id == 'anime-practice' &&
                          sections[i].startsWith('### «'))
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.asset(
                              'assets/quizipedia/anime-scene-${sections.take(i).where((section) => section.startsWith('### «')).length}.webp',
                              width: double.infinity,
                              fit: BoxFit.contain,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                      for (final block
                          in box.maxWidth < 600
                              ? _studyMobileBlocks(sections[i])
                              : <_StudyArticleBlock>[
                                  _StudyMarkdownBlock(sections[i]),
                                ])
                        switch (block) {
                          _StudyMarkdownBlock(:final markdown) => _markdownBody(
                            context,
                            markdown,
                          ),
                          _StudyTableBlock(:final headers, :final rows) =>
                            _StudyMobileTable(headers: headers, rows: rows),
                        },
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final wrap = widget.wrap;
    if (wrap == null) return article;
    final body = wrap(article);
    final indices = [
      for (var i = 0; i < sections.length; i++)
        if (_headingLevel(sections[i]) >= 2 &&
            _contentsHeading(sections[i]).isNotEmpty)
          i,
    ];
    if (!widget.showContents || indices.isEmpty) return body;
    return _ContentsLayout(
      title: AppLocalizations.of(context)!.studyContents,
      body: NotificationListener<ScrollNotification>(
        onNotification: track,
        child: body,
      ),
      entries: (close) => ListView(
        primary: false,
        key: const Key('study-contents'),
        padding: const EdgeInsets.all(10),
        children: [
          for (final i in indices)
            Padding(
              padding: EdgeInsets.only(
                top: 6,
                left: _headingLevel(sections[i]) > 2 ? 12 : 0,
              ),
              child: FilledButton.tonalIcon(
                key: Key('study-contents-item-$i'),
                style: FilledButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  minimumSize: const Size(double.infinity, 46),
                  backgroundColor: active == i
                      ? Theme.of(context).colorScheme.primaryContainer
                      : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  close();
                  setState(() => active = i);
                  final target = sectionKeys[i].currentContext;
                  if (target != null)
                    Scrollable.ensureVisible(
                      target,
                      duration: const Duration(milliseconds: 260),
                      alignment: 0,
                      curve: Curves.easeOut,
                    );
                },
                icon: Icon(
                  active == i
                      ? Icons.arrow_right_alt_rounded
                      : Icons.subdirectory_arrow_right_rounded,
                  size: 17,
                ),
                label: Text(_contentsHeading(sections[i])),
              ),
            ),
        ],
      ),
    );
  }
}

class _StudyQuizLink extends ConsumerWidget {
  const _StudyQuizLink({required this.quizId});
  final String quizId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final packs =
        ref.watch(discoveryCatalogProvider).asData?.value ??
        const <CatalogPack>[];
    CatalogPack? pack;
    for (final item in packs) {
      if (item.id == quizId) {
        pack = item;
        break;
      }
    }
    final readableId = quizId
        .split(RegExp(r'[-_]'))
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
    return _StudyArticleCard(
      child: ListTile(
        leading: const Icon(Icons.quiz_outlined),
        title: Text(pack?.title ?? readableId),
        subtitle: Text(
          pack?.description ?? AppLocalizations.of(context)!.browseQuizzes,
        ),
        onTap: () => context.push('/quiz/${Uri.encodeComponent(quizId)}'),
      ),
    );
  }
}

const _studyPracticeRoundLimit = 25;

class StudyPracticePage extends ConsumerStatefulWidget {
  const StudyPracticePage({
    super.key,
    required this.moduleId,
    this.embedded = false,
    this.topicQuestions,
    this.localModule,
    this.wholeChapter = false,
  });
  final String moduleId;
  final bool embedded;
  final List<StudyQuestion>? topicQuestions;
  final StudyModule? localModule;
  final bool wholeChapter;
  @override
  ConsumerState<StudyPracticePage> createState() => _StudyPracticePageState();
}

class _StudyPracticePageState extends ConsumerState<StudyPracticePage>
    with WidgetsBindingObserver {
  final _feedbackScope = FocusScopeNode();
  late List<int> _order;
  int _index = 0, _score = 0;
  bool? _wasCorrect;
  Timer? _continueTimer;
  bool _paused = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _order = [];
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.embedded && !TickerMode.of(context)) _pause();
  }

  @override
  void didUpdateWidget(StudyPracticePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.moduleId != widget.moduleId) {
      _continueTimer?.cancel();
      _order = [];
      _index = 0;
      _score = 0;
      _wasCorrect = null;
      _paused = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _feedbackScope.dispose();
    _continueTimer?.cancel();
    super.dispose();
  }

  void _pause() {
    _continueTimer?.cancel();
    if (mounted && _wasCorrect == true && !_paused) {
      setState(() => _paused = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _pause();
  }

  void _start(List<StudyQuestion> questions) {
    if (_order.isEmpty) {
      _order =
          (List<int>.generate(questions.length, (i) => i)..shuffle(Random()))
              .take(
                widget.wholeChapter
                    ? questions.length
                    : _studyPracticeRoundLimit,
              )
              .toList();
    }
  }

  void _answer(
    StudyQuestion question,
    String optionId,
    Map<String, int> optionIndexes,
  ) {
    if (_wasCorrect != null || !optionIndexes.containsKey(optionId)) return;
    final correct = optionIndexes[optionId] == question.correctAnswer;
    setState(() {
      _wasCorrect = correct;
      if (correct) _score++;
      if (_index + 1 == _order.length)
        QuizOutcomeScope.report(context, _score, _order.length);
    });
    if (correct) {
      _continueTimer?.cancel();
      _continueTimer = Timer(const Duration(seconds: 1), () {
        if (mounted && !_paused) {
          if (ModalRoute.of(context)?.isCurrent ?? true) {
            _advance();
          } else {
            _pause();
          }
        }
      });
    }
  }

  void _advance() {
    _continueTimer?.cancel();
    setState(() {
      _wasCorrect = null;
      _paused = false;
      _index++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final local = widget.localModule;
    if (local == null) {
      ref.listen(studyModulesProvider, (previous, next) {
        if (next.isLoading || next.hasError) _pause();
      });
    }
    final content =
        (local == null ? ref.watch(studyModulesProvider) : AsyncData([local])).when(
          loading: () => const _QuizLoading(),
          error: (_, _) => _StudyMessage(
            text: AppLocalizations.of(context)!.studyLoadError,
            action: FilledButton(
              onPressed: () => ref.invalidate(studyModulesProvider),
              child: Text(AppLocalizations.of(context)!.retry),
            ),
          ),
          data: (modules) {
            final module = _studyFind(modules, widget.moduleId);
            if (module == null) {
              return Center(
                child: Text(AppLocalizations.of(context)!.studyMissing),
              );
            }
            final questions = widget.topicQuestions ?? module.questions;
            _start(questions);
            if (questions.isEmpty || _index >= _order.length) {
              return _StudyMessage(
                text:
                    '${AppLocalizations.of(context)!.studyComplete}\n${AppLocalizations.of(context)!.studyScore(_score, _order.length)}',
                action: Wrap(
                  spacing: 8,
                  children: [
                    FilledButton(
                      onPressed: () => setState(() {
                        _index = 0;
                        _score = 0;
                        _wasCorrect = null;
                        _order = [];
                        _start(questions);
                      }),
                      child: Text(AppLocalizations.of(context)!.studyRetry),
                    ),
                    if (!widget.embedded)
                      OutlinedButton(
                        onPressed: () => context.go(
                          '/study/${Uri.encodeComponent(module.id)}',
                        ),
                        child: Text(
                          AppLocalizations.of(context)!.studyBackArticle,
                        ),
                      ),
                  ],
                ),
              );
            }
            if (_order.any((index) => index >= questions.length)) {
              _order = [];
              _index = _score = 0;
              _wasCorrect = null;
              _start(questions);
            }
            final question = questions[_order[_index]];
            final shuffled = List<int>.generate(
              question.options.length,
              (i) => i,
            )..shuffle(Random(question.id.hashCode));
            final publicQuestion = PublicQuestion(
              quizId: 'study-local',
              id: question.id,
              revision: Revision(1, '0' * 64),
              stem: question.text,
              kind: AnswerKind.singleChoice,
              options: [
                for (final i in shuffled)
                  PublicOption(
                    id: 'study-${question.id}-option-$i',
                    text: question.options[i],
                  ),
              ],
            );
            final optionIndexes = {
              for (var i = 0; i < question.options.length; i++)
                'study-${question.id}-option-$i': i,
            };
            final wrongOrPaused =
                _wasCorrect == false || (_wasCorrect == true && _paused);
            final reveal = wrongOrPaused
                ? Reveal(
                    answer: question.options[question.correctAnswer],
                    explanation: question.explanation,
                    correctOptionIds: {
                      'study-${question.id}-option-${question.correctAnswer}',
                    },
                  )
                : null;
            final size = MediaQuery.sizeOf(context);
            final compact = size.height < 500;
            // Only questions written around a picture carry one; a picture
            // that would give the answer away stays in the theory.
            final pictures = [
              question.illustrationAsset,
              question.secondIllustrationAsset,
            ].whereType<String>().toList();
            final illustration = pictures.isEmpty
                ? null
                : Row(
                    children: [
                      for (final path in pictures)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: _ReadingImage(
                              path: path,
                              maxHeight: compact
                                  ? 108
                                  : pictures.length > 1
                                  ? 154
                                  : (size.height * .27).clamp(154.0, 320.0),
                            ),
                          ),
                        ),
                    ],
                  );
            final card = QuestionCard(
              key: ValueKey(question.id),
              question: publicQuestion,
              submitting: _wasCorrect != null,
              reveal: reveal,
              showExplanation: false,
              onAnswer: (value) =>
                  _answer(question, value as String, optionIndexes),
            );
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        key: ValueKey(_index),
                        padding: EdgeInsets.all(compact ? 8 : 16),
                        children: [
                          Row(
                            children: [
                              if (compact)
                                const Spacer()
                              else
                                Expanded(
                                  child: Text(
                                    AppLocalizations.of(context)!.studyUnranked,
                                    key: const Key('study-unranked-label'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                              Text('${_index + 1} / ${_order.length}'),
                            ],
                          ),
                          SizedBox(height: compact ? 4 : 12),
                          LinearProgressIndicator(
                            value: (_index + 1) / _order.length,
                          ),
                          SizedBox(height: compact ? 6 : 20),
                          if (illustration != null && size.width >= 680)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 2, child: illustration),
                                const SizedBox(width: 12),
                                Expanded(flex: 5, child: card),
                              ],
                            )
                          else ...[
                            ?illustration,
                            card,
                          ],
                          if (_wasCorrect != null)
                            _StudyFeedbackPanel(
                              question: question,
                              module: module,
                              reveal: reveal,
                              correct: _wasCorrect!,
                              paused: _paused,
                              onPause: _pause,
                            ),
                        ],
                      ),
                    ),
                    if (_wasCorrect != null)
                      SafeArea(
                        top: false,
                        child: FocusScope(
                          node: _feedbackScope,
                          autofocus: true,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              if (_wasCorrect == true && !_paused)
                                TextButton(
                                  autofocus: true,
                                  key: const Key('study-pause'),
                                  onPressed: _pause,
                                  child: Text(
                                    AppLocalizations.of(context)!.studyPause,
                                  ),
                                ),
                              FilledButton(
                                autofocus: _wasCorrect == false || _paused,
                                key: const Key('study-continue'),
                                onPressed: _advance,
                                child: Text(
                                  AppLocalizations.of(context)!.studyContinue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
    return widget.embedded
        ? content
        : SourceScaffold(
            backLocation: '/study/${Uri.encodeComponent(widget.moduleId)}',
            body: content,
          );
  }
}

class _StudyFeedbackPanel extends StatelessWidget {
  const _StudyFeedbackPanel({
    required this.question,
    required this.module,
    required this.reveal,
    required this.correct,
    required this.paused,
    required this.onPause,
  });
  final StudyQuestion question;
  final StudyModule module;
  final Reveal? reveal;
  final bool correct, paused;
  final VoidCallback onPause;
  @override
  Widget build(BuildContext context) {
    final referenced =
        question.citedSources ??
        module.sources.where(
          (source) => question.sourceRefs.contains(source.id),
        );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Card(
          key: const Key('study-feedback-inline'),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  correct ? Icons.check_circle : Icons.info_outline,
                  color: Theme.of(context).colorScheme.primary,
                  size: 28,
                ),
                Text(
                  correct
                      ? AppLocalizations.of(context)!.studyCorrect
                      : AppLocalizations.of(context)!.studyIncorrect,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (reveal != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ExplanationPanel(reveal: reveal!),
                  ),
                if (reveal != null) _StudyExtraFact(question.additionalFact),
                if (reveal != null)
                  QuestionArticleLink(
                    quizId: 'study-${module.id}',
                    questionId: question.id,
                    revision: sha256
                        .convert(
                          utf8.encode(
                            jsonEncode({
                              'id': question.id,
                              'text': question.text,
                              'options': question.options,
                              'correct_answer': question.correctAnswer,
                              'explanation': question.explanation,
                              'source_refs': question.sourceRefs,
                            }),
                          ),
                        )
                        .toString(),
                    onBeforeOpen: onPause,
                  ),
                if (reveal != null)
                  for (final source in referenced)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.open_in_new),
                        title: Text(source.title),
                        onTap: () => _openStudyUrl(source.url),
                      ),
                    ),
                if (correct && !paused)
                  Text(AppLocalizations.of(context)!.studyNextSecond),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StudyMessage extends StatelessWidget {
  const _StudyMessage({required this.text, this.action});
  final String text;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}

StudyModule? _studyFind(List<StudyModule> modules, String id) {
  for (final module in modules) {
    if (module.id == id) return module;
  }
  return null;
}

Future<void> _openStudyUrl(String? value) async {
  final uri = value == null ? null : Uri.tryParse(value);
  if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _ReadingImage extends StatelessWidget {
  const _ReadingImage({
    required this.path,
    this.caption,
    this.compact = false,
    this.maxHeight,
    this.credit,
    this.bytes,
  });
  // Wikimedia author, licence, licence URL and original file page.
  final List<String>? credit;
  final Uint8List? bytes;
  final bool compact;
  final double? maxHeight;
  final String path;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final alt = caption?.trim();
    final ImageProvider image = bytes == null
        ? AssetImage(path)
        : MemoryImage(bytes!);
    Widget visibleImage(Image child) =>
        bytes == null ? child : ColoredBox(color: Colors.white, child: child);
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return Center(
      heightFactor: 1,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: ru ? 'Увеличить изображение' : 'Enlarge image'.tr,
            child: GestureDetector(
              onTap: () => showDialog<void>(
                context: context,
                useSafeArea: false,
                builder: (ctx) => Dialog.fullscreen(
                  backgroundColor: const Color(0xff081425),
                  child: SafeArea(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        InteractiveViewer(
                          maxScale: 6,
                          child: visibleImage(
                            Image(
                              image: image,
                              fit: BoxFit.contain,
                              semanticLabel: alt,
                              errorBuilder: (_, _, _) =>
                                  _StudyImageFallback(label: alt),
                            ),
                          ),
                        ),
                        if (credit case final source?)
                          Positioned(
                            left: 8,
                            right: 8,
                            bottom: 8,
                            child: Center(
                              child: Material(
                                color: const Color(0xe6081425),
                                borderRadius: BorderRadius.circular(16),
                                child: Wrap(
                                  alignment: WrapAlignment.center,
                                  children: [
                                    TextButton(
                                      onPressed: () =>
                                          launchUrl(Uri.parse(source[3])),
                                      child: Text(
                                        source[0].isEmpty
                                            ? (ru ? 'Источник' : 'Source')
                                            : source[0],
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => launchUrl(
                                        Uri.parse(
                                          source[2].isEmpty
                                              ? source[3]
                                              : source[2],
                                        ),
                                      ),
                                      child: Text(source[1]),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          top: 10,
                          right: 10,
                          child: IconButton.filledTonal(
                            tooltip: MaterialLocalizations.of(ctx)
                                .closeButtonTooltip,
                            icon: const Icon(Icons.close),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight:
                      maxHeight ??
                      (compact
                          ? (MediaQuery.sizeOf(context).height * .19).clamp(
                              108.0,
                              164.0,
                            )
                          : (MediaQuery.sizeOf(context).height * .52).clamp(
                              210.0,
                              460.0,
                            )),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      visibleImage(
                        Image(
                          image: ResizeImage.resizeIfNeeded(
                            _studyImageCacheWidth(context),
                            null,
                            image,
                          ),
                          semanticLabel: alt,
                          excludeFromSemantics: alt == null || alt.isEmpty,
                          fit: BoxFit.contain,
                          frameBuilder: (_, child, frame, sync) =>
                              sync || frame != null
                              ? child
                              : const _StudyImageFallback(
                                  label: null,
                                  loading: true,
                                ),
                          errorBuilder: (_, _, _) =>
                              const _StudyImageFallback(label: null),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.all(8),
                        child: CircleAvatar(
                          backgroundColor: Color(0xc4102038),
                          radius: 15,
                          child: Icon(
                            Icons.zoom_in_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (alt != null && alt.isNotEmpty && !alt.contains('Quiz Master'))
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
              child: Text(
                alt,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

const _ariaClips = {
  'aria-donna': '134213',
  'aria-vissi': '134982',
  'aria-habanera': '11761',
  'aria-figaro': '131055',
  'aria-factotum': '131055',
  'aria-un-bel-di': '133074',
};

class _RelatedReadings extends StatelessWidget {
  const _RelatedReadings({required this.modules, required this.article});
  final List<StudyModule> modules;
  final StudyModule article;

  @override
  Widget build(BuildContext context) {
    final seen = {article.title};
    final items = <StudyModule>[
      for (final id in article.relatedIds)
        if (_studyFind(modules, id) case final StudyModule item)
          if (seen.add(item.title)) item,
    ];
    for (final m in modules) {
      if (items.length >= 4) break;
      if (m.category == article.category &&
          m.articleMarkdown.isNotEmpty &&
          seen.add(m.title))
        items.add(m);
    }
    if (items.isEmpty) return const SizedBox.shrink();
    return _StudyArticleCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _atlasQuizLabel(
                context,
                'Related reading',
                article.practiceId == null ? 'В этой теме' : 'Читайте также',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, box) {
                final columns = box.maxWidth < 270
                    ? 1
                    : box.maxWidth < 620
                    ? 2
                    : 4;
                final width = (box.maxWidth - (columns - 1) * 12) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 16,
                  children: [
                    for (final item in items)
                      SizedBox(
                        width: width,
                        child: Material(
                          clipBehavior: Clip.antiAlias,
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: () => context.push(
                              '/study/${Uri.encodeComponent(item.id)}',
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Image.asset(
                                  _studyCover(item),
                                  width: width,
                                  height: width * .91,
                                  fit: BoxFit.contain,
                                  cacheWidth: 480,
                                  errorBuilder: (_, _, _) =>
                                      const SizedBox.shrink(),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall,
                                      ),
                                      if (item.description.isNotEmpty)
                                        Text(
                                          item.description,
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
