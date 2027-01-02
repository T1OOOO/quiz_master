part of 'main.dart';

class _GuideEntry {
  _GuideEntry(Map<String, dynamic> raw, bool ru, this.photo, this.copy)
    : title = raw[ru ? 'ru' : 'en'] as String,
      other = raw[ru ? 'en' : 'ru'] as String,
      article = raw[ru ? 'text' : 'english'] as String,
      prompt = raw[ru ? 'clue' : 'clueEn'] as String?,
      url = Uri.parse(raw['source'] as String);
  final String title, other, article;
  final String? prompt;
  final Uri url;
  final _GuidePhoto? photo;
  final List<dynamic>? copy;

  bool matches(String term) =>
      _fold('$title $other $article ${copy?.join(' ') ?? ''}')
          .contains(_fold(term));
  String get clue {
    var value = prompt ?? article;
    for (final name in [
      title,
      other,
    ]..sort((a, b) => b.length.compareTo(a.length))) {
      value = value.replaceAll(
        RegExp(RegExp.escape(name), caseSensitive: false),
        '…',
      );
    }
    return value;
  }
}

/// A local photograph is deliberately optional. Articles remain readable when
/// an image is unavailable, and the data file keeps the image's provenance out
/// of the editorial guide copy.
class _GuidePhoto {
  const _GuidePhoto({
    required this.bytes,
    required this.ai,
    this.drawn = false,
    this.emblem = false,
    this.caption,
    this.captionEn,
    this.source,
    this.author,
    this.license,
    this.licenseUrl,
  });

  factory _GuidePhoto.fromJson(Map<String, dynamic> row, ByteData pack) {
    final start = row['offset'] as int;
    final bytes = Uint8List.sublistView(
      pack,
      start,
      start + (row['size'] as int),
    );
    final ai = row['ai'] == true;
    if (bytes.isEmpty) {
      throw const FormatException('guide photo asset');
    }
    if (ai) {
      return _GuidePhoto(
        bytes: bytes,
        ai: true,
        drawn: row['drawn'] == true,
        caption: row['caption'] as String?,
        captionEn: row['captionEn'] as String?,
      );
    }
    final source = row['source'];
    final author = row['author'];
    final license = row['license'];
    final licenseUrl = row['licenseUrl'];
    if (![
      source,
      author,
      license,
      licenseUrl,
    ].every((value) => value is String && value.trim().isNotEmpty)) {
      throw const FormatException('guide photo metadata');
    }
    return _GuidePhoto(
      bytes: bytes,
      ai: false,
      emblem: row['emblem'] == true,
      caption: row['caption'] as String?,
      captionEn: row['captionEn'] as String?,
      source: Uri.parse(source as String),
      author: author as String,
      license: license as String,
      licenseUrl: Uri.parse(licenseUrl as String),
    );
  }

  final Uint8List bytes;

  /// Drawn from exact data by the project's own scripts, not generated.
  final bool ai, drawn, emblem;
  final Uri? source, licenseUrl;
  final String? author, license, caption, captionEn;
}

bool _guideMatches(String slug, String term) =>
    term.isNotEmpty &&
    (_guideIndex[slug]?.names.any(
          (name) => _fold(name).contains(_fold(term)),
        ) ??
        false);

String _guidePath(String slug, {String query = '', bool play = false}) => Uri(
  path: '/varieties/$slug',
  queryParameters: {
    'guide': '1',
    if (query.isNotEmpty) 'find': query,
    if (play) 'play': '1',
  },
).toString();

/// Resolves the first credited guide image as an on-demand collection cover.
/// The same image pack is used by the article, so the shelf does not need a
/// second copy of the image or a separately maintained cover catalogue.
class _GuideCollectionCover extends StatefulWidget {
  const _GuideCollectionCover(this.slug, {required this.fallback});
  final String slug;
  final IconData fallback;

  @override
  State<_GuideCollectionCover> createState() => _GuideCollectionCoverState();
}

class _GuideCollectionCoverState extends State<_GuideCollectionCover> {
  static final _covers = <String, Future<String?>>{};

