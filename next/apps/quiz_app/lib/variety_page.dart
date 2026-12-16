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
  @override
  State<VarietyPage> createState() => _VarietyPageState();
}

class _VarietyPageState extends State<VarietyPage> {
  final query = TextEditingController();
  String? section;
  final scroll = ScrollController();
  @override
  void dispose() {
    query.dispose();
    scroll.dispose();
    super.dispose();
  }

  void change(String? value) {
    setState(() => section = value);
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
              i.matches(query.text),
        )
        .toList();
    final wide = MediaQuery.sizeOf(context).width >= 970;
    final theme = Theme.of(context);
    Widget filters() => Wrap(
      direction: wide ? Axis.vertical : Axis.horizontal,
      spacing: wide ? 5 : 8,
      children: [
        for (final s in sections)
          ChoiceChip(
            showCheckmark: false,
            selected: section == s,
            onSelected: (_) => change(s),
            label: Text(
              '${_sectionLabel(s, ru)}  ${_varietyItems.where((v) => (s == null || s == v.section) && v.matches(query.text)).length}',
            ),
          ),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: ru ? 'На главную' : 'Home',
          icon: const Icon(Icons.home_outlined),
          onPressed: () => context.go('/quizipedia'),
        ),
        title: Text(ru ? 'Виды и подборки' : 'Collections'),
        actions: const [_VarietyFeedback()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1530),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => CustomScrollView(
                      controller: scroll,
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
                          sliver: SliverToBoxAdapter(
                            child: Column(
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
                                        : 'Find collections or cards',
                                    suffixIcon: query.text.isEmpty
                                        ? null
                                        : IconButton(
                                            tooltip: ru ? 'Очистить' : 'Clear',
                                            icon: const Icon(Icons.close),
                                            onPressed: () {
                                              query.clear();
                                              change(section);
                                            },
                                          ),
                                  ),
                                ),
                                if (!wide) ...[
                                  const SizedBox(height: 8),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: filters(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        if (visible.isEmpty)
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
                                      : 'No results · Reset filters',
                                ),
                              ),
                            ),
                          )
                        else
                          SliverPadding(
                            padding: const EdgeInsets.fromLTRB(14, 0, 14, 88),
                            sliver: SliverGrid.builder(
                              itemCount: visible.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: ((box.maxWidth - 16) / 293)
                                        .floor()
                                        .clamp(1, 4),
                                    mainAxisSpacing: 14,
                                    crossAxisSpacing: 14,
                                    mainAxisExtent:
                                        155 +
                                        MediaQuery.textScalerOf(context)
                                            .scale(210),
                                  ),
                              itemBuilder: (_, i) => _VarietyCard(
                                item: visible[i],
                                query: query.text,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (wide) ...[
                  const VerticalDivider(),
                  SizedBox(
                    width: 220,
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        Text(
                          ru ? 'Разделы' : 'Sections',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        filters(),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _sectionLabel(String? s, bool ru) => ru
    ? s ?? 'Все'
    : const {
            'Еда и напитки': 'Food and drink',
            'Животные': 'Animals',
            'Растения': 'Plants',
            'Путешествия': 'Travel',
            'Техника': 'Technology',
            'Стиль': 'Style',
            'Природа': 'Nature',
          }[s] ??
          'All';

class _VarietyCard extends StatelessWidget {
  const _VarietyCard({required this.item, required this.query});
  final String query;

  final _VarietyItem item;

  void _open(BuildContext context, {required bool play}) {
    final q = _fold(query);
    final names =
        _pictureNames[item.id] ?? _visualSets[item.slug]!.map((row) => row.$1);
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
              child: item.cover.startsWith(QuizEmblem.prefix)
                  ? QuizEmblem(item.cover)
                  : Image.asset(
                      item.cover,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: Icon(
                          item.icon,
                          size: 48,
                          color: theme.colorScheme.primary,
                        ),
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
                      (_visualSets[item.kind]?.length ??
                              _pictureNames[item.id]!.length)
                          .toString(),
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
                        : 'Browse the gallery or start a quiz',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  _VisitLine(
                    item.kind == null
                        ? '/play/${item.id}'
                        : '/varieties/${item.kind}',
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
                            child: Text(ru ? 'Смотреть' : 'Browse'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          key: Key('variety-${item.slug}-train'),
                          onPressed: () => _open(context, play: true),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: FittedBox(child: Text(ru ? 'Играть' : 'Play')),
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
       asset = null;

  const _VarietyItem.practice({
    required this.id,
    required this.kind,
    required this.title,
    required this.description,
    required this.section,
    required this.icon,
    required this.asset,
  });

  final String id;
  final String? kind;
  final String title;
  final String description;
  final String section;
  final IconData icon;
  final String? asset;

  String get game => kind == null ? '/play/$id' : '/varieties/$kind?play=1';
  String label(bool ru) => ru ? title : _titlesEn[id] ?? title;
  String get slug => kind ?? id;

  String get cover =>
      asset ?? 'assets/quizipedia/${homeChapterIndex['play/$id']!.first[5]}';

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
    asset: "assets/quizipedia/media-animals-monarch_butterfly.jpg",
  ),
  _VarietyItem.practice(
    id: 'marine',
    kind: 'marine',
    title: "Морские рыбы",
    description: "Акулы, скаты и обитатели коралловых рифов",
    section: 'Животные',
    icon: Icons.eco_outlined,
    asset: "assets/quizipedia/media-animals-clownfish.jpg",
  ),
  _VarietyItem.practice(
    id: 'freshwater',
    kind: 'freshwater',
    title: "Пресноводные рыбы",
    description: "От аквариумных рыб до обитателей Амазонки и Байкала",
    section: 'Животные',
    icon: Icons.eco_outlined,
    asset: "assets/quizipedia/media-animals-goldfish.jpg",
  ),
  _VarietyItem.practice(
    id: 'conifers',
    kind: 'conifers',
    title: "Хвойные растения",
    description: "Сравните хвою, шишки и форму кроны",
    section: 'Растения',
    icon: Icons.eco_outlined,
    asset: "assets/quizipedia/rare-plant-wollemia.webp",
  ),
  _VarietyItem.practice(
    id: 'flowers',
    kind: 'flowers',
    title: "Редкие цветковые растения",
    description: "Орхидеи, магнолии и тропические кустарники",
    section: 'Растения',
    icon: Icons.eco_outlined,
    asset: "assets/quizipedia/rare-plant-titan-arum.webp",
  ),

  _VarietyItem.practice(
    id: 'cakes',
    kind: 'cakes',
    title: 'Торты',
    description: 'Классика, слои и узнаваемые десерты.',
    section: 'Еда и напитки',
    icon: Icons.cake_outlined,
    asset: 'assets/quizipedia/variety-cakes-02.webp',
  ),
  _VarietyItem.practice(
    id: 'pastries',
    kind: 'pastries',
    title: 'Пирожные',
    description: 'Небольшие десерты со всего мира.',
    section: 'Еда и напитки',
    icon: Icons.bakery_dining_outlined,
    asset: 'assets/quizipedia/variety-pastries-02.webp',
  ),
  _VarietyItem.practice(
    id: 'hair',
    kind: 'hair',
    title: 'Причёски',
    description: 'Стили, силуэты и известные укладки.',
    section: 'Стиль',
    icon: Icons.content_cut_outlined,
    asset: 'assets/quizipedia/variety-hair-03.webp',
  ),
  _VarietyItem.practice(
    id: "burgers",
    kind: "burgers",
    title: "Бургеры",
    description: "От классики до рисовых булочек",
    section: 'Еда и напитки',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-burgers-02.webp",
  ),
  _VarietyItem.practice(
    id: "sandwiches",
    kind: "sandwiches",
    title: "Бутерброды",
    description: "Открытые и закрытые сэндвичи мира",
    section: 'Еда и напитки',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-sandwiches-02.webp",
  ),
  _VarietyItem.practice(
    id: "drinks",
    kind: "drinks",
    title: "Алкогольные напитки",
    description: "Узнайте напиток по сырью и подаче",
    section: 'Еда и напитки',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-drinks-02.webp",
  ),
  _VarietyItem.practice(
    id: "weather",
    kind: "weather",
    title: "Погода",
    description: "Облака и явления в атмосфере",
    section: 'Природа',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-weather-02.webp",
  ),
  _VarietyItem.practice(
    id: "fruit",
    kind: "fruit",
    title: "Фрукты",
    description: "Сравните кожуру и мякоть плодов",
    section: 'Растения',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-fruit-02.webp",
  ),
  _VarietyItem.practice(
    id: "apples",
    kind: "apples",
    title: "Сорта яблок",
    description: "Подсказки о вкусе и происхождении",
    section: 'Растения',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-apples-02.webp",
  ),
  _VarietyItem.practice(
    id: "branding",
    kind: "branding",
    title: "Бренды",
    description: "Выберите логотип по описанию",
    section: 'Техника',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/media-brands-apple.png",
  ),
  _VarietyItem.practice(
    id: "mixes",
    kind: "mixes",
    title: "Коктейли по составу",
    description: "61 классический и современный микс",
    section: 'Еда и напитки',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/drink-mojito.webp",
  ),
  _VarietyItem.practice(
    id: "beverages",
    kind: "beverages",
    title: "Напитки мира",
    description: "69 напитков из разных стран",
    section: 'Еда и напитки',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/art-drink-lemonade.webp",
  ),
  _VarietyItem.play(
    id: 'pasta',
    title: 'Виды пасты',
    description: 'Формы, названия и итальянские традиции.',
    section: 'Еда и напитки',
    icon: Icons.restaurant_outlined,
  ),
  _VarietyItem.play(
    id: 'dumplings',
    title: 'Пельмени и вареники',
    description: 'Блюда с начинкой из разных стран.',
    section: 'Еда и напитки',
    icon: Icons.ramen_dining_outlined,
  ),
  _VarietyItem.play(
    id: 'bread',
    title: 'Хлеб и лепёшки',
    description: 'От багета до наана.',
    section: 'Еда и напитки',
    icon: Icons.bakery_dining_outlined,
  ),
  _VarietyItem.play(
    id: 'salads',
    title: 'Виды салатов',
    description: 'Знакомые сочетания и мировая классика.',
    section: 'Еда и напитки',
    icon: Icons.eco_outlined,
  ),
  _VarietyItem.play(
    id: 'worldDishes',
    title: 'Блюда мира',
    description: 'Путешествие по кухням разных стран.',
    section: 'Еда и напитки',
    icon: Icons.public_outlined,
  ),
  _VarietyItem.play(
    id: 'cocktails',
    title: 'Коктейли',
    description: 'Узнайте напиток по его составу.',
    section: 'Еда и напитки',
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
    icon: Icons.flutter_dash_outlined,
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
