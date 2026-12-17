part of 'main.dart';

List<String> _ingredientsFor(_Specimen card, bool ru) {
  final pair = _ingredients[card.entry.asset];
  return (ru ? pair?.$1 : pair?.$2) ?? const [];
}

String _cardSummary(_Specimen card, bool ru) {
  final ingredients = _ingredientsFor(card, ru);
  if (ingredients.isNotEmpty) return ingredients.join(' · ');
  final hint = _recognitionHint(card.entry, ru);
  if (hint != null) return hint;
  final fact = card.entry.fact.trim();
  final source = _showCollectionFact(fact, ru) && fact.length >= 22
      ? fact
      : card.note.isNotEmpty
      ? card.note
      : card.where.isNotEmpty
      ? card.where
      : _showCollectionFact(fact, ru)
      ? fact
      : '';
  return source.split('\n').first.replaceAll('**', '').trim();
}

class _RecipeButton extends StatelessWidget {
  const _RecipeButton(this.item, this.cards, this.ru);
  final _VarietyItem item;
  final List<_Specimen> cards;
  final bool ru;
  @override
  Widget build(BuildContext context) {
    final pool = cards.where((c) => _ingredientsFor(c, ru).isNotEmpty).toList();
    if (pool.length < 6) return const SizedBox.shrink();
    return FilledButton.tonalIcon(
      icon: const Icon(Icons.restaurant_menu),
      label: Text(
        ru
            ? 'Угадать по составу · ${pool.length}'
            : 'Guess by ingredients · ${pool.length}',
      ),
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _CollectionRound(item, pool, ru, ingredients: true),
        ),
      ),
    );
  }
}

class _RecipeMenu extends StatelessWidget {
  const _RecipeMenu(this.ru);
  final bool ru;
  @override
  Widget build(BuildContext context) => PopupMenuButton<_VarietyItem>(
    tooltip: ru ? 'Квизы по составу' : 'Ingredient quizzes',
    icon: const Icon(Icons.restaurant_menu),
    itemBuilder: (_) => [
      for (final item in _varietyItems)
        if (_recipeKinds.contains(item.slug))
          PopupMenuItem(value: item, child: Text(item.label(ru))),
    ],
    onSelected: (item) async {
      final cards = await _loadCards(DefaultAssetBundle.of(context), item, ru);
      if (!context.mounted) return;
      final pool = cards
          .where((c) => _ingredientsFor(c, ru).isNotEmpty)
          .toList();
      if (pool.length < 6) {
        context.push('/varieties/${item.slug}');
        return;
      }
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => _CollectionRound(item, pool, ru, ingredients: true),
        ),
      );
    },
  );
}

