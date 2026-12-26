import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'picture_quiz.dart';
import 'quiz_theme.dart';
import 'ui_text.dart';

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
    _catalog = _load(
      DefaultAssetBundle.of(context),
      Localizations.localeOf(context).languageCode == 'ru',
    );
  }

  Future<Map<String, dynamic>> _load(AssetBundle bundle, bool ru) async {
    Future<dynamic> read(String name) async =>
        jsonDecode(await bundle.loadString('assets/quizipedia/$name.json'));
    if (widget.art) {
      return await read('art_catalog_index') as Map<String, dynamic>;
    }
    final catalog = await read('music_catalog') as Map<String, dynamic>;
    final songs = await read('picture_songs') as List;
    final classical = await read('picture_classical') as List;
    catalog['audio'] = [
      for (final song in songs)
        <String, dynamic>{
          'title': song[ru ? 'name_ru' : 'name_en'],
          'by': (song[ru ? 'performer_ru' : 'performer_en'] as String).isEmpty
              ? song['credit']
              : song[ru ? 'performer_ru' : 'performer_en'],
          'info': song[ru ? 'fact_ru' : 'fact_en'],
          'url': song['source'],
          'audio': song['asset'],
          'license_url': song['license_url'],
          'license': song['license'],
          'credit': song['credit'],
          'seconds': song['seconds'],
        },
      for (final track in classical)
        <String, dynamic>{
          'title': track[ru ? 'name_ru' : 'name_en'],
          'by': track[ru ? 'composer_ru' : 'composer_en'],
          'info': track[ru ? 'fact_ru' : 'fact_en'] ?? '',
          'url': track['source'],
          'audio': track['asset'],
          'license_url': track['license_url'] ?? track['source'],
          'license': track['license'],
          'credit': track['credit'] ?? track['performer'],
          'seconds': track['duration_s'],
        },
    ];
    return catalog;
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

  String _title(Map<String, dynamic> row, bool ru) =>
      ((ru ? row['title_ru'] : null) ?? row['title']) as String;

  Future<void> _train(Map<String, dynamic> catalog, bool ru) async {
    final classical = !widget.art && _section == 2;
    final artist = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final mode in [false, true])
            if (!(widget.art && _artist != null && mode))
              ListTile(
                leading: Icon(
                  mode ? Icons.person_outline : Icons.quiz_outlined,
                ),
                title: Text(switch ((widget.art, classical, mode)) {
                  (true, _, false) =>
                    ru ? 'Угадай картину' : 'Name the artwork'.tr,
                  (true, _, true) =>
                    ru ? 'Угадай художника' : 'Name the artist'.tr,
                  (_, true, false) =>
                    ru ? 'Угадай произведение' : 'Name the work'.tr,
                  (_, true, true) =>
                    ru ? 'Угадай композитора' : 'Name the composer'.tr,
                  (_, _, false) => ru ? 'Угадай песню' : 'Name the song'.tr,
                  (_, _, true) =>
                    ru ? 'Угадай исполнителя' : 'Name the performer'.tr,
                }),
                onTap: () => Navigator.pop(sheet, mode),
              ),
        ],
      ),
    );
    if (artist == null || !mounted) return;
    final region = switch (_section) {
      0 => 'ru',
      1 => 'world',
      _ => null,
    };
    final works = widget.art
        ? (catalog['artworks'] as List).cast<Map<String, dynamic>>()
        : null;
    final query = _normalize(_search.text.trim());
    final selection = works
        ?.where(
          (row) =>
              (_artist == null || row['by'] == _artist) &&
              _normalize(
                '${row['title']} ${row['title_ru'] ?? ''} ${row['by']} ${row['artist_en'] ?? ''} ${row['info']}',
              ).contains(query),
        )
        .toList();
    if (works != null && selection!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ru
                ? 'По этому запросу нет картин'
                : 'No artworks match this search'.tr,
          ),
        ),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          if (selection != null) {
            return PictureQuizPage.indexedArtRound(
              context,
              selection,
              artist: artist,
              alternateWorks: works!,
            );
          }
          if (classical) {
            return PictureQuizPage.classicalRound(context, composer: artist);
          }
          return PictureQuizPage.songRound(
            context,
            performer: artist,
            region: region,
          );
        },
      ),
    );
  }

  Widget _catalogList(Map<String, dynamic> catalog, bool ru) {
    final key = widget.art
        ? (_section == 2 ? 'galleries' : 'artworks')
        : const ['ru', 'world', 'classical', 'audio'][_section];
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
          ? Center(child: Text(ru ? 'Ничего не найдено' : 'No matches'.tr))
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
                        : uiText('Works in this selection: {0}', [
                            artist.value.$2,
                          ]),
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
      return Center(child: Text(ru ? 'Ничего не найдено' : 'No matches'.tr));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 5, 16, 5),
          child: Text(
            ru
                ? 'Найдено: ${visible.length}'
                : uiText('Found: {0}', [visible.length]),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: visible.length,
            itemBuilder: (_, i) {
              final row = visible[i];

              final by = !ru
                  ? row['artist_en'] as String? ?? row['by'] as String
                  : row['by'] as String;
              final detail = [
                by,
                row['info'] as String,
                if (row['listens'] case final int n)
                  ru
                      ? '$n прослушиваний в ListenBrainz'
                      : uiText('{0} ListenBrainz plays', [n]),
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
                title: Text(_title(row, ru)),
                subtitle: Text(detail),
                trailing: const Icon(Icons.chevron_right, size: 19),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        _CultureViewer(rows: visible, initialIndex: i, ru: ru),
                  ),
                ),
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
              ? const ['Русские', 'Мировые', 'Классика', 'Аудио']
              : const ['Russian', 'World', 'Classical', 'Audio']);
    final note = widget.art
        ? (ru
              ? 'Работы из открытого каталога National Gallery of Art'
              : 'Artworks from the National Gallery of Art open catalogue'.tr)
        : switch (_section) {
            0 =>
              ru
                  ? 'Русскоязычная подборка · ссылки для поиска в MusicBrainz'
                  : 'Russian-language selection · MusicBrainz search links'.tr,
            1 =>
              ru
                  ? 'Популярные записи по данным ListenBrainz'
                  : 'Popular recordings according to ListenBrainz'.tr,
            3 =>
              ru
                  ? 'Фрагменты, доступные для прослушивания'
                  : 'Excerpts available in the player'.tr,
            _ =>
              ru
                  ? 'Произведения 23 композиторов из полного каталога Open Opus'
                  : 'Works from the full Open Opus catalogues of 23 composers'
                        .tr,
          };
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.art
              ? (ru ? 'Каталог живописи' : 'Art catalogue'.tr)
              : (ru ? 'Музыкальный каталог' : 'Music catalogue'.tr),
        ),
        actions: [
          if (!widget.art || _section != 2)
            FutureBuilder(
              future: _catalog,
              builder: (context, snapshot) {
                final catalog = snapshot.data;
                return TextButton.icon(
                  onPressed: catalog != null ? () => _train(catalog, ru) : null,
                  icon: const Icon(Icons.quiz_outlined),
                  label: Text(ru ? 'Тренировка' : 'Practice'.tr),
                );
              },
            ),
        ],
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
                      icon: const BackGlyph(),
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
                          : 'Search the catalogue'.tr,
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
                            ru
                                ? 'Каталог недоступен'
                                : 'Catalogue unavailable'.tr,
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

