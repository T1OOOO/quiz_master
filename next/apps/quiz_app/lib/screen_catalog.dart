import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show AssetBundle;
import 'package:url_launcher/url_launcher.dart';

import 'learning_topic.dart';

/// Illustrated, source-linked introductions to landmark films and performers.
class ScreenCatalogPage extends StatelessWidget {
  const ScreenCatalogPage({super.key, required this.actors});

  final bool actors;

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final title = actors
        ? (ru ? 'Актёры и роли' : 'Actors and roles')
        : (ru ? 'Фильмы с иллюстрациями' : 'Illustrated film guide');
    return LearningTopicPage(
      title: title,
      theory: (_) => _Catalog(actors: actors),
      practice: (_) => _ScreenPractice(actors: actors),
    );
  }
}

Future<List<_ScreenEntry>> _entries(
  AssetBundle bundle,
  bool actors,
  bool ru,
) async {
  final decoded = jsonDecode(
    await bundle.loadString('assets/quizipedia/screen_catalog.json'),
  ) as Map<String, dynamic>;
  final rows = (decoded[actors ? 'actors' : 'films'] as List).cast<Map>();
  final attributions = decoded['image_attributions'] as Map<String, dynamic>;
  return rows.map((row) {
    final image = row['image'] as String;
    final file = image.split('/').last;
    final attribution = attributions[file] as Map<String, dynamic>;
    final english = (row['en'] as Map).cast<String, dynamic>();
    return _ScreenEntry.fromJson({
      ...row.cast<String, dynamic>(),
      if (!ru) ...english,
      ...attribution,
      'search_alias': ru ? english['title'] : row['title'],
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
                        : 'Could not load this collection',
                  )
                : const CircularProgressIndicator(),
          );
        }
        final visible = snapshot.data!
            .where((entry) => entry.searchable.contains(_query))
            .toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
              child: TextField(
                onChanged: (text) => setState(() {
                  _query = text.trim().toLowerCase().replaceAll('ё', 'е');
                }),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  hintText: ru ? 'Поиск в подборке' : 'Search this collection',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                ru
                    ? '${visible.length} из ${snapshot.data!.length}'
                    : '${visible.length} of ${snapshot.data!.length}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 720 ? 3 : 2;
                  return GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      childAspectRatio: columns == 3 ? .76 : .69,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: visible.length,
                    itemBuilder: (context, index) => _EntryTile(
                      entry: visible[index],
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _EntryDetails(entry: visible[index]),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry, required this.onTap});
  final _ScreenEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: entry.title,
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _ScreenImage(entry: entry)),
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
    ),
  );
}

class _EntryDetails extends StatelessWidget {
  const _EntryDetails({required this.entry});
  final _ScreenEntry entry;

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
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
                                (ru ? 'Источник изображения' : 'Image source'),
                          ),
                        ),
                        if (entry.imageChanged)
                          Text(ru ? 'Размер изменён' : 'Resized'),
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
                  const SizedBox(height: 16),
                  Text(entry.summary),
                  const SizedBox(height: 14),
                  Text(
                    entry.role,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (source?.scheme == 'https') ...[
                    const SizedBox(height: 20),
                    FilledButton.tonalIcon(
                      onPressed: () => launchUrl(
                        source!,
                        mode: LaunchMode.externalApplication,
                      ),
                      icon: const Icon(Icons.open_in_new),
                      label: Text(ru ? 'Открыть источник' : 'Open source'),
                    ),
                  ],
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
  const _ScreenImage({required this.entry, this.fit = BoxFit.cover});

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
  const _ScreenPractice({required this.actors});
  final bool actors;
  @override
  State<_ScreenPractice> createState() => _ScreenPracticeState();
}

class _ScreenPracticeState extends State<_ScreenPractice> {
  int _index = 0;
  String? _answer;
  int _score = 0;
  late Future<List<_ScreenEntry>> _entriesFuture;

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
                        : 'Could not load this collection',
                  )
                : const CircularProgressIndicator(),
          );
        }
        final entries = snapshot.data!;
        final count = entries.length.clamp(0, 20);
        if (_index >= count) {
          return Center(
            child: Text(
              ru ? 'Готово: $_score из $count' : 'Complete: $_score of $count',
            ),
          );
        }
        final entry = entries[_index];
        final answerKey = widget.actors ? entry.role : entry.credit;
        final answers = [
          answerKey,
          ...entries
              .map((item) => widget.actors ? item.role : item.credit)
              .where((answer) => answer != answerKey)
              .toSet()
              .skip(_index % 5)
              .take(3),
        ]..sort();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              ru
                  ? 'Вопрос ${_index + 1} из $count'
                  : 'Question ${_index + 1} of $count',
            ),
            const SizedBox(height: 12),
            Text(entry.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 10),
            Text(
              widget.actors
                  ? (ru
                        ? 'Какую роль сыграл этот артист?'
                        : 'Which role did this performer play?')
                  : (ru ? 'Кто снял этот фильм?' : 'Who directed this film?'),
            ),
            const SizedBox(height: 10),
            for (final answer in answers)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: _answer == null
                      ? () => setState(() {
                          _answer = answer;
                          if (answer == answerKey) _score++;
                        })
                      : null,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(answer),
                  ),
                ),
              ),
            if (_answer != null) ...[
              Text(
                _answer == answerKey
                    ? (ru ? 'Верно' : 'Correct')
                    : (ru
                          ? 'Верный ответ: $answerKey'
                          : 'Correct answer: $answerKey'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => setState(() {
                  _index++;
                  _answer = null;
                }),
                child: Text(ru ? 'Дальше' : 'Next'),
              ),
            ],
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
    required this.searchAlias,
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
    searchAlias: json['search_alias'] as String,
  );
  final String title, years, credit, summary, image, imageCaption, source, role;
  final String? imageSource, imageCredit, imageLicense, imageLicenseUrl;
  final bool imageChanged;
  final String searchAlias;
  String get searchable => '$title $searchAlias $years $credit $summary $role'
      .toLowerCase()
      .replaceAll('ё', 'е');
}
