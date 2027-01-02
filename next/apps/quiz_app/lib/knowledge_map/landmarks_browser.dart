import 'package:flutter/material.dart';

import '../ui_text.dart';

// Bundled reference points have const nested properties. Keep source data intact.
Map<String, dynamic> categorizedLandmark(Map<String, dynamic> feature) {
  final properties = feature['properties'] as Map;
  return {
    ...feature,
    'properties': <String, dynamic>{
      ...Map<String, dynamic>.from(properties),
      'map_category': placeCategory(
        properties['categories'] as List? ?? const [],
      ),
    },
  };
}

String placeCategory(List categories) {
  for (final category in ['mountains', 'depressions', 'deserts', 'reserves']) {
    if (categories.contains(category)) return category;
  }
  return categories.any((item) => item is String && item.endsWith('_wonders'))
      ? 'wonders'
      : 'landmark';
}

Color placeCategoryColor(String category) => switch (category) {
  'mountains' => const Color(0xff7253ad),
  'depressions' => const Color(0xff397ab0),
  'deserts' => const Color(0xffcc8220),
  'reserves' => const Color(0xff258054),
  'wonders' => const Color(0xffbf4672),
  _ => const Color(0xff247a83),
};

IconData placeCategoryIcon(String category) => switch (category) {
  'mountains' => Icons.terrain,
  'depressions' => Icons.south,
  'deserts' => Icons.wb_sunny_outlined,
  'reserves' => Icons.park_outlined,
  'wonders' => Icons.star,
  _ => Icons.place_outlined,
};

class LandmarksBrowser extends StatefulWidget {
  const LandmarksBrowser({
    super.key,
    required this.features,
    required this.category,
    required this.russian,
    required this.onCategory,
    required this.onSelect,
    required this.onClose,
    this.countryName,
    this.loading = false,
    this.retry,
  });

  final List<dynamic> features;
  final String category;
  final bool russian;
  final ValueChanged<String> onCategory;
  final ValueChanged<String> onSelect;
  final VoidCallback onClose;
  final String Function(String)? countryName;
  final bool loading;
  final VoidCallback? retry;

  @override
  State<LandmarksBrowser> createState() => _LandmarksBrowserState();
}

class _LandmarksBrowserState extends State<LandmarksBrowser> {
  String query = '';
  final search = TextEditingController();
  final results = ScrollController();
  List<dynamic>? filteredPlaces;

  @override
  void didUpdateWidget(covariant LandmarksBrowser oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.features, widget.features) ||
        oldWidget.category != widget.category ||
        oldWidget.russian != widget.russian) {
      filteredPlaces = null;
    }
  }

  @override
  void dispose() {
    search.dispose();
    results.dispose();
    super.dispose();
  }

  void updateQuery(String value) {
    setState(() {
      query = value.trim().toLowerCase().replaceAll('ё', 'е');
      filteredPlaces = null;
    });
    if (results.hasClients) results.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final features = widget.features;
    final category = widget.category;
    final russian = widget.russian;
    String tr(String en, String ru) => russian ? ru : en.tr;
    final categories = [
      ('all', tr('All places', 'Все места')),
      ('new_wonders', tr('New wonders', 'Новые чудеса')),
      ('ancient_wonders', tr('Ancient wonders', 'Античные чудеса')),
      ('nature_wonders', tr('Nature wonders', 'Чудеса природы')),
      ('mountains', tr('Mountains', 'Горы')),
      ('depressions', tr('Depressions', 'Впадины')),
      ('deserts', tr('Deserts', 'Пустыни')),
      ('reserves', tr('Reserves', 'Заповедники')),
      ('unesco', tr('UNESCO sites', 'Места ЮНЕСКО')),
    ];
    String country(Map properties) =>
        widget.countryName?.call(properties['country_id'] as String? ?? '') ??
        '';
    final places = filteredPlaces ??=
        features.where((feature) {
          final properties = feature['properties'] as Map;
          final matchesCategory =
              category == 'all' ||
              (properties['categories'] as List? ?? const []).contains(
                category,
              );
          return matchesCategory &&
              [
                for (final key in ['name_ru', 'name_en', 'city_ru', 'city_en'])
                  properties[key] as String? ?? '',
                country(properties),
              ].any(
                (label) =>
                    label.toLowerCase().replaceAll('ё', 'е').contains(query),
              );
        }).toList()..sort(
          (a, b) => (a['properties'][russian ? 'name_ru' : 'name_en'] as String)
              .compareTo(
                b['properties'][russian ? 'name_ru' : 'name_en'] as String,
              ),
        );
    return Material(
      elevation: 4,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    category == 'all'
                        ? tr('Places', 'Места')
                        : categories
                              .firstWhere(
                                (item) => item.$1 == category,
                                orElse: () => categories.first,
                              )
                              .$2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text(
                  '${places.length}',
                  semanticsLabel: tr(
                    '${places.length} places found',
                    'Найдено мест: ${places.length}',
                  ),
                ),
                IconButton(
                  tooltip: tr('Close places', 'Закрыть места'),
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          if (widget.loading)
            LinearProgressIndicator(
              semanticsLabel: tr('Loading places', 'Загружаются места'),
            ),
          if (widget.retry case final retry?)
            TextButton(
              onPressed: retry,
              child: Text(
                tr('Retry loading places', 'Повторить загрузку мест'),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 6, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: tr('Search places', 'Поиск мест'),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: tr('Clear search', 'Очистить поиск'),
                              onPressed: () {
                                search.clear();
                                updateQuery('');
                              },
                              icon: const Icon(Icons.clear),
                            ),
                    ),
                    onChanged: updateQuery,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: tr('Filter places', 'Категории мест'),
                  position: PopupMenuPosition.under,
                  initialValue: category,
                  icon: Badge(
                    isLabelVisible: category != 'all',
                    child: const Icon(Icons.filter_list),
                  ),
                  itemBuilder: (_) => [
                    for (final (id, label) in categories)
                      CheckedPopupMenuItem(
                        value: id,
                        checked: id == category,
                        child: Text(label),
                      ),
                  ],
                  onSelected: (value) {
                    if (results.hasClients) results.jumpTo(0);
                    widget.onCategory(value);
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: places.isEmpty
                ? Center(
                    child: Text(
                      query.isNotEmpty
                          ? tr('No matching places', 'Места не найдены')
                          : tr(
                              'No places in this collection',
                              'В этой подборке пока нет мест',
                            ),
                    ),
                  )
                : Scrollbar(
                    controller: results,
                    thumbVisibility: true,
                    child: ListView.builder(
                      controller: results,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: places.length,
                      itemBuilder: (context, index) {
                        final p = places[index]['properties'] as Map;
                        final categories = p['categories'] as List? ?? const [];
                        final kind = placeCategory(categories);
                        return ExpansionTile(
                          key: ValueKey(p['id'] as String),
                          dense: true,
                          minTileHeight: 50,
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Row(
                            children: [
                              Icon(
                                placeCategoryIcon(kind),
                                color: placeCategoryColor(kind),
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  p[russian ? 'name_ru' : 'name_en'] as String,
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            p[russian ? 'city_ru' : 'city_en'] as String? ??
                                country(p),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            tooltip: tr('Show on map', 'Показать на карте'),
                            onPressed: () => widget.onSelect(p['id'] as String),
                            icon: const Icon(Icons.my_location),
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            16,
                            0,
                            16,
                            8,
                          ),
                          expandedCrossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (p[russian ? 'explanation_ru' : 'explanation_en']
                                is String)
                              Text(
                                p[russian ? 'explanation_ru' : 'explanation_en']
                                    as String,
                              ),
                          ],
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
