part of 'main.dart';

const _titlesEn = {
  'pizza': 'Pizza around the world',
  'pastadishes': 'Pasta dishes',
  'peppers': 'Sweet and hot peppers',
  'steaks': 'Beef steaks',
  'beef': 'Cuts of beef',
  'pork': 'Cuts of pork',
  'sauces': 'French sauces',
  'extra': 'More French sauces',
  'shawarma': 'Shawarma and related dishes',
  'sausage': 'Sausage varieties',
  'ham': 'Hams of the world',
  'cuts': 'Meat cuts',
  'cured': 'Cured and smoked meats',
  'beer': 'Beer styles',
  'cider': 'Cider brands',
  'wine': 'Wine styles and regions',
  'grapes': 'Wine grapes',
  'pilaf': 'Pilaf traditions',
  'delicacies': 'Delicacies',
  'greens': 'Cabbages and salad greens',
  'whisky': 'Whisky styles',
  'cheese': 'Cheeses of the world',
  'fermented': 'Fermented foods and drinks',
  'soups': 'Soups of the world',
  'rice': 'Rice dishes',
  'spirits': 'Alcoholic beverage brands',
  'aquarium': 'Aquarium fish',
  'insects': 'Insects',
  'marine': 'Marine fish',
  'freshwater': 'Freshwater fish',
  'flowers': 'Rare blooms',
  'conifers': 'Conifers',
  'cakes': 'Cakes',
  'pastries': 'Pastries',
  'hair': 'Hairstyles',
  'burgers': 'Burgers',
  'sandwiches': 'Sandwiches',
  'drinks': 'Alcoholic drinks',
  'weather': 'Weather',
  'fruit': 'Fruit',
  'berries': 'Berries',
  'orchids': 'Orchids',
  'coins': 'Coins and medals',
  'amulets': 'Amulets and charms',
  'books': 'Manuscripts and books',
  'egypt': 'Life in Ancient Egypt',
  'rulers': 'Kings and emperors',
  'beasts': 'Animals in art',
  'photohist': 'Early photography',
  'gardens': 'Gardens and fountains',
  'circus': 'Circus and fairground',
  'netsuke': 'Tsuba, inro and netsuke',
  'scent': 'Scent bottles and snuffboxes',
  'lamps': 'Lamps and candlesticks',
  'stage': 'Stage sets and costumes',
  'clocks': 'Clocks and sundials',
  'armor': 'Armor and helmets',
  'playcards': 'Playing cards',
  'fans': 'Hand fans',
  'wallpapers': 'Historic wallpapers',
  'morris': 'William Morris and Arts and Crafts',
  'carpets': 'Carpets, quilts and tapestries',
  'locks': 'Locks, keys and caskets',
  'vases': 'Vases and vessels',
  'masks': 'Masks of the world',
  'headfoot': 'Hats and shoes',
  'teaware': 'Tea and coffee ware',
  'tiles': 'Tiles and roof ornaments',
  'stainedglass': 'Stained glass',
  'rareinstruments': 'Rare musical instruments',
  'knotart': 'Knots in art',
  'travelart': 'Painters on the road',
  'pastimes': 'Pastimes of the past',
  'jewels': 'Jewellery and trinkets',
  'prints': 'Prints by great masters',
  'mail': 'Post and stamps',
  'eastpaint': 'Painting of the East',
  'furniture': 'Furniture, lamps and clocks',
  'fabrics': 'Textiles, lace and embroidery',
  'orient': 'Treasures of the East',
  'knives': 'Knives',
  'luxuries': 'Things of high society',
  'reef': 'Corals, urchins and sea stars',
  'skulls': 'Animal skulls',
  'curios': 'Objects with a story',
  'fossils': 'Fossils',
  'rocks': 'Rocks',
  'artists': 'Artists',
  'arms': 'Arms and armour',
  'masterworks': 'Books, plays and operas',
  'aristocracy': 'Aristocracy and high society',
  'kitchenware': 'Kitchenware',
  'orders': 'Knightly and secret orders',
  'architecture': 'Architecture',
  'colors': 'Colours and shades',
  'wonders': 'Wonders of nature',
  'crafts': 'Crafts and handiwork',
  'toys': 'Toys of the world',
  'cacti': 'Cacti and succulents',
  'chords': 'Chords and harmony',
  'verse': 'Verse and rhyme',
  'orbits': 'Celestial mechanics',
  'atoms': 'Atoms and crystals',
  'numerals': 'Numerals of the world',
  'graphs': 'Graphs and networks',
  'waves': 'Waves and oscillations',
  'optics': 'Light and optics',
  'mechanisms': 'Mechanisms and machines',
  'fractals': 'Fractals and chaos',
  'surfaces': 'Surfaces and solids',
  'automata': 'Game of Life and automata',
  'heraldry': 'Heraldry',
  'rhythms': 'Rhythms of the world',
  'scales': 'Scales and modes',
  'arches': 'Arches and roofs',
  'projections': 'Map projections',
  'tilings': 'Tilings',
  'circuits': 'Circuit symbols',
  'hieroglyphs': 'Egyptian hieroglyphs',
  'molecules': 'Molecules',
  'solids': 'Solids and surfaces',
  'curves': 'Curves and fractals',
  'illusions': 'Optical illusions',
  'chess': 'Chess openings',
  'notation': 'Musical notation',
  'reptiles': 'Reptiles and amphibians',
  'shells': 'Shells and molluscs',
  'trees': 'Trees',
  'butterflies': 'Butterflies and moths',
  'mountains': 'Mountains and volcanoes',
  'galaxies': 'Galaxies and nebulae',
  'castles': 'Castles and palaces',
  'dances': 'Dances',
  'knots': 'Knots',
  'patterns': 'Patterns and ornament',
  'scientists': 'Scientists',
  'composers': 'Composers',
  'writers': 'Writers and poets',
  'explorers': 'Explorers',
  'bridges': 'Bridges',
  'clothing': 'Traditional clothing',
  'sculptures': 'Sculptures and monuments',
  'myths': 'Mythical creatures',
  'sports': 'Sports',
  'inventions': 'Inventions',
  'trains': 'Trains and railways',
  'devices': 'Scientific instruments',
  'paintings': 'Famous paintings',
  'writing': 'Writing systems',
  'solar': 'Solar System',
  'aircraft': 'Aircraft',
  'ships': 'Ships and boats',
  'tools': 'Hand tools',
  'minerals': 'Minerals and gemstones',
  'dinosaurs': 'Dinosaurs and prehistoric animals',
  'spacecraft': 'Spacecraft',
  'instruments': 'Musical instruments',
  'games': 'Board games',
  'mushrooms': 'Mushrooms',
  'herbs': 'Culinary herbs',
  'nuts': 'Nuts',
  'vegetables': 'Vegetables',
  'apples': 'Apple varieties',
  'branding': 'Brands',
  'mixes': 'Cocktail ingredients',
  'beverages': 'Non-alcoholic drinks',
  'mocktails': 'Alcohol-free cocktails',
  'pasta': 'Pasta shapes',
  'dumplings': 'Dumplings',
  'bread': 'Bread and flatbreads',
  'salads': 'Salads',
  'worldDishes': 'World dishes',
  'cocktails': 'Cocktails',
  'cats': 'Cat breeds',
  'dogs': 'Dog breeds',
  'birds': 'Birds',
  'animals': 'Animals',
  'rareAnimals': 'Rare animals',
  'plants': 'Plants',
  'rarePlants': 'Rare plants',
  'cars': 'Car makes',
  'landmarks': 'Landmarks',
  'flags': 'Flags',
};

