import 'country_reading_index.dart';
import 'learning_topic.dart';

import 'package:quiz_app/quiz_outcome.dart';

import 'dart:math';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'atlas_media.dart';
import 'main.dart' show StudyArtPicture;
import 'family_explorer.dart';
import 'fact_practice_models.dart';
import 'ui_text.dart';

String _factMediaEntityId(StudyFact fact) {
  if (fact.scope == 'countries' &&
      (fact.fieldPath.startsWith('links.') ||
          fact.fieldPath.startsWith('waters.') ||
          fact.fieldPath.startsWith('culture.'))) {
    final parts = fact.fieldPath.split('.');
    if (parts.length >= 3 && parts[2].isNotEmpty) return parts[2];
  }
  return fact.entityId;
}

const factPracticeSections = <String, (String, String)>{
  'vascular': ('Артерии и вены', 'Arteries and veins'),
  'animals': ('Животные: виды и породы', 'Animals: species and breeds'),
  'countries': ('Страны', 'Countries'),
  'sky': ('Созвездия', 'Constellations'),
  'endocrine': ('Эндокринная система', 'Endocrine system'),
  'landmarks': ('Достопримечательности', 'Landmarks'),
  'music': ('Музыка', 'Music'),
  'organs': ('Органы и железы', 'Organs and glands'),
  'greek': ('Древнегреческие боги', 'Greek gods'),
  'norse': ('Скандинавские боги', 'Norse gods'),
  'egypt': ('Боги Древнего Египта', 'Egyptian gods'),
  'mesopotamia': ('Боги Месопотамии', 'Gods of Mesopotamia'),
  'slavic': ('Славянские мифы', 'Slavic myths'),
  'celtic': ('Кельтские мифы', 'Celtic myths'),
  'japan': ('Японские мифы', 'Japanese myths'),
  'india': ('Боги и герои Индии', 'Hindu gods and heroes'),
  'mesoamerica': ('Боги ацтеков и майя', 'Aztec and Maya gods'),
  'religions': ('Религии и традиции', 'Religions and traditions'),
  'food': ('Блюда', 'Food'),
  'brands': ('Бренды', 'Brands'),
  'history': ('История', 'History'),
  'works': ('Произведения и открытия', 'Works and discoveries'),
  'people': ('Люди культуры', 'People of culture'),
  'notions': ('Стили, жанры и приёмы', 'Styles, genres and techniques'),
};

class FactPracticeAction extends StatelessWidget {
  const FactPracticeAction({
    super.key,
    required this.scope,
    this.bundle,
    this.entityIds,
  });
  final String scope;
  final AssetBundle? bundle;
  final Set<String>? entityIds;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: Localizations.localeOf(context).languageCode == 'ru'
        ? 'Вопросы по всем фактам'
        : 'Practise all facts'.tr,
    icon: const Icon(Icons.fact_check_outlined),
    onPressed: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FactPracticePage(
          scope: scope,
          bundle: bundle,
          entityIds: entityIds,
        ),
      ),
    ),
  );
}

class FactPracticePage extends StatefulWidget {
  const FactPracticePage({
    super.key,
    required this.scope,
    this.bundle,
    this.facts,
    this.chapter,
    this.title,
    this.fields,
    this.entityIds,
    this.embedded = false,
    this.startImmediately = false,
  });
  final String scope;
  final String? title;
  final AssetBundle? bundle;
  final List<StudyFact>? facts;
  final List<FactQuestion>? chapter;
  final Set<String>? fields;
  final Set<String>? entityIds;
  final bool embedded, startImmediately;
  @override
  State<FactPracticePage> createState() => _FactPracticePageState();
}

class _FactPracticePageState extends State<FactPracticePage> {
  late Future<List<FactQuestion>> _future = _load();
  late String _scope = widget.scope;
  String _query = '';
  String? _field, _chosen;
  bool _reading = true;
  int _tabReset = 0;
  (String, String?, String, int)? _roundFilter;
  (String, String?, String, int) get _filter =>
      (_scope, _field, _query, _length);

  int _page = 0, _length = 20;
  final _random = Random();
  int _seed = 0;
  bool _filters = false;
  final _search = TextEditingController();
  List<FactQuestion>? _round;
  List<FactQuestion> _pool = [];
  final List<FactQuestion> _missed = [];
  final Set<String> _seen = {};
  int _index = 0, _score = 0;
  bool _checked = false, _finished = false;
  final _scroll = ScrollController(keepScrollOffset: false);