class _CultureViewer extends StatefulWidget {
  const _CultureViewer({
    required this.rows,
    required this.initialIndex,
    required this.ru,
  });

  final List<Map<String, dynamic>> rows;
  final int initialIndex;
  final bool ru;

  @override
  State<_CultureViewer> createState() => _CultureViewerState();
}

class _CultureViewerState extends State<_CultureViewer> {
  late final _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _move(int by) => _pages.animateToPage(
    _index + by,
    duration: const Duration(milliseconds: 180),
    curve: Curves.easeOut,
  );

  Image _image(String url, BoxFit fit) => Image.network(
    url,
    fit: fit,
    excludeFromSemantics: true,
    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
    errorBuilder: (_, _, _) =>
        const Center(child: Icon(Icons.image_not_supported_outlined)),
  );

  @override
  Widget build(BuildContext context) {
    final ru = widget.ru;
    return Scaffold(
      appBar: AppBar(
        title: Text('${_index + 1} / ${widget.rows.length}'),
        actions: [
          IconButton(
            tooltip: ru ? 'Предыдущая карточка' : 'Previous card'.tr,
            onPressed: _index > 0 ? () => _move(-1) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          IconButton(
            tooltip: ru ? 'Следующая карточка' : 'Next card'.tr,
            onPressed: _index < widget.rows.length - 1 ? () => _move(1) : null,
            icon: const Icon(Icons.chevron_right),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: widget.rows.length,
        onPageChanged: (index) => setState(() => _index = index),
        itemBuilder: (context, index) {
          final row = widget.rows[index];
          final title =
              ((ru ? row['title_ru'] : null) ?? row['title']) as String;
          final by = (ru ? row['by'] : row['artist_en'] ?? row['by']) as String;
          final thumb = row['image'] as String?;
          final image = thumb?.replaceFirst('!144,144', '!900,900');
          final target = Uri.tryParse(row['url'] as String);
          final detail = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(by, style: Theme.of(context).textTheme.titleMedium),
              if ((row['info'] as String).isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(row['info'] as String),
              ],
              if (row['listens'] case final int n)
                Text(
                  ru
                      ? '$n прослушиваний в ListenBrainz'
                      : uiText('{0} ListenBrainz plays', [n]),
                ),
              if (image != null) ...[
                const SizedBox(height: 8),
                const Text('National Gallery of Art, Washington · CC0'),
              ],
              if (row['audio'] case final String audio) ...[
                const SizedBox(height: 16),
                if (index == _index)
                  AudioExcerptPlayer(
                    key: ValueKey(audio),
                    asset: audio,
                    ru: ru,
                  ),
                const SizedBox(height: 8),
                Text(
                  [
                    row['credit'] as String,
                    row['license'] as String,
                    ru
                        ? "${row['seconds']} с"
                        : uiText('{0}s', [row['seconds']]),
                  ].where((text) => text.isNotEmpty).join(' · '),
                ),
                if (Uri.tryParse(row['license_url'] as String)
                    case final Uri license when license.scheme == 'https')
                  TextButton(
                    onPressed: () => launchUrl(
                      license,
                      mode: LaunchMode.externalApplication,
                    ),
                    child: Text(
                      ru ? 'Условия использования' : 'Reuse terms'.tr,
                    ),
                  ),
              ],
              if (target?.scheme == 'https') ...[
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  onPressed: () =>
                      launchUrl(target!, mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(ru ? 'Открыть источник' : 'Open source'.tr),
                ),
              ],
            ],
          );
          final art = image == null
              ? null
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    _image(image, BoxFit.contain),
                    PositionedDirectional(
                      end: 8,
                      bottom: 8,
                      child: IconButton.filledTonal(
                        tooltip: ru
                            ? 'Увеличить репродукцию'
                            : 'Zoom artwork'.tr,
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (dialog) => Dialog.fullscreen(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                InteractiveViewer(
                                  maxScale: 5,
                                  child: _image(image, BoxFit.contain),
                                ),
                                PositionedDirectional(
                                  top: 8,
                                  end: 8,
                                  child: SafeArea(
                                    child: IconButton.filledTonal(
                                      tooltip: MaterialLocalizations.of(dialog)
                                          .closeButtonTooltip,
                                      icon: const Icon(Icons.close),
                                      onPressed: () => Navigator.pop(dialog),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.zoom_in),
                      ),
                    ),
                  ],
                );
          return SafeArea(
            child: LayoutBuilder(
              builder: (context, box) {
                final sideBySide = art != null && box.maxWidth >= 620;
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1020),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                      child: sideBySide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: (box.maxHeight - 36)
                                        .clamp(170, 530)
                                        .toDouble(),
                                    child: art,
                                  ),
                                ),
                                const SizedBox(width: 18),
                                Expanded(child: detail),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (art != null) ...[
                                  SizedBox(
                                    height: (box.maxHeight * .5)
                                        .clamp(180, 470)
                                        .toDouble(),
                                    child: art,
                                  ),
                                  const SizedBox(height: 16),
                                ],
                                detail,
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