typedef _Specimen = ({
  PictureEntry entry,
  String where,
  String note,
  String? article,
});

List<_Specimen> _nativeCards(String kind, bool ru) {
  final items = _visualSets[kind]!;
  return List.generate(items.length, (i) {
    final row = items[i];
    final asset =
        _visualImages[kind]?[i] ??
        'assets/quizipedia/variety-$kind-${(i + 1).toString().padLeft(2, '0')}.webp';
    final credit = _natureCredits[asset];
    final more =
        _expandedCredits[asset] ??
        _verifiedCredits[asset] ??
        _moreCredits[asset] ??
        _newCredits[asset] ??
        _meatCredits[asset];
    final info = _assetNotes[asset] ?? _notes[row.$1];
    return (
      entry: PictureEntry(
        name: ru ? row.$1 : row.$2.tr,
        asset: asset,
        fact: ru ? row.$3 : _expandedEnglish[asset] ?? '',
        credit: asset.startsWith('assets/quizipedia/var-pack-25.bin#')
            ? (ru ? 'Иллюстрация · ИИ' : 'AI illustration'.tr)
            : credit?.$2 ?? more?.$2 ?? '',
        source: credit?.$1 ?? more?.$1 ?? '',
        licenseUrl: more?.$4 ?? '',
        factSource:
            _moreCredits[_originalAsset[asset]]?.$3 ??
            _verifiedSource[asset] ??
            credit?.$3 ??
            more?.$3 ??
            '',
      ),
      where: ru ? info?.$1 ?? '' : '',
      note: ru ? info?.$2 ?? '' : '',
      article: _articleIds[asset],
    );
  });
}

final _readingNotes = Expando<Map<String, dynamic>>();

Future<Map<String, dynamic>> _readMore(AssetBundle bundle) async {
  try {
    final data = await bundle.load('assets/quizipedia/collection-reading.json');
    final notes = jsonDecode(
      utf8.decode(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      ),
    ) as Map<String, dynamic>;
    _readingNotes[bundle] = notes;
    return notes;
  } catch (error) {
    _readingNotes[bundle] = null;
    debugPrint('Collection articles unavailable: $error');
    return {};
  }
}

Future<List<_Specimen>> _loadCards(
  AssetBundle bundle,
  _VarietyItem item,
  bool ru,
) async {
  final cards = await _baseCards(bundle, item, ru);
  final copy = await _loadCopy(bundle);
  for (final card in cards) {
    final row = copy['${item.slug}/${card.entry.name}'];
    if (row is List) _cardCopy[card.entry] = row;
  }
  final notes = _readingNotes[bundle] ?? await _readMore(bundle);
  return cards.map((card) {
    final key = card.entry.asset ?? 'flags/${card.entry.name}';
    final row = notes[_originalAsset[key] ?? key] as List?;
    if (row == null) return card;
    final extra = row[ru ? 0 : 1] as String;
    if (extra.isEmpty) return card;
    return (
      entry: card.entry,
      where: card.where,
      note: [if (ru && card.note.isNotEmpty) card.note, extra].join('\n\n'),
      article: card.article,
    );
  }).toList();
}

bool _showCollectionFact(String fact, bool ru) =>
    fact.isNotEmpty && (ru || !RegExp('[А-Яа-яЁё]').hasMatch(fact));

