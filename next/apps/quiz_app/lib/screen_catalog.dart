import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiz_app/quiz_outcome.dart';
import 'package:url_launcher/url_launcher.dart';

import 'catalog_tags.dart';
import 'learning_topic.dart';
import 'quiz_chapters.dart';
import 'quiz_theme.dart';
import 'ui_text.dart';

/// Illustrated, source-linked introductions to landmark films and performers.
class ScreenCatalogPage extends StatelessWidget {
  const ScreenCatalogPage({
    super.key,
    required this.actors,
    this.startInPractice = false,
  });

  final bool actors, startInPractice;

  static Future<(int films, int actors)> counts(AssetBundle bundle) async {
    final screens = await _screenData(bundle);
    return (
      (screens['films'] as List).length,
      (screens['actors'] as List).length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final title = actors
        ? (ru ? 'Актёры и роли' : 'Actors and roles'.tr)
        : (ru ? 'Фильмы и афиши' : 'Films and posters'.tr);
    return LearningTopicPage(
      article: actors ? 'play/actors' : 'play/films',
      title: title,
      startInPractice: startInPractice,
      theory: (_) => _Catalog(actors: actors),
      practice: (_) => _ScreenPractice(actors: actors),
    );
  }
}

Future<Map<String, dynamic>> _screenData(AssetBundle bundle) async =>
    jsonDecode(await bundle.loadString('assets/quizipedia/screen_catalog.json'))
        as Map<String, dynamic>;

Future<List<_ScreenEntry>> _entries(
  AssetBundle bundle,
  bool actors,
  bool ru,
) async {
  final decoded = await _screenData(bundle);
  final rows = (decoded[actors ? 'actors' : 'films'] as List).cast<Map>();
  final attributions = decoded['image_attributions'] as Map<String, dynamic>;
  return rows.map((row) {
    final image = row['image'] as String;
    final file = image.split('/').last;
    final attribution = attributions[file] as Map<String, dynamic>;
    final english = (row['en'] as Map).cast<String, dynamic>();
    return _ScreenEntry.fromJson({
      ...row.cast<String, dynamic>(),
      if (!ru) ...{
        'cast': const [],
        'facts': const [],
        'awards': '',
        ...english,
      },
      ...attribution,
      'search_alias': ru ? english['title'] : row['title'],
      'tag_collection': actors ? 'actors' : 'films',
    });
  }).toList();
}

class _Catalog extends StatefulWidget {
  const _Catalog({required this.actors});
  final bool actors;

