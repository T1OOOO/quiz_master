part of 'main.dart';

List<String> _ingredientsFor(_Specimen card, bool ru) {
  final pair = _ingredients[card.entry.asset];
  return (ru ? pair?.$1 : pair?.$2) ?? const [];
}

// Keep the compact catalogue copy separate from ingredients and instructions.
final _catalogueCopy = Expando<Future<Map<String, dynamic>>>();
final _cardCopy = Expando<List<dynamic>>();

Future<Map<String, dynamic>> _loadCopy(AssetBundle bundle) =>
    _catalogueCopy[bundle] ??= () async {
      try {
        return jsonDecode(
          await bundle.loadString('assets/quizipedia/card-copy.json'),
        ) as Map<String, dynamic>;
      } catch (_) {
        return <String, dynamic>{};
      }
    }();

String _briefText(String text) {
  final candidates = text.split(RegExp(r'(?<=[.!?])\s+|\n+'));
  for (final sentence in candidates) {
    final value = sentence.replaceAll('**', '').trim();
    if (value.length < 16 ||
        RegExp(
          r'^[•*0-9–-]|\d+\s*(мл|г\b|ml|oz)| · |^(добавьте|влейте|украсьте|смешайте|состав|ingredients|garnish|add |pour )',
          caseSensitive: false,
        ).hasMatch(value)) {
      continue;
    }
    return value;
  }
  return '';
}

String _cardSummary(_Specimen card, bool ru) {
  final copy = _cardCopy[card.entry];
  if (copy != null) return copy[ru ? 0 : 1] as String;
  for (final value in [card.entry.fact, card.note, card.where]) {
    if (!_showCollectionFact(value, ru)) continue;
    final line = _briefText(value);
    if (line.isNotEmpty) return line;
  }
  return _recognitionHint(card.entry, ru) ?? '';
}

class _OriginLine extends StatelessWidget {
  const _OriginLine(this.copy, this.ru);
  final List<dynamic>? copy;
  final bool ru;
  @override
  Widget build(BuildContext context) {
    final place = copy?[ru ? 2 : 3] as String?;
    if (place == null || place.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Row(
        children: [
          Icon(
            Icons.public_rounded,
            color: Theme.of(context).colorScheme.primary,
            size: 18,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              ru ? 'Происхождение · $place' : uiText('Origin · {0}', [place]),
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(color: Theme.of(context).colorScheme.primary),
            ),
          ),
        ],
      ),
    );
  }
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
            ? (_recipeMethods.containsKey(pool.first.entry.asset)
                  ? 'Угадать по составу и способу'
                  : 'Угадать по составу · ${pool.length}')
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
    tooltip: ru ? 'Квизы по составу' : 'Ingredient quizzes'.tr,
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