@visibleForTesting
Future<Map<String, List<String>>> collectionNames(
  AssetBundle bundle,
  bool ru,
) async => {
  for (final item in _varietyItems)
    item.slug: [
      for (final row in await _baseCards(bundle, item, ru)) row.entry.name,
    ],
};

@visibleForTesting
Future<Map<String, List<String>>> collectionDescriptions(
  AssetBundle bundle,
  bool ru,
) async {
  final out = <String, List<String>>{};
  for (final item in _varietyItems) {
    final rows = await _loadCards(bundle, item, ru);
    out[item.slug] = [
      for (final row in rows)
        [
          if (_showCollectionFact(row.entry.fact, ru)) row.entry.fact,
          if (row.where != row.entry.fact) row.where,
          row.note,
        ].join(' ').trim(),
    ];
  }
  return out;
}

Future<List<_Specimen>> _baseCards(
  AssetBundle bundle,
  _VarietyItem item,
  bool ru,
) async {
  if (item.guideOnly) {
    final index = _guideIndex[item.slug]!;
    final data = jsonDecode(
      await bundle.loadString('assets/quizipedia/guide-${index.file}.json'),
    ) as Map<String, dynamic>;
    return [
      for (final row in (data[item.slug] as List).cast<Map<String, dynamic>>())
        (
          entry: PictureEntry(
            name: row[ru ? 'ru' : 'en'] as String,
            fact: row[ru ? 'text' : 'english'] as String,
            factSource: row['source'] as String,
          ),
          where: '',
          note: '',
          article: null,
        ),
    ];
  }
  if (item.sources case final sources?) {
    final cards = <_Specimen>[];
    for (final slug in sources) {
      final source = _varietyItems.firstWhere(
        (candidate) => candidate.slug == slug,
      );
      cards.addAll(await _baseCards(bundle, source, ru));
    }
    final seen = <String>{};
    return cards
        .where((card) => seen.add(card.entry.asset ?? card.entry.name))
        .toList();
  }
  if (item.kind case final kind?) {
    return _nativeCards(kind, ru);
  }
  final rows = await PictureQuizPage.collectionEntries(bundle, item.id, ru);
  final details = <String, List<String>>{};
  for (final e in rows) {
    if (e.parentKey case final id?) (details[id] ??= []).add(e.fact);
  }
  return [
    for (final e in rows.where(
      (v) =>
          v.parentKey == null &&
          (item.slug != 'cars' || _hasMark(v.asset)) &&
          // These places already have a guide card in the same collection.
          !(v.asset ?? '').startsWith('assets/quizipedia/landmark-') &&
          !_excludedAssets.contains('${item.slug}|${v.asset}'),
    ))
      (
        entry: e,
        where: ru
            ? [_assetNotes[e.asset]?.$1, _notes[e.name]?.$1, e.locationLabel]
                  .whereType<String>()
                  .firstWhere((s) => s.isNotEmpty, orElse: () => '')
            : e.locationLabel,
        note: {
          if (ru) _assetNotes[e.asset]?.$2 ?? _notes[e.name]?.$2 ?? '',
          if (!ru || (_assetNotes[e.asset] == null && _notes[e.name] == null))
            ...?(details[e.questionKey]?.take(2)),
        }.where((s) => s.isNotEmpty && s != e.fact).join('\n\n'),
        article: _articleIds[e.asset],
      ),
  ];
}

class _VarietyReader extends StatefulWidget {
  const _VarietyReader({
    required this.item,
    this.start,
    this.playing = false,
    this.continent = '',
    this.initialQuery = '',
  });
  final _VarietyItem item;
  final int? start;
  final bool playing;
  final String continent;
  final String initialQuery;
  @override
  State<_VarietyReader> createState() => _VarietyReaderState();
}

class _VarietyReaderState extends State<_VarietyReader> {
  bool grid = true;
  late String continent = widget.continent;
  final pager = GlobalKey<_CardPagerState>();
  late final active = ValueNotifier(widget.start ?? -1);
  List<_Specimen> filtered(List<_Specimen> rows) {
    final q = _fold(query.text);
    return rows
        .where(
          (c) =>
              (continent.isEmpty || _continent(c.entry) == continent) &&
              (group.isEmpty ||
                  _collectionGroup(widget.item.slug, c.entry.name) == group) &&
              (q.isEmpty ||
                  _fold(
                    "${c.entry.name} ${_cardCopy[c.entry]?.join(' ') ?? ''} ${c.entry.fact} ${c.where} ${c.note} ${_recognitionHint(c.entry, language!) ?? ''}",
                  ).contains(q)),
        )
        .toList();
  }

  void open(int i) {
    FocusScope.of(context).unfocus();
    if (pager.currentState case final state?) {
      state.controller.jumpToPage(i);
      return;
    }
    if (widget.start == null && (context.size?.width ?? 0) >= 890) {
      setState(() => sideIndex = i);
      select(i);
      return;
    }
    final q = _fold(query.text);
    context.push(
      Uri(
        path: '/varieties/${widget.item.slug}/card/$i',
        queryParameters: {
          if (q.isNotEmpty) 'q': q,
          if (continent.isNotEmpty) 'continent': continent,
        },
      ).toString(),
    );
  }

  int feedStart = 0;
  int? sideIndex;
  String group = '';
  int columns = 1;
  double rowStride = 1;