  @override
  State<_Catalog> createState() => _CatalogState();
}

class _CatalogState extends State<_Catalog> {
  late Future<List<_ScreenEntry>> _entriesFuture;
  String _query = '';
  int? _decade;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _entriesFuture = _entries(
      DefaultAssetBundle.of(context),
      widget.actors,
      Localizations.localeOf(context).languageCode == 'ru',
    );
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return FutureBuilder<List<_ScreenEntry>>(
      future: _entriesFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(
            child: snapshot.hasError
                ? Text(
                    ru
                        ? 'Не удалось загрузить подборку'
                        : 'Could not load this collection'.tr,
                  )
                : const CircularProgressIndicator(),
          );
        }
        final entries = snapshot.data!;
        final decades = widget.actors
            ? const <int>[]
            : (entries.map((entry) => entry.decade).toSet().toList()..sort());
        final visible = entries
            .where((entry) => entry.searchable.contains(_query))
            .where((entry) => _decade == null || entry.decade == _decade)
            .toList();
        return Column(
          children: [
            TextButton.icon(
              icon: const Icon(Icons.tune_rounded),
              label: Text(ru ? 'Квиз по тегам' : 'Quiz by tags'.tr),
              onPressed: () => context.push(
                catalogTagsRoute(widget.actors ? 'actors' : 'films'),
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: TextField(
                onChanged: (text) => setState(() {
                  _query = text.trim().toLowerCase().replaceAll('ё', 'е');
                }),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  hintText: ru
                      ? 'Поиск в подборке'
                      : 'Search this collection'.tr,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 16,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (decades.isNotEmpty)
                    DropdownButton<int?>(
                      key: const Key('film-decade'),
                      value: _decade,
                      items: [
                        DropdownMenuItem(
                          child: Text(
                            ru ? 'Все десятилетия' : 'All decades'.tr,
                          ),
                        ),
                        for (final decade in decades)
                          DropdownMenuItem(
                            value: decade,
                            child: Text(
                              ru ? '$decade-е' : uiText('{0}s', [decade]),
                            ),
                          ),
                      ],
                      onChanged: (decade) => setState(() => _decade = decade),
                    ),
                  Text(
                    ru
                        ? '${visible.length} из ${entries.length}'
                        : uiText('{0} of {1}', [
                            visible.length,
                            entries.length,
                          ]),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Expanded(
              child: visible.isEmpty
                  ? Center(
                      child: Text(ru ? 'Ничего не найдено' : 'No results'.tr),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: widget.actors ? 340 : 232,
                        childAspectRatio: .69,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: visible.length,
                      itemBuilder: (context, index) => _EntryTile(
                        entry: visible[index],
                        actors: widget.actors,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                _EntryDetails(entries: visible, index: index),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.actors,
    required this.onTap,
  });
  final _ScreenEntry entry;
  final bool actors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: _ScreenImage(
                entry: entry,
                fit: actors ? BoxFit.contain : BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 9, 12, 2),
            child: Text(
              entry.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Text(
              '${entry.years} · ${entry.credit}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    ),
  );
}

class _EntryDetails extends StatelessWidget {
  const _EntryDetails({required this.entries, required this.index});
  final List<_ScreenEntry> entries;
  final int index;

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final entry = entries[index];
    final source = Uri.tryParse(entry.source);
    return Scaffold(
      appBar: AppBar(title: Text(entry.title)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: _ScreenImage(entry: entry, fit: BoxFit.contain),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.imageCaption,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  CatalogCardTags(
                    id: entry.tagId,
                    collection: entry.tagCollection,
                  ),
                  if (entry.imageSource != null)
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () => launchUrl(
                            Uri.parse(entry.imageSource!),
                            mode: LaunchMode.externalApplication,
                          ),
                          child: Text(
                            entry.imageCredit ??
                                (ru
                                    ? 'Источник изображения'
                                    : 'Image source'.tr),
                          ),
                        ),
                        if (entry.imageChanged)
                          Text(ru ? 'Размер изменён' : 'Resized'.tr),
                        if (entry.imageLicense != null)
                          TextButton(
                            onPressed: entry.imageLicenseUrl == null
                                ? null
                                : () => launchUrl(
                                    Uri.parse(entry.imageLicenseUrl!),
                                    mode: LaunchMode.externalApplication,
                                  ),
                            child: Text(entry.imageLicense!),
                          ),
                      ],
                    ),
                  const SizedBox(height: 18),
                  Text(
                    entry.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text('${entry.years} · ${entry.credit}'),
                  if (entry.summary.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(entry.summary),
                  ],
                  if (entry.cast.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      ru ? 'В ролях' : 'Cast'.tr,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    for (final actor in entry.cast) Text(actor),
                  ],
                  if (entry.role.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      entry.role,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                  if (entry.awards.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      ru ? 'Награды и признание' : 'Awards and recognition'.tr,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(entry.awards),
                  ],
                  if (entry.facts.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      ru ? 'За кадром' : 'Behind the scenes'.tr,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    for (final fact in entry.facts)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(fact),
                      ),
                  ],
                  if (entry.references.isNotEmpty)
                    Wrap(
                      children: [
                        for (final url in entry.references)
                          TextButton(
                            onPressed: () => launchUrl(
                              Uri.parse(url),
                              mode: LaunchMode.externalApplication,
                            ),
                            child: Text(Uri.parse(url).host),
                          ),
                      ],
                    ),

                  if (source?.scheme == 'https') ...[
                    const SizedBox(height: 20),
                    FilledButton.tonalIcon(
                      onPressed: () => launchUrl(
                        source!,
                        mode: LaunchMode.externalApplication,
                      ),
                      icon: const Icon(Icons.open_in_new),
                      label: Text(ru ? 'Открыть источник' : 'Open source'.tr),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      OutlinedButton.icon(
                        key: const Key('screen-previous'),
                        onPressed: index == 0
                            ? null
                            : () => Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) => _EntryDetails(
                                    entries: entries,
                                    index: index - 1,
                                  ),
                                ),
                              ),
                        icon: const BackGlyph(),
                        label: Text(ru ? 'Предыдущий' : 'Previous'.tr),
                      ),
                      Text('${index + 1} / ${entries.length}'),
                      OutlinedButton.icon(
                        key: const Key('screen-next'),
                        onPressed: index == entries.length - 1
                            ? null
                            : () => Navigator.of(context).pushReplacement(
                                MaterialPageRoute<void>(
                                  builder: (_) => _EntryDetails(
                                    entries: entries,
                                    index: index + 1,
                                  ),
                                ),
                              ),
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(ru ? 'Следующий' : 'Next'.tr),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScreenImage extends StatelessWidget {
  const _ScreenImage({required this.entry, this.fit = BoxFit.contain});

  final _ScreenEntry entry;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) => Image.asset(
    entry.image,
    fit: fit,
    excludeFromSemantics: true,
    errorBuilder: (_, _, _) => Center(
      child: Icon(
        Icons.movie_outlined,
        size: 44,
        color: Theme.of(context).colorScheme.outline,
      ),
    ),
  );
}

class _ScreenPractice extends StatefulWidget {
  const _ScreenPractice({required this.actors, this.chapter});
  final List<_ScreenEntry>? chapter;
  final bool actors;
  @override
  State<_ScreenPractice> createState() => _ScreenPracticeState();
}

class _ScreenPracticeState extends State<_ScreenPractice> {
  Map<String, CatalogTagEntry> _people = const {};
  final int _roundSeed = Random().nextInt(1 << 31);
  int _index = 0;
  String? _answer;
  int _score = 0;
  late Future<List<_ScreenEntry>> _entriesFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    _entriesFuture = () async {
      final entries = await _entries(bundle, widget.actors, ru);
      if (widget.actors) {
        _people = (await CatalogTagIndex.load(bundle)).collections['actors']!;
      }
      final pool = entries
          .where(
            (e) => widget.actors
                ? _people[e.tagId]?.genderKey != null
                : !e.credit.contains(' / '),
          )
          .toList();
      if (widget.actors) {
        final roles = <String, Set<String>>{};
        for (final entry in pool) {
          roles
              .putIfAbsent(_people[entry.tagId]!.genderKey!, () => {})
              .add(entry.role);
        }
        pool.removeWhere((e) => roles[_people[e.tagId]!.genderKey]!.length < 4);
      }
      return pool..shuffle(Random(_roundSeed));
    }();
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return FutureBuilder<List<_ScreenEntry>>(
      future: _entriesFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Center(
            child: snapshot.hasError
                ? Text(
                    ru
                        ? 'Не удалось загрузить подборку'
                        : 'Could not load this collection'.tr,
                  )
                : const CircularProgressIndicator(),
          );
        }
        final entries = snapshot.data!;
        final prompts = widget.chapter == null
            ? entries
            : (widget.chapter!.toList()..shuffle(Random(_roundSeed)));
        final count = widget.chapter == null
            ? entries.length.clamp(0, 20)
            : prompts.length;
        if (_index >= count) {
          return Center(
            child: Text(
              ru
                  ? 'Готово: $_score из $count'
                  : uiText('Complete: {0} of {1}', [_score, count]),
            ),
          );
        }
        final entry = prompts[_index];
        final answerKey = widget.actors ? entry.role : entry.credit;
        final answers = [
          answerKey,
          ...(entries
                  .where(
                    (item) =>
                        !widget.actors ||
                        _people[entry.tagId]!.canCompareWith(
                          _people[item.tagId]!,
                        ),
                  )
                  .map((item) => widget.actors ? item.role : item.credit)
                  .where((answer) => answer != answerKey)
                  .toSet()
                  .toList()
                ..shuffle(Random(_roundSeed ^ (_index + 31))))
              .take(5),
        ]..shuffle(Random(_roundSeed + _index));
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              ru
                  ? 'Вопрос ${_index + 1} из $count'
                  : uiText('Question {0} of {1}', [_index + 1, count]),
            ),
            const SizedBox(height: 12),
            Text(
              widget.actors ? entry.title : '${entry.title} (${entry.years})',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              widget.actors
                  ? (ru
                        ? 'Какую роль сыграл этот артист?'
                        : 'Which role did this performer play?'.tr)
                  : (ru
                        ? 'Кто снял этот фильм?'
                        : 'Who directed this film?'.tr),
            ),
            const SizedBox(height: 10),
            if (_answer != null) ...[
              Text(
                _answer == answerKey
                    ? (ru ? 'Верно' : 'Correct'.tr)
                    : (ru
                          ? 'Верный ответ: $answerKey'
                          : uiText('Correct answer: {0}', [answerKey])),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => setState(() {
                  _index++;
                  _answer = null;
                }),
                child: Text(ru ? 'Дальше' : 'Next'.tr),
              ),
            ],
            for (final answer in answers)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: _answer == null
                      ? () => setState(() {
                          _answer = answer;
                          if (answer == answerKey) _score++;
                          if (_index + 1 == count)
                            QuizOutcomeScope.report(context, _score, count);
                        })
                      : null,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(answer),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ScreenEntry {
  const _ScreenEntry({
    required this.title,
    required this.years,
    required this.credit,
    required this.summary,
    required this.image,
    required this.imageCaption,
    this.imageSource,
    this.imageCredit,
    this.imageLicense,
    this.imageLicenseUrl,
    required this.imageChanged,
    required this.source,
    required this.role,
    required this.awards,
    required this.cast,
    required this.facts,
    required this.references,
    required this.searchAlias,
    required this.tagId,
    required this.tagCollection,
  });
  factory _ScreenEntry.fromJson(Map<String, dynamic> json) => _ScreenEntry(
    title: json['title'] as String,
    years: (json['years'] ?? json['year']) as String,
    credit: json['credit'] as String,
    summary: json['summary'] as String,
    image: json['image'] as String,
    imageCaption: json['image_caption'] as String,
    imageSource: json['image_source'] as String?,
    imageCredit: json['image_credit'] as String?,
    imageLicense: json['image_license'] as String?,
    imageLicenseUrl: json['image_license_url'] as String?,
    imageChanged: json['image_changed'] == true,
    source: json['source'] as String,
    role: json['role'] as String,
    awards: json['awards'] is List
        ? (json['awards'] as List).join('\n')
        : (json['awards'] ?? '') as String,
    cast: [
      for (final member in json['cast'] as List? ?? const [])
        if (member is Map && member['name'] is String)
          [
            member['name'],
            if ((member['role'] ?? '').toString().isNotEmpty) member['role'],
          ].join(' — ')
        else if (member is String)
          member,
    ],
    facts: (json['facts'] as List? ?? const []).whereType<String>().toList(),
    references: (json['sources'] as List? ?? const [])
        .whereType<String>()
        .where((url) => Uri.tryParse(url)?.scheme == 'https')
        .toList(),
    searchAlias: json['search_alias'] as String,
    tagId: (json['id'] ?? json['image']) as String,
    tagCollection: json['tag_collection'] as String,
  );
  final String title,
      years,
      credit,
      summary,
      image,
      imageCaption,
      source,
      role,
      awards;
  final List<String> cast, facts, references;
  final String? imageSource, imageCredit, imageLicense, imageLicenseUrl;
  final bool imageChanged;
  final String searchAlias, tagId, tagCollection;
  int get decade => (int.tryParse(years) ?? 0) ~/ 10 * 10;
  String get searchable => '$title $searchAlias $years $credit $summary $role'
      .toLowerCase()
      .replaceAll('ё', 'е');
}

Future<List<QuizChapter>> screenChapters(
  AssetBundle bundle,
  bool actors,
  bool ru,
) async {
  final entries = await _entries(bundle, actors, ru);
  if (actors) {
    final people = (await CatalogTagIndex.load(bundle)).collections['actors']!;
    final roles = <String?, Set<String>>{};
    for (final e in entries) {
      roles.putIfAbsent(people[e.tagId]?.genderKey, () => {}).add(e.role);
    }
    entries.removeWhere(
      (e) =>
          people[e.tagId]?.genderKey == null ||
          roles[people[e.tagId]?.genderKey]!.length < 4,
    );
  } else {
    entries.removeWhere((e) => e.credit.contains(' / '));
  }
  int year(_ScreenEntry e) =>
      int.tryParse(RegExp(r'\d{4}').firstMatch(e.years)?.group(0) ?? '') ?? 0;
  entries.sort((a, b) {
    final diff = year(a).compareTo(year(b));
    return diff != 0 ? diff : a.title.compareTo(b.title);
  });
  final title = actors
      ? (ru ? 'Актёры по году рождения' : 'Actors by birth year'.tr)
      : (ru ? 'Фильмы по году выхода' : 'Films by release year'.tr);
  return [
    for (final rows in shortQuizGroups(entries))
      QuizChapter(
        '$title · ${chapterRange('${year(rows.first)}', '${year(rows.last)}')}',
        rows.length,
        year(rows.last) < (actors ? 1940 : 1970) ? 3 : 2,
        (context) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: _ScreenPractice(actors: actors, chapter: rows),
        ),
        art: rows.first.image,
      ),
  ];
}