const _recipeKinds = <String>{
  "cocktails",
  "pastadishes",
  "soups",
  "pilaf",
  "sauces",
};
const _ingredients = <String, (List<String>, List<String>)>{
  "assets/quizipedia/pilaf590-8.webp": (
    ["рис", "говядина", "кинза", "лук", "растительное масло", "чёрный перец"],
    ["rice", "beef", "cilantro", "onion", "vegetable oil", "black pepper"],
  ),
  "assets/quizipedia/pilaf590-7.webp": (
    [
      "рис басмати",
      "барбарис",
      "апельсиновая цедра",
      "изюм",
      "миндаль",
      "фисташки",
      "шафран",
      "сахар",
      "масло",
    ],
    [
      "basmati rice",
      "barberries",
      "orange peel",
      "raisins",
      "almonds",
      "pistachios",
      "saffron",
      "sugar",
      "oil",
    ],
  ),
  "assets/quizipedia/pilaf590-6.webp": (
    [
      "рис",
      "курица",
      "куриный бульон",
      "миндаль",
      "сливочное масло",
      "мука",
      "яйца",
      "корица",
      "чёрный перец",
    ],
    [
      "rice",
      "chicken",
      "chicken stock",
      "almonds",
      "butter",
      "flour",
      "eggs",
      "cinnamon",
      "black pepper",
    ],
  ),
  "assets/quizipedia/pilaf590-5.webp": (
    [
      "рис басмати",
      "укроп",
      "петрушка",
      "кинза",
      "зелёный лук",
      "чеснок",
      "рыба",
      "масло",
    ],
    [
      "basmati rice",
      "dill",
      "parsley",
      "cilantro",
      "scallions",
      "garlic",
      "fish",
      "oil",
    ],
  ),
  "assets/quizipedia/pilaf590-4.webp": (
    ["рис басмати", "чечевица", "финики", "изюм", "лук", "корица", "масло"],
    ["basmati rice", "lentils", "dates", "raisins", "onion", "cinnamon", "oil"],
  ),
  "assets/quizipedia/pilaf590-3.webp": (
    [
      "рис басмати",
      "садовые бобы",
      "укроп",
      "шафран",
      "баранья голень",
      "лук",
      "масло",
    ],
    [
      "basmati rice",
      "fava beans",
      "dill",
      "saffron",
      "lamb shank",
      "onion",
      "oil",
    ],
  ),
  "assets/quizipedia/pilaf590-2.webp": (
    [
      "рис басмати",
      "стручковая фасоль",
      "говядина",
      "томатная паста",
      "лук",
      "куркума",
      "корица",
      "масло",
    ],
    [
      "basmati rice",
      "green beans",
      "beef",
      "tomato paste",
      "onion",
      "turmeric",
      "cinnamon",
      "oil",
    ],
  ),
  "assets/quizipedia/pilaf590-1.webp": (
    [
      "рис басмати",
      "вишня",
      "сахар",
      "шафран",
      "говяжий фарш",
      "лук",
      "фисташки",
      "масло",
    ],
    [
      "basmati rice",
      "sour cherries",
      "sugar",
      "saffron",
      "ground beef",
      "onion",
      "pistachios",
      "oil",
    ],
  ),
  "assets/quizipedia/pilaf590-0.webp": (
    [
      "рис басмати",
      "баранина",
      "морковь",
      "изюм",
      "лук",
      "зира",
      "кардамон",
      "масло",
    ],
    [
      "basmati rice",
      "lamb",
      "carrots",
      "raisins",
      "onion",
      "cumin",
      "cardamom",
      "oil",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#928958,10958": (
    ["сливочное масло", "мука", "молоко", "соль", "мускатный орех"],
    ["butter", "flour", "milk", "salt", "nutmeg"],
  ),
  "assets/quizipedia/var-pack-22.bin#939916,10068": (
    ["бешамель", "грюйер или эмменталь", "пармезан", "сливочное масло"],
    ["béchamel", "Gruyère or Emmental", "Parmesan", "butter"],
  ),
  "assets/quizipedia/var-pack-22.bin#949984,10216": (
    [
      "репчатый лук",
      "сливочное масло",
      "бешамель или сливки",
      "соль",
      "белый перец",
    ],
    ["onion", "butter", "béchamel or cream", "salt", "white pepper"],
  ),
  "assets/quizipedia/var-pack-22.bin#960200,10800": (
    ["бешамель", "сливки", "раковое масло", "раковые шейки", "рыбный бульон"],
    ["béchamel", "cream", "crayfish butter", "crayfish tails", "fish stock"],
  ),
  "assets/quizipedia/var-pack-22.bin#971000,7178": (
    ["сливочное масло", "мука", "светлый бульон", "соль", "белый перец"],
    ["butter", "flour", "light stock", "salt", "white pepper"],
  ),
  "assets/quizipedia/var-pack-22.bin#978178,8422": (
    ["велюте", "яичные желтки", "сливки", "лимонный сок", "белый перец"],
    ["velouté", "egg yolks", "cream", "lemon juice", "white pepper"],
  ),
  "assets/quizipedia/var-pack-22.bin#986600,5484": (
    ["куриное велюте", "жирные сливки", "сливочное масло", "лимонный сок"],
    ["chicken velouté", "heavy cream", "butter", "lemon juice"],
  ),
  "assets/quizipedia/var-pack-22.bin#992084,11526": (
    [
      "рыбное велюте",
      "отвар грибов",
      "бульон мидий или устриц",
      "сливки",
      "желтки",
      "лимон",
    ],
    [
      "fish velouté",
      "mushroom liquor",
      "mussel or oyster stock",
      "cream",
      "yolks",
      "lemon",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1003610,10954": (
    [
      "куриное велюте",
      "шампиньоны",
      "отвар грибов",
      "желтки",
      "сливки",
      "лимон",
      "петрушка",
    ],
    [
      "chicken velouté",
      "mushrooms",
      "mushroom liquor",
      "yolks",
      "cream",
      "lemon",
      "parsley",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1014564,9654": (
    [
      "сухое белое вино",
      "лук-шалот",
      "рыбный бульон",
      "рыбное велюте",
      "сливочное масло",
      "лимон",
    ],
    [
      "dry white wine",
      "shallot",
      "fish stock",
      "fish velouté",
      "butter",
      "lemon",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1024218,5908": (
    [
      "яичные желтки",
      "осветлённое сливочное масло",
      "лимонный сок",
      "вода",
      "соль",
      "кайенский перец",
    ],
    [
      "egg yolks",
      "clarified butter",
      "lemon juice",
      "water",
      "salt",
      "cayenne pepper",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1030126,11180": (
    [
      "осветлённое масло",
      "желтки",
      "белый винный уксус",
      "белое вино",
      "шалот",
      "эстрагон",
      "кервель",
    ],
    [
      "clarified butter",
      "yolks",
      "white wine vinegar",
      "white wine",
      "shallot",
      "tarragon",
      "chervil",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1041306,13784": (
    [
      "сливочное масло",
      "мука",
      "коричневый бульон",
      "морковь",
      "лук",
      "сельдерей",
      "томатное пюре",
    ],
    [
      "butter",
      "flour",
      "brown stock",
      "carrot",
      "onion",
      "celery",
      "tomato purée",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1055090,12670": (
    ["эспаньоль", "коричневый телячий или говяжий бульон"],
    ["espagnole", "brown veal or beef stock"],
  ),
  "assets/quizipedia/var-pack-22.bin#1067760,13402": (
    [
      "красное сухое вино",
      "демиглас",
      "шалот",
      "тимьян",
      "лавровый лист",
      "костный мозг",
    ],
    [
      "dry red wine",
      "demi-glace",
      "shallot",
      "thyme",
      "bay leaf",
      "bone marrow",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1081162,17088": (
    [
      "демиглас или эспаньоль",
      "шампиньоны",
      "шалот",
      "масло",
      "томаты",
      "белое вино",
      "петрушка",
    ],
    [
      "demi-glace or espagnole",
      "mushrooms",
      "shallot",
      "butter",
      "tomatoes",
      "white wine",
      "parsley",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1098250,16130": (
    [
      "демиглас",
      "репчатый лук",
      "сливочное масло",
      "белое вино",
      "дижонская горчица",
    ],
    ["demi-glace", "onion", "butter", "white wine", "Dijon mustard"],
  ),
  "assets/quizipedia/var-pack-22.bin#1114380,15654": (
    [
      "эспаньоль или демиглас",
      "морковь",
      "лук",
      "сельдерей",
      "уксус",
      "тимьян",
      "лавровый лист",
      "чёрный перец",
    ],
    [
      "espagnole or demi-glace",
      "carrot",
      "onion",
      "celery",
      "vinegar",
      "thyme",
      "bay leaf",
      "black pepper",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1130034,18490": (
    ["демиглас", "мадера", "сливочное масло", "чёрный трюфель"],
    ["demi-glace", "Madeira", "butter", "black truffle"],
  ),
  "assets/quizipedia/var-pack-22.bin#1148524,12152": (
    [
      "демиглас или эспаньоль",
      "мадера",
      "шалот",
      "сливочное масло",
      "чёрный перец",
    ],
    ["demi-glace or espagnole", "Madeira", "shallot", "butter", "black pepper"],
  ),
  "assets/quizipedia/var-pack-22.bin#1160676,15696": (
    [
      "демиглас",
      "репчатый лук",
      "белое вино",
      "белый винный уксус",
      "масло",
      "петрушка",
    ],
    [
      "demi-glace",
      "onion",
      "white wine",
      "white wine vinegar",
      "butter",
      "parsley",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1176372,16382": (
    [
      "помидоры или пюре",
      "масло",
      "мука",
      "солёная свинина",
      "морковь",
      "лук",
      "чеснок",
      "бульон",
      "букет гарни",
    ],
    [
      "tomatoes or purée",
      "butter",
      "flour",
      "salt pork",
      "carrot",
      "onion",
      "garlic",
      "stock",
      "bouquet garni",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1192754,20246": (
    [
      "томаты",
      "чеснок",
      "лук",
      "оливковое масло",
      "белое вино",
      "петрушка",
      "прованские травы",
    ],
    [
      "tomatoes",
      "garlic",
      "onion",
      "olive oil",
      "white wine",
      "parsley",
      "herbes de Provence",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1213000,19314": (
    [
      "французский томатный соус",
      "демиглас",
      "ветчина",
      "говяжий язык",
      "шампиньоны",
      "чёрный трюфель",
      "масло",
    ],
    [
      "French tomato sauce",
      "demi-glace",
      "ham",
      "beef tongue",
      "mushrooms",
      "black truffle",
      "butter",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1232314,9974": (
    [
      "холодное сливочное масло",
      "белое вино",
      "белый винный уксус",
      "шалот",
      "соль",
      "белый перец",
    ],
    [
      "cold butter",
      "white wine",
      "white wine vinegar",
      "shallot",
      "salt",
      "white pepper",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1242288,14634": (
    [
      "холодное сливочное масло",
      "красное вино",
      "красный винный уксус",
      "шалот",
      "соль",
      "чёрный перец",
    ],
    [
      "cold butter",
      "red wine",
      "red wine vinegar",
      "shallot",
      "salt",
      "black pepper",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1256922,14684": (
    [
      "несолёное сливочное масло",
      "петрушка",
      "лимонный сок",
      "соль",
      "чёрный перец",
    ],
    ["unsalted butter", "parsley", "lemon juice", "salt", "black pepper"],
  ),
  "assets/quizipedia/var-pack-22.bin#1271606,18276": (
    ["сливочное масло", "лимонный сок", "петрушка", "соль", "чёрный перец"],
    ["butter", "lemon juice", "parsley", "salt", "black pepper"],
  ),
  "assets/quizipedia/var-pack-22.bin#1289882,9194": (
    [
      "яичные желтки",
      "нейтральное масло",
      "лимонный сок или уксус",
      "горчица",
      "соль",
    ],
    ["egg yolks", "neutral oil", "lemon juice or vinegar", "mustard", "salt"],
  ),
  "assets/quizipedia/var-pack-22.bin#1299076,17510": (
    [
      "майонез",
      "корнишоны",
      "каперсы",
      "горчица",
      "эстрагон",
      "кервель",
      "анчоусы по желанию",
    ],
    [
      "mayonnaise",
      "cornichons",
      "capers",
      "mustard",
      "tarragon",
      "chervil",
      "anchovies optional",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1316586,14092": (
    [
      "майонез",
      "корнишоны",
      "каперсы",
      "эстрагон",
      "укроп",
      "петрушка",
      "шнитт-лук",
      "лимонный сок",
    ],
    [
      "mayonnaise",
      "cornichons",
      "capers",
      "tarragon",
      "dill",
      "parsley",
      "chives",
      "lemon juice",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1330678,16088": (
    [
      "варёные желтки",
      "горчица",
      "нейтральное масло",
      "корнишоны",
      "каперсы",
      "петрушка",
      "кервель",
      "эстрагон",
      "уксус",
    ],
    [
      "hard-boiled yolks",
      "mustard",
      "neutral oil",
      "cornichons",
      "capers",
      "parsley",
      "chervil",
      "tarragon",
      "vinegar",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1346766,16942": (
    [
      "бульон или велюте",
      "горчица",
      "шалот",
      "каперсы",
      "петрушка",
      "эстрагон",
      "уксус",
    ],
    [
      "stock or velouté",
      "mustard",
      "shallot",
      "capers",
      "parsley",
      "tarragon",
      "vinegar",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1363708,10458": (
    [
      "чеснок",
      "оливковое масло",
      "яичный желток по французской версии",
      "лимонный сок",
      "соль",
    ],
    ["garlic", "olive oil", "egg yolk, French version", "lemon juice", "salt"],
  ),
  "assets/quizipedia/var-pack-22.bin#1374166,18896": (
    [
      "яичный желток",
      "оливковое масло",
      "чеснок",
      "шафран",
      "кайенский перец",
      "хлебный мякиш",
      "рыбный бульон",
    ],
    [
      "egg yolk",
      "olive oil",
      "garlic",
      "saffron",
      "cayenne pepper",
      "bread crumb",
      "fish stock",
    ],
  ),
  "assets/quizipedia/var-pack-22.bin#1393062,16066": (
    [
      "петрушка",
      "эстрагон",
      "кервель или мята",
      "каперсы",
      "оливковое масло",
      "уксус",
      "соль",
    ],
    [
      "parsley",
      "tarragon",
      "chervil or mint",
      "capers",
      "olive oil",
      "vinegar",
      "salt",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#1811554,46908": (
    [
      "рис",
      "баранина или говядина",
      "курдючный жир или масло",
      "красная морковь",
      "лук",
      "зира",
      "чеснок",
      "соль",
    ],
    [
      "rice",
      "lamb or beef",
      "tail fat or oil",
      "red carrots",
      "onion",
      "cumin",
      "garlic",
      "salt",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#1858462,39220": (
    [
      "рис",
      "говядина или баранина",
      "лук",
      "жёлтая и оранжевая морковь",
      "нут",
      "изюм",
      "зира",
      "чеснок",
      "перепелиные яйца",
    ],
    [
      "rice",
      "beef or lamb",
      "onion",
      "yellow and orange carrots",
      "chickpeas",
      "raisins",
      "cumin",
      "garlic",
      "quail eggs",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#1897682,42320": (
    [
      "рис",
      "баранина или говядина",
      "лук",
      "тонкая морковь",
      "нут",
      "изюм",
      "растительное масло",
      "соль",
      "специи",
    ],
    [
      "rice",
      "lamb or beef",
      "onion",
      "fine-cut carrots",
      "chickpeas",
      "raisins",
      "vegetable oil",
      "salt",
      "spices",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#1940002,44686": (
    [
      "рис",
      "баранина на кости",
      "жёлтая морковь",
      "нут",
      "лук",
      "курдючный жир",
      "зира",
      "барбарис",
      "изюм",
      "чеснок",
      "перепелиные яйца",
    ],
    [
      "rice",
      "bone-in lamb",
      "yellow carrots",
      "chickpeas",
      "onion",
      "tail fat",
      "cumin",
      "barberries",
      "raisins",
      "garlic",
      "quail eggs",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#1984688,50548": (
    [
      "рис",
      "баранина или говядина",
      "морковь",
      "лук",
      "масло или курдючный жир",
      "зира",
      "чеснок",
      "нут",
      "изюм",
    ],
    [
      "rice",
      "lamb or beef",
      "carrots",
      "onion",
      "oil or tail fat",
      "cumin",
      "garlic",
      "chickpeas",
      "raisins",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#2035236,40348": (
    ["рис", "нут", "баранина", "морковь", "лук", "жир", "соль", "специи"],
    ["rice", "chickpeas", "lamb", "carrots", "onion", "fat", "salt", "spices"],
  ),
  "assets/quizipedia/var-pack-25.bin#2075584,49870": (
    [
      "рис",
      "лаваш",
      "баранина или курица",
      "лук",
      "сливочное масло",
      "шафран",
      "изюм",
      "курага",
      "чернослив",
      "каштан или орехи",
      "соль",
    ],
    [
      "rice",
      "lavash",
      "lamb or chicken",
      "onion",
      "butter",
      "saffron",
      "raisins",
      "dried apricots",
      "prunes",
      "chestnuts or nuts",
      "salt",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#2125454,52708": (
    [
      "рис",
      "курица или баранина",
      "грецкие орехи",
      "гранатовый соус наршараб",
      "лук",
      "шафран",
      "корица",
      "сливочное масло",
      "соль",
      "перец",
    ],
    [
      "rice",
      "chicken or lamb",
      "walnuts",
      "narsharab pomegranate molasses",
      "onion",
      "saffron",
      "cinnamon",
      "butter",
      "salt",
      "pepper",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#2178162,48514": (
    [
      "рис",
      "баранина",
      "лук",
      "каштаны",
      "чернослив",
      "курага",
      "шафран",
      "сливочное масло",
      "абгора или кислый сок",
      "соль",
      "перец",
    ],
    [
      "rice",
      "lamb",
      "onion",
      "chestnuts",
      "prunes",
      "dried apricots",
      "saffron",
      "butter",
      "abgora or sour juice",
      "salt",
      "pepper",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#2226676,49756": (
    [
      "рис",
      "баранина",
      "шпинат",
      "щавель",
      "кинза",
      "сельдерей",
      "лук",
      "абгора",
      "шафран",
      "сливочное масло",
      "соль",
      "перец",
    ],
    [
      "rice",
      "lamb",
      "spinach",
      "sorrel",
      "cilantro",
      "celery",
      "onion",
      "abgora",
      "saffron",
      "butter",
      "salt",
      "pepper",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#2276432,47314": (
    [
      "басмати",
      "курица",
      "барбарис zereshk",
      "шафран",
      "лук",
      "томатная паста",
      "сливочное масло",
      "сахар",
      "соль",
      "перец",
    ],
    [
      "basmati rice",
      "chicken",
      "zereshk barberries",
      "saffron",
      "onion",
      "tomato paste",
      "butter",
      "sugar",
      "salt",
      "pepper",
    ],
  ),
  "assets/quizipedia/var-pack-25.bin#2323746,46298": (
    [
      "рис",
      "баранья или куриная печень",
      "кедровые орешки",
      "коринка",
      "лук",
      "сливочное масло",
      "укроп",
      "корица",
      "душистый перец",
      "чёрный перец",
      "бульон",
      "соль",
    ],
    [
      "rice",
      "lamb or chicken liver",
      "pine nuts",
      "currants",
      "onion",
      "butter",
      "dill",
      "cinnamon",
      "allspice",
      "black pepper",
      "stock",
      "salt",
    ],
  ),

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

const _recipeMethods = <String, (String, String)>{
  "assets/quizipedia/pilaf590-8.webp": (
    "Промойте рис. Мясо и лук нарежьте мелкими кубиками, кинзу тщательно промойте, обсушите и порубите. Обжарьте мясо с луком, добавьте кинзу и перец. Всыпьте рис, влейте горячую воду и готовьте до её впитывания. Убавьте огонь и дайте рису дойти под крышкой.",
    "Finely dice beef and onion and chop several bunches of cilantro. Brown the beef with onion, add cilantro and pepper, then rice and hot water. Cook until absorbed and finish steaming over low heat.",
  ),
  "assets/quizipedia/pilaf590-7.webp": (
    "Срежьте цедру без белого слоя, нарежьте соломкой, несколько раз бланшируйте и проварите в сиропе. Рис отварите и пропарьте, часть смешайте с шафраном. По отдельности прогрейте изюм и барбарис. Разложите поверх риса полосами вместе с цедрой и нарезанными орехами.",
    "Blanch orange peel several times and simmer in syrup. Steam the rice and colour a portion with saffron. Warm raisins and barberries separately and arrange with the peel and slivered nuts in bands.",
  ),
  "assets/quizipedia/pilaf590-6.webp": (
    "Отварите курицу, отделите мясо и приготовьте рис на бульоне до полуготовности. Смешайте с курицей, корицей и перцем. Замесите тесто из муки, яйца и масла. Выложите смазанную форму миндалём и тестом, заполните рисом, закройте краями теста и выпекайте до золотистой корочки.",
    "Poach chicken and partially cook rice in its stock. Mix with shredded chicken, cinnamon and pepper. Line a buttered mould with almonds and pastry, enclose the pilaf and bake until golden. Invert to serve.",
  ),
  "assets/quizipedia/pilaf590-5.webp": (
    "Вымойте и обсушите зелень, мелко нарежьте её с чесноком. Рис отварите до полуготовности, откиньте на сито и переложите в кастрюлю слоями с травами. Доведите под плотно закрытой крышкой. Рыбное филе обжарьте до готовности и положите рядом с рисом.",
    "Chop dry herbs, scallions and garlic. Layer with parboiled rice and steam under a tight lid. Pan-fry fish fillets separately and serve alongside the herb rice.",
  ),
  "assets/quizipedia/pilaf590-4.webp": (
    "Сварите чечевицу так, чтобы она ещё держала форму, слейте воду. Соедините с полуготовым рисом и пропарьте на слабом огне. Подрумяньте лук, добавьте корицу, промытый изюм и финики без косточек. Разложите горячую смесь поверх риса перед подачей.",
    "Cook lentils separately until just tender. Steam with parboiled rice. Brown onion in oil and briefly warm the raisins and pitted dates with cinnamon. Spoon over the rice.",
  ),
  "assets/quizipedia/pilaf590-3.webp": (
    "Голень потушите отдельно с луком до мягкости. Бобы очистите и бланшируйте. Рис отварите до полуготовности и откиньте на сито. Уложите слоями с бобами и рубленым укропом, добавьте масло, накройте и пропарьте. Часть риса окрасьте шафрановым настоем.",
    "Braise the lamb shank with onion. Blanch peeled fava beans, layer with chopped dill and parboiled rice and steam. Tint a portion with saffron and serve with the lamb.",
  ),
  "assets/quizipedia/pilaf590-2.webp": (
    "Подрумяньте лук и говядину. Добавьте куркуму, томатную пасту и фасоль, потушите с небольшим количеством воды до мягкости мяса. Выпарите избыток жидкости. Переложите начинку слоями с отваренным до полуготовности рисом, добавьте корицу и пропарьте под крышкой.",
    "Brown beef and onions, then braise with turmeric, tomato paste and cut green beans. Reduce the sauce. Layer with parboiled rice and cinnamon and steam until tender.",
  ),
  "assets/quizipedia/pilaf590-1.webp": (
    "Удалите косточки, прогрейте ягоды с сахаром и слейте сироп. Из фарша и тёртого лука скатайте небольшие фрикадельки и обжарьте до готовности. Чередуйте вишню и полуготовый рис, сбрызните сиропом и настоем шафрана. Пропарьте под крышкой, подайте с фрикадельками и фисташками.",
    "Simmer pitted sour cherries with sugar and drain. Steam them between layers of parboiled rice with saffron and a little syrup. Finish with cooked beef meatballs and pistachios.",
  ),
  "assets/quizipedia/pilaf590-0.webp": (
    "Потушите баранину с луком, зирой и кардамоном. Процедите бульон. Морковь обжарьте тонкой соломкой, изюм недолго прогрейте. Полуготовый рис соедините с бульоном и мясом, сверху положите морковь с изюмом и доведите под крышкой на слабом огне.",
    "Braise lamb with onion, cumin and cardamom. Steam the parboiled rice with the meat and its stock. Fry carrot strips and raisins separately and arrange them on top.",
  ),
  "assets/quizipedia/var-pack-22.bin#928958,10958": (
    "Растопите масло и прогрейте в нём муку, не подрумянивая. Постепенно влейте тёплое молоко, взбивая, и проварите до гладкой густоты.",
    "Melt butter and cook flour in it without browning. Gradually whisk in warm milk and simmer until smooth and thick.",
  ),
  "assets/quizipedia/var-pack-22.bin#939916,10068": (
    "Нагрейте белую основу на слабом огне и добавьте тёртые сыры порциями. Помешивайте только до расплавления, чтобы масса не стала зернистой.",
    "Warm the white base over low heat and add grated cheeses in batches. Stir only until melted so the mixture does not turn grainy.",
  ),
  "assets/quizipedia/var-pack-22.bin#949984,10216": (
    "Томите лук в масле под крышкой до полной мягкости без румяной корочки. Соедините с белой основой и протрите через сито или взбейте блендером.",
    "Sweat onion in butter, covered, until completely soft without browning. Combine with the white base and sieve or blend.",
  ),
  "assets/quizipedia/var-pack-22.bin#960200,10800": (
    "Прогрейте сливочную основу с раковым маслом, при необходимости разведя рыбным бульоном. Раковые шейки положите в конце и не кипятите долго.",
    "Warm the creamy base with crayfish butter, loosening with fish stock if needed. Add crayfish tails at the end and do not boil them for long.",
  ),
  "assets/quizipedia/var-pack-22.bin#971000,7178": (
    "Сделайте светлую ру из масла и муки. Постепенно влейте горячий бульон и тихо уваривайте, пока текстура не станет бархатистой.",
    "Make a pale roux from butter and flour. Gradually add hot stock and simmer gently until the texture is velvety.",
  ),
  "assets/quizipedia/var-pack-22.bin#978178,8422": (
    "Темперируйте желтки со сливками горячей основой. Верните на минимальный огонь до лёгкого загустения, затем снимите и добавьте лимон.",
    "Temper yolks and cream with hot base. Return to minimal heat until lightly thickened, then remove and add lemon.",
  ),
  "assets/quizipedia/var-pack-22.bin#986600,5484": (
    "Уварите куриную основу со сливками до глянцевой густоты. Вмешайте холодное масло, лимон и процедите через мелкое сито.",
    "Reduce chicken base with cream until glossy and thick. Whisk in cold butter and lemon, then strain finely.",
  ),
  "assets/quizipedia/var-pack-22.bin#992084,11526": (
    "Уварите рыбную основу с отварами. Темперируйте сливки с желтками, загустите на слабом огне и завершите лимоном без кипячения.",
    "Reduce fish base with the cooking liquors. Temper cream and yolks, thicken over low heat, and finish with lemon without boiling.",
  ),
  "assets/quizipedia/var-pack-22.bin#1003610,10954": (
    "Припустите грибы и добавьте их отвар к горячей основе. Загустите темперированными желтками и сливками, затем вмешайте лимон и петрушку.",
    "Cook mushrooms gently and add their liquor to the hot base. Thicken with tempered yolks and cream, then fold in lemon and parsley.",
  ),
  "assets/quizipedia/var-pack-22.bin#1014564,9654": (
    "Уварите вино с шалотом почти досуха. Добавьте бульон и светлую основу, затем эмульгируйте холодным маслом и отрегулируйте кислотность.",
    "Reduce wine with shallot almost dry. Add stock and pale base, then emulsify with cold butter and adjust acidity.",
  ),
  "assets/quizipedia/var-pack-22.bin#1024218,5908": (
    "Взбейте желтки с водой над едва кипящей водой. Тонкой струёй введите тёплое масло, а лимон и соль добавьте после устойчивой эмульсии.",
    "Whisk yolks with water over barely simmering water. Stream in warm butter, then add lemon and salt after the emulsion is stable.",
  ),
  "assets/quizipedia/var-pack-22.bin#1030126,11180": (
    "Уварите уксус, вино, шалот и травы, затем процедите. Взбейте редукцию с желтками и постепенно эмульгируйте маслом; свежий эстрагон добавьте в конце.",
    "Reduce vinegar, wine, shallot and herbs, then strain. Whisk the reduction with yolks and emulsify gradually with butter; add fresh tarragon last.",
  ),
  "assets/quizipedia/var-pack-22.bin#1041306,13784": (
    "Приготовьте тёмную ру и обжарьте мирпуа до насыщенного цвета. Добавьте бульон с томатным пюре и медленно томите, снимая пену и жир.",
    "Make a dark roux and brown the mirepoix deeply. Add stock and tomato purée and simmer slowly, skimming foam and fat.",
  ),
  "assets/quizipedia/var-pack-22.bin#1055090,12670": (
    "Соедините равные части коричневой основы и крепкого бульона. Медленно уварите примерно наполовину и процедите.",
    "Combine equal parts brown base and rich stock. Reduce slowly by about half and strain.",
  ),
  "assets/quizipedia/var-pack-22.bin#1067760,13402": (
    "Уварите вино с шалотом и травами, затем процедите. Соедините с коричневой основой; ломтики припущенного костного мозга добавьте перед подачей.",
    "Reduce wine with shallot and herbs, then strain. Combine with brown base; add poached bone marrow slices just before serving.",
  ),
  "assets/quizipedia/var-pack-22.bin#1081162,17088": (
    "Обжарьте грибы и шалот до испарения влаги, затем деглазируйте вином. Добавьте основу и томаты, а зелень вмешайте после снятия с огня.",
    "Sauté mushrooms and shallot until dry, then deglaze with wine. Add base and tomatoes, then fold in herbs off heat.",
  ),
  "assets/quizipedia/var-pack-22.bin#1098250,16130": (
    "Медленно обжарьте лук в масле и деглазируйте вином. Добавьте коричневую основу, уварите и вмешайте горчицу вне сильного огня.",
    "Cook onion slowly in butter and deglaze with wine. Add brown base, reduce, and stir in mustard away from high heat.",
  ),
  "assets/quizipedia/var-pack-22.bin#1114380,15654": (
    "Обжарьте овощи с травами, добавьте уксус и уварите. Введите коричневую основу и дроблёный перец, затем тихо томите и процедите.",
    "Sauté vegetables with herbs, add vinegar and reduce. Add brown base and crushed pepper, then simmer gently and strain.",
  ),
  "assets/quizipedia/var-pack-22.bin#1130034,18490": (
    "Уварите креплёное вино и соедините с горячей коричневой основой. Трюфель и масло добавьте в конце, чтобы сохранить аромат.",
    "Reduce fortified wine and combine with hot brown base. Add truffle and butter at the end to retain aroma.",
  ),
  "assets/quizipedia/var-pack-22.bin#1148524,12152": (
    "Уварите мадеру с шалотом и процедите. Добавьте коричневую основу и завершите небольшим количеством масла для блеска.",
    "Reduce Madeira with shallot and strain. Add brown base and finish with a little butter for gloss.",
  ),
  "assets/quizipedia/var-pack-22.bin#1160676,15696": (
    "Карамелизуйте лук в масле до золотистого цвета. Деглазируйте вином и уксусом, добавьте основу и уваривайте до густоты.",
    "Caramelise onion in butter until golden. Deglaze with wine and vinegar, add base and reduce until thick.",
  ),
  "assets/quizipedia/var-pack-22.bin#1176372,16382": (
    "Обжарьте свинину и овощи, добавьте томаты, бульон и травы. Томите под крышкой на слабом огне, затем протрите для ровной текстуры.",
    "Brown pork and vegetables, add tomatoes, stock and herbs. Braise covered over low heat, then sieve for an even texture.",
  ),
  "assets/quizipedia/var-pack-22.bin#1192754,20246": (
    "Мягко прогрейте чеснок и лук в масле. Добавьте томаты и вино, выпарите влагу до густой неоднородной массы и вмешайте травы.",
    "Soften garlic and onion in oil. Add tomatoes and wine, cook off moisture to a thick rustic texture, and stir in herbs.",
  ),
  "assets/quizipedia/var-pack-22.bin#1213000,19314": (
    "Прогрейте равные части томатной и коричневой основы. Соломку ветчины, языка, грибов и трюфеля добавьте ненадолго, чтобы она сохранила форму.",
    "Warm equal parts tomato and brown bases. Add julienne of ham, tongue, mushrooms and truffle only briefly so it keeps shape.",
  ),
  "assets/quizipedia/var-pack-22.bin#1232314,9974": (
    "Уварите вино, уксус и шалот почти досуха. На минимальном огне взбивайте холодное масло кубиками, не позволяя жидкости кипеть.",
    "Reduce wine, vinegar and shallot almost dry. Over minimal heat whisk in cold butter cubes without letting the liquid boil.",
  ),
  "assets/quizipedia/var-pack-22.bin#1242288,14634": (
    "Уварите красное вино с уксусом и шалотом до сиропообразной основы. Вмешивайте холодное масло небольшими кубиками на мягком огне.",
    "Reduce red wine with vinegar and shallot to a syrupy base. Whisk in cold butter in small cubes over gentle heat.",
  ),
  "assets/quizipedia/var-pack-22.bin#1256922,14684": (
    "Разотрите мягкое масло с петрушкой, лимоном и приправами. Сформируйте цилиндр в пергаменте и охладите до твёрдости.",
    "Mash soft butter with parsley, lemon and seasoning. Form a log in parchment and chill until firm.",
  ),
  "assets/quizipedia/var-pack-22.bin#1271606,18276": (
    "Нагрейте масло до золотистых молочных белков и орехового аромата. Снимите с огня и сразу добавьте лимон с петрушкой.",
    "Heat butter until milk solids are golden and nutty. Remove from heat and immediately add lemon and parsley.",
  ),
  "assets/quizipedia/var-pack-22.bin#1289882,9194": (
    "Взбейте желтки с кислотой и горчицей, добавляя масло сначала по каплям. После образования эмульсии вливайте масло тонкой струёй.",
    "Whisk yolks with acid and mustard, adding oil drop by drop at first. Once emulsified, pour oil in a thin stream.",
  ),
  "assets/quizipedia/var-pack-22.bin#1299076,17510": (
    "Мелко нарежьте кислые добавки и зелень. Смешайте с холодной эмульсионной основой и дайте постоять в холодильнике.",
    "Finely chop the pickled additions and herbs. Mix with cold emulsified base and rest in the refrigerator.",
  ),
  "assets/quizipedia/var-pack-22.bin#1316586,14092": (
    "Рубленые огурцы, каперсы и зелень хорошо обсушите. Вмешайте в холодную эмульсию и охладите, не подвергая нагреву.",
    "Dry chopped pickles, capers and herbs well. Fold into cold emulsion and chill without heating.",
  ),
  "assets/quizipedia/var-pack-22.bin#1330678,16088": (
    "Разотрите варёные желтки с горчицей и постепенно введите масло с уксусом. Рубленые белки, корнишоны и травы вмешайте только в гладкую основу.",
    "Mash cooked yolks with mustard and gradually add oil and vinegar. Fold chopped whites, cornichons and herbs into the smooth base only at the end.",
  ),
  "assets/quizipedia/var-pack-22.bin#1346766,16942": (
    "Прогрейте бульонную основу с шалотом и горчицей без сильного кипения. Каперсы и травы добавьте непосредственно перед подачей.",
    "Heat stock base with shallot and mustard without hard boiling. Add capers and herbs immediately before serving.",
  ),
  "assets/quizipedia/var-pack-22.bin#1363708,10458": (
    "Разотрите чеснок с солью в пасту. Вводите оливковое масло тонкой струёй, а при использовании желтка сначала соедините его с чесноком и лимоном.",
    "Pound garlic with salt into a paste. Add olive oil in a thin stream, and if using yolk combine it with garlic and lemon first.",
  ),
  "assets/quizipedia/var-pack-22.bin#1374166,18896": (
    "Размочите хлеб в рыбном бульоне и разотрите с чесноком, шафраном и перцем. Добавьте желток и эмульгируйте оливковым маслом до густой оранжевой массы.",
    "Soak bread in fish stock and pound with garlic, saffron and pepper. Add yolk and emulsify with olive oil to a thick orange mixture.",
  ),
  "assets/quizipedia/var-pack-22.bin#1393062,16066": (
    "Очень мелко порубите зелень и каперсы, не делая водянистое пюре. Смешайте с маслом и уксусом непосредственно перед подачей.",
    "Chop herbs and capers very finely without making a watery purée. Mix with oil and vinegar immediately before serving.",
  ),
  "assets/quizipedia/var-pack-25.bin#1811554,46908": (
    "Рис промыть и замочить. В казане вытопить жир, обжарить мясо и лук, затем добавить длинно нарезанную морковь, зиру и воду; дать основе тихо приготовиться. Разровнять сверху рис, не перемешивая нижний слой, влить горячую воду, вложить головки чеснока. После впитывания влаги собрать рис горкой, сделать отверстия, накрыть и довести на слабом огне.",
    "Rinse and soak the rice. Render fat in a kazan, brown meat and onion, then add long-cut carrot, cumin and water; let the base cook gently. Level rice over the top without stirring the lower layer, add hot water and insert whole garlic heads. When liquid is absorbed, mound the rice, make steam holes, cover and finish over low heat.",
  ),
  "assets/quizipedia/var-pack-25.bin#1858462,39220": (
    "Обжарить мясо, затем медленно потушить его с луком и небольшим количеством воды. Сверху разложить морковь отдельным слоем и не мешать. Замоченный рис распределить последним, добавить горячую воду и чеснок. Когда жидкость уйдёт, накрыть посуду и дать пару закончить приготовление. На блюдо сначала переложить рис, затем морковь и мясо.",
    "Brown the meat, then braise it slowly with onion and a little water. Arrange carrot above it as a separate layer and do not stir. Spread soaked rice last, add hot water and garlic. Once liquid is gone, cover and let steam finish the cooking. Transfer rice to the platter first, then carrot and meat.",
  ),
  "assets/quizipedia/var-pack-25.bin#1897682,42320": (
    "Мясо и нарезанный лук медленно отварить. Рис отдельно опустить в кипящую подсоленную воду всего на несколько минут, затем откинуть. В казан уложить бульон, мясо, морковь, нут, изюм и рис последовательными слоями. Закрыть плотно и готовить на пару; в финале полить разогретым маслом и дать постоять под крышкой.",
    "Slowly boil meat with sliced onion. Put rice in salted boiling water for only a few minutes, then drain it. Layer broth, meat, carrot, chickpeas, raisins and rice in a pot. Seal tightly and steam; at the end pour over heated oil and let it rest covered.",
  ),
  "assets/quizipedia/var-pack-25.bin#1940002,44686": (
    "Нут замочить на ночь, рис промыть и выдержать в воде. В разогретом жире обжарить мясо и лук, добавить морковь, нут, специи и воду; приготовить насыщенную основу. Разложить рис ровным слоем, добавить горячую воду, барбарис, изюм и чеснок. После испарения воды собрать рис, накрыть и выдержать на слабом огне; яйцами украсить уже готовую подачу.",
    "Soak chickpeas overnight, rinse and soak rice. Brown meat and onion in hot fat, add carrot, chickpeas, spices and water to make a rich base. Spread rice evenly, add hot water, barberries, raisins and garlic. After water evaporates, mound the rice, cover and rest over low heat; add eggs only when serving.",
  ),
  "assets/quizipedia/var-pack-25.bin#1984688,50548": (
    "Разогреть жир в казане, обжарить мясо и лук, добавить морковь и пряности. Влить воду и спокойно приготовить мясную основу; нут кладут заранее замоченным. Сверху распределить промытый рис и влить ровно столько кипятка, чтобы зёрна дошли паром. Не мешать, пока вода не уйдёт; затем собрать рис к центру, сделать отверстия и оставить под крышкой.",
    "Heat fat in a kazan, brown meat and onion, then add carrots and spices. Add water and gently cook the meat base; chickpeas go in pre-soaked. Spread washed rice above it and add only enough boiling water for grains to finish by steam. Do not stir until water is gone; then mound rice, make holes and rest covered.",
  ),
  "assets/quizipedia/var-pack-25.bin#2035236,40348": (
    "Сухой нут замочить накануне. Подрумянить мясо и лук, добавить морковь, затем нут и воду. Когда горох станет мягким, посолить, разложить сверху промытый рис. После впитывания воды довести рис под крышкой на слабом огне.",
    "Soak the dried chickpeas overnight. Brown the lamb and onions, add carrots, the drained chickpeas and water. Once tender, season and spread the washed rice over the top. Allow it to absorb the liquid and finish covered over low heat.",
  ),
  "assets/quizipedia/var-pack-25.bin#2075584,49870": (
    "Рис отварить до полуготовности и смешать с шафрановым настоем и маслом. Форму щедро смазать и выстелить полосами лаваша с запасом по краям. Внутрь уложить слоями рис и отдельно приготовленную мясо-фруктовую начинку, закрыть свисающим лавашем. Запекать до хрустящей золотистой оболочки, дать постоять, затем осторожно перевернуть на блюдо.",
    "Parboil rice and combine it with saffron infusion and butter. Grease a deep pan generously and line it with lavash strips overhanging the rim. Layer rice with separately prepared meat-and-fruit filling, then fold the lavash over. Bake until the shell is crisp and golden, rest it, then carefully invert onto a platter.",
  ),
  "assets/quizipedia/var-pack-25.bin#2125454,52708": (
    "Рис приготовить отдельно: слегка отварить, затем довести паром с маслом и шафраном. Для гарнира обжарить мясо или сформированные тефтели, добавить лук, молотые орехи, гранатовый соус, немного бульона и корицу. Томить до густоты, пока жир орехов не соединит соус. На тарелку сначала выложить рис, рядом — орехово-гранатовую часть и кусок хрустящей корки.",
    "Cook rice separately: parboil it, then steam it with butter and saffron. For the accompaniment brown meat or formed meatballs, add onion, ground walnuts, pomegranate molasses, a little stock and cinnamon. Simmer until thick, as walnut fat emulsifies the sauce. Plate rice first, then the walnut-pomegranate component and a piece of crisp crust beside it.",
  ),
  "assets/quizipedia/var-pack-25.bin#2178162,48514": (
    "Рис отварить до полуготовности и допарить с маслом и шафраном под крышкой. Отдельно обжарить крупные куски баранины, добавить лук и немного жидкости, затем каштаны, чернослив, курагу и кислый компонент. Томить, пока мясо не станет мягким, а фрукты не дадут густой сок. Подать мясную часть рядом с рисом, не смешивая заранее.",
    "Parboil rice and steam it covered with butter and saffron. Separately brown large lamb pieces, add onion and a little liquid, then chestnuts, prunes, apricots and a sour element. Simmer until meat is tender and fruit makes a thick juice. Serve the meat component next to rice without mixing in advance.",
  ),
  "assets/quizipedia/var-pack-25.bin#2226676,49756": (
    "Рис приготовить отдельно на пару с маслом, часть зёрен окрасить шафраном. Куски баранины обжарить с луком, добавить абгору или кислый сок и немного воды. Когда мясо почти мягкое, положить крупно нарезанную зелень и быстро потушить, сохраняя свежий цвет. Рис выложить горкой, а мясо с зеленью и соком подать сбоку.",
    "Steam rice separately with butter, colouring part of it with saffron. Brown lamb pieces with onion, add abgora or sour juice and a little water. When meat is nearly tender, add coarsely cut herbs and braise briefly to preserve fresh colour. Mound rice and serve meat, greens and juices alongside.",
  ),
  "assets/quizipedia/var-pack-25.bin#2276432,47314": (
    "Рис замочить, отварить почти до готовности и допарить в кастрюле, сделав шафрановый слой из части зёрен. Курицу обжарить, затем потушить с луком, томатной пастой и водой до мягкости. Барбарис промыть и прогреть считанные минуты в масле с сахаром: долгий нагрев делает его тёмным и горьким. Выложить рис, сверху барбарис, рядом — курицу и её соус.",
    "Soak rice, parboil it and finish steaming in a pot, making a saffron layer from part of the grains. Brown chicken, then braise it with onion, tomato paste and water until tender. Rinse barberries and warm them for only minutes in butter with sugar; long heat makes them dark and bitter. Plate rice, scatter barberries over it, and serve chicken with its sauce alongside.",
  ),
  "assets/quizipedia/var-pack-25.bin#2323746,46298": (
    "Промытый рис ненадолго замочить и обсушить. Отдельно быстро обжарить мелко нарезанную печень. В масле обжарить лук и кедровые орехи до золотистости, добавить рис и прогреть, затем вернуть печень, коринку и пряности. Влить горячий бульон, плотно закрыть и готовить на слабом огне до впитывания. После выключения дать постоять, вмешать укроп и аккуратно распушить.",
    "Briefly soak rinsed rice and drain it. Quickly sauté finely diced liver separately. Brown onion and pine nuts in butter, add rice and toast it, then return liver with currants and spices. Add hot stock, seal tightly and cook over low heat until absorbed. Rest off heat, fold in dill and fluff gently.",
  ),
};
