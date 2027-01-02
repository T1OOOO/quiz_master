import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ui_text.dart';

typedef CatalogTag = ({String facet, String value});
typedef CatalogQuestion = ({
  String id,
  String prompt,
  String answer,
  List<String> choices,
  Uri? source,
  CatalogPhoto? photo,
  String? fact,
});

typedef CatalogPhoto = ({
  String asset,
  String source,
  String credit,
  String license,
});

const catalogCollections = {
  'athletes': ('Спортсмены', 'Athletes'),
  'clubs': ('Клубы и сборные', 'Clubs and national teams'),
  'notablePeople': ('Известные люди', 'Notable people'),
  'actors': ('Актёры', 'Actors'),
  'films': ('Фильмы', 'Films'),
  'worldDishes': ('Кухни мира', 'World dishes'),
  'foodVarieties': ('Виды блюд', 'Food varieties'),
  'recipes': ('Рецепты', 'Recipes'),
  'drinks': ('Напитки', 'Drinks'),
  'childhoodPhotos': ('В детстве и взрослыми', 'Childhood photos'),
  'animals': ('Животные', 'Animals'),
  'rarePlants': ('Редкие растения', 'Rare plants'),
  'plants': ('Растения', 'Plants'),
  'placesAndCars': ('Места и автомобили', 'Places and cars'),
  'bands': ('Музыкальные группы', 'Bands'),
  'landmarks': ('Достопримечательности', 'Landmarks'),
  'constellations': ('Созвездия', 'Constellations'),
};

const _facets = {
  'sport': ('Вид спорта', 'Sport'),
  'represented_country': ('Представляемая страна', 'Represented country'),
  'citizenship': ('Гражданство', 'Citizenship'),
  'gender': ('Пол', 'Gender'),
  'birth_year': ('Год рождения', 'Birth year'),
  'birth_decade': ('Десятилетие рождения', 'Birth decade'),
  'birth_place': ('Место рождения', 'Birthplace'),
  'occupation': ('Профессия', 'Occupation'),
  'specialty': ('Область', 'Field'),
  'team_country': ('Страна команды', 'Team country'),
  'team_type': ('Тип команды', 'Team type'),
  'founded_year': ('Год основания', 'Founding year'),
  'league': ('Лига', 'League'),
  'genre': ('Жанр', 'Genre'),
  'release_year': ('Год выхода', 'Release year'),
  'release_decade': ('Десятилетие выхода', 'Release decade'),
  'director': ('Режиссёр', 'Director'),
  'production_country': ('Страна производства', 'Production country'),
  'original_language': ('Язык оригинала', 'Original language'),
  'cuisine_country': ('Национальная кухня', 'Cuisine'),
  'cuisine_region': ('Регион', 'Region'),
  'food_type': ('Вид блюда или напитка', 'Food or drink type'),
  'ingredient': ('Ингредиент', 'Ingredient'),
  'animal_group': ('Группа животных', 'Animal group'),
  'animal_type': ('Вид карточки', 'Animal category'),
  'scientific_name': ('Научное название', 'Scientific name'),
  'plant_group': ('Группа растений', 'Plant group'),
  'subject': ('Тип', 'Type'),
  'subject_group': ('Категория', 'Category'),
  'music_genre': ('Музыкальный жанр', 'Music genre'),
  'country_code': ('Страна, код', 'Country code'),
  'city': ('Город', 'City'),
};

String _local((String, String) text, bool ru) => ru ? text.$1 : text.$2.tr;

const _valueLabels = {
  'club': ('Клуб', 'Club'),
  'national': ('Сборная', 'National team'),
  'tv': ('Телевидение', 'Television'),
  'notable': ('Известные люди', 'Notable people'),
  'acting': ('Актёрское искусство', 'Acting'),
  'pasta': ('Паста', 'Pasta'),
  'dumplings': ('Пельмени и вареники', 'Dumplings'),
  'salads': ('Салаты', 'Salads'),
  'bread': ('Хлеб', 'Bread'),
  'cocktail': ('Коктейли', 'Cocktails'),
  'landmark': ('Достопримечательности', 'Landmarks'),
  'car': ('Автомобили', 'Cars'),
};

class CatalogTagIndex {
  CatalogTagIndex(Map<String, dynamic> json)
    : collections = {
        for (final MapEntry(key: collection, value: data)
            in (json['collections'] as Map<String, dynamic>).entries)
          collection: {
            for (final MapEntry(key: key, value: row)
                in (data['entries'] as Map<String, dynamic>).entries)
              key: CatalogTagEntry(
                key,
                collection,
                row as Map<String, dynamic>,
              ),
          },
      },
      labels = (json['labels'] as Map<String, dynamic>);

