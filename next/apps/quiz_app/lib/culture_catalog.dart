import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CultureCatalogPage extends StatefulWidget {
  const CultureCatalogPage({
    super.key,
    this.art = false,
    this.classical = false,
  });

  final bool art, classical;

  @override
  State<CultureCatalogPage> createState() => _CultureCatalogPageState();
}

class _CultureCatalogPageState extends State<CultureCatalogPage> {
  final _search = TextEditingController();
  late int _section = widget.classical ? 2 : 0;
  late Future<Map<String, dynamic>> _catalog;
  String? _artist;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final name = widget.art ? 'art_catalog_index' : 'music_catalog';
    _catalog = DefaultAssetBundle.of(context)
        .loadString('assets/quizipedia/$name.json')
        .then((raw) => jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _chooseSection(int index) {
    setState(() {
      _section = index;
      _artist = null;
      _search.clear();
    });
  }

  String _normalize(String value) => value.toLowerCase().replaceAll('ё', 'е');

  Widget _catalogList(Map<String, dynamic> catalog, bool ru) {
    final key = widget.art
        ? (_section == 2 ? 'galleries' : 'artworks')
        : const ['ru', 'world', 'classical'][_section];
    final rows = (catalog[key] as List).cast<Map<String, dynamic>>();
    final query = _normalize(_search.text.trim());
    bool matches(String value) => _normalize(value).contains(query);
    if (widget.art && _section == 1 && _artist == null) {
      final names = <String, (String, int)>{};
      for (final row in rows) {
        final by = row['by'] as String;
        final english = row['artist_en'] as String;
        names.update(
          by,
          (old) => (old.$1, old.$2 + 1),
          ifAbsent: () => (english, 1),
        );
      }
      final visible = names.entries
          .where((name) => matches(name.key) || matches(name.value.$1))
          .toList();
      return visible.isEmpty
          ? Center(child: Text(ru ? 'Ничего не найдено' : 'No matches'))
          : ListView.builder(
              itemCount: visible.length,
              itemBuilder: (_, i) {
                final artist = visible[i];
                return ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(ru ? artist.key : artist.value.$1),
                  subtitle: Text(
                    ru
                        ? 'Работ в подборке: ${artist.value.$2}'
                        : 'Works in this selection: ${artist.value.$2}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => setState(() {
                    _artist = artist.key;
                    _search.clear();
                  }),
                );
              },
            );
    }
    final visible = rows.where((row) {
      if (_artist != null && row['by'] != _artist) return false;
      return matches(
        '${row['title']} ${row['title_ru'] ?? ''} ${row['by']} ${row['artist_en'] ?? ''} ${row['info']}',
      );
    }).toList();
    if (visible.isEmpty) {
      return Center(child: Text(ru ? 'Ничего не найдено' : 'No matches'));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
          child: Text(
            ru ? 'Найдено: ${visible.length}' : 'Found: ${visible.length}',
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: visible.length,
            itemBuilder: (_, i) {
              final row = visible[i];
              final target = Uri.tryParse(row['url'] as String);
              final by = !ru
                  ? row['artist_en'] as String? ?? row['by'] as String
                  : row['by'] as String;
              final detail = [
                by,
                row['info'] as String,
                if (row['listens'] case final int n)
                  ru
                      ? '$n прослушиваний в ListenBrainz'
                      : '$n ListenBrainz plays',
              ].where((v) => v.isNotEmpty).join(' · ');
              final thumbnail = row['image'] as String?;
              const artIcon = Icon(Icons.image_outlined);
              return ListTile(
                leading: thumbnail != null
                    ? Image.network(
                        thumbnail,
                        width: 44,
                        height: 44,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                        errorBuilder: (_, _, _) => artIcon,
                      )
                    : Icon(
                        widget.art
                            ? Icons.account_balance_outlined
                            : Icons.music_note_outlined,
                      ),
                title: Text(
                  (ru ? row['title_ru'] : null) as String? ??
                      row['title'] as String,
                ),
                subtitle: Text(detail),
                trailing: const Icon(Icons.open_in_new, size: 18),
                onTap: target?.scheme == 'https'
                    ? () => launchUrl(
                        target!,
                        mode: LaunchMode.externalApplication,
                      )
                    : null,
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final filters = widget.art
        ? (ru
              ? const ['Работы', 'Художники', 'Галереи']
              : const ['Artworks', 'Artists', 'Galleries'])
        : (ru
              ? const ['Русские', 'Мировые', 'Классика']
              : const ['Russian', 'World', 'Classical']);
    final note = widget.art
        ? (ru
              ? 'Работы из открытого каталога National Gallery of Art'
              : 'Artworks from the National Gallery of Art open catalogue')
        : switch (_section) {
            0 =>
              ru
                  ? 'Русскоязычная подборка · ссылки для поиска в MusicBrainz'
                  : 'Russian-language selection · MusicBrainz search links',
            1 =>
              ru
                  ? 'Популярные записи по данным ListenBrainz'
                  : 'Popular recordings according to ListenBrainz',
            _ =>
              ru
                  ? 'Произведения 23 композиторов из полного каталога Open Opus'
                  : 'Works from the full Open Opus catalogues of 23 composers',
          };
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.art
              ? (ru ? 'Каталог живописи' : 'Art catalogue')
              : (ru ? 'Музыкальный каталог' : 'Music catalogue'),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (var i = 0; i < filters.length; ++i)
                        ChoiceChip(
                          label: Text(filters[i]),
                          selected: i == _section,
                          onSelected: (selected) {
                            if (selected) _chooseSection(i);
                          },
                        ),
                    ],
                  ),
                ),
                if (_artist case final String artist)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => _chooseSection(1),
                      icon: const Icon(Icons.arrow_back),
                      label: Text(artist),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search),
                      hintText: ru
                          ? 'Поиск по каталогу'
                          : 'Search the catalogue',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                if (!widget.art || _section != 2)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                    child: Text(
                      note,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                Expanded(
                  child: FutureBuilder(
                    future: _catalog,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            ru ? 'Каталог недоступен' : 'Catalogue unavailable',
                          ),
                        );
                      }
                      final contents = snapshot.data;
                      if (contents == null) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return _catalogList(contents, ru);
                    },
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