  void reveal(int i, List<int> indices) {
    FocusScope.of(context).unfocus();
    if (pager.currentState case final state?) {
      state.controller.jumpToPage(i);
      return;
    }
    select(i);
    final position = indices.indexOf(i);
    if (!grid || position < 0) {
      if (scroll.hasClients) scroll.jumpTo(0);
      setState(() {
        grid = false;
        feedStart = i;
      });
    } else if (scroll.hasClients) {
      final offset = (position ~/ columns) * rowStride;
      scroll.jumpTo(min(offset, scroll.position.maxScrollExtent));
      setState(() {});
    }
  }

  Widget contents(
    List<_Specimen> cards,
    List<int> indices,
    VoidCallback close,
  ) => ValueListenableBuilder<int>(
    valueListenable: active,
    builder: (context, index, _) => ListView.builder(
      controller: toc,
      itemExtent: 56,
      key: ValueKey((widget.item.slug, continent, query.text)),
      padding: const EdgeInsets.only(bottom: 84),
      itemCount: cards.length,
      itemBuilder: (context, i) => ListTile(
        dense: true,
        selected: i == index,
        selectedTileColor: Theme.of(context).colorScheme.primaryContainer
            .withValues(alpha: .38),
        title: Text(
          '${i + 1}. ${cards[i].entry.name}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        onTap: () {
          close();
          reveal(i, indices);
        },
      ),
    ),
  );
  late final query = TextEditingController(text: widget.initialQuery);
  final scroll = ScrollController(keepScrollOffset: false);
  late final toc = ScrollController(
    initialScrollOffset: max(0, (widget.start ?? 0) - 2) * 56.0,
  );
  void select(int i) {
    active.value = i;
    if (toc.hasClients) {
      final pos = toc.position;
      final offset = i * 56.0;
      if (offset < pos.pixels ||
          offset + 56 > pos.pixels + pos.viewportDimension) {
        toc.jumpTo((offset - 112).clamp(0.0, pos.maxScrollExtent));
      }
    }
  }

