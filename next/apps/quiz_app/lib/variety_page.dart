part of 'main.dart';

String _fold(String value) => value.toLowerCase().replaceAll('ё', 'е').trim();

class _VarietyFeedback extends StatelessWidget {
  const _VarietyFeedback();
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: AppLocalizations.of(context)!.feedbackSendFeedback,
    onPressed: () =>
        context.findAncestorStateOfType<_FeedbackOverlayState>()?._open(),
    icon: const Icon(Icons.support_agent),
  );
}

class VarietyPage extends StatefulWidget {
  const VarietyPage({super.key});

  /// False until the covers of the first screen are in memory, so the first
  /// visit shows a loading state instead of empty card frames.
  @visibleForTesting
  static bool coversReady = false;
  @override
  State<VarietyPage> createState() => _VarietyPageState();
}

class _VarietyPageState extends State<VarietyPage> {
  final query = TextEditingController();
  String? section;
  String? focusedSlug;
  final filtersKey = GlobalKey();
  int columns = 1;
  double rowStride = 1;
  final scroll = ScrollController();
  bool _warming = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (VarietyPage.coversReady || _warming) return;
    _warming = true;
    Future.wait<void>([
          for (final item
              in _varietyItems
                  .where((i) => i.section == _varietyItems.first.section)
                  .take(8))
            if (packedCollectionCover(item.id) case final packed?)
              _PackedPhotoState.read(packed).then<void>((_) {}, onError: (_) {})
            else if (!item.guideOnly)
              precacheImage(
                AssetImage(item.cover),
                context,
                onError: (_, _) {},
              ),
        ])
        // A slow network must not hide the page: after the limit the cards
        // show their own placeholders.
        .timeout(const Duration(seconds: 4), onTimeout: () => const [])
        .whenComplete(() {
          VarietyPage.coversReady = true;
          if (mounted) setState(() {});
        });
  }

  @override
  void dispose() {
    query.dispose();
    scroll.dispose();
    super.dispose();
  }

  void change(String? value) {
    setState(() {
      section = value;
      focusedSlug = null;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final sections = <String?>[
      null,
      ..._varietyItems.map((i) => i.section).toSet(),
    ];
    final visible = _varietyItems
        .where(
          (i) =>
              (section == null || section == i.section) &&
              (i.matches(query.text) ||
                  _guideMatches(i.slug, _fold(query.text))),
        )
        .toList();
    final needle = query.text.trim().toLowerCase().replaceAll('ё', 'е');
    if (needle.isNotEmpty) {
      bool titleMatch(_VarietyItem item) =>
          item.label(ru).toLowerCase().replaceAll('ё', 'е').contains(needle);
      final matches = visible.where(titleMatch).toList();
      visible.removeWhere(titleMatch);
      visible.insertAll(0, matches);
    }
    final showHeroes =
        section == null && _profiles.any((p) => p.matches(_heroQuery(needle)));
    final theme = Theme.of(context);
    void back() {
      if (section != null) {
        change(null);
        return;
      }
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/quizipedia');
      }
    }

    Widget index(VoidCallback close) => ListView(
      padding: const EdgeInsets.symmetric(vertical: 6),
      children: [
        if (showHeroes) _heroLink(context, ru, query.text, close: close),
        for (final s in sections) ...[
          ListTile(
            dense: true,
            selected: section == s,
            selectedTileColor: theme.colorScheme.primaryContainer.withValues(
              alpha: .36,
            ),
            leading: Icon(
              s == null
                  ? Icons.grid_view_rounded
                  : _varietyItems.firstWhere((it) => it.section == s).icon,
              size: 20,
            ),
            title: Text(
              _sectionLabel(s, ru),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            trailing: Text(
              _varietyItems
                  .where(
                    (v) =>
                        (s == null || s == v.section) && v.matches(query.text),
                  )
                  .length
                  .toString(),
            ),
            onTap: () {
              change(s);
              close();
            },
          ),
          if (s != null)
            for (final item in _varietyItems.where(
              (v) => v.section == s && v.matches(query.text),
            ))
              ListTile(
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 22,
                  end: 6,
                ),
                dense: true,
                visualDensity: VisualDensity.compact,
                // One fixed box for every kind of cover: a guide cover has
                // no size of its own and would fill the whole leading slot.
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox.square(
                    dimension: 32,
                    child: item.guideOnly
                        ? _GuideCollectionCover(item.slug, fallback: item.icon)
                        : packedCollectionCover(item.id) != null
                        ? _PackedPhoto(packedCollectionCover(item.id)!)
                        : Image.asset(item.cover, cacheWidth: 72),
                  ),
                ),
                title: Text(item.label(ru)),
                onTap: () {
                  close();
                  FocusManager.instance.primaryFocus?.unfocus();
                  change(item.section);
                  setState(() => focusedSlug = item.slug);
                },
              ),
        ],
      ],
    );
    final bar = AppBar(
      leading: IconButton(
        tooltip: ru ? 'На главную' : 'Home'.tr,
        icon: const BackGlyph(),
        onPressed: () => context.go('/quizipedia'),
      ),
      title: Text(ru ? 'Виды и подборки' : 'Collections'.tr),
      actions: [_RecipeMenu(ru), const _VarietyFeedback()],
    );
    if (!VarietyPage.coversReady) {
      return Scaffold(appBar: bar, body: const _QuizLoading());
    }
    return Scaffold(
      appBar: bar,
      body: SafeArea(
        child: ContentsLayout(
          title: ru ? 'Оглавление' : 'Contents'.tr,
          breakpoint: 890,
          onBack: back,
          entries: index,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1310),
              child: LayoutBuilder(
                builder: (context, box) {
                  columns = ((box.maxWidth - 16) / 293).floor().clamp(1, 4);
                  rowStride =
                      155 + MediaQuery.textScalerOf(context).scale(210) + 14;
                  final target = focusedSlug;
                  if (target != null) {
                    final index = visible.indexWhere(
                      (item) => item.slug == target,
                    );
                    if (index >= 0)
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!mounted ||
                            !scroll.hasClients ||
                            focusedSlug != target)
                          return;
                        final header =
                            (filtersKey.currentContext?.size?.height ?? 0) + 20;
                        scroll.jumpTo(
                          min(
                            scroll.position.maxScrollExtent,
                            header + (index ~/ columns) * rowStride,
                          ),
                        );
                        focusedSlug = null;
                      });
                  }
                  final grouped = section == null && needle.isEmpty;
                  List<_VarietyItem> inSection(String? s) => [
                    for (final v in visible)
                      if (s == null || v.section == s) v,
                  ];
                  return CustomScrollView(
                    controller: scroll,
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            key: filtersKey,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextField(
                                key: const Key('varieties-search'),
                                controller: query,
                                onChanged: (_) => change(section),
                                decoration: InputDecoration(
                                  filled: true,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(18),
                                    borderSide: BorderSide.none,
                                  ),
                                  prefixIcon: const Icon(Icons.search),
                                  hintText: ru
                                      ? 'Подборка или название карточки'
                                      : 'Find collections or cards'.tr,
                                  suffixIcon: query.text.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: ru ? 'Очистить' : 'Clear'.tr,
                                          icon: const Icon(Icons.close),
                                          onPressed: () {
                                            query.clear();
                                            change(section);
                                          },
                                        ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final s in sections)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 6,
                                        ),
                                        child: ChoiceChip(
                                          showCheckmark: false,
                                          selected: section == s,
                                          label: Text(
                                            '${_sectionLabel(s, ru)}  ${_varietyItems.where((v) => (s == null || s == v.section) && v.matches(query.text)).length}',
                                          ),
                                          onSelected: (_) => change(s),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (showHeroes)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                            child: Card(
                              child: _heroLink(context, ru, query.text),
                            ),
                          ),
                        ),
                      if (visible.isEmpty && !showHeroes)
                        SliverToBoxAdapter(
                          child: Center(
                            child: TextButton(
                              onPressed: () {
                                query.clear();
                                change(null);
                              },
                              child: Text(
                                ru
                                    ? 'Ничего не найдено · Сбросить фильтры'
                                    : 'No results · Reset filters'.tr,
                              ),
                            ),
                          ),
                        )
                      else ...[
                        // «Все» without a search is split by theme; a search
                        // keeps one grid ordered by relevance.
                        for (final s in grouped ? sections.skip(1) : [section])
                          if (inSection(s) case final items
                              when items.isNotEmpty) ...[
                            if (grouped)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    left: 6,
                                    bottom: 6,
                                  ),
                                  child: Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Semantics(
                                      header: true,
                                      child: TextButton.icon(
                                        key: Key('variety-section-$s'),
                                        onPressed: () => change(s),
                                        icon: Icon(items.first.icon),
                                        label: Text(
                                          '${_sectionLabel(s, ru)}  ${items.length}',
                                          style: theme.textTheme.titleLarge,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                              sliver: SliverGrid.builder(
                                itemCount: items.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      mainAxisSpacing: 14,
                                      crossAxisSpacing: 14,
                                      mainAxisExtent: rowStride - 14,
                                    ),
                                itemBuilder: (_, i) => _VarietyCard(
                                  item: items[i],
                                  query: query.text,
                                ),
                              ),
                            ),
                          ],
                        const SliverToBoxAdapter(child: SizedBox(height: 74)),
                      ],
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

String _sectionLabel(String? s, bool ru) => ru
    ? s ?? 'Все'
    : (const {
                'Еда': 'Food',
                'Напитки': 'Drinks',
                'Мясо': 'Meat',
                'Выпечка и десерты': 'Baking and desserts',
                'Животные': 'Animals',
                'Растения': 'Plants',
                'Путешествия': 'Travel',
                'Техника': 'Technology',
                'Стиль': 'Style',
                'Природа': 'Nature',
                'Культура и досуг': 'Culture and leisure',
                'Искусство': 'Art',
                'История и вещи': 'History and objects',
                'Наука и логика': 'Science and logic',
                'Люди': 'People',
              }[s] ??
              'All')
          .tr;

class _VarietyCard extends StatelessWidget {
  const _VarietyCard({required this.item, required this.query});
  final String query;

  final _VarietyItem item;

  void _open(BuildContext context, {required bool play}) {
    final q = _fold(query);
    if (item.guideOnly) {
      context.push(_guidePath(item.slug, query: q, play: play));
      return;
    }
    if (_guideMatches(item.slug, q) &&
        !_fold(item.label(true)).contains(q) &&
        !_fold(item.label(false)).contains(q)) {
      context.push(_guidePath(item.slug, query: q, play: play));
      return;
    }
    final names = item.searchNames;
    final filtered =
        q.isNotEmpty &&
        !_fold(item.title).contains(q) &&
        names.any((name) => _fold(name).contains(q));
    context.push(
      play
          ? item.game
          : Uri(
              path: '/varieties/${item.slug}',
              queryParameters: filtered ? {'find': q} : null,
            ).toString(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return Card(
      key: Key('variety-${item.slug}'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context, play: false),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ColoredBox(
                color: const Color(0xff12243b),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    item.guideOnly
                        ? _GuideCollectionCover(item.slug, fallback: item.icon)
                        : packedCollectionCover(item.id) != null
                        ? _PackedPhoto(packedCollectionCover(item.id)!)
                        : Image.asset(
                            item.cover,
                            fit: BoxFit.contain,
                            excludeFromSemantics: true,
                            errorBuilder: (_, _, _) => Icon(
                              item.icon,
                              size: 48,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                    const Align(
                      alignment: Alignment.bottomRight,
                      child: Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(
                          Icons.pets_rounded,
                          size: 22,
                          color: Color(0xccd7ecff),
                          semanticLabel: 'Quizipedia cat mark',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [
                      _sectionLabel(item.section, ru),
                      item.countLabel(ru),
                    ].join('  ·  '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.label(ru),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ru
                        ? item.description
                        : 'Browse the gallery or start a quiz'.tr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  _VisitLine(
                    item.kind == null && item.sources == null
                        ? '/play/${item.id}'
                        : '/varieties/${item.slug}',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: Key('variety-${item.slug}-read'),
                          onPressed: () => _open(context, play: false),
                          icon: const Icon(Icons.menu_book_outlined, size: 18),
                          label: FittedBox(
                            child: Text(ru ? 'Смотреть' : 'Browse'.tr),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          key: Key('variety-${item.slug}-train'),
                          onPressed: () => _open(context, play: true),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: FittedBox(
                            child: Text(ru ? 'Играть' : 'Play'.tr),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VarietyItem {
  const _VarietyItem.play({
    required this.id,
    required this.title,
    required this.description,
    required this.section,
    required this.icon,
  }) : kind = null,
       guideOnly = false,
       coverId = null,
       sources = null;

  const _VarietyItem.virtual({
    required this.id,
    required this.title,
    required this.description,
    required this.section,
    required this.icon,
    required this.sources,
    required this.coverId,
  }) : kind = null,
       guideOnly = false;

  const _VarietyItem.practice({
    required this.id,
    required this.kind,
    required this.title,
    required this.description,
    required this.section,
    required this.icon,
    this.coverId,
  }) : sources = null,
       guideOnly = false;

  const _VarietyItem.guide({
    required this.id,
    required this.title,
    required this.description,
    required this.section,
    required this.icon,
  }) : kind = null,
       guideOnly = true,
       coverId = null,
       sources = null;

  final String id;
  final String? kind;
  final String title;
  final String description;
  final String section;
  final IconData icon;
  final String? coverId;
  final List<String>? sources;
  final bool guideOnly;

  String get game =>
      guideOnly ? _guidePath(slug, play: true) : '/varieties/$slug?play=1';
  String label(bool ru) => ru ? title : (_titlesEn[id] ?? title).tr;
  String get slug => kind ?? id;

  String get cover => 'assets/quizipedia/collection-${coverId ?? id}.webp';

  Iterable<String> get searchNames => guideOnly
      ? _guideIndex[slug]?.names ?? const []
      : _pictureNames[id] ??
            _visualSets[slug]?.map((row) => row.$1) ??
            const [];

  String countLabel(bool ru) => sources == null
      ? (guideOnly
                ? (_guideIndex[slug]?.names.length ?? 0) ~/ 2
                : _visualSets[kind]?.length ?? _pictureNames[id]!.length)
            .toString()
      : {for (final slug in sources!) ...?_visualImages[slug]}.length
            .toString();

  bool matches(String value) {
    final query = value.trim().toLowerCase().replaceAll('ё', 'е');
    if (query.isEmpty) return true;
    return '$title ${label(false)} $description $section ${_pictureNames[id]?.join(' ') ?? ''} ${_visualSets[kind]?.map((x) => '${x.$1} ${x.$2}').join(' ') ?? ''}'
        .toLowerCase()
        .replaceAll('ё', 'е')
        .contains(query);
  }
}

const _varietyItems = <_VarietyItem>[
  _VarietyItem.practice(
    id: 'insects',
    kind: 'insects',
    title: "Насекомые",
    description: "От крыльев махаона до надкрылий жука-оленя",
    section: 'Животные',
    icon: Icons.eco_outlined,
  ),
  _VarietyItem.practice(
    id: 'aquarium',
    kind: 'aquarium',
    title: 'Аквариумные рыбки',
    description: 'От стайных неонов до дискусов и астронотусов',
    section: 'Животные',
    icon: Icons.water_outlined,
  ),
  _VarietyItem.practice(
    id: 'marine',
    kind: 'marine',
    title: "Морские рыбы",
    description: "Акулы, скаты и обитатели коралловых рифов",
    section: 'Животные',
    icon: Icons.eco_outlined,
  ),
  _VarietyItem.practice(
    id: 'freshwater',
    kind: 'freshwater',
    title: "Пресноводные рыбы",
    description: "От аквариумных рыб до обитателей Амазонки и Байкала",
    section: 'Животные',
    icon: Icons.eco_outlined,
  ),
  _VarietyItem.practice(
    id: 'conifers',
    kind: 'conifers',
    title: "Хвойные растения",
    description: "Сравните хвою, шишки и форму кроны",
    section: 'Растения',
    icon: Icons.eco_outlined,
  ),
  _VarietyItem.practice(
    id: 'flowers',
    kind: 'flowers',
    title: "Редкие цветковые растения",
    description: "Орхидеи, магнолии и тропические кустарники",
    section: 'Растения',
    icon: Icons.eco_outlined,
  ),

  _VarietyItem.practice(
    id: 'soups',
    kind: 'soups',
    title: 'Супы мира',
    description: 'Бульоны, похлёбки и холодные супы',
    section: 'Еда',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'pilaf',
    kind: 'pilaf',
    title: 'Виды плова',
    description:
        'От ферганского плова до шах-плова. Состав и способы приготовления',
    section: 'Еда',
    icon: Icons.rice_bowl_outlined,
  ),
  _VarietyItem.practice(
    id: 'rice',
    kind: 'rice',
    title: 'Блюда из риса',
    description: 'Паэлья, онигири и другие блюда из риса',
    section: 'Еда',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'pizza',
    kind: 'pizza',
    title: 'Пицца мира',
    description: 'Начинки, региональные стили и родственные лепёшки',
    section: 'Еда',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'pastadishes',
    kind: 'pastadishes',
    title: 'Блюда из пасты',
    description: 'Карбонара, аматричана, лазанья и паста с морепродуктами',
    section: 'Еда',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'peppers',
    kind: 'peppers',
    title: 'Сладкие и острые перцы',
    description: 'От болгарского перца до хабанеро и каролинского жнеца',
    section: 'Еда',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'steaks',
    kind: 'steaks',
    title: 'Виды стейков',
    description: 'Где проходит кость и как устроены волокна у разных стейков',
    section: 'Мясо',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'beef',
    kind: 'beef',
    title: 'Части говядины',
    description: 'Где расположен каждый отруб и какие блюда из него готовят',
    section: 'Мясо',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'pork',
    kind: 'pork',
    title: 'Части свинины',
    description: 'Как отличить корейку от вырезки и что идёт на запекание',
    section: 'Мясо',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'sauces',
    kind: 'sauces',
    title: 'Французские соусы',
    description: 'Пять основных соусов, их производные и холодные заправки. Состав и подача',
    section: 'Еда',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'extra',
    kind: 'extra',
    title: 'Ещё французские соусы',
    description: 'От соуса шорон до карамели. Состав, подача и десертные соусы',
    section: 'Еда',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'shawarma',
    kind: 'shawarma',
    title: 'Шаурма и шаверма',
    description: '12 региональных вариантов и 12 родственных блюд. Мясо, хлеб, начинка и соусы',
    section: 'Еда',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'sausage',
    kind: 'sausage',
    title: 'Виды колбас',
    description:
        'Чем отличаются салями, чоризо, мортаделла и ещё 21 вид колбас',
    section: 'Мясо',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'ham',
    kind: 'ham',
    title: 'Ветчина мира',
    description: 'От испанского хамона до китайской ветчины из Цзиньхуа',
    section: 'Мясо',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'cuts',
    kind: 'cuts',
    title: 'Мясные отрубы',
    description: 'Говядина, свинина, курица и баранина. Как узнать отруб и для каких блюд его выбрать',
    section: 'Мясо',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'cured',
    kind: 'cured',
    title: 'Вяленое и копчёное мясо',
    description: 'Бастурма, пастрами, панчетта и другие мясные деликатесы',
    section: 'Мясо',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'beer',
    kind: 'beer',
    title: 'Стили пива',
    description: 'Как отличить пильзнер от пшеничного пива, а портер от стаута',
    section: 'Напитки',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'wine',
    kind: 'wine',
    title: 'Стили и регионы вина',
    description: 'Игристые, креплёные и десертные вина',
    section: 'Напитки',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'grapes',
    kind: 'grapes',
    title: 'Винные сорта винограда',
    description: 'Белые и красные сорта, грозди и аромат',
    section: 'Напитки',
    icon: Icons.eco,
  ),
  _VarietyItem.practice(
    id: 'whisky',
    kind: 'whisky',
    title: 'Марки виски',
    description: 'Зерно, перегонка и выдержка в бочках',
    section: 'Напитки',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'cider',
    kind: 'cider',
    title: 'Марки сидра',
    description: 'Как узнать марку по бутылке, банке и этикетке',
    section: 'Напитки',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'greens',
    kind: 'greens',
    title: 'Капуста и листовые салаты',
    description: 'Кочаны, соцветия и салатные листья',
    section: 'Еда',
    icon: Icons.grass,
  ),
  _VarietyItem.practice(
    id: 'delicacies',
    kind: 'delicacies',
    title: 'Деликатесы',
    description: 'Вагю, говядина Кобе и фуа-гра',
    section: 'Еда',
    icon: Icons.restaurant,
  ),
  _VarietyItem.practice(
    id: 'cheese',
    kind: 'cheese',
    title: 'Сыры мира',
    description: 'Как по корке и текстуре узнать сорт сыра',
    section: 'Еда',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.virtual(
    id: 'fermented',
    title: 'Ферментированные продукты',
    description: 'Как брожение меняет вкус сыра, пива, вина и сидра',
    section: 'Еда',
    icon: Icons.science_outlined,
    coverId: 'cheese',
    sources: ['cheese', 'beer', 'wine', 'cider'],
  ),
  _VarietyItem.practice(
    id: 'spirits',
    kind: 'spirits',
    title: 'Марки алкоголя',
    description:
        'История брендов, бутылки и этикетки виски, рома, джина и коньяка',
    section: 'Напитки',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.practice(
    id: 'cakes',
    kind: 'cakes',
    title: 'Торты',
    description: 'Классика, слои и узнаваемые десерты.',
    section: 'Выпечка и десерты',
    icon: Icons.cake_outlined,
  ),
  _VarietyItem.practice(
    id: 'pastries',
    kind: 'pastries',
    title: 'Пирожные и десерты',
    description: 'Небольшие десерты со всего мира.',
    section: 'Выпечка и десерты',
    icon: Icons.bakery_dining_outlined,
  ),
  _VarietyItem.practice(
    id: 'hair',
    kind: 'hair',
    title: 'Причёски',
    description: 'Стили, силуэты и известные укладки.',
    section: 'Стиль',
    icon: Icons.content_cut_outlined,
  ),
  _VarietyItem.practice(
    id: "burgers",
    kind: "burgers",
    title: "Бургеры: сети и регионы",
    description:
        "Фирменные бургеры сетей, региональные стили и необычные булочки",
    section: 'Еда',
    icon: Icons.collections_outlined,
  ),
  _VarietyItem.practice(
    id: "sandwiches",
    kind: "sandwiches",
    title: "Бутерброды",
    description: "Открытые и закрытые сэндвичи мира",
    section: 'Еда',
    icon: Icons.collections_outlined,
  ),
  _VarietyItem.practice(
    id: "drinks",
    kind: "drinks",
    title: "Алкогольные напитки",
    description: "Узнайте напиток по сырью и подаче",
    section: 'Напитки',
    icon: Icons.collections_outlined,
  ),
  _VarietyItem.practice(
    id: "weather",
    kind: "weather",
    title: "Погода",
    description: "Облака и явления в атмосфере",
    section: 'Природа',
    icon: Icons.collections_outlined,
  ),
  _VarietyItem.practice(
    id: "fruit",
    kind: "fruit",
    title: "Фрукты",
    description: "Сравните кожуру и мякоть плодов",
    section: 'Растения',
    icon: Icons.collections_outlined,
  ),
  _VarietyItem.guide(
    id: 'rocks',
    title: 'Горные породы',
    description: 'Как рождаются и чем отличаются камни под ногами',
    section: 'Природа',
    icon: Icons.landscape_outlined,
  ),
  _VarietyItem.guide(
    id: 'fossils',
    title: 'Окаменелости',
    description: 'Следы и останки древней жизни',
    section: 'Природа',
    icon: Icons.pets_outlined,
  ),
  _VarietyItem.guide(
    id: 'minerals',
    title: 'Минералы и самоцветы',
    description: 'Цвет, блеск, происхождение и применение камней',
    section: 'Природа',
    icon: Icons.diamond_outlined,
  ),
  _VarietyItem.guide(
    id: 'dinosaurs',
    title: 'Динозавры и древние животные',
    description: 'Ящеры, морские рептилии и звери ледникового периода',
    section: 'Животные',
    icon: Icons.pets_outlined,
  ),
  _VarietyItem.guide(
    id: 'spacecraft',
    title: 'Космические аппараты',
    description: 'Спутники, зонды, ракеты, телескопы и станции',
    section: 'Техника',
    icon: Icons.rocket_launch_outlined,
  ),
  _VarietyItem.guide(
    id: 'rareinstruments',
    title: 'Редкие музыкальные инструменты',
    description: 'Серпент, арпеджионе, мелофон и другие музейные диковины',
    section: 'Культура и досуг',
    icon: Icons.queue_music_rounded,
  ),
  _VarietyItem.guide(
    id: 'instruments',
    title: 'Музыкальные инструменты',
    description:
        'Струнные, духовые, ударные и электронные: как устроены и звучат',
    section: 'Культура и досуг',
    icon: Icons.piano_outlined,
  ),
  _VarietyItem.guide(
    id: 'games',
    title: 'Настольные игры',
    description: 'Древние и современные игры на доске и головоломки',
    section: 'Культура и досуг',
    icon: Icons.casino_outlined,
  ),
  _VarietyItem.guide(
    id: 'paintings',
    title: 'Знаменитые картины',
    description: 'Шедевры живописи: сюжет, автор и где их увидеть',
    section: 'Искусство',
    icon: Icons.palette_outlined,
  ),
  _VarietyItem.guide(
    id: 'writing',
    title: 'Письменности мира',
    description: 'Алфавиты, иероглифы и другие способы записи',
    section: 'История и вещи',
    icon: Icons.translate_outlined,
  ),
  _VarietyItem.guide(
    id: 'solar',
    title: 'Солнечная система',
    description: 'Планеты, спутники, кометы и астероиды',
    section: 'Природа',
    icon: Icons.public_outlined,
  ),
  _VarietyItem.guide(
    id: 'aircraft',
    title: 'Самолёты и вертолёты',
    description: 'Лайнеры, рекордсмены, дирижабли и планёры',
    section: 'Техника',
    icon: Icons.flight_outlined,
  ),
  _VarietyItem.guide(
    id: 'ships',
    title: 'Корабли и суда',
    description: 'Парусники, пароходы, ледоколы и лодки',
    section: 'Техника',
    icon: Icons.sailing_outlined,
  ),
  _VarietyItem.guide(
    id: 'tools',
    title: 'Ручные инструменты',
    description: 'Чем пилят, строгают, измеряют и куют',
    section: 'Техника',
    icon: Icons.handyman_outlined,
  ),
  _VarietyItem.guide(
    id: 'sculptures',
    title: 'Скульптуры и монументы',
    description: 'Античные статуи, памятники и колоссы со всего мира',
    section: 'Искусство',
    icon: Icons.account_balance_outlined,
  ),
  _VarietyItem.guide(
    id: 'myths',
    title: 'Мифические существа',
    description: 'Драконы, грифоны, жар-птицы и другие герои легенд',
    section: 'История и вещи',
    icon: Icons.auto_awesome_outlined,
  ),
  _VarietyItem.guide(
    id: 'masterworks',
    title: 'Книги, пьесы и оперы',
    description: 'Сюжет, автор и картина: от «Илиады» до «Жар-птицы»',
    section: 'Искусство',
    icon: Icons.auto_stories_outlined,
  ),
  _VarietyItem.guide(
    id: 'arms',
    title: 'Оружие и доспехи',
    description: 'Мечи, шлемы, латы и самурайские маски из музея',
    section: 'История и вещи',
    icon: Icons.shield_outlined,
  ),
  _VarietyItem.guide(
    id: 'sports',
    title: 'Виды спорта',
    description: 'От кёрлинга до сумо: правила, снаряды и история',
    section: 'Культура и досуг',
    icon: Icons.sports_outlined,
  ),
  _VarietyItem.guide(
    id: 'inventions',
    title: 'Изобретения',
    description: 'Машины и вещи, которые изменили повседневную жизнь',
    section: 'Техника',
    icon: Icons.lightbulb_outlined,
  ),
  _VarietyItem.guide(
    id: 'trains',
    title: 'Поезда и рельсовый транспорт',
    description: 'Паровозы, экспрессы, метро и горные дороги',
    section: 'Техника',
    icon: Icons.train_outlined,
  ),
  _VarietyItem.guide(
    id: 'devices',
    title: 'Научные приборы',
    description: 'Чем измеряют, наблюдают и ставят опыты',
    section: 'Техника',
    icon: Icons.science_outlined,
  ),
  _VarietyItem.guide(
    id: 'kitchenware',
    title: 'Кухонная утварь',
    description: 'Самовары, казаны, ножи и другие помощники повара',
    section: 'Еда',
    icon: Icons.soup_kitchen_outlined,
  ),
  _VarietyItem.guide(
    id: 'aristocracy',
    title: 'Аристократия и высший свет',
    description: 'Титулы, короны, балы, слуги и загородные дома',
    section: 'Люди',
    icon: Icons.diamond_outlined,
  ),
  _VarietyItem.guide(
    id: 'orders',
    title: 'Рыцарские и тайные ордена',
    description: 'Тамплиеры, госпитальеры, масоны, карбонарии',
    section: 'Люди',
    icon: Icons.shield_outlined,
  ),
  _VarietyItem.guide(
    id: 'scientists',
    title: 'Учёные',
    description: 'Кто открыл законы природы и изменил науку',
    section: 'Люди',
    icon: Icons.biotech_outlined,
  ),
  _VarietyItem.guide(
    id: 'skulls',
    title: 'Черепа животных',
    description: 'Чей это череп: зубы, клювы и глазницы рассказывают о хозяине',
    section: 'Животные',
    icon: Icons.pets_outlined,
  ),
  _VarietyItem.guide(
    id: 'reef',
    title: 'Кораллы, ежи и морские звёзды',
    description: 'Обитатели морского дна: кораллы, губки, ежи, звёзды',
    section: 'Животные',
    icon: Icons.water_outlined,
  ),
  _VarietyItem.guide(
    id: 'knives',
    title: 'Ножи',
    description: 'Столовые, складные, рабочие и церемониальные клинки',
    section: 'История и вещи',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.guide(
    id: 'orient',
    title: 'Сокровища Востока',
    description: 'Нэцкэ, чайные чаши, ритуальная бронза, нефрит',
    section: 'Искусство',
    icon: Icons.temple_buddhist_outlined,
  ),
  _VarietyItem.guide(
    id: 'fabrics',
    title: 'Ткани, кружево и вышивка',
    description: 'Шантильи, батик, бархат, макраме, шали',
    section: 'Искусство',
    icon: Icons.dry_cleaning_outlined,
  ),
  _VarietyItem.guide(
    id: 'stainedglass',
    title: 'Витражи и цветное стекло',
    description: 'Окна соборов, лампы Тиффани и мозаичное стекло',
    section: 'Искусство',
    icon: Icons.wb_twilight_outlined,
  ),
  _VarietyItem.guide(
    id: 'tiles',
    title: 'Плитка и изразцы',
    description: 'Звёзды Персии, изразцы печей и львы на полу',
    section: 'Искусство',
    icon: Icons.grid_view_rounded,
  ),
  _VarietyItem.guide(
    id: 'teaware',
    title: 'Чайная и кофейная посуда',
    description: 'Чайники, чаши, сахарницы и шоколадники',
    section: 'История и вещи',
    icon: Icons.emoji_food_beverage_outlined,
  ),
  _VarietyItem.guide(
    id: 'headfoot',
    title: 'Шляпы и обувь',
    description: 'Цилиндры, капоры, мокасины и сандалии',
    section: 'История и вещи',
    icon: Icons.checkroom_rounded,
  ),
  _VarietyItem.guide(
    id: 'masks',
    title: 'Маски мира',
    description: 'Театральные, погребальные и обрядовые лица',
    section: 'Искусство',
    icon: Icons.theater_comedy_outlined,
  ),
  _VarietyItem.guide(
    id: 'vases',
    title: 'Вазы и сосуды',
    description: 'Амфоры, кратеры, акваманилы и альбарелло',
    section: 'Искусство',
    icon: Icons.local_florist_outlined,
  ),
  _VarietyItem.guide(
    id: 'locks',
    title: 'Замки, ключи и ларцы',
    description: 'Замки-звери, дверные молотки и сундуки',
    section: 'История и вещи',
    icon: Icons.vpn_key_outlined,
  ),
  _VarietyItem.guide(
    id: 'carpets',
    title: 'Ковры, одеяла и шпалеры',
    description: 'Лоскутные звёзды, молитвенные коврики и единорог',
    section: 'Искусство',
    icon: Icons.texture_rounded,
  ),
  _VarietyItem.guide(
    id: 'morris',
    title: 'Моррис и «Искусства и ремёсла»',
    description: 'Обои, ткани, ковры и керамика викторианских мастеров',
    section: 'Искусство',
    icon: Icons.local_florist_outlined,
  ),
  _VarietyItem.guide(
    id: 'wallpapers',
    title: 'Старинные обои',
    description: 'Панорамы, обманки, павлины и детские стишки',
    section: 'Искусство',
    icon: Icons.wallpaper_rounded,
  ),
  _VarietyItem.guide(
    id: 'fans',
    title: 'Веера',
    description: 'Кружевные, расписные, перьевые и с секретом',
    section: 'История и вещи',
    icon: Icons.air,
  ),
  _VarietyItem.guide(
    id: 'playcards',
    title: 'Игральные карты',
    description: 'Охотничьи масти, минкьяте и карты с превращениями',
    section: 'Культура и досуг',
    icon: Icons.style,
  ),
  _VarietyItem.guide(
    id: 'armor',
    title: 'Доспехи и шлемы',
    description: 'Рыцарские латы, самурайские каски и щиты',
    section: 'История и вещи',
    icon: Icons.shield_outlined,
  ),
  _VarietyItem.guide(
    id: 'clocks',
    title: 'Часы всех времён',
    description: 'Солнечные, водяные, карманные и каминные',
    section: 'История и вещи',
    icon: Icons.schedule,
  ),
  _VarietyItem.guide(
    id: 'stage',
    title: 'Театр: декорации и костюмы',
    description: 'Эскизы для оперы, балета и сказочных спектаклей',
    section: 'Культура и досуг',
    icon: Icons.theater_comedy_outlined,
  ),
  _VarietyItem.guide(
    id: 'lamps',
    title: 'Светильники и подсвечники',
    description: 'От масляных ламп до люстр Тиффани',
    section: 'История и вещи',
    icon: Icons.light_outlined,
  ),
  _VarietyItem.guide(
    id: 'scent',
    title: 'Флаконы и табакерки',
    description: 'Духи, сурьма, нюхательный табак и мушки',
    section: 'История и вещи',
    icon: Icons.spa_outlined,
  ),
  _VarietyItem.guide(
    id: 'coins',
    title: 'Монеты и медали',
    description: 'Ауреусы, талеры, медали и рисунки банкнот',
    section: 'История и вещи',
    icon: Icons.monetization_on_outlined,
  ),
  _VarietyItem.guide(
    id: 'amulets',
    title: 'Амулеты и обереги',
    description: 'Скарабеи, глаза, джед и обереги разных стран',
    section: 'История и вещи',
    icon: Icons.auto_awesome_outlined,
  ),
  _VarietyItem.guide(
    id: 'books',
    title: 'Рукописи и книги',
    description: 'Часословы, папирусы, переплёты и первые печатные листы',
    section: 'История и вещи',
    icon: Icons.menu_book_outlined,
  ),
  _VarietyItem.guide(
    id: 'egypt',
    title: 'Жизнь Древнего Египта',
    description: 'Хлеб, сандалии, игры, школа и мастерские',
    section: 'История и вещи',
    icon: Icons.temple_buddhist_outlined,
  ),
  _VarietyItem.guide(
    id: 'rulers',
    title: 'Короли и императоры',
    description: 'Портреты правителей от Хатшепсут до Калакауа',
    section: 'История и вещи',
    icon: Icons.workspace_premium_outlined,
  ),
  _VarietyItem.guide(
    id: 'beasts',
    title: 'Звери в искусстве',
    description: 'Носорог Дюрера, осьминог на вазе и другие',
    section: 'Искусство',
    icon: Icons.pets_outlined,
  ),
  _VarietyItem.guide(
    id: 'photohist',
    title: 'Ранняя фотография',
    description: 'Дагеротипы, калотипы, автохромы и их герои',
    section: 'Искусство',
    icon: Icons.photo_camera_outlined,
  ),
  _VarietyItem.guide(
    id: 'gardens',
    title: 'Сады и фонтаны',
    description: 'Партеры, гроты, оранжереи и водяные затеи',
    section: 'Искусство',
    icon: Icons.yard_outlined,
  ),
  _VarietyItem.guide(
    id: 'circus',
    title: 'Цирк и балаган',
    description: 'Клоуны, силачи, Пьеро, шарманщики и карусели',
    section: 'Культура и досуг',
    icon: Icons.festival_outlined,
  ),
  _VarietyItem.guide(
    id: 'netsuke',
    title: 'Цуба, инро и нэцкэ',
    description: 'Мелочи самурайского костюма и меча',
    section: 'Искусство',
    icon: Icons.filter_vintage_outlined,
  ),
  _VarietyItem.guide(
    id: 'furniture',
    title: 'Мебель, лампы и часы',
    description: 'Кресла, комоды, люстры, часы, замки и ключи',
    section: 'История и вещи',
    icon: Icons.chair_outlined,
  ),
  _VarietyItem.guide(
    id: 'eastpaint',
    title: 'Живопись Востока',
    description: 'Ширмы, свитки и миниатюры Японии, Китая, Кореи и Индии',
    section: 'Искусство',
    icon: Icons.landscape_outlined,
  ),
  _VarietyItem.guide(
    id: 'mail',
    title: 'Почта и марки',
    description: 'Пёс Оуни, ключи с «Титаника», ящики разных стран',
    section: 'История и вещи',
    icon: Icons.markunread_mailbox_outlined,
  ),
  _VarietyItem.guide(
    id: 'prints',
    title: 'Гравюры великих мастеров',
    description: 'Дюрер, Рембрандт, Пиранези, Гойя, Хокусай',
    section: 'Искусство',
    icon: Icons.brush_outlined,
  ),
  _VarietyItem.guide(
    id: 'jewels',
    title: 'Украшения и безделушки',
    description: 'Броши, гребни, пуговицы, пряжки, спичечницы',
    section: 'История и вещи',
    icon: Icons.diamond_outlined,
  ),
  _VarietyItem.guide(
    id: 'pastimes',
    title: 'Старинные забавы',
    description: 'Карты, куклы, бумажные театры, открытки',
    section: 'Культура и досуг',
    icon: Icons.toys_outlined,
  ),
  _VarietyItem.guide(
    id: 'travelart',
    title: 'Художники в пути',
    description: 'Айсберги, вулканы и каньоны кистью Чёрча, Хомера и Морана',
    section: 'Искусство',
    icon: Icons.palette_outlined,
  ),
  _VarietyItem.guide(
    id: 'luxuries',
    title: 'Вещи высшего света',
    description: 'Веера, табакерки, лорнеты, шатлены: быт аристократов',
    section: 'История и вещи',
    icon: Icons.diamond_outlined,
  ),
  _VarietyItem.guide(
    id: 'curios',
    title: 'Вещи с историей',
    description: 'Подлинные предметы, за которыми стоят события и люди',
    section: 'История и вещи',
    icon: Icons.museum_outlined,
  ),
  _VarietyItem.guide(
    id: 'artists',
    title: 'Художники',
    description: 'Живописцы, гравёры и скульпторы: портреты и работы',
    section: 'Люди',
    icon: Icons.palette_outlined,
  ),
  _VarietyItem.guide(
    id: 'composers',
    title: 'Композиторы',
    description: 'Авторы симфоний, опер и балетов',
    section: 'Люди',
    icon: Icons.music_note_outlined,
  ),
  _VarietyItem.guide(
    id: 'writers',
    title: 'Писатели и поэты',
    description: 'Классики мировой и русской литературы',
    section: 'Люди',
    icon: Icons.menu_book_outlined,
  ),
  _VarietyItem.guide(
    id: 'explorers',
    title: 'Путешественники и первооткрыватели',
    description: 'Мореплаватели, полярники и космонавты',
    section: 'Люди',
    icon: Icons.explore_outlined,
  ),
  _VarietyItem.guide(
    id: 'bridges',
    title: 'Мосты',
    description: 'Каменные арки, висячие гиганты и разводные мосты',
    section: 'Техника',
    icon: Icons.architecture_outlined,
  ),
  _VarietyItem.guide(
    id: 'clothing',
    title: 'Традиционная одежда',
    description: 'Костюмы, обувь и головные уборы народов мира',
    section: 'Стиль',
    icon: Icons.checkroom_outlined,
  ),
  _VarietyItem.guide(
    id: 'trees',
    title: 'Деревья',
    description: 'Дубы, баобабы, сакура и другие деревья планеты',
    section: 'Растения',
    icon: Icons.park_outlined,
  ),
  _VarietyItem.guide(
    id: 'butterflies',
    title: 'Бабочки',
    description: 'Дневные красавицы и ночные мотыльки',
    section: 'Животные',
    icon: Icons.emoji_nature_outlined,
  ),
  _VarietyItem.guide(
    id: 'wonders',
    title: 'Чудеса природы',
    description: 'Каньоны, водопады, гейзеры, фьорды',
    section: 'Природа',
    icon: Icons.terrain_outlined,
  ),
  _VarietyItem.guide(
    id: 'mountains',
    title: 'Горы и вулканы',
    description: 'Высочайшие вершины и огнедышащие горы',
    section: 'Природа',
    icon: Icons.terrain_outlined,
  ),
  _VarietyItem.guide(
    id: 'galaxies',
    title: 'Галактики и туманности',
    description: 'Звёзды, скопления и далёкие миры',
    section: 'Природа',
    icon: Icons.auto_awesome_outlined,
  ),
  _VarietyItem.guide(
    id: 'castles',
    title: 'Замки и дворцы',
    description: 'Крепости, замки и дворцы разных эпох',
    section: 'История и вещи',
    icon: Icons.castle_outlined,
  ),
  _VarietyItem.guide(
    id: 'dances',
    title: 'Танцы',
    description: 'Бальные, народные и уличные танцы',
    section: 'Культура и досуг',
    icon: Icons.nightlife_outlined,
  ),
  _VarietyItem.guide(
    id: 'knotart',
    title: 'Узлы в искусстве',
    description:
        'Амулеты, украшения, сети и канаты с узлами из музейных собраний',
    section: 'Искусство',
    icon: Icons.all_inclusive_rounded,
  ),
  _VarietyItem.guide(
    id: 'knots',
    title: 'Узлы',
    description: 'Морские, альпинистские, рыбацкие и декоративные',
    section: 'Культура и досуг',
    icon: Icons.all_inclusive_outlined,
  ),
  _VarietyItem.guide(
    id: 'patterns',
    title: 'Узоры и орнаменты',
    description: 'Клетка, гжель, батик, мехенди и другие',
    section: 'Искусство',
    icon: Icons.texture_outlined,
  ),
  _VarietyItem.guide(
    id: 'molecules',
    title: 'Молекулы',
    description: 'Вода, кофеин, ванилин и другие вещества',
    section: 'Наука и логика',
    icon: Icons.science_outlined,
  ),
  _VarietyItem.guide(
    id: 'solids',
    title: 'Геометрические тела',
    description: 'От куба до бутылки Клейна',
    section: 'Наука и логика',
    icon: Icons.view_in_ar_outlined,
  ),
  _VarietyItem.guide(
    id: 'curves',
    title: 'Кривые и фракталы',
    description: 'Спирали, розы и узоры хаоса',
    section: 'Наука и логика',
    icon: Icons.gesture_outlined,
  ),
  _VarietyItem.guide(
    id: 'illusions',
    title: 'Оптические иллюзии',
    description: 'Рисунки, которые обманывают глаз',
    section: 'Наука и логика',
    icon: Icons.visibility_outlined,
  ),
  _VarietyItem.guide(
    id: 'projections',
    title: 'Картографические проекции',
    description: 'Как шар Земли превращают в карту',
    section: 'Наука и логика',
    icon: Icons.public_outlined,
  ),
  _VarietyItem.guide(
    id: 'tilings',
    title: 'Мозаики и паркеты',
    description: 'От сот до плитки, которая не повторяется',
    section: 'Наука и логика',
    icon: Icons.hexagon_outlined,
  ),
  _VarietyItem.guide(
    id: 'circuits',
    title: 'Знаки электросхем',
    description: 'Резисторы, диоды, логические элементы',
    section: 'Наука и логика',
    icon: Icons.electrical_services_outlined,
  ),
  _VarietyItem.guide(
    id: 'hieroglyphs',
    title: 'Египетские иероглифы',
    description: 'Анх, скарабей, сова и другие знаки',
    section: 'История и вещи',
    icon: Icons.history_edu_outlined,
  ),
  _VarietyItem.guide(
    id: 'rhythms',
    title: 'Ритмы мира',
    description: 'Клаве, вальс, реггетон, индийские талы',
    section: 'Культура и досуг',
    icon: Icons.album_outlined,
  ),
  _VarietyItem.guide(
    id: 'scales',
    title: 'Лады и гаммы',
    description: 'От мажора до раг и японских ладов',
    section: 'Культура и досуг',
    icon: Icons.piano_outlined,
  ),
  _VarietyItem.guide(
    id: 'arches',
    title: 'Арки и крыши',
    description: 'Готика, подкова, мансарда, купола',
    section: 'Культура и досуг',
    icon: Icons.roofing_outlined,
  ),
  _VarietyItem.guide(
    id: 'fractals',
    title: 'Фракталы и хаос',
    description: 'Мандельброт, снежинка Коха, бабочка Лоренца',
    section: 'Наука и логика',
    icon: Icons.filter_vintage_outlined,
  ),
  _VarietyItem.guide(
    id: 'surfaces',
    title: 'Поверхности и тела',
    description: 'Лента Мёбиуса, бутылка Клейна, гироид',
    section: 'Наука и логика',
    icon: Icons.view_in_ar_outlined,
  ),
  _VarietyItem.guide(
    id: 'automata',
    title: 'Игра «Жизнь» и автоматы',
    description: 'Планер, ружьё Госпера, муравей Лэнгтона',
    section: 'Наука и логика',
    icon: Icons.grid_on_outlined,
  ),
  _VarietyItem.guide(
    id: 'heraldry',
    title: 'Геральдика',
    description: 'Тинктуры, перевязь, стропило, лилия',
    section: 'История и вещи',
    icon: Icons.shield_outlined,
  ),
  _VarietyItem.guide(
    id: 'graphs',
    title: 'Графы и сети',
    description: 'Кёнигсбергские мосты, граф Петерсена, тесный мир',
    section: 'Наука и логика',
    icon: Icons.hub_outlined,
  ),
  _VarietyItem.guide(
    id: 'waves',
    title: 'Волны и колебания',
    description: 'Фигуры Хладни, резонанс, эффект Доплера',
    section: 'Наука и логика',
    icon: Icons.waves_outlined,
  ),
  _VarietyItem.guide(
    id: 'optics',
    title: 'Свет и оптика',
    description: 'Призма, радуга, телескопы, мираж',
    section: 'Наука и логика',
    icon: Icons.light_mode_outlined,
  ),
  _VarietyItem.guide(
    id: 'mechanisms',
    title: 'Механизмы и машины',
    description: 'Шестерни, рычаги, двигатель Ванкеля',
    section: 'Наука и логика',
    icon: Icons.settings_outlined,
  ),
  _VarietyItem.guide(
    id: 'orbits',
    title: 'Небесная механика',
    description: 'Затмения, орбиты, приливы, чёрная дыра',
    section: 'Наука и логика',
    icon: Icons.public_outlined,
  ),
  _VarietyItem.guide(
    id: 'atoms',
    title: 'Атомы и кристаллы',
    description: 'Орбитали, решётки, спектры, ядерные реакции',
    section: 'Наука и логика',
    icon: Icons.blur_on_outlined,
  ),
  _VarietyItem.guide(
    id: 'numerals',
    title: 'Цифры мира',
    description: 'Майя, вавилонские клинья, кипу, тайские цифры',
    section: 'Культура и досуг',
    icon: Icons.pin_outlined,
  ),
  _VarietyItem.guide(
    id: 'chords',
    title: 'Аккорды и гармония',
    description: 'Трезвучия, септаккорды, кадансы, блюз',
    section: 'Культура и досуг',
    icon: Icons.piano_outlined,
  ),
  _VarietyItem.guide(
    id: 'verse',
    title: 'Стих и рифма',
    description: 'Ямб, сонет, хайку, терцины, онегинская строфа',
    section: 'Культура и досуг',
    icon: Icons.format_quote_outlined,
  ),
  _VarietyItem.guide(
    id: 'colors',
    title: 'Цвета и оттенки',
    description: 'Кармин, охра, индиго, ультрамарин, шартрез',
    section: 'Искусство',
    icon: Icons.palette_outlined,
  ),
  _VarietyItem.guide(
    id: 'architecture',
    title: 'Архитектура',
    description: 'Готика, барокко, ар-деко, пагода, изба',
    section: 'Искусство',
    icon: Icons.architecture_outlined,
  ),
  _VarietyItem.guide(
    id: 'crafts',
    title: 'Ремёсла и рукоделие',
    description: 'Кинцуги, эбру, хохлома, филигрань, витраж',
    section: 'Культура и досуг',
    icon: Icons.handyman_outlined,
  ),
  _VarietyItem.guide(
    id: 'toys',
    title: 'Игрушки мира',
    description: 'Матрёшка, дарума, кэндама, калейдоскоп',
    section: 'Культура и досуг',
    icon: Icons.smart_toy_outlined,
  ),
  _VarietyItem.guide(
    id: 'chess',
    title: 'Шахматные дебюты',
    description: 'Начала партий и быстрые маты',
    section: 'Культура и досуг',
    icon: Icons.grid_on_outlined,
  ),
  _VarietyItem.guide(
    id: 'notation',
    title: 'Нотные знаки',
    description: 'Ключи, длительности, паузы и оттенки',
    section: 'Культура и досуг',
    icon: Icons.music_note_outlined,
  ),
  _VarietyItem.guide(
    id: 'reptiles',
    title: 'Рептилии и амфибии',
    description: 'Змеи, ящерицы, черепахи и лягушки',
    section: 'Животные',
    icon: Icons.pets_outlined,
  ),
  _VarietyItem.guide(
    id: 'shells',
    title: 'Раковины и моллюски',
    description: 'Морские раковины, улитки и осьминоги',
    section: 'Животные',
    icon: Icons.waves_outlined,
  ),
  _VarietyItem.guide(
    id: 'berries',
    title: 'Ягоды',
    description: 'Садовые и лесные ягоды, строение плодов и вкус',
    section: 'Растения',
    icon: Icons.local_florist_outlined,
  ),
  _VarietyItem.guide(
    id: 'mushrooms',
    title: 'Грибы',
    description: 'Форма, место обитания и роль в природе',
    section: 'Природа',
    icon: Icons.forest_outlined,
  ),
  _VarietyItem.guide(
    id: 'herbs',
    title: 'Пряная зелень',
    description: 'Как отличить пряные травы и в какие блюда их добавляют',
    section: 'Растения',
    icon: Icons.grass_outlined,
  ),
  _VarietyItem.guide(
    id: 'nuts',
    title: 'Орехи',
    description:
        'Вкус, скорлупа, происхождение и применение орехов и похожих семян',
    section: 'Растения',
    icon: Icons.spa_outlined,
  ),
  _VarietyItem.guide(
    id: 'vegetables',
    title: 'Овощи',
    description:
        'Корнеплоды, капусты и плодовые овощи с признаками и способами готовки',
    section: 'Растения',
    icon: Icons.eco_outlined,
  ),
  _VarietyItem.practice(
    id: "apples",
    kind: "apples",
    title: "Сорта яблок",
    description: "Подсказки о вкусе и происхождении",
    section: 'Растения',
    icon: Icons.collections_outlined,
  ),
  _VarietyItem.practice(
    id: "branding",
    kind: "branding",
    title: "Бренды",
    description: "Выберите логотип по описанию",
    section: 'Техника',
    icon: Icons.collections_outlined,
  ),
  _VarietyItem.practice(
    id: "mixes",
    kind: "mixes",
    title: "Алкогольные коктейли",
    description: "Классика баров, пунши и горячие коктейли",
    section: 'Напитки',
    icon: Icons.collections_outlined,
  ),
  _VarietyItem.practice(
    id: "beverages",
    kind: "beverages",
    title: "Безалкогольные напитки",
    description: "Чай, кофе, кисломолочные и фруктовые напитки",
    section: 'Напитки',
    icon: Icons.collections_outlined,
  ),
  _VarietyItem.practice(
    id: "mocktails",
    kind: "mocktails",
    title: "Безалкогольные коктейли",
    description: "Лимонады, фруктовые миксы и коктейли без алкоголя",
    section: 'Напитки',
    icon: Icons.local_cafe_outlined,
    coverId: 'beverages',
  ),
  _VarietyItem.play(
    id: 'pasta',
    title: 'Виды пасты',
    description: 'Формы, названия и итальянские традиции.',
    section: 'Еда',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.play(
    id: 'dumplings',
    title: 'Пельмени и вареники',
    description: 'Блюда с начинкой из разных стран.',
    section: 'Еда',
    icon: Icons.ramen_dining_outlined,
  ),
  _VarietyItem.play(
    id: 'bread',
    title: 'Хлеб и лепёшки',
    description: 'От багета до наана.',
    section: 'Выпечка и десерты',
    icon: Icons.bakery_dining_outlined,
  ),
  _VarietyItem.play(
    id: 'salads',
    title: 'Виды салатов',
    description: 'Знакомые сочетания и мировая классика.',
    section: 'Еда',
    icon: Icons.eco_outlined,
  ),
  _VarietyItem.play(
    id: 'worldDishes',
    title: 'Блюда мира',
    description: 'Путешествие по кухням разных стран.',
    section: 'Еда',
    icon: Icons.public_outlined,
  ),
  _VarietyItem.play(
    id: 'cocktails',
    title: 'Коктейли по фото',
    description: 'Узнайте коктейль по внешнему виду и подаче.',
    section: 'Напитки',
    icon: Icons.local_bar_outlined,
  ),
  _VarietyItem.play(
    id: 'cats',
    title: 'Породы кошек',
    description: 'Пушистые и короткошёрстные знакомые.',
    section: 'Животные',
    icon: Icons.pets_outlined,
  ),
  _VarietyItem.play(
    id: 'dogs',
    title: 'Породы собак',
    description: 'Узнавайте собак по внешности.',
    section: 'Животные',
    icon: Icons.pets_outlined,
  ),
  _VarietyItem.play(
    id: 'birds',
    title: 'Птицы',
    description: 'Пернатые обитатели разных континентов.',
    section: 'Животные',
    icon: Icons.emoji_nature_outlined,
  ),
  _VarietyItem.play(
    id: 'animals',
    title: 'Животные',
    description: 'Виды дикой природы.',
    section: 'Животные',
    icon: Icons.cruelty_free_outlined,
  ),
  _VarietyItem.play(
    id: 'rareAnimals',
    title: 'Редкие животные',
    description: 'Виды, которым нужна защита.',
    section: 'Животные',
    icon: Icons.volunteer_activism_outlined,
  ),
  _VarietyItem.play(
    id: 'plants',
    title: 'Растения',
    description: 'Распознавайте растения по фото.',
    section: 'Растения',
    icon: Icons.local_florist_outlined,
  ),
  _VarietyItem.guide(
    id: 'orchids',
    title: 'Орхидеи',
    description: 'Ваниль, башмачки, цветы-обезьянки, звезда Дарвина',
    section: 'Растения',
    icon: Icons.local_florist_outlined,
  ),
  _VarietyItem.guide(
    id: 'cacti',
    title: 'Кактусы и суккуленты',
    description: 'Сагуаро, опунция, алоэ, агава, живые камни',
    section: 'Растения',
    icon: Icons.local_florist_outlined,
  ),
  _VarietyItem.play(
    id: 'rarePlants',
    title: 'Редкие растения',
    description: 'Необычные и охраняемые виды.',
    section: 'Растения',
    icon: Icons.spa_outlined,
  ),
  _VarietyItem.play(
    id: 'cars',
    title: 'Марки автомобилей',
    description: 'Угадайте марку по силуэту и эмблеме.',
    section: 'Техника',
    icon: Icons.directions_car_outlined,
  ),
  _VarietyItem.play(
    id: 'landmarks',
    title: 'Достопримечательности',
    description: 'Знаковые места и памятники мира.',
    section: 'Путешествия',
    icon: Icons.account_balance_outlined,
  ),
  _VarietyItem.play(
    id: 'flags',
    title: 'Страны по флагам',
    description: 'Узнавайте страны по их флагам.',
    section: 'Путешествия',
    icon: Icons.flag_outlined,
  ),
];