const _recipeKinds = <String>{"cocktails", "pastadishes", "soups"};
const _ingredients = <String, (List<String>, List<String>)>{
  "assets/quizipedia/drink-mojito.webp": (
    [
      "45 мл белого кубинского рома",
      "20 мл свежего сока лайма",
      "6 веточек мяты",
      "2 ч. л. белого тростникового сахара",
      "содовая и лёд",
    ],
    ["white rum", "lime", "mint", "cane sugar", "soda"],
  ),
  "assets/quizipedia/drink-negroni.webp": (
    ["30 мл джина", "30 мл Campari", "30 мл красного сладкого вермута", "лёд"],
    ["gin", "Campari", "sweet vermouth"],
  ),
  "assets/quizipedia/drink-daiquiri.webp": (
    [
      "60 мл белого кубинского рома",
      "20 мл свежего сока лайма",
      "2 барные ложки мелкого сахара",
      "лёд",
    ],
    ["white rum", "lime", "sugar"],
  ),
  "assets/quizipedia/drink-margarita.webp": (
    [
      "50 мл текилы из 100% агавы",
      "20 мл трипл-сека",
      "15 мл свежего сока лайма",
      "лёд и соль по желанию",
    ],
    ["tequila", "triple sec", "lime"],
  ),
  "assets/quizipedia/drink-moscow-mule.webp": (
    ["45 мл водки", "120 мл имбирного пива", "10 мл свежего сока лайма", "лёд"],
    ["vodka", "ginger beer", "lime"],
  ),
  "assets/quizipedia/drink-cuba-libre.webp": (
    ["50 мл белого рома", "120 мл колы", "10 мл свежего сока лайма", "лёд"],
    ["white rum", "cola", "lime"],
  ),
  "assets/quizipedia/drink-espresso-martini.webp": (
    [
      "50 мл водки",
      "30 мл кофейного ликёра Kahlúa",
      "10 мл сахарного сиропа",
      "1 порция крепкого эспрессо",
      "лёд",
    ],
    ["vodka", "coffee liqueur", "sugar syrup", "espresso"],
  ),
  "assets/quizipedia/drink-pina-colada.webp": (
    [
      "50 мл белого рома",
      "30 мл кокосовых сливок",
      "50 мл свежего ананасового сока",
      "лёд",
    ],
    ["white rum", "coconut cream", "pineapple"],
  ),
  "assets/quizipedia/drink-aperol-spritz.webp": (
    ["90 мл просекко", "60 мл Aperol", "немного содовой", "лёд"],
    ["Prosecco", "Aperol", "soda"],
  ),
  "assets/quizipedia/drink-whiskey-sour.webp": (
    [
      "45 мл бурбона",
      "25 мл свежего лимонного сока",
      "20 мл сахарного сиропа",
      "лёд",
      "несколько капель пастеризованного яичного белка по желанию",
    ],
    ["bourbon", "lemon", "syrup", "optional egg white"],
  ),
  "assets/quizipedia/drink-americano.webp": (
    [
      "30 мл Campari",
      "30 мл красного сладкого вермута",
      "немного содовой",
      "лёд",
    ],
    ["Campari", "sweet vermouth", "soda"],
  ),
  "assets/quizipedia/drink-cosmopolitan.webp": (
    [
      "40 мл цитрусовой водки",
      "15 мл Cointreau",
      "15 мл свежего сока лайма",
      "30 мл клюквенного сока",
      "лёд",
    ],
    ["citrus vodka", "Cointreau", "lime", "cranberry"],
  ),
  "assets/quizipedia/drink-manhattan.webp": (
    [
      "50 мл ржаного виски",
      "20 мл красного сладкого вермута",
      "1 дэш биттера Angostura",
      "лёд",
    ],
    ["rye whiskey", "sweet vermouth", "Angostura"],
  ),
  "assets/quizipedia/drink-sidecar.webp": (
    [
      "50 мл коньяка",
      "20 мл трипл-сека",
      "20 мл свежего лимонного сока",
      "лёд",
    ],
    ["cognac", "triple sec", "lemon"],
  ),
  "assets/quizipedia/drink-bellini.webp": (
    ["100 мл просекко", "50 мл пюре из белых персиков", "лёд"],
    ["Prosecco", "white peach purée"],
  ),
  "assets/quizipedia/drink-old-fashioned.webp": (
    [
      "45 мл бурбона или ржаного виски",
      "1 кубик сахара",
      "несколько дэшей биттера Angostura",
      "несколько капель воды",
      "лёд",
    ],
    ["whiskey", "sugar cube", "Angostura", "water"],
  ),
  "assets/quizipedia/drink-dry-martini.webp": (
    ["60 мл джина", "10 мл сухого вермута", "лёд"],
    ["gin", "dry vermouth"],
  ),
  "assets/quizipedia/drink-french-75.webp": (
    [
      "30 мл джина",
      "15 мл свежего лимонного сока",
      "15 мл сахарного сиропа",
      "60 мл шампанского",
      "лёд для шейкера",
    ],
    ["gin", "lemon", "syrup", "champagne"],
  ),
  "assets/quizipedia/drink-bloody-mary.webp": (
    [
      "45 мл водки",
      "90 мл томатного сока",
      "15 мл свежего лимонного сока",
      "2 дэша вустерского соуса",
      "соус табаско, сельдерейная соль и перец по вкусу",
      "лёд",
    ],
    ["vodka", "tomato juice", "lemon", "Worcestershire sauce", "Tabasco"],
  ),
  "assets/quizipedia/drink-caipirinha.webp": (
    [
      "60 мл кашасы",
      "1 лайм, нарезанный мелкими дольками",
      "4 ч. л. белого тростникового сахара",
      "колотый лёд",
    ],
    ["cachaça", "lime", "cane sugar"],
  ),
  "assets/quizipedia/drink-paloma.webp": (
    [
      "50 мл текилы из 100% агавы",
      "5 мл свежего сока лайма",
      "щепотка соли",
      "100 мл содовой из розового грейпфрута",
      "лёд",
    ],
    ["tequila", "lime", "salt", "pink grapefruit soda"],
  ),
  "assets/quizipedia/drink-black-russian.webp": (
    ["50 мл водки", "20 мл кофейного ликёра", "кубики льда"],
    ["vodka", "coffee liqueur"],
  ),
  "assets/quizipedia/drink-aviation.webp": (
    [
      "45 мл джина",
      "15 мл ликёра Luxardo Maraschino",
      "15 мл свежего лимонного сока",
      "1 барная ложка фиалкового ликёра",
      "лёд",
    ],
    ["gin", "maraschino", "lemon", "violet liqueur"],
  ),
  "assets/quizipedia/drink-boulevardier.webp": (
    [
      "45 мл бурбона или ржаного виски",
      "30 мл Campari",
      "30 мл красного сладкого вермута",
      "лёд",
    ],
    ["bourbon", "Campari", "sweet vermouth"],
  ),
  "assets/quizipedia/drink-alexander.webp": (
    ["30 мл коньяка", "30 мл тёмного какао-ликёра", "30 мл сливок", "лёд"],
    ["cognac", "brown crème de cacao", "cream"],
  ),
  "assets/quizipedia/drink-angel-face.webp": (
    ["30 мл джина", "30 мл абрикосового бренди", "30 мл кальвадоса", "лёд"],
    ["gin", "apricot brandy", "Calvados"],
  ),
  "assets/quizipedia/drink-bees-knees.webp": (
    [
      "52,5 мл сухого джина",
      "2 ч. л. медового сиропа",
      "22,5 мл свежего лимонного сока",
      "22,5 мл свежего апельсинового сока",
      "лёд",
    ],
    ["gin", "honey", "lemon", "orange"],
  ),
  "assets/quizipedia/drink-bramble.webp": (
    [
      "50 мл джина",
      "25 мл свежего лимонного сока",
      "12,5 мл сахарного сиропа",
      "15 мл ежевичного ликёра",
      "лёд",
    ],
    ["gin", "lemon", "syrup", "blackberry liqueur"],
  ),
  "assets/quizipedia/drink-clover-club.webp": (
    [
      "45 мл джина",
      "15 мл малинового сиропа",
      "15 мл свежего лимонного сока",
      "несколько капель пастеризованного белка",
      "лёд",
    ],
    ["gin", "raspberry syrup", "lemon", "egg white"],
  ),
  "assets/quizipedia/drink-dark-n-stormy.webp": (
    ["60 мл тёмного рома Goslings", "100 мл имбирного пива", "лёд"],
    ["dark rum", "ginger beer"],
  ),
  "assets/quizipedia/drink-fernandito.webp": (
    ["50 мл Fernet-Branca", "кола до верха стакана", "лёд"],
    ["Fernet-Branca", "cola"],
  ),
  "assets/quizipedia/drink-french-martini.webp": (
    [
      "45 мл водки",
      "15 мл малинового ликёра",
      "15 мл свежего ананасового сока",
      "лёд",
    ],
    ["vodka", "raspberry liqueur", "pineapple"],
  ),
  "assets/quizipedia/drink-garibaldi.webp": (
    ["45 мл Campari", "120 мл свежего апельсинового сока", "лёд"],
    ["Campari", "orange juice"],
  ),
  "assets/quizipedia/drink-gin-basil-smash.webp": (
    [
      "60 мл джина",
      "22,5 мл свежего лимонного сока",
      "22,5 мл сахарного сиропа",
      "10 листьев базилика",
      "лёд",
    ],
    ["gin", "lemon", "syrup", "basil"],
  ),
  "assets/quizipedia/drink-grasshopper.webp": (
    [
      "20 мл белого какао-ликёра",
      "20 мл зелёного мятного ликёра",
      "20 мл сливок",
      "лёд",
    ],
    ["white crème de cacao", "green crème de menthe", "cream"],
  ),
  "assets/quizipedia/drink-hanky-panky.webp": (
    [
      "45 мл сухого лондонского джина",
      "45 мл красного сладкого вермута",
      "7,5 мл фернета",
      "лёд",
    ],
    ["London dry gin", "sweet vermouth", "fernet"],
  ),
  "assets/quizipedia/drink-irish-coffee.webp": (
    [
      "50 мл ирландского виски",
      "120 мл свежего горячего чёрного кофе",
      "50 мл холодных жирных сливок",
      "1 ч. л. сахара",
    ],
    ["Irish whiskey", "hot coffee", "cream", "sugar"],
  ),
  "assets/quizipedia/drink-kir.webp": (
    [
      "90 мл сухого белого вина",
      "10 мл черносмородинового ликёра crème de cassis",
    ],
    ["dry white wine", "crème de cassis"],
  ),
  "assets/quizipedia/drink-last-word.webp": (
    [
      "22,5 мл джина",
      "22,5 мл зелёного шартрёза",
      "22,5 мл ликёра Luxardo Maraschino",
      "22,5 мл свежего сока лайма",
      "лёд",
    ],
    ["gin", "green Chartreuse", "maraschino", "lime"],
  ),
  "assets/quizipedia/drink-mai-tai.webp": (
    [
      "30 мл янтарного ямайского рома",
      "30 мл мартиникского рома из патоки",
      "15 мл апельсинового кюрасао",
      "15 мл миндального сиропа оржат",
      "30 мл свежего сока лайма",
      "7,5 мл сахарного сиропа",
      "лёд",
    ],
    [
      "Jamaican rum",
      "Martinique rum",
      "orange curaçao",
      "orgeat",
      "lime",
      "syrup",
    ],
  ),
  "assets/quizipedia/drink-mimosa.webp": (
    ["75 мл свежего апельсинового сока", "75 мл охлаждённого просекко"],
    ["orange juice", "Prosecco"],
  ),
  "assets/quizipedia/drink-mint-julep.webp": (
    [
      "60 мл бурбона",
      "4 веточки свежей мяты",
      "1 ч. л. сахарной пудры",
      "2 ч. л. воды",
      "колотый лёд",
    ],
    ["bourbon", "mint", "powdered sugar", "water"],
  ),
  "assets/quizipedia/drink-naked-famous.webp": (
    [
      "22,5 мл мескаля",
      "22,5 мл жёлтого шартрёза",
      "22,5 мл Aperol",
      "22,5 мл свежего сока лайма",
      "лёд",
    ],
    ["mezcal", "yellow Chartreuse", "Aperol", "lime"],
  ),
  "assets/quizipedia/drink-old-cuban.webp": (
    [
      "6–8 листьев мяты",
      "45 мл выдержанного рома",
      "22,5 мл свежего сока лайма",
      "30 мл сахарного сиропа",
      "2 дэша Angostura",
      "60 мл шампанского брют или просекко",
      "лёд",
    ],
    ["mint", "aged rum", "lime", "syrup", "Angostura", "champagne"],
  ),
  "assets/quizipedia/drink-paper-plane.webp": (
    [
      "30 мл бурбона",
      "30 мл Amaro Nonino",
      "30 мл Aperol",
      "30 мл свежего лимонного сока",
      "лёд",
    ],
    ["bourbon", "Amaro Nonino", "Aperol", "lemon"],
  ),
  "assets/quizipedia/drink-penicillin.webp": (
    [
      "60 мл купажированного шотландского виски",
      "7,5 мл Lagavulin 16",
      "22,5 мл свежего лимонного сока",
      "22,5 мл медового сиропа",
      "2–3 тонких ломтика свежего имбиря",
      "лёд",
    ],
    ["blended Scotch", "Islay whisky", "lemon", "honey syrup", "ginger"],
  ),
  "assets/quizipedia/drink-pisco-sour.webp": (
    [
      "60 мл писко",
      "30 мл свежего лимонного сока",
      "20 мл сахарного сиропа",
      "1 сырой яичный белок, предпочтительно пастеризованный",
      "лёд",
    ],
    ["pisco", "lemon", "syrup", "egg white"],
  ),
  "assets/quizipedia/drink-sea-breeze.webp": (
    [
      "40 мл водки",
      "120 мл клюквенного сока",
      "30 мл грейпфрутового сока",
      "лёд",
    ],
    ["vodka", "cranberry juice", "grapefruit juice"],
  ),
  "assets/quizipedia/drink-stinger.webp": (
    ["50 мл коньяка", "20 мл белого мятного ликёра", "лёд"],
    ["cognac", "white crème de menthe"],
  ),
  "assets/quizipedia/drink-tequila-sunrise.webp": (
    [
      "45 мл текилы",
      "90 мл свежего апельсинового сока",
      "15 мл гренадина",
      "лёд",
    ],
    ["tequila", "orange juice", "grenadine"],
  ),
  "assets/quizipedia/drink-vesper.webp": (
    ["45 мл джина", "15 мл водки", "7,5 мл Lillet Blanc", "лёд"],
    ["gin", "vodka", "Lillet Blanc"],
  ),
  "assets/quizipedia/drink-white-lady.webp": (
    ["40 мл джина", "30 мл трипл-сека", "20 мл свежего лимонного сока", "лёд"],
    ["gin", "triple sec", "lemon"],
  ),
  "assets/quizipedia/var-pack-23.bin#1201378,26992": (
    ["спагетти", "гуанчале", "желтки", "пекорино романо", "чёрный перец"],
    ["spaghetti", "guanciale", "egg yolks", "pecorino romano", "black pepper"],
  ),
  "assets/quizipedia/var-pack-23.bin#1228370,31252": (
    [
      "тальятелле",
      "говядина",
      "панчетта",
      "томаты",
      "сельдерей",
      "морковь",
      "лук",
    ],
    [
      "tagliatelle",
      "beef",
      "pancetta",
      "tomatoes",
      "celery",
      "carrot",
      "onion",
    ],
  ),
  "assets/quizipedia/var-pack-23.bin#1259622,28218": (
    ["лингвине", "моллюски в раковинах", "чеснок", "белое вино", "петрушка"],
    ["linguine", "clams", "garlic", "white wine", "parsley"],
  ),
  "assets/quizipedia/var-pack-23.bin#1287840,33112": (
    ["паста", "баклажаны", "томаты", "солёная рикотта", "базилик"],
    ["pasta", "eggplant", "tomatoes", "ricotta salata", "basil"],
  ),
  "assets/quizipedia/var-pack-23.bin#1320952,29986": (
    [
      "трофье",
      "базилик",
      "кедровые орехи",
      "пармезан",
      "чеснок",
      "оливковое масло",
    ],
    ["trofie", "basil", "pine nuts", "Parmesan", "garlic", "olive oil"],
  ),
  "assets/quizipedia/var-pack-23.bin#1350938,32970": (
    ["букатини", "гуанчале", "томаты", "пекорино", "острый перец"],
    ["bucatini", "guanciale", "tomatoes", "pecorino", "chilli"],
  ),
  "assets/quizipedia/var-pack-23.bin#1383908,26764": (
    ["тоннарелли", "пекорино романо", "чёрный перец", "вода от варки пасты"],
    ["tonnarelli", "pecorino romano", "black pepper", "pasta water"],
  ),
  "assets/quizipedia/var-pack-23.bin#1410672,32878": (
    ["букатини", "сардины", "дикий фенхель", "изюм", "кедровые орехи"],
    ["bucatini", "sardines", "wild fennel", "raisins", "pine nuts"],
  ),
  "assets/quizipedia/var-pack-23.bin#1443550,30770": (
    ["спагетти", "томаты", "маслины", "каперсы", "чеснок", "анчоусы"],
    ["spaghetti", "tomatoes", "olives", "capers", "garlic", "anchovies"],
  ),
  "assets/quizipedia/var-pack-23.bin#1474320,33328": (
    ["листы яичной пасты", "мясное рагу", "бешамель", "пармезан"],
    ["egg pasta sheets", "meat ragù", "béchamel", "Parmesan"],
  ),
  "assets/quizipedia/var-pack-23.bin#1507648,33304": (
    ["ореккьетте", "ботва репы", "анчоусы", "чеснок", "острый перец"],
    ["orecchiette", "turnip greens", "anchovies", "garlic", "chilli"],
  ),
  "assets/quizipedia/var-pack-23.bin#1594906,28052": (
    ["короткая паста", "фасоль", "бульон", "сельдерей", "розмарин"],
    ["short pasta", "beans", "stock", "celery", "rosemary"],
  ),
  "assets/quizipedia/var-pack-24.bin#1379180,16370": (
    ["ригатони", "гуанчале", "пекорино романо", "чёрный перец"],
    ["rigatoni", "guanciale", "pecorino romano", "black pepper"],
  ),
  "assets/quizipedia/var-pack-24.bin#1395550,20042": (
    [
      "гречневая лапша",
      "картофель",
      "савойская капуста",
      "сыр казера",
      "сливочное масло",
    ],
    ["buckwheat pasta", "potatoes", "Savoy cabbage", "Casera cheese", "butter"],
  ),
  "assets/quizipedia/var-pack-24.bin#1415592,38636": (
    ["спагетти", "чеснок", "оливковое масло", "сушёный чили"],
    ["spaghetti", "garlic", "olive oil", "dried chilli"],
  ),
  "assets/quizipedia/var-pack-00.bin#0,54962": (
    [
      "свёкла",
      "капуста",
      "картофель",
      "морковь",
      "говяжий бульон",
      "томатная паста",
    ],
    ["beetroot", "cabbage", "potatoes", "carrot", "beef stock", "tomato paste"],
  ),
  "assets/quizipedia/var-pack-00.bin#54962,73242": (
    ["квашеная капуста", "мясной бульон", "картофель", "лук", "лавровый лист"],
    ["sauerkraut", "meat stock", "potatoes", "onion", "bay leaf"],
  ),
  "assets/quizipedia/var-pack-00.bin#128204,45588": (
    ["копчёности", "солёные огурцы", "маслины", "лимон", "каперсы"],
    ["smoked meats", "pickles", "olives", "lemon", "capers"],
  ),
  "assets/quizipedia/var-pack-00.bin#173792,37892": (
    ["квас", "огурец", "редис", "варёное яйцо", "картофель", "зелёный лук"],
    ["kvass", "cucumber", "radish", "boiled egg", "potatoes", "scallions"],
  ),
  "assets/quizipedia/var-pack-00.bin#211684,38352": (
    ["речная рыба", "картофель", "лук", "перец горошком", "лавровый лист"],
    ["freshwater fish", "potatoes", "onion", "peppercorns", "bay leaf"],
  ),
  "assets/quizipedia/var-pack-00.bin#250036,15388": (
    ["солёные огурцы", "рассол", "перловка", "говядина", "картофель"],
    ["pickled cucumbers", "brine", "pearl barley", "beef", "potatoes"],
  ),
  "assets/quizipedia/var-pack-00.bin#265424,37362": (
    ["говядина", "рис", "ткемали", "грецкие орехи", "кинза"],
    ["beef", "rice", "tkemali", "walnuts", "coriander"],
  ),
  "assets/quizipedia/var-pack-00.bin#302786,44326": (
    ["куриный бульон", "яйца", "винный уксус", "мука", "кинза"],
    ["chicken stock", "eggs", "wine vinegar", "flour", "coriander"],
  ),
  "assets/quizipedia/var-pack-00.bin#347112,28880": (
    ["сезонные овощи", "белая фасоль", "мелкая паста", "сельдерей", "кабачок"],
    [
      "seasonal vegetables",
      "white beans",
      "small pasta",
      "celery",
      "courgette",
    ],
  ),
  "assets/quizipedia/var-pack-00.bin#375992,29546": (
    [
      "сырые томаты",
      "огурец",
      "сладкий перец",
      "винный уксус",
      "оливковое масло",
    ],
    ["raw tomatoes", "cucumber", "pepper", "wine vinegar", "olive oil"],
  ),
  "assets/quizipedia/var-pack-00.bin#405538,17546": (
    [
      "томаты",
      "белый хлеб",
      "оливковое масло",
      "чеснок",
      "хамон",
      "варёное яйцо",
    ],
    ["tomatoes", "white bread", "olive oil", "garlic", "ham", "boiled egg"],
  ),
  "assets/quizipedia/var-pack-00.bin#423084,24460": (
    [
      "морская рыба разных видов",
      "фенхель",
      "шафран",
      "апельсиновая цедра",
      "чеснок",
    ],
    ["mixed sea fish", "fennel", "saffron", "orange peel", "garlic"],
  ),
  "assets/quizipedia/var-pack-00.bin#447544,20070": (
    ["лук-порей", "картофель", "сливки", "куриный бульон", "шнитт-лук"],
    ["leeks", "potatoes", "cream", "chicken stock", "chives"],
  ),
  "assets/quizipedia/var-pack-00.bin#467614,38674": (
    ["карамелизованный лук", "говяжий бульон", "багет", "грюйер"],
    ["caramelised onions", "beef stock", "baguette", "Gruyère"],
  ),
  "assets/quizipedia/var-pack-00.bin#506288,71180": (
    [
      "креветки",
      "лемонграсс",
      "галангал",
      "листья макрут-лайма",
      "чили",
      "сок лайма",
    ],
    [
      "prawns",
      "lemongrass",
      "galangal",
      "makrut lime leaves",
      "chilli",
      "lime juice",
    ],
  ),
  "assets/quizipedia/var-pack-00.bin#577468,21452": (
    ["курица", "кокосовое молоко", "галангал", "лемонграсс", "грибы"],
    ["chicken", "coconut milk", "galangal", "lemongrass", "mushrooms"],
  ),
  "assets/quizipedia/var-pack-00.bin#598920,59488": (
    ["говяжьи кости", "плоская рисовая лапша", "бадьян", "корица", "имбирь"],
    ["beef bones", "flat rice noodles", "star anise", "cinnamon", "ginger"],
  ),
  "assets/quizipedia/var-pack-00.bin#658408,40604": (
    [
      "щелочная пшеничная лапша",
      "свиной бульон",
      "тясю",
      "маринованное яйцо",
      "нори",
    ],
    ["alkaline wheat noodles", "pork stock", "chashu", "marinated egg", "nori"],
  ),
  "assets/quizipedia/var-pack-00.bin#699012,28632": (
    ["даси", "ферментированная соевая паста", "тофу", "вакаме"],
    ["dashi", "fermented soybean paste", "tofu", "wakame"],
  ),
  "assets/quizipedia/var-pack-00.bin#727644,35044": (
    ["лапша", "кокосовое молоко", "паста карри", "креветки", "жареный тофу"],
    ["noodles", "coconut milk", "curry paste", "prawns", "fried tofu"],
  ),
  "assets/quizipedia/var-pack-00.bin#762688,28262": (
    ["двустворчатые моллюски", "сливки", "картофель", "бекон", "сельдерей"],
    ["clams", "cream", "potatoes", "bacon", "celery"],
  ),
  "assets/quizipedia/var-pack-00.bin#790950,18690": (
    ["копчёная пикша", "картофель", "молоко", "лук"],
    ["smoked haddock", "potatoes", "milk", "onion"],
  ),
  "assets/quizipedia/var-pack-00.bin#809640,52028": (
    ["курица", "три сорта картофеля", "кукуруза", "гуаскас", "каперсы"],
    ["chicken", "three kinds of potato", "corn", "guasca", "capers"],
  ),
  "assets/quizipedia/var-pack-00.bin#861668,28584": (
    ["никстамализованная кукуруза", "свинина", "сушёный чили", "редис", "лайм"],
    ["hominy", "pork", "dried chillies", "radish", "lime"],
  ),
  "assets/quizipedia/var-pack-01.bin#0,69320": (
    ["баранина", "нут", "томаты", "морковь", "вермишель"],
    ["lamb", "chickpeas", "tomatoes", "carrot", "vermicelli"],
  ),
  "assets/quizipedia/var-pack-01.bin#69320,8678": (
    ["кислое молоко", "огурцы", "чеснок", "укроп", "грецкие орехи"],
    ["yogurt", "cucumbers", "garlic", "dill", "walnuts"],
  ),
  "assets/quizipedia/var-pack-01.bin#77998,48144": (
    ["курица", "порей", "морковь", "сливки", "яичные желтки"],
    ["chicken", "leeks", "carrots", "cream", "egg yolks"],
  ),
  "assets/quizipedia/var-pack-01.bin#126142,38226": (
    ["чёрная листовая капуста", "чёрствый хлеб", "фасоль каннеллини", "томаты"],
    ["Tuscan kale", "stale bread", "cannellini beans", "tomatoes"],
  ),
  "assets/quizipedia/var-pack-01.bin#164368,33984": (
    ["тонко нарезанная капуста", "картофель", "чорису", "оливковое масло"],
    ["shredded greens", "potatoes", "chouriço", "olive oil"],
  ),
  "assets/quizipedia/var-pack-01.bin#198352,20860": (
    ["мягкий тофу", "кочукару", "моллюски", "яйцо", "зелёный лук"],
    ["soft tofu", "gochugaru", "clams", "egg", "scallions"],
  ),
  "assets/quizipedia/var-pack-01.bin#219212,42652": (
    ["целый цыплёнок", "женьшень", "клейкий рис", "зизифус", "чеснок"],
    ["whole chicken", "ginseng", "sticky rice", "jujube", "garlic"],
  ),
  "assets/quizipedia/var-pack-01.bin#261864,33198": (
    ["тамаринд", "свинина", "водяной шпинат", "редька", "окра"],
    ["tamarind", "pork", "water spinach", "radish", "okra"],
  ),
  "assets/quizipedia/var-pack-01.bin#295062,69270": (
    [
      "круглая рисовая лапша",
      "говядина",
      "лемонграсс",
      "креветочная паста",
      "чили",
    ],
    ["round rice noodles", "beef", "lemongrass", "shrimp paste", "chilli"],
  ),
  "assets/quizipedia/var-pack-01.bin#364332,59966": (
    ["креветки", "молоко", "картофель", "кукуруза", "яйцо", "андская мята"],
    ["prawns", "milk", "potatoes", "corn", "egg", "huacatay"],
  ),
  "assets/quizipedia/var-pack-01.bin#424298,78580": (
    [
      "яичная лапша двух текстур",
      "курица",
      "кокосовое карри",
      "маринованная горчица",
    ],
    [
      "boiled and fried egg noodles",
      "chicken",
      "coconut curry",
      "pickled mustard greens",
    ],
  ),
  "assets/quizipedia/var-pack-26.bin#1245866,41346": (
    [
      "толстая паста ручной раскатки",
      "крупный тосканский чеснок",
      "томаты",
      "оливковое масло",
    ],
    ["thick hand-rolled pasta", "large Tuscan garlic", "tomatoes", "olive oil"],
  ),
  "assets/quizipedia/var-pack-26.bin#1287212,39604": (
    ["толстые спагетти", "лук", "сардины или анчоусы", "оливковое масло"],
    ["thick spaghetti", "onion", "sardines or anchovies", "olive oil"],
  ),
  "assets/quizipedia/var-pack-26.bin#1326816,39240": (
    ["яичное тесто", "мясная начинка", "сыр", "шалфей", "сливочное масло"],
    ["egg pasta dough", "meat filling", "cheese", "sage", "butter"],
  ),
  "assets/quizipedia/var-pack-26.bin#1366056,38494": (
    ["яичная паста", "тыква", "амаретти", "mostarda", "пармиджано"],
    ["egg pasta", "squash", "amaretti", "mostarda", "Parmigiano"],
  ),
  "assets/quizipedia/var-pack-26.bin#1404550,42598": (
    ["тесто из семолины", "картофель", "пекорино", "мята"],
    ["semolina dough", "potato", "pecorino", "mint"],
  ),
  "assets/quizipedia/var-pack-26.bin#1447148,42716": (
    ["листы пасты", "мясное рагу", "бешамель", "пармиджано", "куриные потроха"],
    ["pasta sheets", "meat ragù", "béchamel", "Parmigiano", "chicken giblets"],
  ),
  "assets/quizipedia/var-pack-26.bin#1489864,32314": (
    ["панировочные сухари", "яйца", "пармиджано", "бульон", "мускатный орех"],
    ["breadcrumbs", "eggs", "Parmigiano", "broth", "nutmeg"],
  ),
  "assets/quizipedia/var-pack-26.bin#1522178,34022": (
    ["тонкая яичная лапша", "яичные желтки", "сливочное масло", "трюфель"],
    ["fine egg noodles", "egg yolks", "butter", "truffle"],
  ),
  "assets/quizipedia/var-pack-26.bin#1556200,41188": (
    [
      "спагетти",
      "цукини",
      "provolone del Monaco",
      "базилик",
      "оливковое масло",
    ],
    ["spaghetti", "zucchini", "provolone del Monaco", "basil", "olive oil"],
  ),
  "assets/quizipedia/var-pack-26.bin#1597388,48082": (
    ["паста", "гуанчале", "колбаса", "яйцо", "пекорино", "томаты"],
    ["pasta", "guanciale", "sausage", "egg", "pecorino", "tomatoes"],
  ),
  "assets/quizipedia/var-pack-26.bin#1645470,20466": (
    ["тесто на яйцах", "мясная начинка", "пармиджано", "мясной бульон"],
    ["egg dough", "meat filling", "Parmigiano", "meat broth"],
  ),
  "assets/quizipedia/var-pack-26.bin#1665936,39952": (
    ["клёцки из муки и сухарей", "фасоль", "томаты", "лук", "оливковое масло"],
    [
      "flour and breadcrumb dumplings",
      "beans",
      "tomatoes",
      "onion",
      "olive oil",
    ],
  ),
  "assets/quizipedia/var-pack-26.bin#1705888,37462": (
    [
      "бульон",
      "тофу",
      "древесные грибы",
      "яйцо",
      "рисовый уксус",
      "белый перец",
    ],
    [
      "broth",
      "tofu",
      "wood ear mushrooms",
      "egg",
      "rice vinegar",
      "white pepper",
    ],
  ),
  "assets/quizipedia/var-pack-26.bin#1743350,38592": (
    ["кимчи", "свинина или тунец", "тофу", "кочуджан", "зелёный лук"],
    ["kimchi", "pork or tuna", "tofu", "gochujang", "spring onion"],
  ),
  "assets/quizipedia/var-pack-26.bin#1781942,37478": (
    ["свинина", "мисо", "даси", "дайкон", "морковь", "конняку"],
    ["pork", "miso", "dashi", "daikon", "carrot", "konnyaku"],
  ),
  "assets/quizipedia/var-pack-26.bin#1819420,47964": (
    ["курица", "куркума", "рисовая лапша", "яйцо", "лайм", "лук"],
    ["chicken", "turmeric", "rice noodles", "egg", "lime", "onion"],
  ),
  "assets/quizipedia/var-pack-26.bin#1867384,43348": (
    [
      "рыбный бульон",
      "рисовая лапша",
      "рыба",
      "банановый стебель",
      "нутовая мука",
    ],
    ["fish broth", "rice noodles", "fish", "banana stem", "chickpea flour"],
  ),
  "assets/quizipedia/var-pack-26.bin#1910732,39362": (
    ["картофель", "сыр", "молоко", "авокадо", "лук"],
    ["potato", "cheese", "milk", "avocado", "onion"],
  ),
  "assets/quizipedia/var-pack-26.bin#1950094,43390": (
    ["томаты", "чечевица", "нут", "зелень", "баранина или говядина"],
    ["tomatoes", "lentils", "chickpeas", "herbs", "lamb or beef"],
  ),
  "assets/quizipedia/var-pack-26.bin#1993484,47488": (
    ["тархана", "вода или бульон", "сливочное масло", "сушёная мята", "чили"],
    ["tarhana", "water or stock", "butter", "dried mint", "chilli"],
  ),
  "assets/quizipedia/var-pack-26.bin#2040972,50998": (
    ["карп", "паприка", "лук", "перец", "вода"],
    ["carp", "paprika", "onion", "pepper", "water"],
  ),
};
