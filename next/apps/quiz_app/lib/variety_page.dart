part of 'main.dart';

/// A visual directory of collections with a direct reading and practice path.
class VarietyPage extends StatelessWidget {
  const VarietyPage({super.key});

  @override
  Widget build(BuildContext context) {
    var query = '';
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'На главную',
          icon: const Icon(Icons.home_outlined),
          onPressed: () => context.go('/quizipedia'),
        ),
        title: const Text('Виды'),
      ),
      body: SafeArea(
        child: StatefulBuilder(
          builder: (context, setState) {
            final visible = _varietyItems
                .where((item) => item.matches(query))
                .toList(growable: false);
            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  12,
                  16,
                  constraints.maxWidth >= 720 ? 32 : 20,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1240),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Виды и подборки',
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Смотрите карточки или сразу начинайте тренировку.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          key: const Key('varieties-search'),
                          initialValue: query,
                          onChanged: (value) => setState(() => query = value),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: 'Поиск по подборкам',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (visible.isEmpty)
                          _VarietyEmptyState(query: query)
                        else
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: visible.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount:
                                      (min(1240.0, constraints.maxWidth - 36) /
                                              302)
                                          .floor()
                                          .clamp(1, 4),
                                  mainAxisSpacing: 16,
                                  crossAxisSpacing: 16,
                                  mainAxisExtent:
                                      170 +
                                      MediaQuery.textScalerOf(context)
                                          .scale(194),
                                ),
                            itemBuilder: (context, index) =>
                                _VarietyCard(item: visible[index]),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _VarietyCard extends StatelessWidget {
  const _VarietyCard({required this.item});

  final _VarietyItem item;

  void _open(BuildContext context, {required bool play}) {
    if (item.kind case final kind?) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VarietyPractice(kind: kind, play: play),
        ),
      );
      return;
    }
    context.push('/play/${item.id}${play ? '' : '?read=1'}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                    item.section,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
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
                          label: const FittedBox(child: Text('Смотреть')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          key: Key('variety-${item.slug}-train'),
                          onPressed: () => _open(context, play: true),
                          icon: const Icon(Icons.play_arrow_rounded, size: 18),
                          label: const Text('Играть'),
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

class _VarietyEmptyState extends StatelessWidget {
  const _VarietyEmptyState({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Column(
        children: [
          const Icon(Icons.search_off_outlined, size: 44),
          const SizedBox(height: 12),
          Text('По запросу «$query» ничего не найдено.'),
        ],
      ),
    ),
  );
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

  String get slug => kind ?? id;

  String get cover =>
      asset ?? 'assets/quizipedia/${homeChapterIndex['play/$id']!.first[5]}';

  bool matches(String value) {
    final query = value.trim().toLowerCase().replaceAll('ё', 'е');
    if (query.isEmpty) return true;
    return '$title $description $section ${_visualSets[kind]?.map((x) => x.$1).join(' ') ?? ''}'
        .toLowerCase()
        .replaceAll('ё', 'е')
        .contains(query);
  }
}

const _varietyItems = <_VarietyItem>[
  _VarietyItem.practice(
    id: 'cakes',
    kind: 'cakes',
    title: 'Торты',
    description: 'Классика, слои и узнаваемые десерты.',
    section: 'Новое',
    icon: Icons.cake_outlined,
    asset: 'assets/quizipedia/variety-cakes-02.webp',
  ),
  _VarietyItem.practice(
    id: 'pastries',
    kind: 'pastries',
    title: 'Пирожные',
    description: 'Небольшие десерты со всего мира.',
    section: 'Новое',
    icon: Icons.bakery_dining_outlined,
    asset: 'assets/quizipedia/variety-pastries-02.webp',
  ),
  _VarietyItem.practice(
    id: 'hair',
    kind: 'hair',
    title: 'Причёски',
    description: 'Стили, силуэты и известные укладки.',
    section: 'Новое',
    icon: Icons.content_cut_outlined,
    asset: 'assets/quizipedia/variety-hair-03.webp',
  ),
  _VarietyItem.practice(
    id: "burgers",
    kind: "burgers",
    title: "Бургеры",
    description: "От классики до рисовых булочек",
    section: 'Новое',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-burgers-02.webp",
  ),
  _VarietyItem.practice(
    id: "sandwiches",
    kind: "sandwiches",
    title: "Бутерброды",
    description: "Открытые и закрытые сэндвичи мира",
    section: 'Новое',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-sandwiches-02.webp",
  ),
  _VarietyItem.practice(
    id: "drinks",
    kind: "drinks",
    title: "Алкогольные напитки",
    description: "Узнайте напиток по сырью и подаче",
    section: 'Новое',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-drinks-02.webp",
  ),
  _VarietyItem.practice(
    id: "weather",
    kind: "weather",
    title: "Погода",
    description: "Облака и явления в атмосфере",
    section: 'Новое',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-weather-02.webp",
  ),
  _VarietyItem.practice(
    id: "fruit",
    kind: "fruit",
    title: "Фрукты",
    description: "Сравните кожуру и мякоть плодов",
    section: 'Новое',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-fruit-02.webp",
  ),
  _VarietyItem.practice(
    id: "apples",
    kind: "apples",
    title: "Сорта яблок",
    description: "Подсказки о вкусе и происхождении",
    section: 'Новое',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/variety-apples-02.webp",
  ),
  _VarietyItem.practice(
    id: "branding",
    kind: "branding",
    title: "Бренды",
    description: "Выберите логотип по описанию",
    section: 'Новое',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/media-brands-apple.png",
  ),
  _VarietyItem.practice(
    id: "mixes",
    kind: "mixes",
    title: "Коктейли по составу",
    description: "61 классический и современный микс",
    section: 'Новое',
    icon: Icons.collections_outlined,
    asset: "assets/quizipedia/drink-mojito.webp",
  ),
  _VarietyItem.practice(
    id: "beverages",
    kind: "beverages",
    title: "Напитки мира",
    description: "69 напитков из разных стран",
    section: 'Новое',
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