  late Future<List<_Specimen>> future;
  bool? language;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    if (language != ru) {
      language = ru;
      future = _loadCards(DefaultAssetBundle.of(context), widget.item, ru).then(
        (rows) {
          if (widget.item.slug == 'flags')
            rows.sort((a, b) {
              final c = _continent(a.entry).compareTo(_continent(b.entry));
              return c != 0 ? c : a.entry.name.compareTo(b.entry.name);
            });
          return rows;
        },
      );
    }
  }

  @override
  void dispose() {
    toc.dispose();
    active.dispose();
    scroll.dispose();
    query.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(_VarietyReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item != widget.item ||
        oldWidget.initialQuery != widget.initialQuery) {
      query.text = widget.initialQuery;
      if (scroll.hasClients) scroll.jumpTo(0);
      future = _loadCards(
        DefaultAssetBundle.of(context),
        widget.item,
        language!,
      );
    }
  }

  void refresh() {
    feedStart = 0;
    active.value = -1;
    sideIndex = null;
    if (toc.hasClients) toc.jumpTo(0);
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final ru = language!;
    final detail = widget.start != null;
    final t = Theme.of(context);

    if (widget.playing)
      return FutureBuilder<List<_Specimen>>(
        future: future,
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Scaffold(
              appBar: AppBar(),
              body: Center(
                child: snapshot.hasError
                    ? const Icon(Icons.error_outline)
                    : const CircularProgressIndicator(),
              ),
            );
          final pool = filtered(snapshot.requireData)
              .where((c) => item.slug != 'cars' || _quizMark(c.entry.asset))
              .toList();
          if (pool.map((c) => c.entry.name).toSet().length < 2)
            return Scaffold(
              appBar: AppBar(),
              body: Center(
                child: Text(
                  ru ? 'Выберите больше карточек' : 'Select more cards'.tr,
                ),
              ),
            );
          return _CollectionRound(
            item,
            pool,
            ru,
            key: ValueKey((item.slug, ru, continent)),
          );
        },
      );
    return PopScope(
      canPop: sideIndex == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && sideIndex != null) setState(() => sideIndex = null);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: detail
                ? (ru ? 'Все карточки' : 'All cards'.tr)
                : (ru ? 'Подборки' : 'Collections'.tr),
            icon: const BackGlyph(),
            onPressed: () {
              if (sideIndex != null) {
                setState(() => sideIndex = null);
                return;
              }
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(detail ? '/varieties/${item.slug}' : '/varieties');
              }
            },
          ),
          titleSpacing: 4,
          title: Text(
            item.label(ru),
            maxLines: 2,
            style: MediaQuery.sizeOf(context).width < 480
                ? t.textTheme.titleMedium
                : null,
          ),
          actions: [
            TextButton(
              onPressed: () => context.push(
                Uri.parse(item.game)
                    .replace(
                      queryParameters: {
                        'play': '1',
                        if (continent.isNotEmpty) 'continent': continent,
                      },
                    )
                    .toString(),
              ),
              child: Text(ru ? 'Играть' : 'Play'.tr),
            ),
            const _VarietyFeedback(),
          ],
        ),
        body: SafeArea(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: FutureBuilder<List<_Specimen>>(
                  future: future,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: TextButton(
                          onPressed: () => setState(
                            () => future = _loadCards(
                              DefaultAssetBundle.of(context),
                              item,
                              ru,
                            ),
                          ),
                          child: Text(ru ? 'Загрузить ещё раз' : 'Retry'.tr),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final all = snapshot.data!;
                    final q = _fold(query.text);
                    final cards = filtered(all);
                    final groups = _collectionGroups(item.slug, all);
                    final indices = List<int>.generate(cards.length, (i) => i);
                    Widget layout(Widget body) => ContentsLayout(
                      title: ru ? 'Оглавление' : 'Contents'.tr,
                      breakpoint: 890,
                      bottomInset: detail ? 76 : 0,
                      onBack: () {
                        if (sideIndex != null) {
                          setState(() => sideIndex = null);
                          return;
                        }
                        if (context.canPop()) {
                          context.pop();
                        } else {
                          context.go(
                            detail ? '/varieties/${item.slug}' : '/varieties',
                          );
                        }
                      },
                      entries: (close) => contents(cards, indices, close),
                      detailPane: sideIndex == null || detail || cards.isEmpty
                          ? null
                          : Column(
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    key: const Key('close-side-card'),
                                    onPressed: () =>
                                        setState(() => sideIndex = null),
                                    icon: const BackGlyph(),
                                    label: Text(
                                      ru ? 'К оглавлению' : 'Contents'.tr,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: _CardPager(
                                    key: pager,
                                    onSelected: select,
                                    cards: cards,
                                    item: item,
                                    start: sideIndex!.clamp(
                                      0,
                                      cards.length - 1,
                                    ),
                                    ru: ru,
                                  ),
                                ),
                              ],
                            ),
                      body: body,
                    );
                    if (detail && cards.isNotEmpty) {
                      return layout(
                        _CardPager(
                          key: pager,
                          onSelected: select,
                          cards: cards,
                          item: item,
                          start: widget.start!.clamp(0, cards.length - 1),
                          ru: ru,
                        ),
                      );
                    }
                    return layout(
                      Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: grid ? 1400 : 900,
                          ),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  12,
                                  4,
                                  10,
                                  8,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: query,
                                        onChanged: (_) => refresh(),
                                        decoration: InputDecoration(
                                          isDense: true,
                                          filled: true,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                            borderSide: BorderSide.none,
                                          ),
                                          prefixIcon: const Icon(Icons.search),
                                          hintText: ru
                                              ? 'Найти в подборке'
                                              : 'Search cards'.tr,
                                          suffixIcon: q.isEmpty
                                              ? null
                                              : IconButton(
                                                  tooltip: ru
                                                      ? 'Очистить'
                                                      : 'Clear'.tr,
                                                  icon: const Icon(Icons.close),
                                                  onPressed: () {
                                                    query.clear();
                                                    refresh();
                                                  },
                                                ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${cards.length}',
                                      style: t.textTheme.titleSmall,
                                    ),
                                    TextButton.icon(
                                      key: const Key('variety-layout'),
                                      label: Text(
                                        grid
                                            ? (ru ? 'Лента' : 'Feed'.tr)
                                            : (ru ? 'Сетка' : 'Grid'.tr),
                                      ),
                                      onPressed: () {
                                        grid = !grid;
                                        refresh();
                                      },
                                      icon: Icon(
                                        grid
                                            ? Icons.view_agenda_outlined
                                            : Icons.grid_view_rounded,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              _GuideButton(item, q, ru),
                              if (groups.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    0,
                                    12,
                                    8,
                                  ),
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        ChoiceChip(
                                          label: Text(ru ? 'Все' : 'All'.tr),
                                          selected: group.isEmpty,
                                          onSelected: (_) => setState(() {
                                            group = '';
                                            refresh();
                                          }),
                                        ),
                                        for (final value in groups)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              left: 8,
                                            ),
                                            child: ChoiceChip(
                                              label: Text(value),
                                              selected: group == value,
                                              onSelected: (_) => setState(() {
                                                group = value;
                                                refresh();
                                              }),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              if (const {
                                'beef',
                                'pork',
                                'steaks',
                              }.contains(item.slug))
                                FilledButton.tonalIcon(
                                  icon: const Icon(Icons.touch_app_outlined),
                                  label: Text(
                                    ru
                                        ? 'Карта отрубов и тренажёр'
                                        : 'Cut map and trainer'.tr,
                                  ),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) =>
                                          _CutTrainer(kind: item.slug, ru: ru),
                                    ),
                                  ),
                                ),
                              if (_recipeKinds.contains(item.slug))
                                _RecipeButton(item, all, ru),
                              if (item.slug == 'flags')
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  padding: const EdgeInsets.fromLTRB(
                                    12,
                                    0,
                                    12,
                                    8,
                                  ),
                                  child: Row(
                                    children: [
                                      for (final region in {
                                        '',
                                        ...all.map((e) => _continent(e.entry)),
                                      })
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            right: 6,
                                          ),
                                          child: ChoiceChip(
                                            label: Text(
                                              _continentTitle(region, ru),
                                            ),
                                            selected: region == continent,
                                            onSelected: (_) {
                                              continent = region;
                                              refresh();
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              if (indices.isEmpty && cards.isNotEmpty)
                                TextButton(
                                  onPressed: () {
                                    grid = false;
                                    refresh();
                                  },
                                  child: Text(
                                    ru ? 'Открыть статьи' : 'Open articles'.tr,
                                  ),
                                ),
                              if (cards.isEmpty)
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      ru
                                          ? 'Ничего не найдено'
                                          : 'No matches'.tr,
                                    ),
                                  ),
                                )
                              else
                                Expanded(
                                  child: LayoutBuilder(
                                    builder: (context, b) {
                                      Widget tile(BuildContext context, int n) {
                                        final i = indices[n];
                                        final card = cards[i];
                                        return Card(
                                          key: ValueKey('specimen-$i'),
                                          shape: i == active.value
                                              ? RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(14),
                                                  side: BorderSide(
                                                    color:
                                                        t.colorScheme.primary,
                                                    width: 2,
                                                  ),
                                                )
                                              : null,
                                          clipBehavior: Clip.antiAlias,
                                          margin: EdgeInsets.zero,
                                          child: InkWell(
                                            onTap: () => open(i),
                                            child: grid
                                                ? Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .stretch,
                                                    children: [
                                                      Expanded(
                                                        child: _SpecimenImage(
                                                          card.entry,
                                                          ru,
                                                          item.slug,
                                                          small: true,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        height:
                                                            18 +
                                                            MediaQuery.textScalerOf(
                                                              context,
                                                            ).scale(78),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets.fromLTRB(
                                                                10,
                                                                8,
                                                                10,
                                                                8,
                                                              ),
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .stretch,
                                                            children: [
                                                              Text(
                                                                card.entry.name,
                                                                maxLines: 2,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style: t
                                                                    .textTheme
                                                                    .titleSmall,
                                                              ),
                                                              ...[
                                                                const SizedBox(
                                                                  height: 4,
                                                                ),
                                                                Text(
                                                                  _cardSummary(
                                                                    card,
                                                                    ru,
                                                                  ),
                                                                  maxLines: 2,
                                                                  overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                  style: t
                                                                      .textTheme
                                                                      .bodySmall
                                                                      ?.copyWith(
                                                                        color: t
                                                                            .colorScheme
                                                                            .onSurfaceVariant,
                                                                      ),
                                                                ),
                                                              ],
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                : _SpecimenStory(
                                                    card,
                                                    item,
                                                    ru,
                                                  ),
                                          ),
                                        );
                                      }

                                      const pad = EdgeInsets.fromLTRB(
                                        12,
                                        4,
                                        12,
                                        90,
                                      );
                                      if (!grid) {
                                        final first = feedStart.clamp(
                                          0,
                                          cards.length - 1,
                                        );
                                        final anchor = ValueKey((
                                          'feed',
                                          first,
                                        ));
                                        Widget entry(
                                          BuildContext context,
                                          int index,
                                        ) => Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            12,
                                            4,
                                            12,
                                            12,
                                          ),
                                          child: tile(context, index),
                                        );
                                        return CustomScrollView(
                                          key: ValueKey(('feed-view', first)),
                                          controller: scroll,
                                          center: anchor,
                                          slivers: [
                                            if (first > 0)
                                              SliverList.builder(
                                                itemCount: first,
                                                itemBuilder: (ctx, n) =>
                                                    entry(ctx, first - 1 - n),
                                              ),
                                            SliverList.builder(
                                              key: anchor,
                                              itemCount: cards.length - first,
                                              itemBuilder: (ctx, n) =>
                                                  entry(ctx, first + n),
                                            ),
                                            const SliverToBoxAdapter(
                                              child: SizedBox(height: 90),
                                            ),
                                          ],
                                        );
                                      }
                                      final cols = ((b.maxWidth - 12) / 168)
                                          .floor()
                                          .clamp(b.maxWidth >= 335 ? 2 : 1, 6);
                                      columns = cols;
                                      final extent =
                                          min(
                                            236.0,
                                            (b.maxWidth - 12) / cols - 12,
                                          ) +
                                          18 +
                                          MediaQuery.textScalerOf(context)
                                              .scale(40) +
                                          MediaQuery.textScalerOf(context)
                                              .scale(38) +
                                          4;
                                      rowStride = extent + 12;
                                      return GridView.builder(
                                        controller: scroll,
                                        padding: pad,
                                        itemCount: indices.length,
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: cols,
                                              crossAxisSpacing: 12,
                                              mainAxisSpacing: 12,
                                              mainAxisExtent: extent,
                                            ),
                                        itemBuilder: tile,
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

List<String> _collectionGroups(String kind, List<_Specimen> rows) =>
    {for (final row in rows) _collectionGroup(kind, row.entry.name)}
        .where((value) => value.isNotEmpty)
        .toList()
      ..sort();

String _collectionGroup(String kind, String name) {
  if (kind == 'landmarks') {
    const countries = <String, String>{
      'Колизей': 'Италия',
      'Пизанская башня': 'Италия',
      'Тадж-Махал': 'Индия',
      'Кутб-Минар': 'Индия',
      'Хава-Махал': 'Индия',
      'Пирамида Хеопса': 'Египет',
      'Храмы Абу-Симбела': 'Египет',
      'Эль-Хазне': 'Иордания',
      'Сиднейский оперный театр': 'Австралия',
      'Эйфелева башня': 'Франция',
      'Мон-Сен-Мишель': 'Франция',
      'Опера Гарнье': 'Франция',
      'Статуя Свободы': 'США',
      'Мост «Золотые Ворота»': 'США',
      'Спейс-Нидл': 'США',
      'Дом над водопадом': 'США',
      'Тауэрский мост': 'Великобритания',
      'Биг-Бен и башня Елизаветы': 'Великобритания',
      'Стоунхендж': 'Великобритания',
      'Лондонский Тауэр': 'Великобритания',
      'Афинский Акрополь': 'Греция',
      'Саграда Фамилия': 'Испания',
      'Альгамбра': 'Испания',
      'Сеговийский алькасар': 'Испания',
      'Собор Василия Блаженного': 'Россия',
      'Спас на Крови': 'Россия',
      'Статуя Христа-Искупителя': 'Бразилия',
      'Бранденбургские ворота': 'Германия',
      'Замок Нойшванштайн': 'Германия',
      'Атомиум': 'Бельгия',
      'Круглая башня Рундеторн': 'Дания',
      'Айя-София': 'Турция',
      'Голубая мечеть': 'Турция',
      'Замок Химэдзи': 'Япония',
      'Святилище Ицукусима': 'Япония',
      'Фусими Инари-тайся': 'Япония',
      'Храм Неба': 'Китай',
      'Запретный город': 'Китай',
      'Великая Китайская стена, Бадалин': 'Китай',
      'Мерлайон': 'Сингапур',
      'Ват Арун': 'Таиланд',
      'Ступа Боднатх': 'Непал',
      'Мечеть Кутубия': 'Марокко',
      'Большая мечеть Дженне': 'Мали',
      'Си-Эн Тауэр': 'Канада',
      'Башня Белен': 'Португалия',
      'Дворец Пена': 'Португалия',
      'Мачу-Пикчу': 'Перу',
      'Ангкор-Ват': 'Камбоджа',
      'Боробудур': 'Индонезия',
      'Пирамида Кукулькана': 'Мексика',
      'Моаи Аху-Тонгарики': 'Чили',
      'Невьянская наклонная башня': 'Россия',
      'Скульптуры «Келпи»': 'Великобритания',
      'Дворец Потала': 'Китай',
    };
    return countries[name] ?? 'Другие страны';
  }
  if (kind == 'rarePlants') {
    if (RegExp('Непентес|Саррацения|Дарлингтония|Раффлезия').hasMatch(name)) {
      return 'Хищные и необычные';
    }
    if (RegExp('Орхидея|Ванда|Венерин башмачок|Каттлея|Нефритовая лоза')
        .hasMatch(name)) {
      return 'Орхидеи и лианы';
    }
    if (RegExp(
      'Пихта|Ель|Сосна|Араукария|Кипарис|Секвой|Тайвания|Агатис|Куннингамия|Можжевельник|Австроцедрус|Фицройя|Тетраклинис|Прумнопитис|Глиптостробус|Акмопиле|Метасеквойя',
    ).hasMatch(name)) {
      return 'Деревья и хвойные';
    }
    if (RegExp(
      'Пальма|Пальм|Брахея|Юбея|Гиофорба|Беккариофеникс|Тахина|Равенея|Баобаб|Драцена|Колчанное|Сокотрийская',
    ).hasMatch(name)) {
      return 'Пальмы и суккуленты';
    }
    return 'Цветковые и кустарники';
  }
  return '';
}

class _SpecimenImage extends StatelessWidget {
  const _SpecimenImage(this.entry, this.ru, this.kind, {this.small = false});
  final PictureEntry entry;
  final bool ru, small;
  final String kind;
  @override
  Widget build(BuildContext context) {
    final logo = kind == 'branding' || kind == 'cars';
    final asset = entry.asset;
    return ColoredBox(
      color: logo
          ? Colors.white
          : Theme.of(context).colorScheme.surfaceContainerLow,
      child: Padding(
        padding: EdgeInsets.all(logo ? 12 : 0),
        child: asset != null && asset.isNotEmpty
            ? (kind == 'branding' || (kind == 'cars' && _hasMark(asset)))
                  ? _mark(asset)
                  : small && _birdThumbs.containsKey(asset)
                  ? _PackedPhoto(_birdThumbs[asset]!)
                  : asset.contains('.bin#')
                  ? _PackedPhoto(asset)
                  : Image.asset(
                      asset,
                      excludeFromSemantics: true,
                      fit: BoxFit.contain,
                      cacheWidth: small ? 460 : null,
                      frameBuilder: (_, child, frame, _) =>
                          frame == null ? _waitingImage : child,
                    )
            : PictureQuizPage.collectionImage(entry, ru) ??
                  const Icon(Icons.photo_outlined),
      ),
    );
  }
}

class _SpecimenStory extends StatelessWidget {
  const _SpecimenStory(this.card, this.item, this.ru);
  final _Specimen card;
  final _VarietyItem item;
  final bool ru;
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final e = card.entry;
    final heading = switch (item.slug) {
      'weather' ||
      'marine' ||
      'freshwater' ||
      'insects' ||
      'flowers' ||
      'conifers' ||
      'animals' ||
      'birds' ||
      'rareAnimals' ||
      'rarePlants' ||
      'plants' => 'Где встречается',
      'landmarks' || 'flags' => 'Расположение',
      'hair' => 'Когда выбирают',
      'mixes' ||
      'mocktails' ||
      'beverages' ||
      'cocktails' ||
      'drinks' => 'Как подают',
      'branding' => 'Где можно увидеть',
      'cars' => 'Где используют',
      'cakes' || 'pastries' || 'burgers' || 'sandwiches' => 'Как подают',
      'worldDishes' => 'Откуда блюдо',
      'bread' || 'salads' || 'dumplings' || 'pasta' => 'С чем подают',
      _ => 'Где используют',
    };
    final text = Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            e.name,
            style: t.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          _OriginLine(_cardCopy[e], ru),
          if (_showCollectionFact(e.fact, ru)) ...[
            if (_meatCards.containsKey(item.slug) ||
                const {
                  'beer',
                  'wine',
                  'whisky',
                  'cider',
                  'cheese',
                }.contains(item.slug))
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  ru ? 'Как отличить' : 'How to recognise it'.tr,
                  style: t.textTheme.titleMedium?.copyWith(
                    color: t.colorScheme.primary,
                  ),
                ),
              ),
            const SizedBox(height: 10),
            Text(e.fact, style: t.textTheme.bodyLarge),
          ],
          if (_recipeMethods[e.asset] case final recipe?) ...[
            const SizedBox(height: 16),
            Text(
              ru ? 'Ингредиенты' : 'Ingredients'.tr,
              style: t.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              _ingredientsFor(card, ru).join(' • '),
              style: t.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Text(
              ru ? 'Как готовят' : 'Preparation'.tr,
              style: t.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(ru ? recipe.$1 : recipe.$2.tr, style: t.textTheme.bodyLarge),
          ],
          if (card.where.isNotEmpty && card.where != e.fact) ...[
            const SizedBox(height: 18),
            Text(
              ru ? heading : 'Location',
              style: t.textTheme.titleMedium?.copyWith(
                color: t.colorScheme.primary,
              ),
            ),
            Text(card.where, style: t.textTheme.bodyLarge),
          ],
          if (card.note.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              ru
                  ? (const {
                          'mixes',
                          'beverages',
                          'cocktails',
                        }.contains(item.slug)
                        ? 'О напитке и приготовлении'
                        : const {
                            'sauces',
                            'extra',
                            'pastadishes',
                            'pizza',
                            'shawarma',
                          }.contains(item.slug)
                        ? 'Состав и подача'
                        : 'Подробнее')
                  : 'Details',
              style: t.textTheme.titleMedium?.copyWith(
                color: t.colorScheme.primary,
              ),
            ),
            Text(card.note, style: t.textTheme.bodyLarge),
          ],
          if (_carMarks.containsKey(e.asset))
            TextButton(
              onPressed: () => launchUrl(
                Uri.parse(
                  'https://github.com/filippofilip95/car-logos-dataset',
                ),
              ),
              child: const Text('Car Logos Dataset · MIT'),
            ),
          if (card.article case final id?)
            TextButton.icon(
              onPressed: () => context.push('/study/$id'),
              icon: const Icon(Icons.menu_book_outlined),
              label: Text(ru ? 'Открыть статью' : 'Read more'.tr),
            ),
          if (e.credit.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(e.credit, style: t.textTheme.bodySmall),
            ),
          Wrap(
            children: [
              for (final pair in [
                (e.factSource, ru ? 'Источник' : 'Source'.tr),
                (e.source, ru ? 'Иллюстрация' : 'Image'.tr),
                (e.licenseUrl, ru ? 'Лицензия' : 'Licence'.tr),
                if (const {'beef', 'pork', 'steaks'}.contains(item.slug))
                  (
                    Uri.https('commons.wikimedia.org', '/w/index.php', {
                      'title': 'Special:MediaSearch',
                      'type': 'image',
                      'search': e.name,
                    }).toString(),
                    ru ? 'Другие фото' : 'More photos'.tr,
                  ),
              ])
                if (pair.$1.startsWith('https://') ||
                    pair.$1.startsWith('http://'))
                  TextButton(
                    onPressed: () => launchUrl(Uri.parse(pair.$1)),
                    child: Text(pair.$2),
                  ),
            ],
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, b) {
        final wide = b.maxWidth >= 660;
        final photo = SizedBox(
          width: wide ? b.maxWidth * .45 : b.maxWidth,
          height: min(wide ? 420.0 : 310.0, b.maxWidth * .78),
          child: _SpecimenImage(e, ru, item.slug),
        );
        return wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  photo,
                  Expanded(child: text),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [photo, text],
              );
      },
    );
  }
}

class _CardPager extends StatefulWidget {
  final ValueChanged<int> onSelected;
  const _CardPager({
    super.key,
    required this.cards,
    required this.onSelected,
    required this.start,
    required this.item,
    required this.ru,
  });
  final List<_Specimen> cards;
  final int start;
  final _VarietyItem item;
  final bool ru;
  @override
  State<_CardPager> createState() => _CardPagerState();
}

class _CardPagerState extends State<_CardPager> {
  late int index = widget.start;
  late final controller = PageController(initialPage: index);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void go(int i) => controller.animateToPage(
    i,
    duration: const Duration(milliseconds: 230),
    curve: Curves.easeOut,
  );
  @override
  Widget build(BuildContext context) {
    final ru = widget.ru;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
          if (index > 0) go(index - 1);
        },
        const SingleActivator(LogicalKeyboardKey.arrowRight): () {
          if (index + 1 < widget.cards.length) go(index + 1);
        },
        const SingleActivator(LogicalKeyboardKey.home): () =>
            controller.jumpToPage(0),
        const SingleActivator(LogicalKeyboardKey.end): () =>
            controller.jumpToPage(widget.cards.length - 1),
      },
      child: Focus(
        autofocus: true,
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: controller,
                onPageChanged: (v) {
                  widget.onSelected(v);
                  setState(() => index = v);
                },
                itemCount: widget.cards.length,
                itemBuilder: (_, i) => SingleChildScrollView(
                  key: ValueKey(i),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: _SpecimenStory(widget.cards[i], widget.item, ru),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: ru ? 'Предыдущая карточка' : 'Previous card'.tr,
                  onPressed: index > 0 ? () => go(index - 1) : null,
                  icon: const Icon(Icons.arrow_back),
                ),
                TextButton.icon(
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/varieties/${widget.item.slug}');
                    }
                  },
                  icon: const Icon(Icons.grid_view),
                  label: Text(
                    "${ru ? 'Все' : 'All'.tr} · ${index + 1} / ${widget.cards.length}",
                  ),
                ),
                IconButton(
                  tooltip: ru ? 'Следующая карточка' : 'Next card'.tr,
                  onPressed: index + 1 < widget.cards.length
                      ? () => go(index + 1)
                      : null,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