  bool get _ru => Localizations.localeOf(context).languageCode == 'ru';
  String _t(String ru, String en) => _ru ? ru : en.tr;
  String _section(String id) {
    final value = factPracticeSections[id];
    return value == null ? id : (_ru ? value.$1 : value.$2.tr);
  }

  final _photos = <String, Map>{};
  final _credits = <String, Map>{};

  CountryReadingIndex? _countries;
  String? _focusId;

  Future<List<FactQuestion>> _load() async {
    final facts =
        widget.facts ??
        (widget.chapter == null
            ? await loadStudyFacts(widget.scope, bundle: widget.bundle)
            : widget.chapter!.map((q) => q.fact).toList());
    if (facts.any((f) => f.scope == 'countries')) {
      final notes = widget.facts != null
          ? const <String, dynamic>{}
          : jsonDecode(
              await rootBundle.loadString('assets/study/capital-notes.json'),
            ) as Map<String, dynamic>;
      _countries = CountryReadingIndex(facts, capitalNotes: notes);
    }
    final questions =
        widget.chapter ??
        buildFactQuestions(facts, seed: _random.nextInt(0x7fffffff));
    final entityIds = widget.entityIds;
    final filtered = widget.fields == null
        ? questions
        : questions
              .where(
                (q) =>
                    widget.fields!.contains(q.fact.fieldPath.split(".").first),
              )
              .toList();
    final eligible = entityIds == null
        ? filtered
        : filtered.where((q) => entityIds.contains(q.fact.entityId)).toList();
    if (eligible.any(
      (q) => q.fact.scope == 'landmarks' && q.fact.fieldPath == 'explanation',
    )) {
      final data = jsonDecode(
        await (widget.bundle ?? rootBundle).loadString(
          'assets/quizipedia/catalog.json',
        ),
      ) as Map;
      for (final row in (data['landmarks'] as List).cast<Map>()) {
        _photos[row['id']] = row;
      }
      for (final row in (data['credits'] as List).cast<Map>()) {
        _credits[row['id']] = row;
      }
    }
    if (widget.startImmediately && eligible.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _round == null) _start(eligible);
      });
    }
    return eligible;
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _top() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
  });

  void _nextQuestion() {
    setState(() {
      if (_index + 1 == _round!.length) {
        if (_round!.length >= 10)
          QuizOutcomeScope.report(context, _score, _round!.length);
        _finished = true;
      } else {
        _index++;
      }
      _chosen = null;
      _checked = false;
    });
    _top();
  }

  void _start(
    List<FactQuestion> questions, {
    bool retry = false,
    bool single = false,
    List<FactQuestion>? continueWith,
  }) {
    final candidates = questions
        .where((q) => !_seen.contains(q.fact.id))
        .toList();
    final pool = retry || single
        ? List.of(questions)
        : (candidates.isEmpty ? List.of(questions) : candidates);
    if (pool.isEmpty) return;
    if (!retry && !single) {
      if (candidates.isEmpty) _seen.removeAll(questions.map((q) => q.fact.id));
      pool.shuffle(_random);
      // Show different subjects first, even when one country has dozens of facts.
      final distinct = <String>{};
      final more = <FactQuestion>[];
      pool.removeWhere((q) {
        if (distinct.add('${q.fact.scope}/${q.fact.entityId}')) return false;
        more.add(q);
        return true;
      });
      pool.addAll(more);
    }
    setState(() {
      _reading = false;
      _roundFilter = _filter;
      if (!retry) _pool = List.of(continueWith ?? questions);
      _seed = _random.nextInt(0x7fffffff);
      _round = pool
          .take(
            single
                ? 1
                : retry
                ? pool.length
                : widget.chapter?.length ?? _length,
          )
          .map(
            (q) => FactQuestion(
              fact: q.fact,
              correctId: q.correctId,
              contextFacts: q.contextFacts,
              options: List.of(q.options)..shuffle(_random),
            ),
          )
          .toList();
      _missed.clear();
      _index = 0;
      _score = 0;
      _chosen = null;
      _checked = false;
      _finished = false;
    });
    _top();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: widget.embedded
        ? null
        : AppBar(
            title: Text(
              widget.title?.tr ??
                  (widget.scope == 'all'
                      ? _t('Факты', 'Facts')
                      : _section(widget.scope)),
            ),
          ),
    body: SafeArea(
      child: FutureBuilder<List<FactQuestion>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _t(
                        'Не удалось загрузить факты.',
                        'Could not load facts.',
                      ),
                    ),
                    FilledButton(
                      onPressed: () => setState(() => _future = _load()),
                      child: Text(_t('Повторить', 'Retry')),
                    ),
                  ],
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return _browse(snapshot.data!);
        },
      ),
    ),
    bottomNavigationBar: !_reading && _round != null && !_finished && _checked
        ? SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Center(
                heightFactor: 1,
                child: SizedBox(
                  width: 720,
                  child: FilledButton(
                    onPressed: _nextQuestion,
                    child: Text(
                      _index + 1 == _round!.length
                          ? _t('Завершить', 'Finish')
                          : _t('Дальше', 'Next'),
                    ),
                  ),
                ),
              ),
            ),
          )
        : null,
  );

  Widget _browse(List<FactQuestion> bank) {
    final scoped = bank
        .where((q) => _scope == 'all' || q.fact.scope == _scope)
        .toList();
    final fields = <String, String>{
      for (final q in scoped) q.fact.fieldRu: q.fact.fieldEn.tr,
    };
    final query = _query.toLowerCase().trim();
    final visible = scoped
        .where(
          (q) =>
              (_field == null || q.fact.fieldRu == _field) &&
              '${q.fact.nameRu} ${q.fact.nameEn} ${q.fact.fieldRu} ${q.fact.fieldEn} ${q.fact.valueRu} ${q.fact.valueEn}'
                  .toLowerCase()
                  .contains(query),
        )
        .toList();
    final groups = <String, List<FactQuestion>>{};
    for (final q in visible) {
      final groupId = q.fact.scope == 'countries'
          ? q.fact.entityId.split(':').first
          : q.fact.entityId;
      groups.putIfAbsent('${q.fact.scope}/$groupId', () => []).add(q);
    }
    final cards = groups.values.toList();
    final theme = Theme.of(context);
    if (_page >= cards.length) _page = 0;
    final active = cards.isEmpty ? <FactQuestion>[] : cards[_page];
    final ordered = [...active];
    final focus = ordered.indexWhere((q) => q.fact.id == _focusId);
    if (focus > 0) ordered.insert(0, ordered.removeAt(focus));
    final f = active.firstOrNull?.fact;
    void move(int delta) {
      setState(() => _page = (_page + delta) % cards.length);
      _top();
    }

    final filterActive =
        _field != null || _query.isNotEmpty || _scope != widget.scope;
    // Explanations and the browsable fact cards belong to one reading flow.
    // Readers can go from an idea to concrete examples without a duplicate tab.
    final mode = !_reading ? 1 : 0;
    final view = !_reading && _round != null
        ? ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: _quiz(bank),
          )
        : Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 780),
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(14, 8, 14, 78),
                children: [
                  if (_scope == 'greek') ...[
                    const FamilyExplorer(royal: false),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _t(
                            'Доступно вопросов: ${visible.length}',
                            '${visible.length} questions available',
                          ),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      if (visible.length > 10 && widget.chapter == null)
                        PopupMenuButton<int>(
                          tooltip: _t('Вопросов за игру', 'Round length'),
                          initialValue: _length,
                          onSelected: (n) => setState(() => _length = n),
                          itemBuilder: (_) => [
                            for (final n in {
                              10,
                              min(20, visible.length),
                              min(30, visible.length),
                            })
                              PopupMenuItem(
                                value: n,
                                child: Text(
                                  _t('За игру · $n', 'Per game · $n'),
                                ),
                              ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              children: [
                                Text(
                                  _t(
                                    'За игру · ${min(_length, visible.length)}',
                                    'Play · ${min(_length, visible.length)}',
                                  ),
                                  style: theme.textTheme.labelLarge,
                                ),
                                const Icon(Icons.expand_more_rounded),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  ...[
                    Row(
                      children: [
                        IconButton(
                          tooltip: _t('Поиск и фильтры', 'Search and filters'),
                          icon: Icon(
                            filterActive
                                ? Icons.filter_alt
                                : Icons.search_rounded,
                          ),
                          onPressed: () => setState(() => _filters = !_filters),
                        ),
                        if (filterActive)
                          IconButton(
                            tooltip: _t('Сбросить', 'Reset'),
                            onPressed: () => setState(() {
                              _field = null;
                              _query = '';
                              _search.clear();
                              _scope = widget.scope;
                              _page = 0;
                              _filters = false;
                            }),
                            icon: const Icon(Icons.clear),
                          ),
                        const Spacer(),
                        IconButton(
                          tooltip: _t('Назад', 'Previous'),
                          icon: const Icon(Icons.chevron_left),
                          onPressed: cards.length < 2 ? null : () => move(-1),
                        ),
                        Text(
                          '${cards.isEmpty ? 0 : _page + 1} / ${cards.length}',
                          style: theme.textTheme.labelLarge,
                        ),
                        IconButton(
                          tooltip: _t('Вперёд', 'Next card'),
                          icon: const Icon(Icons.chevron_right),
                          onPressed: cards.length < 2 ? null : () => move(1),
                        ),
                      ],
                    ),
                    if (_filters) ...[
                      if (widget.scope == 'all') ...[
                        DropdownButtonFormField<String>(
                          initialValue: _scope,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: _t('Раздел', 'Section'),
                          ),
                          items: [
                            DropdownMenuItem(
                              value: 'all',
                              child: Text(_t('Все разделы', 'All sections')),
                            ),
                            for (final id in factPracticeSections.keys)
                              DropdownMenuItem(
                                value: id,
                                child: Text(
                                  _section(id),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (v) => setState(() {
                            _scope = v ?? 'all';
                            _field = null;
                            _page = 0;
                          }),
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextField(
                        controller: _search,
                        decoration: InputDecoration(
                          labelText: _t('Название или тема', 'Name or topic'),
                          prefixIcon: const Icon(Icons.search),
                        ),
                        onChanged: (v) => setState(() {
                          _query = v;
                          _page = 0;
                        }),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        key: ValueKey(_scope),
                        initialValue: _field,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: _t('Тип факта', 'Fact topic'),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(_t('Все факты', 'All facts')),
                          ),
                          for (final entry in fields.entries)
                            DropdownMenuItem(
                              value: entry.key,
                              child: Text(
                                _ru ? entry.key : entry.value.tr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() {
                          _field = v;
                          _page = 0;
                        }),
                      ),
                    ],
                    if (f == null)
                      Text(
                        _t(
                          'Измените поиск или тему.',
                          'Change your search or topic.',
                        ),
                      )
                    else
                      GestureDetector(
                        onHorizontalDragEnd: (e) {
                          if (cards.length > 1 &&
                              (e.primaryVelocity ?? 0).abs() > 160)
                            move(e.primaryVelocity! < 0 ? 1 : -1);
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Card(
                              margin: EdgeInsets.zero,
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    if (f.scope == 'countries')
                                      _CountryBanner(
                                        f.entityId.split(':').first,
                                      )
                                    else
                                      AtlasMedia(
                                        scope: f.scope,
                                        entityId: f.entityId,
                                        fieldPath: f.fieldPath,
                                        compact: true,
                                        thumbnailSize: 74,
                                        hideWhenMissing: true,
                                      ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _ru ? f.nameRu : f.shownName,
                                            style:
                                                theme.textTheme.headlineSmall,
                                          ),
                                          Text(
                                            _t(
                                              'Фактов: ${ordered.length}',
                                              'Facts: ${ordered.length}',
                                            ),
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (f.scope == 'countries')
                              Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: StudyArtPicture(
                                  'capital-${f.entityId.split(':').first.toUpperCase()}',
                                ),
                              ),
                            for (final q in ordered) _theoryCard(q, visible),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
          );
    if (widget.embedded && widget.startImmediately) return view;
    return Column(
      children: [
        DefaultTabController(
          key: ValueKey((mode, _tabReset)),
          length: 2,
          initialIndex: mode,
          child: LessonNavigation(
            reference: false,
            onTap: (target) {
              if (target == mode) return;
              if (target == 1) {
                if (_round != null && !_finished && _filter == _roundFilter) {
                  setState(() => _reading = false);
                } else if (visible.isNotEmpty) {
                  _start(visible);
                } else {
                  setState(() {
                    _tabReset++;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        _t(
                          'Измените фильтры, чтобы выбрать вопросы',
                          'Change the filters to select questions',
                        ),
                      ),
                    ),
                  );
                }
              } else {
                setState(() {
                  if (_round != null && !_finished && _index < _round!.length) {
                    _focusId = _round![_index].fact.id;
                    final target = cards.indexWhere(
                      (list) => list.any((q) => q.fact.id == _focusId),
                    );
                    if (target >= 0) _page = target;
                  }
                  _reading = true;
                });
              }
              _top();
            },
          ),
        ),
        Expanded(child: view),
      ],
    );
  }

  String _prompt(StudyFact f) => f.scope == 'countries'
      ? _countryPrompt(f, _ru)
      : factQuestionPrompt(f, russian: _ru);

  Widget _countryDetails(StudyFact f) {
    final text = _countries?.explain(f, _ru) ?? '';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
      ),
    );
  }

  /// One fact as a card: subject and topic, the answer, its own picture when
  /// the atlas has one, then the surrounding facts.  Practice and theory use
  /// the same [FactQuestion], so every answer stays traceable to its source
  /// fact and sibling facts.
  Widget _theoryCard(FactQuestion q, List<FactQuestion> visible) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final f = q.fact;
    final value = _ru ? f.valueRu : f.shownValue;
    final name = _ru ? f.nameRu : f.shownName;
    final muted = theme.textTheme.labelMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    void open() => _start([q], single: true, continueWith: visible);
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(color: colors.primary),
      ),
    );
    Widget chip(String title, String text, String separator) => DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: '$title$separator', style: muted),
              TextSpan(
                text: text,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
    Widget chips(List<Widget> children) =>
        Wrap(spacing: 8, runSpacing: 8, children: children);

    final rows = <Widget>[];
    final compare = <Widget>[];
    if (f.scope == 'countries') {
      // [CountryReadingIndex.explain] returns lines: «label — text» pairs,
      // free sentences, and a comparison heading followed by its examples.
      final lines = (_countries?.explain(f, _ru) ?? '').split('\n');
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        if (line == 'Для сравнения' || line == 'Compare') {
          // ponytail: the block has at most three examples and the region
          // line «name — …» follows it; expose the list from the index if
          // this ever misfiles a row.
          while (compare.length < 3 &&
              i + 1 < lines.length &&
              lines[i + 1].contains(' — ') &&
              !lines[i + 1].startsWith('$name — ')) {
            final pair = lines[++i].split(' — ');
            compare.add(chip(pair.first, pair.skip(1).join(' — '), ' — '));
          }
          continue;
        }
        final cut = line.indexOf(' — ');
        rows.add(
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: cut < 0
                ? Text(
                    line,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                  )
                : Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${line.substring(0, cut)}\n',
                          style: muted,
                        ),
                        TextSpan(text: line.substring(cut + 3)),
                      ],
                    ),
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
          ),
        );
      }
    }
    final relatedFacts = q.contextFacts
        .where((other) => other.entityId == f.entityId)
        .toList();
    final ownMedia = _factMediaEntityId(f);
    return Card(
      key: Key('fact-card-${f.id}'),
      margin: const EdgeInsets.only(top: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 6, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$name · ${_ru ? f.fieldRu : f.fieldEn.tr}',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          value,
                          style:
                              (value.length > 90
                                      ? theme.textTheme.titleMedium
                                      : theme.textTheme.titleLarge)
                                  ?.copyWith(
                                    color: colors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ],
                    ),
                  ),
                  // The country header already shows the subject; a named
                  // landmark, dish or river gets its own picture here.
                  if (ownMedia != f.entityId)
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: AtlasMedia(
                        scope: f.scope,
                        entityId: ownMedia,
                        fieldPath: f.fieldPath,
                        compact: true,
                        thumbnailSize: 88,
                        hideWhenMissing: true,
                      ),
                    ),
                  IconButton(
                    key: Key('fact-open-${f.id}'),
                    tooltip: _t('Проверить себя', 'Test yourself'),
                    onPressed: open,
                    icon: const Icon(Icons.play_circle_outline_rounded),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...rows,
                    if (compare.isNotEmpty) ...[
                      label(_t('Для сравнения', 'Compare')),
                      chips(compare),
                    ],
                    if (relatedFacts.isNotEmpty) ...[
                      label(_t('Связанные факты', 'Related facts')),
                      chips([
                        for (final fact in relatedFacts)
                          chip(
                            _ru ? fact.fieldRu : fact.fieldEn.tr,
                            _ru ? fact.valueRu : fact.shownValue,
                            ': ',
                          ),
                      ]),
                    ],
                    if (f.sources.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () => launchUrl(
                          Uri.parse(f.sources.first.url),
                          mode: LaunchMode.externalApplication,
                        ),
                        icon: const Icon(Icons.open_in_new, size: 15),
                        label: Text(
                          _t(
                            'Источник ответа: ${f.sources.first.titleRu}',
                            'Answer source: ${f.sources.first.titleEn}',
                          ),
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
    );
  }

  void _answer(FactQuestion q, String id) {
    if (_checked) return;
    setState(() {
      _chosen = id;
      _checked = true;
      _seen.add(q.fact.id);
      if (id == q.correctId) {
        _score++;
      } else {
        _missed.add(q);
      }
    });
    _top();
  }

  Widget _placeQuiz(FactQuestion q, Map photo) {
    final f = q.fact;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final credit = _credits[photo['credit_id']];
    final candidates = q.options
        .where(
          (e) =>
              e.reference != null &&
              e.id != q.correctId &&
              e.reference!.scope == 'landmarks' &&
              e.reference!.entityId != f.entityId,
        )
        .map((e) => e.reference!);
    final options = [
      f,
      ...{for (final e in candidates) e.entityId: e}.values.take(3),
    ]..shuffle(Random(f.id.hashCode ^ _seed));
    final correct = _chosen == f.id;
    final progress = Row(
      children: [
        Text(
          '${_index + 1} / ${_round!.length}',
          style: theme.textTheme.labelLarge,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: LinearProgressIndicator(
            value: (_index + 1) / _round!.length,
            minHeight: 6,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(width: 14),
        Icon(Icons.check_circle_outline, size: 18, color: colors.primary),
        Text('  $_score'),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 680;
        final prompt = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _checked
                  ? (_ru ? f.nameRu : f.shownName)
                  : _t('Что на фотографии?', 'Which landmark is this?'),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            if (!_checked)
              for (final (i, option) in options.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Material(
                    color: colors.surfaceContainerHigh,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: colors.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: ValueKey('place-answer-$i'),
                      onTap: () => _answer(q, option.id),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: colors.primaryContainer,
                              foregroundColor: colors.onPrimaryContainer,
                              child: Text(
                                (_ru ? 'АБВГ' : 'ABCD'.tr)[i],
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _ru ? option.nameRu : option.shownName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            if (_checked) ...[
              Row(
                children: [
                  Icon(
                    correct ? Icons.check_circle : Icons.info_outline,
                    color: correct ? colors.primary : colors.error,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      correct
                          ? _t('Верно!', 'Correct!')
                          : _t(
                              'Ваш ответ — ${options.firstWhere((e) => e.id == _chosen).nameRu}',
                              'You chose ${options.firstWhere((e) => e.id == _chosen).shownName}',
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _ru ? f.valueRu : f.shownValue,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
              ),
              for (final source in f.sources)
                TextButton.icon(
                  onPressed: () => launchUrl(Uri.parse(source.url)),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(_ru ? source.titleRu : source.titleEn),
                ),
            ],
            if (credit != null)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  _t('Автор и лицензия фото', 'Photo credits'),
                  style: theme.textTheme.bodySmall,
                ),
                children: [
                  Text(credit['attribution'], style: theme.textTheme.bodySmall),
                  TextButton(
                    onPressed: () => launchUrl(Uri.parse(credit['source_url'])),
                    child: Text(credit['license']),
                  ),
                  TextButton(
                    onPressed: () =>
                        launchUrl(Uri.parse(credit['license_url'])),
                    child: Text(_t('Условия использования', 'License terms')),
                  ),
                ],
              ),
          ],
        );
        final image = ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: ColoredBox(
            color: colors.surfaceContainerHighest,
            child: Image.asset(
              photo['image_asset'],
              key: ValueKey(f.id),
              excludeFromSemantics: true,
              width: double.infinity,
              height: (box.maxHeight * (wide ? 0.68 : 0.34)).clamp(
                154.0,
                420.0,
              ),
              fit: BoxFit.contain,
            ),
          ),
        );
        return SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  progress,
                  const SizedBox(height: 14),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: image),
                        const SizedBox(width: 22),
                        Expanded(child: prompt),
                      ],
                    )
                  else ...[
                    image,
                    const SizedBox(height: 16),
                    prompt,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _quiz(List<FactQuestion> bank) {
    if (_finished) {
      return ListView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
        children: [
          Text(
            _t(
              'Верных ответов: $_score из ${_round!.length}',
              'Correct: $_score of ${_round!.length}',
            ),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          if (_missed.isNotEmpty)
            FilledButton(
              onPressed: () => _start(List.of(_missed), retry: true),
              child: Text(_t('Повторить ошибки', 'Retry mistakes')),
            ),
          FilledButton.tonal(
            onPressed: () => _start(_pool),
            child: Text(_t('Следующий раунд', 'Next round')),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _reading = true;
                _round = null;
              });
              _top();
            },
            child: Text(_t('К теории', 'Back to theory')),
          ),
        ],
      );
    }
    final q = _round![_index];
    final f = q.fact;
    if (f.scope == 'landmarks' &&
        f.fieldPath == 'explanation' &&
        _photos[f.entityId] != null)
      return _placeQuiz(q, _photos[f.entityId]!);
    final animal = f.scope == 'animals';
    final horizontalPadding = max(
      16.0,
      (MediaQuery.sizeOf(context).width - 760) / 2,
    );
    final answer = q.options.firstWhere((choice) => choice.id == q.correctId);
    return ListView(
      key: ValueKey((q.fact.id, _checked)),
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        16,
        horizontalPadding,
        80,
      ),
      children: [
        Text(
          _t(
            'Без рейтинга · вопрос ${_index + 1} из ${_round!.length}',
            'Unranked · question ${_index + 1} of ${_round!.length}',
          ),
        ),
        const SizedBox(height: 16),
        LinearProgressIndicator(
          value: (_index + 1) / _round!.length,
          borderRadius: BorderRadius.circular(6),
        ),
        if (f.scope == 'countries')
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                _CountryBanner(f.entityId.split(':').first),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    _ru ? f.nameRu : f.shownName,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
          ),
        if (animal && !_checked) ...[
          const SizedBox(height: 12),
          AtlasMedia(
            scope: f.scope,
            entityId: _factMediaEntityId(f),
            fieldPath: f.fieldPath,
            hideWhenMissing: !f.isBreedPhoto,
            imageOnly: true,
          ),
        ],
        const SizedBox(height: 16),
        Text(_prompt(f), style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        if (_checked) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _chosen == q.correctId
                        ? _t('Верно', 'Correct')
                        : _t('Пока неверно', 'Not quite'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _t(
                      'Правильный ответ: ${answer.textRu}',
                      'Correct answer: ${answer.shownText}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  AtlasMedia(
                    scope: f.scope,
                    entityId: _factMediaEntityId(f),
                    fieldPath: f.fieldPath,
                    hideWhenMissing: true,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _t('Почему этот ответ', 'Why this answer'),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (f.scope == 'countries')
                    _countryDetails(f)
                  else
                    Text(
                      f.isBreedPhoto
                          ? (_ru ? f.valueRu : f.shownValue)
                          : _t(
                              '${f.nameRu} · ${f.fieldRu}: ${f.valueRu}',
                              '${f.shownName} · ${f.fieldEn.tr}: ${f.shownValue}',
                            ),
                    ),
                  if (f.scope != "countries")
                    for (final contextFact in q.contextFacts)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          _ru ? contextFact.valueRu : contextFact.shownValue,
                        ),
                      ),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      _t(
                        'Чем отличаются другие варианты',
                        'Compare the other choices',
                      ),
                    ),
                    children: [
                      for (final option in q.options.where(
                        (option) => option.id != q.correctId,
                      ))
                        if (option.reference case final reference?)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(_ru ? option.textRu : option.shownText),
                            subtitle: Text(
                              f.isBreedPhoto
                                  ? (_ru
                                        ? reference.valueRu
                                        : reference.shownValue)
                                  : _t(
                                      '${reference.nameRu} · ${reference.fieldRu}',
                                      '${reference.shownName} · ${reference.fieldEn.tr}',
                                    ),
                            ),
                            trailing: reference.sources.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: _t(
                                      'Источник варианта',
                                      'Choice source',
                                    ),
                                    icon: const Icon(
                                      Icons.open_in_new,
                                      size: 18,
                                    ),
                                    onPressed: () => launchUrl(
                                      Uri.parse(reference.sources.first.url),
                                      mode: LaunchMode.externalApplication,
                                    ),
                                  ),
                          ),
                    ],
                  ),
                  if (f.sources.isNotEmpty)
                    ExpansionTile(
                      title: Text(_t('Источники', 'Sources')),
                      children: [
                        for (final source in f.sources)
                          TextButton.icon(
                            onPressed: () => launchUrl(
                              Uri.parse(source.url),
                              mode: LaunchMode.externalApplication,
                            ),
                            icon: const Icon(Icons.open_in_new, size: 16),
                            label: Text(_ru ? source.titleRu : source.titleEn),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
        LayoutBuilder(
          builder: (context, b) => Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final choice in q.options)
                SizedBox(
                  width: b.maxWidth >= 600 ? (b.maxWidth - 10) / 2 : b.maxWidth,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      minimumSize: const Size.fromHeight(54),
                      padding: const EdgeInsets.all(16),
                      backgroundColor: _checked && choice.id == q.correctId
                          ? Theme.of(context).colorScheme.primaryContainer
                          : _chosen == choice.id
                          ? Theme.of(context).colorScheme.errorContainer
                          : Theme.of(context).colorScheme.surfaceContainerHigh,
                      disabledForegroundColor: Theme.of(context)
                          .colorScheme
                          .onSurface,
                    ),
                    onPressed: _checked ? null : () => _answer(q, choice.id),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(_ru ? choice.textRu : choice.shownText),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CountryBanner extends StatelessWidget {
  const _CountryBanner(this.code);
  final String code;
  static final _flags = rootBundle
      .loadString('assets/quizipedia/country_flag_images.json')
      .then((v) => jsonDecode(v)['flags'] as Map);
  @override
  Widget build(BuildContext context) => FutureBuilder<Map>(
    future: _flags,
    builder: (context, result) {
      final flag = result.data?[code.toUpperCase()];
      if (flag is! String) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsets.zero,
        child: Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(
              base64Decode(flag.split(',').last),
              height: 62,
              width: 96,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
        ),
      );
    },
  );
}

String _countryPrompt(StudyFact f, bool ru) {
  final field = ru ? f.fieldRu : f.fieldEn.tr;
  if (f.fieldPath.endsWith('.relation')) {
    final item = field.substring(field.indexOf(':') + 1).trim();
    return ru
        ? 'Как связаны ${f.nameRu} и $item?'
        : uiText('How are {0} and {1} connected?', [f.shownName, item]);
  }
  final prompts = switch (f.fieldPath.split('.').first) {
    'waters' => (
      'С каким водоёмом связана эта страна?',
      'Which body of water is associated with this country?',
    ),
    'culture' => (
      'Что относится к культуре этой страны?',
      'Which cultural tradition is associated with this country?',
    ),
    'religion_shares' => (
      'Какова доля населения по категории «$field»?',
      'What is the population share for “$field”?',
    ),
    'capital' => ('Какой город служит столицей?', 'Which city is the capital?'),
    'languages' => (
      'На каком языке здесь говорят?',
      'Which language is spoken here?',
    ),
    'official_languages' => (
      'Какой язык имеет официальный статус?',
      'Which language has official status?',
    ),
    'currencies' => (
      'Какая валюта здесь в обращении?',
      'Which currency is used here?',
    ),
    'neighbors' => (
      'С какой страной есть общая граница?',
      'Which country shares a border with it?',
    ),
    'region' => (
      'В какой части света находится эта страна?',
      'Which part of the world is it in?',
    ),
    'subregion' => (
      'К какому субрегиону относится эта страна?',
      'Which subregion does it belong to?',
    ),
    'area_km2' => ('Какова площадь страны?', 'What is its area?'),
    'population' => ('Сколько здесь жителей?', 'What is its population?'),
    'president' => (
      'Кто возглавляет государство?',
      'Who is the head of state?',
    ),
    _ => switch (f.fieldRu) {
      'Достопримечательность' => (
        'Какая достопримечательность находится в этой стране?',
        'Which landmark is in this country?',
      ),
      'Блюдо' => (
        'Какое блюдо характерно для местной кухни?',
        'Which dish is associated with the local cuisine?',
      ),
      'Учёный' => (
        'Какой учёный связан с этой страной?',
        'Which scientist is associated with this country?',
      ),
      'Мост' => ('Какой мост здесь находится?', 'Which bridge is found here?'),
      'Спортивная команда' => (
        'Какая команда представляет эту страну?',
        'Which team represents this country?',
      ),
      'Интересный факт' => (
        'Что верно для этой страны?',
        'Which statement is true about this country?',
      ),
      _ => (
        'Выберите подходящий вариант. ${f.fieldRu}',
        'Choose the matching answer. ${f.fieldEn.tr}',
      ),
    },
  };
  return '${ru ? f.nameRu : f.shownName} · ${ru ? prompts.$1 : prompts.$2.tr}';
}