  final Map<String, Map<String, CatalogTagEntry>> collections;
  final Map<String, dynamic> labels;
  static final _cache = Expando<Future<CatalogTagIndex>>();

  static Future<CatalogTagIndex> load(AssetBundle bundle) =>
      _cache[bundle] ??= bundle
          .loadString('assets/quizipedia/catalog_tags.json')
          .then(
            (text) => CatalogTagIndex(jsonDecode(text) as Map<String, dynamic>),
          );

  String label(String value, bool ru) {
    final translations = labels[value] as Map?;
    return (translations?[ru ? 'ru' : 'en'] ??
            translations?['en'] ??
            translations?['ru'] ??
            (_valueLabels[value] == null
                ? value
                : _local(_valueLabels[value]!, ru)))
        as String;
  }

  CatalogTagEntry? entry(String key, String? collection) {
    if (collection != null) return collections[collection]?[key];
    for (final entries in collections.values) {
      if (entries[key] case final found?) return found;
    }
    return null;
  }

  static const _photoCatalogs = {
    'worldDishes': 'world_dishes',
    'foodVarieties': 'food_varieties',
    'drinks': 'study_drinks',
    'rarePlants': 'picture_rare_plants',
    'athletes': 'sports_athletes',
    'clubs': 'sports_teams',
    'notablePeople': 'notable_people',
  };

  Future<Map<String, CatalogPhoto>> pictures(
    AssetBundle bundle,
    String collection,
  ) async {
    final file = _photoCatalogs[collection];
    if (file == null) return {};
    final data = await bundle.loadString('assets/quizipedia/$file.json');
    return {
      for (final row in (jsonDecode(data) as List).cast<Map>())
        if (row['photo_quiz'] != false && row['asset'] is String)
          (row['article_id'] ?? row['id'] ?? row['asset']) as String: (
            asset: row['asset'] as String,
            source: (row['photo_source'] ?? row['source'] ?? '') as String,
            credit: [
              row['credit'],
              row['license'],
            ].whereType<String>().join(' · '),
            license: (row['license_url'] ?? '') as String,
          ),
    };
  }

  List<CatalogQuestion> round(
    String collection,
    Set<CatalogTag> selected,
    bool ru,
    Random random, {
    Map<String, CatalogPhoto> photos = const {},
  }) {
    final pool = collections[collection]!.values;
    final possible = <String, Set<String>>{};
    for (final entry in pool) {
      for (final t in entry.visibleTags) {
        possible.putIfAbsent(t.facet, () => {}).add(label(t.value, ru));
      }
    }
    final askedFacets = selected.map((tag) => tag.facet).toSet();
    // The correct value must be unique for the entry and different from all
    // displayed distractors. A chosen filter must never give away an answer.
    final matches = pool.where((entry) => entry.matches(selected)).toList()
      ..shuffle(random);
    final questions = <CatalogQuestion>[];
    final seenNames = <String>{};
    for (final entry in matches) {
      if (seenNames.contains(entry.name)) continue;
      final candidates =
          entry.visibleTags
              .where(
                (tag) =>
                    !askedFacets.contains(tag.facet) &&
                    entry.tags[tag.facet]!.length == 1 &&
                    possible[tag.facet]!.length >= 4 &&
                    !RegExp(r'^Q\d+$').hasMatch(label(tag.value, ru)),
              )
              .toList()
            ..shuffle(random);
      if (candidates.isEmpty) {
        final photo = photos[entry.id];
        if (photo == null) continue;
        final names =
            pool
                .where(
                  (other) =>
                      other.name != entry.name &&
                      entry.canCompareWith(other) &&
                      photos.containsKey(other.id) &&
                      photos[other.id]?.asset != photo.asset,
                )
                .map((other) => other.name)
                .toSet()
                .toList()
              ..shuffle(random);
        if (names.length < 3) continue;
        final related = {
          for (final other in pool)
            if (other.matches(selected)) other.name,
        };
        names.sort(
          (a, b) => (related.contains(b) ? 1 : 0).compareTo(
            related.contains(a) ? 1 : 0,
          ),
        );
        questions.add((
          id: entry.id,
          prompt: entry.tags['type']?.contains('person') == true
              ? (ru ? 'Кто на фотографии?' : 'Who is in the photo?'.tr)
              : ru
              ? 'Что изображено на фото?'
              : 'What is shown in the photo?'.tr,
          answer: entry.name,
          choices: [entry.name, ...names.take(5)]..shuffle(random),
          source: Uri.tryParse(entry.factSource ?? entry.source ?? ''),
          photo: photo,
          fact: ru ? entry.fact : null,
        ));
        seenNames.add(entry.name);
        if (questions.length == 20) break;
        continue;
      }
      final tag = candidates.first;
      final answer = label(tag.value, ru);
      final alternatives =
          possible[tag.facet]!
              .where(
                (choice) =>
                    choice.toLowerCase() != answer.toLowerCase() &&
                    !RegExp(r'^Q\d+$').hasMatch(choice),
              )
              .toList()
            ..shuffle(random);
      if (alternatives.length < 3) continue;
      final facet = _local(_facets[tag.facet]!, ru);
      final source =
          entry.fieldSources[tag.facet] ??
          ((labels.containsKey(tag.value) ||
                      {
                        'birth_year',
                        'birth_decade',
                        'founded_year',
                      }.contains(tag.facet)) &&
                  entry.wikidata != null
              ? 'https://www.wikidata.org/wiki/${entry.wikidata}'
              : entry.factSource ?? entry.source);
      questions.add((
        id: entry.id,
        prompt: '$facet — «${entry.name}»',
        answer: answer,
        choices: [answer, ...alternatives.take(5)]..shuffle(random),
        source: source == null ? null : Uri.tryParse(source),
        photo: null,
        fact: ru ? entry.fact : null,
      ));
      seenNames.add(entry.name);
      if (questions.length == 20) break;
    }
    return questions;
  }
}

