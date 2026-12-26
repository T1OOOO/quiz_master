import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'animal_atlas.dart';
import 'brand_atlas.dart';
import 'food_atlas.dart';
import 'russian_learning_text.dart';
import 'ui_text.dart';

enum _Collection {
  brands('Brands', 'Бренды', Icons.storefront_outlined),
  cats('Cat breeds', 'Породы кошек', Icons.pets_outlined),
  dogs('Dog breeds', 'Породы собак', Icons.pets_outlined),
  rare('Rare animals', 'Редкие животные', Icons.park_outlined),
  food('Dishes', 'Блюда', Icons.restaurant_outlined);

  const _Collection(this.en, this.ru, this.icon);
  final String en, ru;
  final IconData icon;
}

typedef _Match = ({
  _Collection collection,
  String title,
  String terms,
  Widget page,
});

class AtlasSearchPage extends StatefulWidget {
  const AtlasSearchPage({super.key, this.bundle});

  final AssetBundle? bundle;

  @override
  State<AtlasSearchPage> createState() => _AtlasSearchPageState();
}

class _AtlasSearchPageState extends State<AtlasSearchPage> {
  _Collection? _collection;
  String _query = '';
  late Future<List<_Match>> _index = _load();

  static String _normalize(String value) => value
      .toLowerCase()
      .replaceAll('ё', 'е')
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .trim();

  Future<List<_Match>> _load() async {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final bundle = widget.bundle ?? DefaultAssetBundle.of(context);
    final (brands, animals, food) = await (
      loadBrandAtlas(bundle),
      loadAnimals(bundle),
      loadFoodAtlas(bundle),
    ).wait;
    final matches = <_Match>[
      for (final brand in brands.brands)
        (
          collection: _Collection.brands,
          title: ru ? russianLearningText(brand.name) : brand.name,
          terms: _normalize(
            '${brand.name} ${russianLearningText(brand.name)} ${brand.countryRu} ${brand.countryEn} ${brand.formerNames.map((item) => item.name).join(' ')}',
          ),
          page: BrandAtlasPage(bundle: bundle, initialBrand: brand.id),
        ),
      for (final animal in animals)
        if (animal.groupRu == BreedAtlas.cats.group ||
            animal.groupRu == BreedAtlas.dogs.group ||
            animal.isRare)
          (
            collection: animal.groupRu == BreedAtlas.cats.group
                ? _Collection.cats
                : animal.groupRu == BreedAtlas.dogs.group
                ? _Collection.dogs
                : _Collection.rare,
            title: animal.nameRu,
            terms: _normalize(
              '${animal.nameRu} ${animal.nameEn} ${animal.wikiTitle}',
            ),
            page: AnimalsPage(
              bundle: bundle,
              breeds: animal.groupRu == BreedAtlas.cats.group
                  ? BreedAtlas.cats
                  : animal.groupRu == BreedAtlas.dogs.group
                  ? BreedAtlas.dogs
                  : null,
              initialAnimal: animal,
            ),
          ),
      for (final dish in food.dishes)
        (
          collection: _Collection.food,
          title: ru ? dish.nameRu : dish.nameEn,
          terms: _normalize(
            '${dish.nameRu} ${dish.nameEn} ${dish.countryRu} ${dish.countryEn} ${dish.ingredients.map((item) => '${item.nameRu} ${item.nameEn}').join(' ')}',
          ),
          page: FoodAtlasPage(bundle: bundle, initialDish: dish),
        ),
    ];
    return matches..sort((a, b) => a.title.compareTo(b.title));
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    String label(_Collection value) => ru ? value.ru : value.en;
    final terms = _normalize(_query)
        .split(' ')
        .where((term) => term.isNotEmpty);
    return Scaffold(
      appBar: AppBar(
        title: Text(ru ? 'Поиск по атласам' : 'Search atlases'.tr),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 740),
            child: FutureBuilder<List<_Match>>(
              future: _index,
              builder: (context, snapshot) => CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(16),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            autofocus: true,
                            textInputAction: TextInputAction.search,
                            onChanged: (value) =>
                                setState(() => _query = value),
                            decoration: InputDecoration(
                              labelText: ru
                                  ? 'Название или ключевое слово'
                                  : 'Name or keyword'.tr,
                              prefixIcon: const Icon(Icons.search),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              ChoiceChip(
                                label: Text(ru ? 'Все' : 'All'.tr),
                                selected: _collection == null,
                                onSelected: (_) =>
                                    setState(() => _collection = null),
                              ),
                              for (final collection in _Collection.values)
                                ChoiceChip(
                                  label: Text(label(collection)),
                                  selected: collection == _collection,
                                  onSelected: (selected) => setState(
                                    () => _collection = selected
                                        ? collection
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (snapshot.hasError)
                    SliverToBoxAdapter(
                      child: TextButton(
                        onPressed: () => setState(() => _index = _load()),
                        child: Text(
                          ru ? 'Повторить загрузку' : 'Retry loading'.tr,
                        ),
                      ),
                    )
                  else if (!snapshot.hasData)
                    const SliverToBoxAdapter(child: LinearProgressIndicator())
                  else
                    _results(context, snapshot.data!, terms, label, ru),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _results(
    BuildContext context,
    List<_Match> index,
    Iterable<String> terms,
    String Function(_Collection) label,
    bool ru,
  ) {
    final results = index
        .where(
          (item) =>
              (_collection == null || item.collection == _collection) &&
              terms.every(item.terms.contains),
        )
        .toList();
    if (results.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(ru ? 'Ничего не найдено' : 'No results'.tr),
        ),
      );
    }
    return SliverList.builder(
      itemCount: results.length,
      itemBuilder: (context, i) {
        final item = results[i];
        return ListTile(
          leading: Icon(item.collection.icon),
          title: Text(item.title),
          subtitle: Text(label(item.collection)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            FocusScope.of(context).unfocus();
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => item.page));
          },
        );
      },
    );
  }
}