  Future<String?> _cover(AssetBundle bundle) =>
      _covers.putIfAbsent(widget.slug, () async {
        try {
          final data = jsonDecode(
            await bundle.loadString('assets/quizipedia/guide-photos.json'),
          ) as Map<String, dynamic>;
          final entry = data.entries.firstWhere(
            (row) => row.key.startsWith('${widget.slug}/'),
          );
          final photo = Map<String, dynamic>.from(entry.value as Map);
          final asset = photo['asset'];
          final offset = photo['offset'];
          final size = photo['size'];
          if (asset is! String || offset is! int || size is! int || size <= 0) {
            return null;
          }
          return '$asset#$offset,$size';
        } catch (_) {
          return null;
        }
      });

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    future: _cover(DefaultAssetBundle.of(context)),
    builder: (context, snapshot) {
      if (snapshot.data case final cover?) return _PackedPhoto(cover);
      return Center(child: Icon(widget.fallback, size: 44));
    },
  );
}

class _GuideButton extends StatelessWidget {
  const _GuideButton(this.item, this.term, this.ru);
  final _VarietyItem item;
  final String term;
  final bool ru;
  @override
  Widget build(BuildContext context) {
    final index = _guideIndex[item.slug];
    if (index == null) return const SizedBox.shrink();
    final match = _guideMatches(item.slug, term);
    final n = index.names.length ~/ 2;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: SizedBox(
        width: double.infinity,
        child: TextButton.icon(
          key: Key('guide-open-${item.slug}'),
          style: TextButton.styleFrom(
            alignment: AlignmentDirectional.centerStart,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer
                .withValues(alpha: .32),
          ),
          onPressed: () =>
              context.push(_guidePath(item.slug, query: match ? term : '')),
          icon: const Icon(Icons.auto_stories_outlined, size: 19),
          label: Row(
            children: [
              Expanded(
                child: Text(
                  match
                      ? (ru ? 'Найдено в справочнике' : 'Found in the guide'.tr)
                      : (ru
                            ? 'Ещё в справочнике · $n'
                            : uiText('More in the guide · {0}', [n])),
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuidePage extends StatefulWidget {
  const _GuidePage({
    super.key,
    required this.item,
    required this.initialQuery,
    required this.play,
  });
  final _VarietyItem item;
  final String initialQuery;
  final bool play;
  @override
  State<_GuidePage> createState() => _GuidePageState();
}

class _GuidePageState extends State<_GuidePage> {
  late final query = TextEditingController(text: widget.initialQuery);
  bool grid = true;
  late bool playing = widget.play;
  late Future<List<_GuideEntry>> cards;
  List<_Specimen> _original = [];
  bool? previousRu;
  AssetBundle? lastBundle;
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final bundle = DefaultAssetBundle.of(context);
    if (ru != previousRu || bundle != lastBundle) {
      lastBundle = bundle;
      previousRu = ru;
      cards = _load(bundle, ru);
    }
  }

  Future<List<_GuideEntry>> _load(AssetBundle bundle, bool ru) async {
    final index = _guideIndex[widget.item.slug]!;
    final loaded = await Future.wait([
      bundle.loadString('assets/quizipedia/guide-${index.file}.json'),
      _loadPhotos(bundle),
      _loadCopy(bundle),
    ]);
    final data = jsonDecode(loaded.first as String) as Map<String, dynamic>;
    final copy = loaded[2] as Map<String, dynamic>;
    final photos = loaded[1] as Map<String, _GuidePhoto>;
    final original = widget.item.guideOnly
        ? <_Specimen>[]
        : await _loadCards(bundle, widget.item, ru);
    if (bundle == lastBundle && previousRu == ru) _original = original;
    final rows = (data[widget.item.slug] as List).cast<Map<String, dynamic>>();
    return rows
        .map(
          (r) => _GuideEntry(
            r,
            ru,
            photos['${widget.item.slug}/${r['en']}'],
            copy['${widget.item.slug}/${r['en']}'] as List?,
          ),
        )
        .toList();
  }

  Future<Map<String, _GuidePhoto>> _loadPhotos(AssetBundle bundle) async {
    try {
      final raw = jsonDecode(
        await bundle.loadString('assets/quizipedia/guide-photos.json'),
      ) as Map<String, dynamic>;
      final photos = <String, _GuidePhoto>{};
      // New media ships separately, so Light can reuse older downloaded packs.
      final slug = widget.item.slug;
      const dir = 'assets/quizipedia/guide-photos';
      final packs = <String, Future<ByteData>>{};
      final rows = raw.entries.where((row) => row.key.startsWith('$slug/'));
      await Future.wait(
        rows.map((entry) async {
          try {
            final row = Map<String, dynamic>.from(entry.value as Map);
            final path = row['asset'] as String? ?? '$dir/$slug.bin';
            if (path != '$dir/$slug.bin' &&
                !RegExp(r'^assets/quizipedia/guide-photos/add-[0-9]+\.bin$')
                    .hasMatch(path)) {
              return;
            }
            final pack = await packs.putIfAbsent(path, () => bundle.load(path));
            photos[entry.key] = _GuidePhoto.fromJson(row, pack);
          } catch (_) {
            // Other packs and articles remain available offline.
          }
        }),
      );
      return photos;
    } catch (_) {
      return const {};
    }
  }

  void back() {
    if (playing && !widget.play) {
      setState(() => playing = false);
      return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(
        widget.item.guideOnly ? '/varieties' : '/varieties/${widget.item.slug}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ru = previousRu!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: back),
        title: Text(
          widget.item.label(ru),
          style: theme.textTheme.titleMedium,
          maxLines: 2,
        ),
        actions: [const _VarietyFeedback()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: grid && !playing ? 1600 : 840,
            ),
            child: FutureBuilder<List<_GuideEntry>>(
              future: cards,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: TextButton.icon(
                      icon: const Icon(Icons.refresh),
                      onPressed: () =>
                          setState(() => cards = _load(lastBundle!, ru)),
                      label: Text(ru ? 'Загрузить ещё раз' : 'Retry'.tr),
                    ),
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final entries = snapshot.requireData;
                if (playing) {
                  return _GuidePractice(
                    key: ValueKey(ru),
                    entries: entries,
                    options: [for (final card in _original) card.entry.name],
                    ru: ru,
                    done: () => setState(() => playing = false),
                  );
                }
                final visible = entries
                    .where((e) => e.matches(query.text))
                    .toList();
                final term = _fold(query.text.trim());
                final original = _original
                    .where(
                      (card) =>
                          term.isEmpty ||
                          _fold(
                            '${card.entry.name} ${_cardCopy[card.entry]?.join(' ') ?? ''} ${card.entry.fact} ${card.where} ${card.note}',
                          ).contains(term),
                    )
                    .toList();
                return Column(
                  children: [
                    if (widget.item.slug == 'mushrooms')
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                        child: Text(
                          ru
                              ? 'По фото нельзя определить, безопасно ли есть гриб. Покажите находку специалисту.'
                              : 'A photo cannot tell you if a mushroom is safe to eat. Have an expert identify it.'
                                    .tr,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              ru
                                  ? 'Всего · ${visible.length + original.length}'
                                  : uiText('Total · {0}', [
                                      visible.length + original.length,
                                    ]),
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                          IconButton(
                            key: const Key('guide-layout'),
                            tooltip: grid
                                ? (ru ? 'Лента' : 'List'.tr)
                                : (ru ? 'Плитка' : 'Grid'.tr),
                            onPressed: () => setState(() => grid = !grid),
                            icon: Icon(
                              grid
                                  ? Icons.view_agenda_outlined
                                  : Icons.grid_view_rounded,
                            ),
                          ),
                          FilledButton.tonalIcon(
                            key: const Key('guide-practice'),
                            onPressed: () => setState(() => playing = true),
                            icon: const Icon(Icons.quiz_outlined, size: 18),
                            label: Text(ru ? 'Угадать' : 'Practice'.tr),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                      child: TextField(
                        controller: query,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          isDense: true,
                          filled: true,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          prefixIcon: const Icon(Icons.search),
                          hintText: ru
                              ? 'Поиск по статьям'
                              : 'Search articles'.tr,
                          suffixIcon: query.text.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.close),
                                  onPressed: () => setState(query.clear),
                                ),
                        ),
                      ),
                    ),
                    if (visible.isEmpty && original.isEmpty)
                      Expanded(
                        child: Center(
                          child: Text(ru ? 'Нет совпадений' : 'No matches'.tr),
                        ),
                      )
                    else if (grid)
                      Expanded(
                        child: _GuideTiles(
                          key: ValueKey((query.text, ru)),
                          entries: visible,
                          original: original,
                          item: widget.item,
                          ru: ru,
                        ),
                      )
                    else
                      Expanded(
                        child: Scrollbar(
                          child: ListView.builder(
                            key: ValueKey(query.text),
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 24),
                            itemCount: visible.length + original.length,
                            itemBuilder: (context, index) {
                              if (index < visible.length) {
                                return _GuideArticle(visible[index], ru);
                              }
                              final card = original[index - visible.length];
                              return Card(
                                child: ExpansionTile(
                                  key: PageStorageKey((
                                    widget.item.slug,
                                    card.entry.name,
                                    index,
                                  )),
                                  leading: const Icon(Icons.image_outlined),
                                  title: Text(card.entry.name),
                                  children: [
                                    _SpecimenStory(card, widget.item, ru),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideArticle extends StatelessWidget {
  const _GuideArticle(this.entry, this.ru);
  final _GuideEntry entry;
  final bool ru;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SelectableText(
              entry.title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            if (_fold(entry.other) != _fold(entry.title))
              Text(
                entry.other,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            _OriginLine(entry.copy, ru),
            if (entry.photo case final photo?) ...[
              const SizedBox(height: 12),
              _GuideImage(photo: photo, entry: entry, ru: ru),
            ],
            const SizedBox(height: 10),
            SelectableText(
              entry.article,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                icon: const Icon(Icons.open_in_new, size: 16),
                onPressed: () => launchUrl(entry.url),
                label: Text(
                  '${ru ? 'Источник' : 'Source'.tr} · ${entry.url.host.replaceFirst('www.', '')}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideImage extends StatelessWidget {
  const _GuideImage({
    required this.photo,
    required this.entry,
    required this.ru,
  });
  final _GuidePhoto photo;
  final _GuideEntry entry;
  final bool ru;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: ColoredBox(
            color: photo.emblem
                ? const Color(0xffe9f2fa)
                : colors.surfaceContainerHighest.withValues(alpha: .58),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Image.memory(
                  photo.bytes,
                  fit: BoxFit.contain,
                  semanticLabel: entry.title,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
        if ((ru ? photo.caption : photo.captionEn) case final caption?)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(caption, style: Theme.of(context).textTheme.bodySmall),
          ),
        if (photo.ai)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              photo.drawn
                  ? (ru ? 'Рисунок Квизипедии' : 'Quizipedia drawing'.tr)
                  : (ru ? 'ИИ-иллюстрация' : 'AI illustration'.tr),
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
          )
        else
          Wrap(
            spacing: 2,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.photo_camera_outlined, size: 16),
                onPressed: () => launchUrl(photo.source!),
                label: Text(
                  photo.emblem
                      ? '${ru ? 'Эмблема' : 'Emblem'.tr} · ${photo.author}'
                      : '${ru ? 'Фото' : 'Photo'.tr} · ${photo.author}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.gavel_outlined, size: 16),
                onPressed: () => launchUrl(photo.licenseUrl!),
                label: Text(photo.license!),
              ),
            ],
          ),
      ],
    );
  }
}

class _GuidePractice extends StatefulWidget {
  const _GuidePractice({
    super.key,
    required this.entries,
    required this.options,
    required this.ru,
    required this.done,
  });
  final List<_GuideEntry> entries;
  final List<String> options;
  final bool ru;
  final VoidCallback done;
  @override
  State<_GuidePractice> createState() => _GuidePracticeState();
}

class _GuidePracticeState extends State<_GuidePractice> {
  late final pool = [...widget.entries]..shuffle();
  int step = 0;
  String? pick;
  late final options = List.generate(pool.length, (i) {
    final options = <String>{
      ...widget.options,
      for (final row in pool) row.title,
    };
    final others =
        options.where((v) => _fold(v) != _fold(pool[i].title)).toList()
          ..shuffle();
    return [pool[i].title, ...others.take(5)]..shuffle();
  });
  @override
  Widget build(BuildContext context) {
    final ru = widget.ru;
    final entry = pool[step];
    final colors = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      key: ValueKey((step, pick)),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ru ? 'Угадайте по описанию' : 'Identify by description'.tr,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Text('${step + 1} / ${pool.length}'),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(value: (step + 1) / pool.length),
          const SizedBox(height: 18),
          if (pick == null)
            Text(
              entry.clue,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(height: 1.48),
            )
          else ...[
            Text(
              pick == entry.title
                  ? (ru ? 'Верно!' : 'Correct!'.tr)
                  : (ru
                        ? 'Ответ: ${entry.title}'
                        : uiText('Answer: {0}', [entry.title])),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: step + 1 == pool.length
                  ? widget.done
                  : () => setState(() {
                      step++;
                      pick = null;
                    }),
              child: Text(
                step + 1 == pool.length
                    ? (ru ? 'К статьям' : 'Back to guide'.tr)
                    : (ru ? 'Дальше' : 'Next'.tr),
              ),
            ),
            _GuideArticle(entry, ru),
          ],
          if (pick == null) ...[
            const SizedBox(height: 18),
            for (final v in options[step])
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.onSurface,
                  ),
                  onPressed: () => setState(() => pick = v),
                  child: Text(v, textAlign: TextAlign.center),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _GuideTiles extends StatefulWidget {
  const _GuideTiles({
    super.key,
    required this.entries,
    required this.original,
    required this.item,
    required this.ru,
  });
  final List<_GuideEntry> entries;
  final List<_Specimen> original;
  final _VarietyItem item;
  final bool ru;
  @override
  State<_GuideTiles> createState() => _GuideTilesState();
}

class _GuideTilesState extends State<_GuideTiles> {
  int selected = 0;
  int get count => widget.entries.length + widget.original.length;
  Widget story(int i) => i < widget.entries.length
      ? _GuideArticle(widget.entries[i], widget.ru)
      : _SpecimenStory(
          widget.original[i - widget.entries.length],
          widget.item,
          widget.ru,
        );

  void open(int i, bool wide) {
    setState(() => selected = i);
    if (wide) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: .9,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 32),
          child: story(i),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ru = widget.ru;
    if (count == 1) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: story(0),
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 940;
        final pane = (box.maxWidth * .345).clamp(360.0, 540.0);
        final available = box.maxWidth - (wide ? pane : 0);
        final columns = ((available - 14) / 184).floor().clamp(
          available >= 324 ? 2 : 1,
          6,
        );
        final height =
            ((available - 28) / columns - 10).clamp(124.0, 227.0) +
            32 +
            MediaQuery.textScalerOf(context).scale(106);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: GridView.builder(
                key: const Key('guide-tiles'),
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 12,
                  mainAxisExtent: height,
                ),
                itemCount: count,
                itemBuilder: (ctx, i) {
                  final e = i < widget.entries.length
                      ? widget.entries[i]
                      : null;
                  final old = e == null
                      ? widget.original[i - widget.entries.length]
                      : null;
                  final name = e?.title ?? old!.entry.name;
                  final brief = e == null
                      ? _cardSummary(old!, ru)
                      : (e.copy?[ru ? 0 : 1] as String? ??
                            _briefText(e.article));
                  final photo = e?.photo;
                  // Swords and polearms are too long to crop.
                  final whole =
                      photo != null &&
                      (photo.emblem ||
                          photo.drawn ||
                          widget.item.slug == 'arms');
                  final chosen = selected == i && wide;
                  return Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    color: chosen
                        ? theme.colorScheme.primaryContainer
                        : theme.colorScheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        width: chosen ? 2 : 1,
                        color: chosen
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: InkWell(
                      onTap: () => open(i, wide),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: old != null
                                ? _SpecimenImage(
                                    old.entry,
                                    ru,
                                    widget.item.slug,
                                    small: true,
                                  )
                                : photo == null
                                ? const Icon(Icons.image_outlined)
                                : Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      ColoredBox(
                                        color: photo.emblem
                                            ? Colors.white
                                            : theme
                                                  .colorScheme
                                                  .surfaceContainerHigh,
                                        child: Image.memory(
                                          photo.bytes,
                                          fit: whole
                                              ? BoxFit.contain
                                              : BoxFit.cover,
                                          // Keeps faces in tall portraits.
                                          alignment: Alignment(
                                            0,
                                            whole ? 0 : -0.75,
                                          ),
                                          cacheWidth: 420,
                                          excludeFromSemantics: true,
                                          errorBuilder: (_, _, _) => const Icon(
                                            Icons.broken_image_outlined,
                                          ),
                                        ),
                                      ),
                                      if (photo.ai && !photo.drawn)
                                        Positioned(
                                          right: 7,
                                          bottom: 6,
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: Colors.black87,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 7,
                                                    vertical: 3,
                                                  ),
                                              child: Text(
                                                ru ? 'ИИ' : 'AI'.tr,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                          ),
                          SizedBox(
                            height:
                                24 +
                                MediaQuery.textScalerOf(context).scale(106),
                            child: Padding(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 5),
                                  Flexible(
                                    child: Text(
                                      brief,
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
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
              ),
            ),
            if (wide)
              SizedBox(
                width: pane,
                child: SingleChildScrollView(
                  key: ValueKey(selected),
                  primary: false,
                  padding: const EdgeInsets.only(right: 10, bottom: 32),
                  child: story(selected),
                ),
              ),
          ],
        );
      },
    );
  }
}