class CatalogTagEntry {
  CatalogTagEntry(this.id, this.collection, Map<String, dynamic> json)
    : name = json['name'] as String,
      tags = {
        for (final MapEntry(key: k, value: v) in (json['tags'] as Map).entries)
          k as String: (v as List).map((value) => value.toString()).toSet(),
      },
      fact = json['fact_ru'] as String?,
      source = json['source'] as String?,
      factSource = json['fact_source'] as String?,
      wikidata = json['wikidata'] as String?,
      fieldSources =
          (json['field_sources'] as Map?)?.cast<String, String>() ?? const {};

  final String id, collection, name;
  final Map<String, Set<String>> tags;
  final String? fact, source, factSource, wikidata;
  final Map<String, String> fieldSources;

  // The catalogue stores Wikidata IDs, independent of the display language.
  // An unknown tag must never match another unknown by accident.
  String? get genderKey {
    final values = tags['gender'];
    if (values == null || values.isEmpty) return null;
    return (values.toList()..sort()).join(',');
  }

  int? get birthYear => int.tryParse(tags['birth_year']?.firstOrNull ?? '');
  bool canCompareWith(CatalogTagEntry other) {
    if (tags['type']?.contains('person') != true && !tags.containsKey('gender'))
      return true;
    return genderKey != null && genderKey == other.genderKey;
  }

  Iterable<CatalogTag> get visibleTags sync* {
    for (final facet in _facets.keys) {
      for (final value in tags[facet] ?? const <String>{}) {
        yield (facet: facet, value: value);
      }
    }
  }

  // OR between values of one property, AND between different properties.
  bool matches(Set<CatalogTag> selected) {
    final allowed = <String, Set<String>>{};
    for (final t in selected) {
      allowed.putIfAbsent(t.facet, () => {}).add(t.value);
    }
    return allowed.entries.every(
      (e) => tags[e.key]?.any(e.value.contains) ?? false,
    );
  }
}

String catalogTagsRoute(String collection, [CatalogTag? tag]) => Uri(
  path: '/quizipedia/tags',
  queryParameters: {
    'collection': collection,
    if (tag != null) 'facet': tag.facet,
    if (tag != null) 'value': tag.value,
  },
).toString();

class CatalogCardTags extends StatelessWidget {
  const CatalogCardTags({super.key, required this.id, this.collection});
  final String id;
  final String? collection;

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: CatalogTagIndex.load(DefaultAssetBundle.of(context)),
    builder: (context, snapshot) {
      final index = snapshot.data;
      final entry = index?.entry(id, collection);
      if (index == null || entry == null || entry.visibleTags.isEmpty) {
        return const SizedBox.shrink();
      }
      return _CardTags(
        index: index,
        entry: entry,
        preview: true,
        onSelect: (tag) {
          context.push(catalogTagsRoute(entry.collection, tag));
        },
      );
    },
  );
}

