import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ui_text.dart';

const _asset = 'assets/quizipedia/literature_catalog.json';

String _normalize(String value) => value.toLowerCase().replaceAll('ё', 'е');

class LiteratureCatalogPage extends StatefulWidget {
  const LiteratureCatalogPage({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<LiteratureCatalogPage> createState() => _LiteratureCatalogPageState();
}

class _LiteratureCatalogPageState extends State<LiteratureCatalogPage> {
  AssetBundle? _bundle;
  late Future<_LiteratureData> _catalog;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bundle = DefaultAssetBundle.of(context);
    if (bundle != _bundle) {
      _bundle = bundle;
      _catalog = bundle.loadString(_asset).then(_LiteratureData.parse);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final onBack = widget.onBack;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: onBack == null ? null : BackButton(onPressed: onBack),
          title: Text(ru ? 'Литература' : 'Literature'.tr),
          bottom: TabBar(
            tabs: [
              Tab(text: ru ? 'Произведения' : 'Works'.tr),
              Tab(text: ru ? 'Авторы' : 'Authors'.tr),
            ],
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: FutureBuilder(
                future: _catalog,
                builder: (context, snapshot) {
                  final catalog = snapshot.data;
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        ru
                            ? 'Подборка недоступна'
                            : 'Collection unavailable'.tr,
                      ),
                    );
                  }
                  if (catalog == null) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final works = catalog.works.where((work) {
                    final author = catalog.authors[work.authorId]!;
                    return _normalize('${work.searchText} ${author.searchText}')
                        .contains(_query);
                  }).toList();
                  final authors = catalog.authors.entries.where((entry) {
                    return _normalize(entry.value.searchText)
                            .contains(_query) ||
                        catalog.byAuthor[entry.key]!.any(
                          (work) =>
                              _normalize(work.searchText).contains(_query),
                        );
                  }).toList();
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: TextField(
                          onChanged: (value) =>
                              setState(() => _query = _normalize(value.trim())),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            border: const OutlineInputBorder(),
                            hintText: ru
                                ? 'Поиск по названию или автору'
                                : 'Search by title or author'.tr,
                          ),
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _EntryList(
                              ru: ru,
                              count: works.length,
                              total: catalog.works.length,
                              tile: (_, index) => _workTile(
                                context,
                                catalog,
                                works[index],
                                ru,
                                showAuthor: true,
                              ),
                            ),
                            _EntryList(
                              ru: ru,
                              count: authors.length,
                              total: catalog.authors.length,
                              tile: (_, index) {
                                final entry = authors[index];
                                return _authorTile(
                                  context,
                                  catalog,
                                  entry.key,
                                  ru,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EntryList extends StatelessWidget {
  const _EntryList({
    required this.ru,
    required this.count,
    required this.total,
    required this.tile,
  });

  final bool ru;
  final int count;
  final int total;
  final IndexedWidgetBuilder tile;

  @override
  Widget build(BuildContext context) {
    if (count == 0) {
      return Center(child: Text(ru ? 'Ничего не найдено' : 'No results'.tr));
    }
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
      itemCount: count + 1,
      itemBuilder: (context, index) => index == 0
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                ru ? '$count из $total' : uiText('{0} of {1}', [count, total]),
              ),
            )
          : Card(child: tile(context, index - 1)),
    );
  }
}

Widget _workTile(
  BuildContext context,
  _LiteratureData catalog,
  _Work work,
  bool ru, {
  bool showAuthor = false,
}) {
  final author = catalog.authors[work.authorId]!;
  final meta = [
    if (showAuthor) author.name(ru),
    work.date(ru),
    work.genre(ru),
  ].join(' · ');
  return ListTile(
    leading: const Icon(Icons.menu_book_outlined),
    title: Text(work.title(ru)),
    subtitle: Text(meta),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _LiteraryDetails(
          ru: ru,
          title: work.title(ru),
          source: work.source,
          children: [
            Text('${work.date(ru)} · ${work.genre(ru)}'),
            if ((ru ? work.data['summaryRu'] : null)
                case final String synopsis) ...[
              const SizedBox(height: 12),
              Text(synopsis, style: Theme.of(context).textTheme.bodyLarge),
            ],
            if ((ru ? work.data['factRu'] : null) case final String fact) ...[
              const SizedBox(height: 12),
              Text(
                'На что обратить внимание',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(fact),
            ],
            if (ru && work.noteRu.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(work.noteRu),
              ),
            Card(child: _authorTile(context, catalog, work.authorId, ru)),
          ],
        ),
      ),
    ),
  );
}

Widget _authorTile(
  BuildContext context,
  _LiteratureData catalog,
  String id,
  bool ru,
) {
  final author = catalog.authors[id]!;
  return ListTile(
    leading: const Icon(Icons.person_outline),
    title: Text(author.name(ru)),
    subtitle: author.period(ru).isEmpty ? null : Text(author.period(ru)),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _LiteraryDetails(
          ru: ru,
          title: author.name(ru),
          source: author.source,
          children: [
            if (author.period(ru).isNotEmpty) Text(author.period(ru)),
            if (author.bio(ru).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 10),
                child: Text(author.bio(ru)),
              ),
            for (final work in catalog.byAuthor[id]!)
              Card(child: _workTile(context, catalog, work, ru)),
          ],
        ),
      ),
    ),
  );
}

class _LiteraryDetails extends StatelessWidget {
  const _LiteraryDetails({
    required this.ru,
    required this.title,
    required this.source,
    required this.children,
  });

  final bool ru;
  final String title;
  final Uri source;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              ...children,
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () =>
                      launchUrl(source, mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(ru ? 'Открыть источник' : 'Open source'.tr),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _LiteratureData {
  _LiteratureData(this.works, this.authors) {
    for (final work in works) {
      byAuthor.putIfAbsent(work.authorId, () => []).add(work);
    }
  }

  final List<_Work> works;
  final Map<String, _Author> authors;
  final Map<String, List<_Work>> byAuthor = {};

  static _LiteratureData parse(String raw) {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return _LiteratureData(
      [
        for (final work in data['works'] as List)
          _Work(work as Map<String, dynamic>),
      ],
      {
        for (final author in data['authors'] as List)
          author['id'] as String: _Author(author as Map<String, dynamic>),
      },
    );
  }
}

class _Work {
  const _Work(this.data);

  final Map<String, dynamic> data;
  String get authorId => data['authorId'] as String;
  String date(bool ru) =>
      (data[ru ? 'dateRu' : 'dateEn'] ?? data['date']) as String;
  String get noteRu => data['noteRu'] as String;
  Uri get source => Uri.parse(data['source'] as String);
  String title(bool ru) => data[ru ? 'titleRu' : 'titleEn'] as String;
  String genre(bool ru) => data[ru ? 'genreRu' : 'genreEn'] as String;
  String get searchText =>
      '${title(true)} ${title(false)} ${genre(true)} ${genre(false)}';
}

class _Author {
  const _Author(this.data);

  final Map<String, dynamic> data;
  Uri get source => Uri.parse(data['source'] as String);
  String name(bool ru) => data[ru ? 'nameRu' : 'nameEn'] as String;
  String period(bool ru) =>
      (data[ru ? 'periodRu' : 'periodEn'] ?? data['period']) as String;
  String bio(bool ru) => data[ru ? 'bioRu' : 'bioEn'] as String;
  String get searchText => '${name(true)} ${name(false)}';
}
