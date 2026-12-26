part of 'picture_quiz.dart';

class _GuidePhoto extends StatelessWidget {
  const _GuidePhoto({
    required this.path,
    required this.caption,
    this.compact = false,
  });
  final bool compact;
  final String path, caption;
  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return Semantics(
      button: true,
      label: caption,
      hint: ru ? 'Увеличить' : 'Enlarge'.tr,
      child: InkWell(
        onTap: () => showDialog<void>(
          context: context,
          useSafeArea: false,
          builder: (ctx) => Dialog.fullscreen(
            backgroundColor: Colors.black,
            child: SafeArea(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  InteractiveViewer(
                    maxScale: 6,
                    child: Image.asset(
                      path,
                      fit: BoxFit.contain,
                      semanticLabel: caption,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: IconButton.filledTonal(
                      tooltip: MaterialLocalizations.of(ctx).closeButtonTooltip,
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerLow,
                child: Image.asset(
                  path,
                  width: double.infinity,
                  height: compact
                      ? 210
                      : (MediaQuery.sizeOf(context).height * .34).clamp(
                          220.0,
                          310.0,
                        ),
                  cacheWidth: 960,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(8),
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: Colors.black54,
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
    );
  }
}

class _LandmarkReader extends StatefulWidget {
  const _LandmarkReader({required this.entries});
  final List<PictureEntry> entries;
  @override
  State<_LandmarkReader> createState() => _LandmarkReaderState();
}

class _LandmarkReaderState extends State<_LandmarkReader> {
  int index = 0;
  late final Future<Map> stories = DefaultAssetBundle.of(context)
      .loadString('assets/quizipedia/landmark_stories.json')
      .then((s) => jsonDecode(s) as Map);

  Future<void> pick() async {
    var query = '';
    final chosen = await showDialog<int>(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.all(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 580, maxHeight: 680),
          child: StatefulBuilder(
            builder: (context, update) {
              final matches = widget.entries.indexed
                  .where(
                    (row) => ('${row.$2.name} ${row.$2.locationLabel}')
                        .toLowerCase()
                        .replaceAll('ё', 'е')
                        .contains(query),
                  )
                  .toList();
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 4, 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: localText(
                                context,
                                'Место, город или страна',
                                'Place, city or country',
                              ),
                              prefixIcon: Icon(Icons.search),
                            ),
                            onChanged: (s) => update(
                              () => query = s.toLowerCase().trim().replaceAll(
                                'ё',
                                'е',
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: localText(context, 'Закрыть', 'Close'),
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: matches.isEmpty
                        ? Center(
                            child: Text(
                              localText(
                                context,
                                'Мест не найдено',
                                'No places found',
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: matches.length,
                            itemBuilder: (context, i) {
                              final (number, entry) = matches[i];
                              return ListTile(
                                selected: number == index,
                                leading: ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: Image.asset(
                                    entry.asset!,
                                    width: 62,
                                    height: 50,
                                    fit: BoxFit.contain,
                                    cacheWidth: 176,
                                  ),
                                ),
                                title: Text(entry.name),
                                subtitle: entry.locationLabel.isEmpty
                                    ? null
                                    : Text(entry.locationLabel),
                                onTap: () => Navigator.pop(ctx, number),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
    if (mounted && chosen != null) setState(() => index = chosen);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.entries.length;
    final e = widget.entries[index];
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: localText(
                    context,
                    'Предыдущее место',
                    'Previous place',
                  ),
                  onPressed: index > 0 ? () => setState(() => index--) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: pick,
                    icon: const Icon(Icons.list_alt_rounded, size: 19),
                    label: Text(
                      '${localText(context, 'Все места', 'All places')}  ·  ${index + 1} / $total',
                    ),
                  ),
                ),
                IconButton(
                  tooltip: localText(context, 'Следующее место', 'Next place'),
                  onPressed: index + 1 < total
                      ? () => setState(() => index++)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Expanded(
              child: FutureBuilder<Map>(
                future: stories,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done)
                    return const Center(child: LinearProgressIndicator());
                  final record = snapshot.data?[e.asset] as Map?;
                  final photo = record?['image'] as Map?;
                  final paragraphs =
                      (record?[ru ? 'text' : 'text_en'] as List?)
                          ?.cast<String>() ??
                      [e.fact];
                  Widget block(String path, String caption, String paragraph) {
                    final picture = _GuidePhoto(path: path, caption: caption);
                    final prose = Text(
                      paragraph,
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                    );
                    return LayoutBuilder(
                      builder: (ctx, box) {
                        final image = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            picture,
                            if (path != e.asset)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                  caption,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                          ],
                        );
                        if (box.maxWidth >= 680)
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: image),
                              const SizedBox(width: 22),
                              Expanded(child: prose),
                            ],
                          );
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [image, const SizedBox(height: 12), prose],
                        );
                      },
                    );
                  }

                  return ListView(
                    key: ValueKey(e.asset),
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 46),
                    children: [
                      Text(
                        e.name,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        e.locationLabel.isEmpty
                            ? (record?[ru ? 'location' : 'location_en'] ?? '')
                            : e.locationLabel,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      block(e.asset!, e.name, paragraphs.first),
                      const SizedBox(height: 20),
                      if (photo != null)
                        block(
                          photo['path'],
                          photo[ru ? 'caption' : 'caption_en'],
                          paragraphs.skip(1).join('\n\n'),
                        )
                      else
                        for (final paragraph in paragraphs.skip(1))
                          Text(
                            paragraph,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              height: 1.55,
                            ),
                          ),
                      const Divider(height: 32),
                      for (final (label, url) in [
                        (
                          localText(
                            context,
                            'Подробнее о месте',
                            'More about the place',
                          ),
                          e.factSource,
                        ),
                        (e.credit, e.source),
                        if (photo != null)
                          (
                            '${photo["credit"]} · ${photo["license"]} · ${localText(context, 'уменьшено', 'scaled down')}',
                            photo['source'] as String,
                          ),
                        if (photo != null &&
                            (photo['licenseUrl'] as String).isNotEmpty)
                          (
                            localText(
                              context,
                              'Лицензия иллюстрации',
                              'Illustration license',
                            ),
                            photo['licenseUrl'] as String,
                          ),
                      ])
                        if (url.startsWith('https://'))
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton.icon(
                              onPressed: () => launchUrl(Uri.parse(url)),
                              icon: const Icon(Icons.open_in_new, size: 16),
                              label: Text(label),
                            ),
                          ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