class _CardTags extends StatelessWidget {
  const _CardTags({
    required this.index,
    required this.entry,
    required this.onSelect,
    this.preview = false,
  });
  final CatalogTagIndex index;
  final CatalogTagEntry entry;
  final ValueChanged<CatalogTag> onSelect;
  final bool preview;

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text(ru ? 'Теги' : 'Tags'.tr),
      subtitle: !preview
          ? null
          : Text(
              entry.visibleTags
                  .map((tag) => index.label(tag.value, ru))
                  .toSet()
                  .take(3)
                  .join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
      childrenPadding: const EdgeInsets.only(bottom: 8),
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final tag in entry.visibleTags)
                ActionChip(
                  label: Text(
                    '${_local(_facets[tag.facet]!, ru)} · ${index.label(tag.value, ru)}',
                  ),
                  onPressed: () => onSelect(tag),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class CatalogTagsPage extends StatefulWidget {
  const CatalogTagsPage({
    super.key,
    this.collection,
    this.initialTag,
    required this.quiz,
  });
  final String? collection;
  final CatalogTag? initialTag;
  final Widget Function(List<CatalogQuestion>) quiz;

  @override
  State<CatalogTagsPage> createState() => _CatalogTagsPageState();
}

class _CatalogTagsPageState extends State<CatalogTagsPage> {
  late String _collection = catalogCollections.containsKey(widget.collection)
      ? widget.collection!
      : 'athletes';
  late Set<CatalogTag> _selected = {if (widget.initialTag case final tag?) tag};

  bool _starting = false;

  Future<void> _start(CatalogTagIndex index, bool ru) async {
    final bundle = DefaultAssetBundle.of(context);
    final collection = _collection;
    final tags = Set<CatalogTag>.of(_selected);
    setState(() => _starting = true);
    Map<String, CatalogPhoto> photos = {};
    try {
      photos = await index.pictures(bundle, collection);
    } on Exception {
      // The text quiz can still run when an image catalogue is unavailable.
    }
    if (!mounted) return;
    setState(() => _starting = false);
    final questions = index.round(
      collection,
      tags,
      ru,
      Random(),
      photos: photos,
    );
    if (questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ru
                ? 'Для этой комбинации мало данных для вопросов. Уберите один из фильтров.'
                : 'Too few quiz facts for this selection. Remove a filter.'.tr,
          ),
        ),
      );
      return;
    }
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => widget.quiz(questions)));
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return Scaffold(
      appBar: AppBar(title: Text(ru ? 'Квиз по тегам' : 'Quiz by tags'.tr)),
      body: FutureBuilder(
        future: CatalogTagIndex.load(DefaultAssetBundle.of(context)),
        builder: (context, snapshot) {
          final index = snapshot.data;
          if (index == null) {
            return Center(
              child: snapshot.hasError
                  ? Text(
                      ru
                          ? 'Не удалось загрузить теги'
                          : 'Could not load tags'.tr,
                    )
                  : const CircularProgressIndicator(),
            );
          }
          final pool = index.collections[_collection]!.values;
          final matches = pool
              .where((entry) => entry.matches(_selected))
              .toList();
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: CustomScrollView(
                key: const PageStorageKey('tag-catalog'),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          DropdownButtonFormField<String>(
                            key: ValueKey(_collection),
                            initialValue: _collection,
                            isExpanded: true,
                            decoration: InputDecoration(
                              labelText: ru ? 'Каталог' : 'Collection'.tr,
                            ),
                            items: [
                              for (final e in catalogCollections.entries)
                                DropdownMenuItem(
                                  value: e.key,
                                  child: Text(_local(e.value, ru)),
                                ),
                            ],
                            onChanged: (collection) => setState(() {
                              _collection = collection!;
                              _selected = {};
                            }),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              OutlinedButton.icon(
                                icon: const Icon(Icons.tune_rounded),
                                label: Text(ru ? 'Фильтры' : 'Filters'.tr),
                                onPressed: () async {
                                  final filters =
                                      await showModalBottomSheet<
                                        Set<CatalogTag>
                                      >(
                                        context: context,
                                        isScrollControlled: true,
                                        useSafeArea: true,
                                        builder: (_) => _TagFilters(
                                          index: index,
                                          pool: pool,
                                          selected: _selected,
                                          ru: ru,
                                        ),
                                      );
                                  if (mounted && filters != null) {
                                    setState(() => _selected = filters);
                                  }
                                },
                              ),
                              FilledButton.icon(
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: Text(
                                  ru ? 'Начать квиз' : 'Start quiz'.tr,
                                ),
                                onPressed: matches.isEmpty || _starting
                                    ? null
                                    : () => _start(index, ru),
                              ),
                              if (_selected.isNotEmpty)
                                TextButton(
                                  onPressed: () => setState(_selected.clear),
                                  child: Text(ru ? 'Сбросить' : 'Clear'.tr),
                                ),
                            ],
                          ),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              for (final tag in _selected)
                                InputChip(
                                  label: Text(index.label(tag.value, ru)),
                                  onDeleted: () =>
                                      setState(() => _selected.remove(tag)),
                                ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              ru
                                  ? 'Карточек: ${matches.length}'
                                  : uiText('{0} cards', [matches.length]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    sliver: SliverList.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, i) {
                        final entry = matches[i];
                        final tags = entry.visibleTags
                            .map((t) => index.label(t.value, ru))
                            .toSet()
                            .take(3)
                            .join(' · ');
                        return Card(
                          child: ExpansionTile(
                            title: Text(entry.name),
                            subtitle: tags.isEmpty
                                ? null
                                : Text(
                                    tags,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                            childrenPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            expandedCrossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              if (ru && entry.fact != null) Text(entry.fact!),
                              _CardTags(
                                index: index,
                                entry: entry,
                                onSelect: (tag) =>
                                    setState(() => _selected.add(tag)),
                              ),
                              if (Uri.tryParse(
                                    entry.factSource ?? entry.source ?? '',
                                  )
                                  case final Uri uri when uri.scheme == 'https')
                                TextButton(
                                  onPressed: () => launchUrl(uri),
                                  child: Text(ru ? 'Источник' : 'Source'.tr),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TagFilters extends StatefulWidget {
  const _TagFilters({
    required this.index,
    required this.pool,
    required this.selected,
    required this.ru,
  });
  final CatalogTagIndex index;
  final Iterable<CatalogTagEntry> pool;
  final Set<CatalogTag> selected;
  final bool ru;

  @override
  State<_TagFilters> createState() => _TagFiltersState();
}

class _TagFiltersState extends State<_TagFilters> {
  late final _draft = {...widget.selected};
  late final _values = <String, Set<String>>{
    for (final facet in _facets.keys)
      if (widget.pool.expand((e) => e.tags[facet] ?? const <String>{}).toSet()
          case final values when values.isNotEmpty)
        facet: values,
  };
  late String _facet = _values.keys.first;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final ru = widget.ru;
    final values = _values[_facet]!.toList()
      ..sort(
        (a, b) =>
            widget.index.label(a, ru).compareTo(widget.index.label(b, ru)),
      );
    final visible = values
        .where((v) => widget.index.label(v, ru).toLowerCase().contains(_search))
        .toList();
    return FractionallySizedBox(
      heightFactor: .91,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            8,
            16,
            8 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _facet,
                isExpanded: true,
                items: [
                  for (final f in _values.keys)
                    DropdownMenuItem(
                      value: f,
                      child: Text(_local(_facets[f]!, ru)),
                    ),
                ],
                onChanged: (facet) => setState(() {
                  _facet = facet!;
                  _search = '';
                }),
                decoration: InputDecoration(
                  labelText: ru ? 'Признак' : 'Property'.tr,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                key: ValueKey(_facet),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: ru ? 'Найти тег' : 'Find a tag'.tr,
                ),
                onChanged: (query) =>
                    setState(() => _search = query.trim().toLowerCase()),
              ),
              Expanded(
                child: ListView.builder(
                  key: ValueKey(_facet),
                  itemCount: visible.length,
                  itemBuilder: (context, i) {
                    final tag = (facet: _facet, value: visible[i]);
                    return CheckboxListTile(
                      dense: true,
                      title: Text(widget.index.label(tag.value, ru)),
                      value: _draft.contains(tag),
                      onChanged: (on) => setState(() {
                        if (on == true) {
                          _draft.add(tag);
                        } else {
                          _draft.remove(tag);
                        }
                      }),
                    );
                  },
                ),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, _draft),
                child: Text(
                  ru
                      ? 'Применить (${_draft.length})'
                      : uiText('Apply ({0})', [_draft.length]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
