import 'package:quiz_app/quiz_outcome.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../country_labels_ru.dart';
import 'android_install.dart';
import 'country_marker.dart';
import 'flag_sprite.dart';
import 'atlas_search_dialog.dart';
import 'atlas_preview.dart';
import 'country_fact_reader.dart';
import 'country_connections.dart';
import 'relief_basemap.dart';
import 'country_label_layout.dart';
import 'landmarks_browser.dart';
import 'country_number_format.dart';
import 'countries_browser.dart';
import 'map_state.dart';
import 'map_detail_store.dart';
import 'geo_guide.dart';
import 'map_projection.dart';
import 'atlas_controls.dart';
import 'atlas_practice_panel.dart';
import 'atlas_view.dart';
import 'world_globe.dart';
import 'geography_lines.dart';
import 'practice_hints.dart';
import 'thematic_legend.dart';
import 'history_map.dart';
import '../ui_text.dart';

const _majorCityBands = [
  ('major-city-pins', 1.5, 0, 1),
  ('major-city-regional-pins', 3.5, 2, 3),
  ('major-city-local-pins', 5.0, 4, 10),
];
const _majorCityLabelLayer = 'major-city-labels';
const _guideCityFocusSource = 'guide-city-focus';
const _guideCityFocusLayer = 'guide-city-focus';
const _smallFlagLayer = 'country-small-flags';
const _selectedLabelLayer = 'country-selected-label';
const _selectedFillLayer = 'country-selection-fill';
const _countryLabelImage = [
  'case',
  ['has', 'data_sprite'],
  ['get', 'data_sprite'],
  ['get', 'sprite'],
];
const _countryMarkerLayer = 'country-markers';
const _majorCountryLabelLayer = 'country-major-labels';
const _compactCountryLabelLayer = 'country-compact-labels';
const _compactCountryIconScale = [
  'interpolate',
  ['linear'],
  ['zoom'],
  1,
  .39,
  7,
  .47,
];
// The inward padding makes every candidate collide with its own flag in the
// composite label and with the other candidates for the same name.
const _countryNamePlacements = {
  'country-name-left': ('right', [-18, 0], [0, 10, 0, 0]),
  'country-name-right': ('left', [18, 0], [0, 0, 0, 10]),
  'country-name-above': ('bottom', [0, -13], [0, 0, 7, 0]),
  'country-name-below': ('top', [0, 13], [7, 0, 0, 0]),
};
const _atlasToolbarHeight = 56.0;
const _aboveAtlasToolbar = 12 + _atlasToolbarHeight + 8;

// These are deliberately point markers: the polar regions, a sea area and a
// mountain range cannot honestly be represented by a country-shaped pin. They
// are kept with the atlas (rather than a remote API) so every map build has
// the same explorable reference points.
const _atlasReferenceFeatures = <Map<String, dynamic>>[
  {
    'type': 'Feature',
    'geometry': {
      'type': 'Point',
      'coordinates': [0.0, 90.0],
    },
    'properties': {
      'id': 'geographic-north-pole',
      'country_id': 'AQ',
      'kind': 'landmark',
      'categories': ['nature_wonders'],
      'name_ru': 'Северный географический полюс',
      'name_en': 'Geographic North Pole',
      'explanation_ru': 'Точка 90° северной широты лежит в Северном Ледовитом океане, на дрейфующем морском льду. Здесь сходятся все меридианы; «север» на карте становится направлением от полюса.',
      'explanation_en': 'The point at 90° north lies in the Arctic Ocean on drifting sea ice. Every meridian meets here, so on a map “south” is the only direction away from the pole.',
      'source_url': 'https://www.britannica.com/place/North-Pole',
      'coordinate_source_url': 'https://www.openstreetmap.org/?mlat=90&mlon=0',
      'data_attribution': 'Encyclopaedia Britannica',
    },
  },
  {
    'type': 'Feature',
    'geometry': {
      'type': 'Point',
      'coordinates': [0.0, -90.0],
    },
    'properties': {
      'id': 'geographic-south-pole',
      'country_id': 'AQ',
      'kind': 'landmark',
      'categories': ['nature_wonders'],
      'name_ru': 'Южный географический полюс',
      'name_en': 'Geographic South Pole',
      'explanation_ru': 'Точка 90° южной широты находится на высоком ледяном плато Антарктиды. Это географический полюс, а не магнитный: положение магнитного полюса со временем меняется.',
      'explanation_en': 'The point at 90° south sits on Antarctica’s high ice plateau. It is the geographic pole, not the magnetic pole, whose position changes over time.',
      'source_url': 'https://www.bas.ac.uk/about/antarctica/geography/',
      'coordinate_source_url': 'https://www.openstreetmap.org/?mlat=-90&mlon=0',
      'data_attribution': 'British Antarctic Survey',
    },
  },
  {
    'type': 'Feature',
    'geometry': {
      'type': 'Point',
      'coordinates': [-71.0, 26.0],
    },
    'properties': {
      'id': 'bermuda-triangle',
      'country_id': 'BS',
      'kind': 'landmark',
      'categories': ['nature_wonders'],
      'name_ru': 'Бермудский треугольник',
      'name_en': 'Bermuda Triangle',
      'explanation_ru': 'Условное название района между Флоридой, Бермудскими островами и Пуэрто-Рико. У него нет официальных границ; исследования не подтверждают, что исчезновения судов и самолётов здесь происходят чаще, чем на других загруженных морских путях.',
      'explanation_en': 'A popular name for an area between Florida, Bermuda and Puerto Rico. It has no official boundaries, and research does not show ship or aircraft losses to be unusually frequent compared with other busy sea routes.',
      'source_url': 'https://www.britannica.com/place/Bermuda-Triangle',
      'coordinate_source_url':
          'https://www.openstreetmap.org/?mlat=26&mlon=-71',
      'data_attribution': 'Encyclopaedia Britannica',
    },
  },
  {
    'type': 'Feature',
    'geometry': {
      'type': 'Point',
      'coordinates': [86.9250, 27.9881],
    },
    'properties': {
      'id': 'mount-everest-reference',
      'country_id': 'NP',
      'kind': 'landmark',
      'categories': ['mountains'],
      'name_ru': 'Эверест (Джомолунгма)',
      'name_en': 'Mount Everest',
      'explanation_ru': 'Вершина на границе Непала и Тибета (Китай) — высшая точка суши над средним уровнем моря: 8 848,86 м. Высота над уровнем моря — один из способов сравнивать горы; высота от подножия и удалённость от центра Земли дают другие рекорды.',
      'explanation_en': 'On the Nepal–Tibet (China) border, this summit is the highest point above mean sea level at 8,848.86 m. Base-to-peak height and distance from Earth’s centre are different ways to compare mountains.',
      'source_url':
          'https://education.nationalgeographic.org/resource/mount-everest/',
      'coordinate_source_url':
          'https://www.openstreetmap.org/?mlat=27.9881&mlon=86.9250',
      'data_attribution':
          'National Geographic Education; photo: Wikimedia Commons',
      'thumbnail_asset':
          'assets/quizipedia/media-countries-mount-everest-wonder.jpg',
      'image_attribution': 'Wikimedia Commons (Mount Everest)',
      'image_license': 'CC BY-SA 4.0',
      'image_license_url': 'https://creativecommons.org/licenses/by-sa/4.0/',
      'image_source_url': 'https://commons.wikimedia.org/wiki/File:Mt._Everest_from_Gokyo_Ri_November_5,_2012.jpg',
    },
  },
  {
    'type': 'Feature',
    'geometry': {
      'type': 'Point',
      'coordinates': [-78.817, -1.469],
    },
    'properties': {
      'id': 'chimborazo-reference',
      'country_id': 'EC',
      'kind': 'landmark',
      'categories': ['mountains'],
      'name_ru': 'Чимборасо',
      'name_en': 'Chimborazo',
      'explanation_ru': 'Эквадорский вулкан не выше Эвереста над уровнем моря, но его вершина дальше всего от центра Земли. Причина — экваториальное утолщение Земли: Чимборасо расположен почти у экватора.',
      'explanation_en': 'This Ecuadorian volcano is not higher than Everest above sea level, but its summit is farthest from Earth’s centre. Earth’s equatorial bulge matters because Chimborazo lies almost on the Equator.',
      'source_url': 'https://oceanservice.noaa.gov/facts/highestpoint.html',
      'coordinate_source_url':
          'https://www.openstreetmap.org/?mlat=-1.469&mlon=-78.817',
      'data_attribution': 'NOAA Ocean Service; illustration: Quizipedia',
      'thumbnail_asset':
          'assets/quizipedia/media-countries-chimborazo-farthest-point.jpg',
      'image_attribution': 'Quizipedia illustration',
      'image_license': 'CC BY-SA 4.0',
      'image_license_url': 'https://creativecommons.org/licenses/by-sa/4.0/',
      'image_source_url':
          'https://www.britannica.com/place/Chimborazo-mountain',
    },
  },
  {
    'type': 'Feature',
    'geometry': {
      'type': 'Point',
      'coordinates': [-155.468, 19.820],
    },
    'properties': {
      'id': 'mauna-kea-reference',
      'country_id': 'US',
      'kind': 'landmark',
      'categories': ['mountains'],
      'name_ru': 'Мауна-Кеа',
      'name_en': 'Mauna Kea',
      'explanation_ru': 'Потухший вулкан на Гавайях поднимается над уровнем моря примерно на 4 207 м, но от подводного основания до вершины его высота превышает 10 км. Поэтому его часто называют самой высокой горой при измерении «от основания до вершины».',
      'explanation_en': 'This dormant Hawaiian volcano rises about 4,207 m above sea level, but exceeds 10 km from its submarine base to summit. That makes it a leading answer when “tallest” means base to peak.',
      'source_url': 'https://oceanservice.noaa.gov/facts/highestpoint.html',
      'coordinate_source_url':
          'https://www.openstreetmap.org/?mlat=19.820&mlon=-155.468',
      'data_attribution': 'NOAA Ocean Service; photo: Wikimedia Commons',
      'thumbnail_asset': 'assets/quizipedia/media-countries-mauna-kea-observatories-hawaii.jpg',
      'image_attribution': 'Wikimedia Commons (Mauna Kea Observatories)',
      'image_license': 'CC BY-SA 4.0',
      'image_license_url': 'https://creativecommons.org/licenses/by-sa/4.0/',
      'image_source_url': 'https://commons.wikimedia.org/wiki/File:Mauna_Kea_Summit_2021-06-16_33_(cropped).jpg',
    },
  },
];
final _countryLabelLayers = [
  ..._unselectedCountryLabelLayers,
  _selectedLabelLayer,
];
final _unselectedCountryLabelLayers = [
  _countryMarkerLayer,
  _majorCountryLabelLayer,
  _compactCountryLabelLayer,
  if (kIsWeb) ..._countryNamePlacements.keys,
  _smallFlagLayer,
];
List<Object> _selectedCountryFilter(String id) => [
  '==',
  ['get', 'country_id'],
  id,
];
List<Object> _notSelectedCountryFilter(String id) => [
  '!=',
  ['get', 'country_id'],
  id,
];
List<Object> _smallFlagFilter(String selected) => [
  'all',
  ['has', 'small_flag'],
  _notSelectedCountryFilter(selected),
];
List<Object> _countryNameFilter(String selected) => [
  'all',
  ['has', 'name_sprite'],
  ['has', 'small_flag'],
  _notSelectedCountryFilter(selected),
];
List<Object> _countryLabelFilter(String selected, {required bool major}) => [
  'all',
  _notSelectedCountryFilter(selected),
  [
    '==',
    ['get', 'overview_label'],
    major,
  ],
];
final _majorCityLayers = [
  _majorCityLabelLayer,
  for (final (id, _, _, _) in _majorCityBands) id,
];

@visibleForTesting
String? waterFeatureId(Map properties) {
  final canonical = properties['water_id'];
  if (canonical is String && canonical.isNotEmpty) return canonical;
  final sourceId = properties['source_water_id'];
  if (sourceId is String && sourceId.isNotEmpty) return sourceId;
  final id = properties['id'];
  return id is String && id.isNotEmpty ? id : null;
}

// These nearly enclosed basins have coastlines on all sides except at narrow
// straits. Open seas use a point highlight to avoid inventing a visible border.
const coastalBasins = {
  'Q166', // Black Sea
  'Q23406', // Red Sea
  'Q27092', // Sea of Japan
  'Q3040', // Hudson Bay
  'Q34675', // Persian Gulf
  'Q4918', // Mediterranean Sea
  'Q5484', // Caspian Sea
};

@visibleForTesting
Map? preferredMarineFeature(List features) {
  if (features.isEmpty) return null;
  return features.cast<Map>().firstWhere(
    (feature) => !((feature['properties'] as Map)['name_en'] as String? ?? '')
        .toLowerCase()
        .contains('ocean'),
    orElse: () => features.first as Map,
  );
}

@visibleForTesting
String thematicNumberLabel(
  num? value, {
  required bool russian,
  required bool area,
}) {
  if (value == null) return russian ? 'Нет данных' : 'No data'.tr;
  return '${formatCountryNumber(value, russian: russian)}${area ? (russian ? ' км²' : ' km²'.tr) : ''}';
}

@visibleForTesting
List<Object> thematicFillExpression(String value) {
  if (value != 'population' && value != 'area') {
    return const ['literal', '#00000000'];
  }
  final getter = [
    'coalesce',
    ['get', value],
    0,
  ];
  final thresholds = value == 'population'
      ? <Object>[
          '#eef7f5',
          1000000,
          '#cce9e1',
          10000000,
          '#8dcbbb',
          50000000,
          '#4a9c88',
          150000000,
          '#216556',
        ]
      : <Object>[
          '#f8f2e5',
          10000,
          '#ead9b2',
          100000,
          '#d5b477',
          500000,
          '#b47f4c',
          1000000,
          '#815231',
        ];
  return [
    'case',
    ['has', value],
    ['step', getter, ...thresholds],
    '#b8bec0',
  ];
}

@visibleForTesting
String? capitalThematicLabel(MapCountry? country, {required bool russian}) {
  final value = country?.capital;
  if (value == null || value.trim().isEmpty) return null;
  return russian ? russianCountryLabel(value) : value;
}

const regionRu = <String, String>{
  'Africa': 'Африка',
  'Americas': 'Америка',
  'Antarctic': 'Антарктика',
  'Asia': 'Азия',
  'Europe': 'Европа',
  'Oceania': 'Океания',
  'Australia and New Zealand': 'Австралия и Новая Зеландия',
  'Caribbean': 'Карибский регион',
  'Central America': 'Центральная Америка',
  'Central Asia': 'Центральная Азия',
  'Central Europe': 'Центральная Европа',
  'Eastern Africa': 'Восточная Африка',
  'Eastern Asia': 'Восточная Азия',
  'Eastern Europe': 'Восточная Европа',
  'Melanesia': 'Меланезия',
  'Micronesia': 'Микронезия',
  'Middle Africa': 'Центральная Африка',
  'North America': 'Северная Америка',
  'Northern Africa': 'Северная Африка',
  'Northern Europe': 'Северная Европа',
  'Polynesia': 'Полинезия',
  'South America': 'Южная Америка',
  'South-Eastern Asia': 'Юго-Восточная Азия',
  'Southeast Europe': 'Юго-Восточная Европа',
  'Southern Africa': 'Южная Африка',
  'Southern Asia': 'Южная Азия',
  'Southern Europe': 'Южная Европа',
  'Western Africa': 'Западная Африка',
  'Western Asia': 'Западная Азия',
  'Western Europe': 'Западная Европа',
};

@visibleForTesting
String? countryThematicDatum(
  MapCountry? country,
  String mode, {
  required bool russian,
  Map border = const {},
  List waters = const [],
  List<String> dishes = const [],
}) {
  if (country == null) return null;
  String local(String name) => russian ? russianCountryLabel(name) : name;
  String? compact(Iterable<String> values, int limit) {
    final names = values
        .map((name) => name.trim())
        .where((n) => n.isNotEmpty)
        .toSet();
    if (names.isEmpty) return null;
    final hidden = names.length - limit;
    return '${names.take(limit).join(' · ')}${hidden > 0 ? ' +$hidden' : ''}';
  }

  final area = country.area;
  final population = country.population;
  final region = country.subregion ?? country.region;
  final borderKm = border['total_km'];
  String number(num value) => formatCountryNumber(value, russian: russian);
  return switch (mode) {
    'capital' => capitalThematicLabel(country, russian: russian),
    'population' when population != null => number(population),
    'area' when area != null => '${number(area)} ${russian ? 'км²' : 'km²'.tr}',
    'density' when area != null && area > 0 && population != null =>
      '${number(population / area)} ${russian ? 'чел./км²' : 'people/km²'.tr}',
    'region' when region != null =>
      russian ? (regionRu[region] ?? region) : region,
    'currency' => compact(country.currencies, 2),
    'language' => compact(country.languages.map(local), 2),
    'neighbors' when country.neighbors.isNotEmpty =>
      '${country.neighbors.toSet().length}',
    'neighbors' when border['total_known'] == true && borderKm == 0 => '0',
    'borders' when border['total_known'] == true && borderKm is num =>
      '${number(borderKm)} ${russian ? 'км' : 'km'.tr}',
    'waters' => compact(
      waters
          .whereType<Map>()
          .map((row) => row[russian ? 'name_ru' : 'name_en'] ?? row['name_en'])
          .whereType<String>(),
      1,
    ),
    'food' => compact(dishes, 1),
    _ => null,
  };
}

@visibleForTesting
Future<void> commitCountryLabelsUpdate({
  required Future<void> Function() update,
  required void Function() commit,
}) async {
  await update();
  commit();
}

class KnowledgeMapPage extends StatefulWidget {
  const KnowledgeMapPage({
    super.key,
    this.onExit,
    this.onHome,
    this.initialView,
    this.initialPracticeMode,
    this.initialSection,
  }) : mapBuilder = null,
       hoverMapBuilder = null,
       landmarkMapBuilder = null,
       featureMapBuilder = null,
       visibleCountryIds = null,
       bundle = null;
  @visibleForTesting
  const KnowledgeMapPage.test({
    super.key,
    required this.mapBuilder,
    this.hoverMapBuilder,
    this.landmarkMapBuilder,
    this.featureMapBuilder,
    this.visibleCountryIds,
    this.bundle,
    this.onExit,
    this.onHome,
    this.initialView,
    this.initialPracticeMode,
    this.initialSection,
  });
  final Widget Function(
    BuildContext,
    void Function(String?),
    void Function(String?, Offset),
    VoidCallback,
  )?
  hoverMapBuilder;
  final Widget Function(
    BuildContext,
    void Function(String?),
    void Function(String?, Offset),
  )?
  landmarkMapBuilder;
  final Widget Function(
    BuildContext,
    void Function(String, Map<String, dynamic>),
  )?
  featureMapBuilder;
  final AssetBundle? bundle;
  final List<String>? visibleCountryIds;
  final VoidCallback? onExit;
  final VoidCallback? onHome;
  final AtlasView? initialView;
  final int? initialPracticeMode;
  final String? initialSection;
  final Widget Function(BuildContext, void Function(String?))? mapBuilder;
  @override
  State<KnowledgeMapPage> createState() => _KnowledgeMapPageState();
}

class _KnowledgeMapPageState extends State<KnowledgeMapPage> {
  // Keep these labels inside their outlines and clear of their neighbors
  // at the regional overview scale.
  static const _regionalLabelAnchors = {
    'KE': (36.90, 0.54),
    'SS': (31.45, 5.01),
    'MD': (28.78, 47.14),
    'ME': (19.04, 42.79),
    'XK': (21.16, 42.77),
    'MK': (22.60, 41.60),
    'TJ': (70.30, 38.58),
    'CG': (16.30, 2.40),
    'GQ': (10.27, 2.16),
  };

  // Composite sprites are drawn at 2×. Anchor the flag itself above the name.
  static const countryIconOffset = [0, -2 * compactCountryFlagCenterY];
  static const countryIconScale = [
    'interpolate',
    ['linear'],
    ['zoom'],
    1,
    0.46,
    7,
    0.56,
  ];
  static const _selectedCountryLabelStyle = SymbolLayerProperties(
    iconImage: _countryLabelImage,
    iconSize: countryIconScale,
    iconAnchor: 'top',
    iconOffset: countryIconOffset,
    iconAllowOverlap: true,
    iconIgnorePlacement: false,
  );
  Future<void> Function()? loadZoomLabels;
  MapDetailStore? _mapPacks;
  late final _guide = GeoGuide.load((path) => _readMapPart(path, cache: false));
  late final _locations = _loadLocationDirectory();
  Future<Map> _loadLocationDirectory() async {
    try {
      return jsonDecode(
        await _readMapPart('assets/quizipedia/geo-places.json', cache: false),
      ) as Map;
    } catch (e) {
      debugPrint('Local place list unavailable: $e');
      return const {};
    }
  }

  Widget _guidePanel(String id, {bool water = false, List facts = const []}) =>
      FutureBuilder<GeoGuide>(
        key: ValueKey('guide-$id'),
        future: _guide,
        builder: (_, snapshot) {
          final g = snapshot.data;
          if (g == null) return const SizedBox.shrink();
          final entries = water
              ? [if (g.waters[id] case final Map info) info]
              : (g.regions[id] as List? ?? const []);
          if (water) return GuidePanel(entries: entries, ru: ru, water: true);
          return FutureBuilder<Map>(
            future: _locations,
            builder: (_, places) {
              final merged = GeoGuide.combine(
                entries,
                places.data?[id] as List? ?? const [],
              );
              final cards = [
                for (final row in merged) GeoGuide.withFacts(row, facts),
              ];
              return GuidePanel(
                entries: cards,
                ru: ru,
                onCitySelected: (city) => unawaited(_focusGuideCity(city)),
              );
            },
          );
        },
      );
  final _downloads = ValueNotifier<(int, int)>((0, 0));
  Timer? _progressDelay;
  int _startedFiles = 0, _finishedFiles = 0;
  bool _closed = false;

  Future<String> _readMapPart(String path, {bool cache = true}) async {
    final bundle = widget.bundle ?? rootBundle;
    if (_closed) return bundle.loadString(path, cache: cache);
    if (_startedFiles++ == 0) {
      _progressDelay = Timer(const Duration(milliseconds: 240), () {
        _downloads.value = (_finishedFiles, _startedFiles);
      });
    } else if (_downloads.value.$2 > 0) {
      _downloads.value = (_finishedFiles, _startedFiles);
    }
    try {
      return await loadMapAssetWithRetry(
        () => bundle.loadString(path, cache: cache),
      );
    } finally {
      if (!_closed) {
        if (++_finishedFiles == _startedFiles) {
          _progressDelay?.cancel();
          _startedFiles = _finishedFiles = 0;
          _downloads.value = (0, 0);
        } else if (_downloads.value.$2 > 0) {
          _downloads.value = (_finishedFiles, _startedFiles);
        }
      }
    }
  }

  Future<String> _loadBaseMapAsset(String path) {
    final bundle = widget.bundle ?? rootBundle;
    // Fixtures own their asset lifecycle. The production bundle is immutable,
    // so retain its decoded text across route transitions instead of fetching
    // the complete base map every time the user returns to the atlas.
    if (widget.bundle != null) {
      return loadMapAssetWithRetry(() => bundle.loadString(path, cache: false));
    }
    return loadCachedMapAsset(path, () => bundle.loadString(path));
  }

  int _detailTicket = 0;
  Future<void> _detailQueue = Future.value();
  final _loadedAreas = <String, String>{};
  Timer? _detailDelay;
  List _overviewWater = const [];
  Future<void>? _extraData;
  void _requestExtras() {
    if (state != null && mounted)
      _extraData ??= loadSupplementaryData(generation);
  }

  bool cameraMoving = false;
  math.Point<double>? pointerOnMap;

  MapLibreMapController? controller;
  ui.Image? _feedbackMapFrame;
  Timer? startupTimer;
  MapState? state;
  Map<String, dynamic>? countries,
      capitals,
      waterways,
      riverDetails,
      countryLabels,
      waterLabels,
      landmarks;
  Map<String, dynamic> flags = {};
  final Map<String, Uint8List> flagCache = {};
  Uint8List flagImageBytes(String encoded) =>
      flagCache.putIfAbsent(encoded, () => base64Decode(encoded));
  Map<String, dynamic> featureFacts = {};
  Map<String, dynamic>? selectedFeature;
  Map<String, dynamic>? selectedMajorCity;
  String? selectedFeatureKind;
  String? hoveredWaterId;
  LatLng? hoveredMarinePoint, selectedMarinePoint;
  bool detailRiversReady = false, detailLakesReady = false;
  bool failed = false,
      ready = false,
      showCapitals = false,
      showLandmarks = false,
      showCountryLabels = true,
      showWaterLabels = true,
      showRivers = true,
      showLakes = true,
      showMarine = true;
  bool showMajorCities = false;
  bool majorCitiesInstalled = false;
  Future<void>? majorCitiesRequest;
  bool guideCityFocusInstalled = false;
  Future<void>? guideCityFocusRequest;
  bool layersOpen = false, mapMenuOpen = false;
  bool showGeographyLines = false;
  bool geographyLinesInstalled = false;
  Future<void> geographyCommands = Future.value();
  Future<void> waterCommands = Future.value();
  final Set<String> visiblePlaceCategories = {
    'wonders',
    'mountains',
    'deserts',
    'depressions',
    'reserves',
    'landmark',
  };
  String thematic = 'none';
  bool globeMode = false;
  bool atlasSwitching = false;
  bool appliedInitialView = false;
  bool projectionBusy = false;
  bool projectionVeil = false;
  CameraPosition? beforeGlobe;
  List<dynamic> dishes = [];
  Map<String, dynamic> waters = {};
  String? regionalCountry;
  Map<String, dynamic> regionalRows = {};
  Set<String>? regionCountries;
  Set<String> _generalRegions = {};
  bool _regionalGeneral = false;
  bool _upgradingRegions = false;
  bool _regionLabelsReady = false, _regionLabelsPending = false;
  Future<List>? _regionLabels;
  Future<List>? _regionProfiles;
  Future<List> _loadRegionPart(String part) async => jsonDecode(
    await _readMapPart('assets/quizipedia/$part.json', cache: false),
  ) as List;

  bool admin1Installed = false;
  Map<String, dynamic> borders = {};
  final relief = ReliefBasemap();
  List<dynamic> waterSources = [], foodSources = [];
  final Set<String> thematicSprites = {};
  final hover = MapHoverState();
  final tapRequests = MapTapRequests();
  Timer? hoverTimer;
  Future<void> hoverFilter = Future.value();
  String? queuedHoverFilterKey;
  Future<void> capitalCommands = Future.value();
  Future<void> labelCommands = Future.value();
  Future<void> thematicCommands = Future.value();
  int thematicSequence = 0;
  int generation = 0;
  int visibleRequest = 0;
  Size mapViewport = Size.zero;
  List<MapCountry> visible = [];
  bool visibleOpen = false;
  Map<String, dynamic>? appliedCountryLabels;
  List<dynamic> _overviewOutlines = const [];
  Map<String, dynamic>? _controlLines;
  Map<String, (double, double)> _countryCenters = const {};
  String appliedThematic = 'none';
  Map<String, (double, double)> labelOverrides = {};
  bool browserOpen = false;
  bool placesOpen = false;
  AndroidInstallRelease? androidRelease;
  bool checkedAndroidRelease = false;
  bool androidOfferDismissed = false;
  List<dynamic> heritagePlaces = const [];
  List<dynamic> places = const [];
  Future<void>? heritageRequest;
  bool heritageLoading = false, heritageFailed = false;
  String placesCategory = 'all';
  Future<void> placesCommands = Future.value();
  final factRotation = CountryFactRotation.session;
  final panelStoryKey = GlobalKey();
  Map<String, List<MapInterestingFact>> readingLists = {};
  bool countryDetailsOpen = false;
  bool get countryPanelOnSide {
    final screen = MediaQuery.sizeOf(context);
    return (screen.width >= 1000 ||
        (screen.width >= 560 && screen.height <= 500) ||
        (screen.width >= 760 && screen.width >= screen.height * 1.25));
  }

  double _initialCountryPanelHeight(Size viewport) =>
      math.min(320, viewport.height * .38);
  double? countryPanelHeight;
  double? _sideWidth;
  double _sideInset = 0;
  final _hint = ValueNotifier<(MapCountry, Offset)?>(null);

  Future<void> _countryMenu(Offset local, Offset global) async {
    final c = controller;
    if (practice || !ready || c == null) return;
    final point = math.Point<double>(local.dx, local.dy);
    String? id;
    try {
      final markers = await queryCountryMarkers(c, point);
      final hits = markers.isEmpty
          ? await c.queryRenderedFeatures(point, ['land'], null)
          : markers;
      id = hits.firstOrNull?['properties']?['country_id'] as String?;
    } catch (_) {
      return;
    }
    if (!mounted || c != controller || id == null || practice) return;
    final country = state?.countryById(id);
    if (country == null) return;
    clearHover();
    final bounds = Overlay.of(context).context.findRenderObject() as RenderBox;
    final result = await showMenu<int>(
      context: context,
      position: RelativeRect.fromRect(
        bounds.globalToLocal(global) & const Size(1, 1),
        Offset.zero & bounds.size,
      ),
      items: [
        PopupMenuItem<int>(
          enabled: false,
          child: Text(ru ? country.nameRu : country.nameEn.tr),
        ),
        PopupMenuItem(value: 0, child: Text(tr('Country details', 'О стране'))),
        PopupMenuItem(
          value: 1,
          child: Text(tr('Centre on country', 'Показать в центре')),
        ),
        PopupMenuItem(
          value: 2,
          child: Text(tr('Neighbours and waters', 'Соседи и водоёмы')),
        ),
      ],
    );
    if (!mounted || result == null || practice) return;
    if (result == 2) {
      final choice = await showCountryConnections(
        context,
        country: country,
        countries: state!.countries,
        borders: borders,
        waters: waters,
        russian: ru,
      );
      if (mounted && choice != null) await select(choice, move: true);
    } else {
      await select(id, move: result == 1);
      if (mounted && result == 0) setState(() => countryDetailsOpen = true);
    }
  }

  bool practice = false;
  bool practiceBusy = false;
  int practiceMode = 0;
  bool _initialPracticeStarted = false;
  String? practiceTarget;
  List<MapCountry> practiceOptions = [];
  String? practiceAnswer;
  bool get practiceSolved =>
      practiceAnswer != null && practiceAnswer == practiceTarget;
  int practiceRound = 0, practiceCorrect = 0;
  static const practiceLength = 10;
  final practiceGuesses = <String>[];
  final practiceResults = <({MapCountry country, int attempts, bool solved})>[];
  bool practiceFinished = false;
  int practiceHintLevel = 0;
  bool get ru => Localizations.localeOf(context).languageCode == 'ru';
  String tr(String en, String russian) => ru ? russian : en.tr;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void>? _mapDetailsReady;
  bool _baseLayersInstalled = false;
  bool _landPainted = false;

  void _onMapIdle() {
    if (mounted && _baseLayersInstalled && !_landPainted) {
      setState(() => _landPainted = true);
      notifyAtlasLandReady();
    }
  }

  static const _dismissedAndroidVersionKey = 'atlas.android_offer_dismissed';

  Future<void> _checkAndroidRelease() async {
    final release = await AndroidInstallRelease.check();
    if (!mounted || release == null) return;
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      androidRelease = release;
      androidOfferDismissed =
          preferences.getInt(_dismissedAndroidVersionKey) ==
          release.versionCode;
    });
  }

  Future<void> _dismissAndroidOffer(AndroidInstallRelease release) async {
    setState(() => androidOfferDismissed = true);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(_dismissedAndroidVersionKey, release.versionCode);
  }

  Future<void> load() async {
    startupTimer?.cancel();
    final details = Completer<void>();
    _mapDetailsReady = details.future;
    _baseLayersInstalled = false;
    _landPainted = false;
    countries = null;
    hoverTimer?.cancel();
    hover.clear();
    tapRequests.invalidate();
    visibleRequest++;
    visible = [];
    labelOverrides = {};
    globeMode = false;
    beforeGlobe = null;
    visibleOpen = false;
    browserOpen = false;
    placesOpen = false;
    placesCategory = 'all';
    heritagePlaces = const [];
    places = const [];
    heritageRequest = null;
    heritageLoading = heritageFailed = false;
    controller = null;
    loadZoomLabels = null;
    _detailDelay?.cancel();
    _detailTicket++;
    _loadedAreas.clear();
    _extraData = null;
    cameraMoving = false;
    pointerOnMap = null;
    thematicSprites.clear();
    dishes = [];
    foodSources = [];
    waters = {};
    regionalCountry = null;
    _regionalGeneral = false;
    regionalRows = {};
    admin1Installed = false;
    waterSources = [];
    featureFacts = {};
    selectedMajorCity = null;
    majorCitiesInstalled = false;
    majorCitiesRequest = null;
    thematic = 'none';
    thematicSequence++;
    detailRiversReady = false;
    detailLakesReady = false;
    riverDetails = null;
    setState(() {
      failed = false;
      ready = false;
      state = null;
      showCapitals = false;
      showLandmarks = false;
      showCountryLabels = true;
      showWaterLabels = true;
      showRivers = !practice;
      showLakes = true;
      showMarine = true;
      showMajorCities = false;
      layersOpen = mapMenuOpen = false;
      countryDetailsOpen = false;
      generation++;
    });
    final attempt = generation;
    final historyReady = widget.bundle == null
        ? factRotation.restore()
        : Future<void>.value();
    try {
      final bundle = widget.bundle ?? rootBundle;
      final controlLines = _loadControlLines(bundle);
      final overview = await _loadBaseMapAsset(
        'assets/quizipedia/map_v2/countries_overview.geojson',
      );
      if (!mounted || generation != attempt) return;
      setState(() {
        countries = jsonDecode(overview) as Map<String, dynamic>;
      });
      if (widget.mapBuilder == null) {
        startupTimer = Timer(const Duration(seconds: 90), () {
          if (mounted && generation == attempt && !ready) {
            notifyAtlasLandReady();
            setState(() => failed = true);
          }
        });
      }
      final texts = await Future.wait([
        _loadBaseMapAsset('assets/quizipedia/map_v2/capitals.geojson'),
        _loadBaseMapAsset(
          'assets/quizipedia/map_v2/waterways_overview.geojson',
        ),
        _loadBaseMapAsset('assets/quizipedia/map_v2/country_labels.geojson'),
        _loadBaseMapAsset('assets/quizipedia/country_facts.json'),
        _loadBaseMapAsset('assets/quizipedia/country_flag_images.json'),
        _loadBaseMapAsset('assets/quizipedia/map_v2/water_labels.geojson'),
        _loadBaseMapAsset('assets/quizipedia/map_v2/landmarks.geojson'),
        _loadBaseMapAsset('assets/quizipedia/country_interesting_facts.json'),
      ]);
      await historyReady;
      if (!mounted || generation != attempt) return;
      _controlLines = await controlLines;
      if (!mounted || generation != attempt) return;
      capitals = jsonDecode(texts[0]) as Map<String, dynamic>;
      waterways = jsonDecode(texts[1]) as Map<String, dynamic>;
      _overviewWater = waterways!['features'] as List;
      countryLabels = jsonDecode(texts[2]) as Map<String, dynamic>;
      _overviewOutlines = countries!['features'] as List;
      _countryCenters = {
        ...visibleCountryLabelAnchors(
          countryLabels!['features'] as List,
          _overviewOutlines,
          const GeoViewport(west: -180, east: 180, south: -85, north: 85),
        ),
        ..._regionalLabelAnchors,
      };
      final facts =
          (jsonDecode(texts[3]) as Map<String, dynamic>)['countries'] as List;
      final byId = {for (final f in facts) f['id']: f};
      for (final feature in countries!['features'] as List) {
        final p = feature['properties'] as Map;
        final f = byId[p['country_id']];
        if (f?['area_km2'] is num) p['area'] = f['area_km2'];
        if (f?['population'] is num && f['population'] > 0) {
          p['population'] = f['population'];
        }
      }
      flags =
          (jsonDecode(texts[4]) as Map<String, dynamic>)['flags']
              as Map<String, dynamic>;
      waterLabels = jsonDecode(texts[5]) as Map<String, dynamic>;
      landmarks = jsonDecode(texts[6]) as Map<String, dynamic>;
      // Keep reference places alongside the curated landmark catalogue.  They
      // use the same source, pin, browser and detail-card paths as every other
      // clickable place on the map.
      landmarks!['features'] = [
        for (final feature in landmarks!['features'] as List)
          categorizedLandmark(feature as Map<String, dynamic>),
        ..._atlasReferenceFeatures.map(categorizedLandmark),
      ];
      places = landmarks!['features'] as List;
      final interesting =
          (jsonDecode(texts[7]) as Map<String, dynamic>)['countries']
              as Map<String, dynamic>;
      final landmarkItems = (landmarks!['features'] as List)
          .map(
            (f) => MapLandmark.fromProperties(
              f['properties'] as Map<String, dynamic>,
            ),
          )
          .toList();
      final items = <MapCountry>[];
      for (final feature in countryLabels!['features'] as List) {
        final p = feature['properties'] as Map<String, dynamic>;
        final f = byId[p['country_id']];
        if (_countryCenters[p['country_id']] case final center?) {
          feature['geometry']['coordinates'] = [center.$1, center.$2];
        }
        // MapLibre resolves collisions in ascending sort order.
        final area = (f?['area_km2'] as num?) ?? 0;
        p['overview_label'] = area >= 1900000;
        // Keep Tajikistan visible at overview zooms beside larger neighbors.
        p['label_priority'] = p['country_id'] == 'TJ' ? -5000000 : -area;
        items.add(
          MapCountry(
            id: p['country_id'],
            nameRu: p['name_ru'],
            nameEn: p['name_en'],
            capital: f?['capital'],
            region: f?['region'],
            subregion: f?['subregion'],
            neighbors: (f?['neighbors'] as List? ?? const [])
                .whereType<String>()
                .toList(),
            area: f?['area_km2'],
            population: (f?['population'] as num?) == 0
                ? null
                : f?['population'],
            populationYear: f?['population_year'] == 0
                ? null
                : f?['population_year'],
            currencies:
                (f?['currencies'] as List?)
                    ?.whereType<String>()
                    .where((s) => s.trim().isNotEmpty)
                    .toList() ??
                const [],
            languages:
                (f?['languages'] as List?)
                    ?.whereType<String>()
                    .where((s) => s.trim().isNotEmpty)
                    .toList() ??
                const [],
            interestingFacts:
                (interesting[p['country_id']] as List? ?? const [])
                    .map(MapInterestingFact.fromJson)
                    .whereType<MapInterestingFact>()
                    .toList(),
          ),
        );
      }
      final existingIds = items.map((item) => item.id).toSet();
      for (final f in facts) {
        if (existingIds.contains(f['id'])) continue;
        items.add(
          MapCountry(
            id: f['id'],
            nameRu: f['name_ru'] ?? f['name_en'],
            nameEn: f['name_en'],
            capital: f['capital'],
            region: f['region'],
            subregion: f['subregion'],
            area: f['area_km2'],
            population: f['population'] == 0 ? null : f['population'],
            populationYear: f['population_year'] == 0
                ? null
                : f['population_year'],
            currencies: (f['currencies'] as List? ?? const [])
                .whereType<String>()
                .toList(),
            languages: (f['languages'] as List? ?? const [])
                .whereType<String>()
                .toList(),
            neighbors: (f['neighbors'] as List? ?? const [])
                .whereType<String>()
                .toList(),
            interestingFacts: (interesting[f['id']] as List? ?? const [])
                .map(MapInterestingFact.fromJson)
                .whereType<MapInterestingFact>()
                .toList(),
          ),
        );
      }
      if (mounted) {
        setState(() {
          state = MapState(items, landmarks: landmarkItems)
            ..select(widget.initialView?.country);
          readingLists = countryReadingLists(
            items,
            landmarkItems,
            const [],
            const {},
          );
          if (widget.visibleCountryIds != null) {
            visible = items
                .where((item) => widget.visibleCountryIds!.contains(item.id))
                .toList();
          }
          ready = widget.mapBuilder != null;
        });
        if (ready) await _openInitialMapSection();
        if (state?.selected != null) _requestExtras();
      }
    } catch (error, stack) {
      debugPrint('Knowledge map: asset load failed: $error\n$stack');
      if (mounted && generation == attempt) {
        notifyAtlasLandReady();
        setState(() => failed = true);
      }
    } finally {
      details.complete();
    }
  }

  Future<void> loadSupplementaryData(int attempt) async {
    Future<Map<String, dynamic>> read(String asset) async {
      try {
        return jsonDecode(await _readMapPart(asset, cache: false))
            as Map<String, dynamic>;
      } catch (_) {
        return {};
      }
    }

    final results = await Future.wait([
      read('assets/quizipedia/food_atlas.json'),
      read('assets/quizipedia/country_waters.json'),
      read('assets/quizipedia/map_feature_facts.json'),
      read('assets/quizipedia/map_v2/country_borders.json'),
      for (final pack in countryStoryPacks)
        read('assets/quizipedia/map_v2/$pack.json'),
    ]);
    if (!mounted || generation != attempt) return;
    setState(() {
      dishes = results[0]['dishes'] as List? ?? [];
      foodSources = results[0]['sources'] as List? ?? [];
      waters = results[1]['countries'] as Map<String, dynamic>? ?? {};
      waterSources = results[1]['sources'] as List? ?? [];
      featureFacts = results[2];
      borders = results[3];
      readingLists = countryReadingLists(
        state!.countries,
        state!.landmarks,
        capitals?['features'] as List? ?? const [],
        featureFacts['capitals'] as Map? ?? const {},
        dishes: dishes,
        foodSources: foodSources,
        storyPacks: results.skip(4),
      );
    });
    unawaited(_highlightCountryContext());
    if (const {'food', 'waters', 'borders', 'neighbors'}.contains(thematic)) {
      unawaited(setThematic(thematic));
    }
  }

  Future<void> setup() async {
    final c = controller;
    if (c == null) return;
    _loadedAreas.clear();
    geographyLinesInstalled = false;
    majorCitiesInstalled = false;
    majorCitiesRequest = null;
    guideCityFocusInstalled = false;
    guideCityFocusRequest = null;
    final attempt = generation;
    final details = _mapDetailsReady;
    final alreadyEnriched = state != null;
    thematicSprites.clear();
    thematicSequence++;
    queuedHoverFilterKey = null;
    var stage = 'countries';
    try {
      await c.addGeoJsonSource('countries', countries!);
      await c.addFillLayer(
        'countries',
        'land',
        const FillLayerProperties(fillColor: '#f3e9cf', fillAntialias: false),
      );
      await c.addLineLayer(
        'countries',
        'borders',
        const LineLayerProperties(
          lineColor: '#858b72',
          lineOpacity: 0.65,
          lineJoin: 'round',
          lineCap: 'round',
          lineBlur: 0.15,
          lineWidth: [
            'interpolate',
            ['linear'],
            ['zoom'],
            1,
            0.34,
            5,
            0.52,
            10,
            0.78,
          ],
        ),
      );
      if (!mounted || generation != attempt || controller != c || failed) {
        return;
      }
      _baseLayersInstalled = true;
      await details;
      if (!mounted ||
          generation != attempt ||
          controller != c ||
          failed ||
          state == null) {
        return;
      }
      if (!alreadyEnriched) await c.setGeoJsonSource('countries', countries!);
      await c.addFillLayer(
        'countries',
        'practice-excluded',
        const FillLayerProperties(fillColor: '#68717a', fillOpacity: 0.5),
        belowLayerId: 'borders',
        filter: [
          'in',
          ['get', 'country_id'],
          ['literal', <String>[]],
        ],
      );
      await c.addFillLayer(
        'countries',
        'practice-region',
        const FillLayerProperties(fillColor: '#f6c34f', fillOpacity: 0.35),
        belowLayerId: 'borders',
        filter: [
          'in',
          ['get', 'country_id'],
          ['literal', <String>[]],
        ],
      );
      await c.addFillLayer(
        'countries',
        'thematic-countries',
        const FillLayerProperties(
          fillColor: '#00000000',
          fillOpacity: 0,
          fillAntialias: false,
        ),
        belowLayerId: 'practice-excluded',
      );
      await c.addLineLayer(
        'countries',
        'country-neighbors',
        const LineLayerProperties(
          lineColor: '#537568',
          lineOpacity: 0.8,
          lineWidth: [
            'interpolate',
            ['linear'],
            ['zoom'],
            0,
            2.25,
            4,
            1.9,
            8,
            1.5,
          ],
          lineDasharray: [2.6, 1.65],
          lineJoin: 'round',
        ),
        filter: _countryContextFilter('country_id', const []),
      );
      await c.addFillLayer(
        'countries',
        _selectedFillLayer,
        const FillLayerProperties(
          fillColor: '#9574a5',
          fillOpacity: 0.18,
          fillAntialias: false,
        ),
        belowLayerId: 'borders',
        filter: _selectedCountryFilter(''),
      );
      await c.addLineLayer(
        'countries',
        'selected',
        const LineLayerProperties(
          lineColor: '#a8792a',
          lineOpacity: 0.86,
          lineWidth: 1.7,
          lineJoin: 'round',
          lineCap: 'round',
        ),
        filter: [
          '==',
          ['get', 'country_id'],
          '',
        ],
      );
      await c.addLineLayer(
        'countries',
        'hovered',
        const LineLayerProperties(
          lineColor: '#27635e',
          lineWidth: 2,
          lineJoin: 'round',
          lineCap: 'round',
        ),
        belowLayerId: 'selected',
        filter: [
          '==',
          ['get', 'country_id'],
          '',
        ],
      );
      await c.addLineLayer(
        'countries',
        'practice-guesses',
        const LineLayerProperties(lineColor: '#b25645', lineWidth: 1.6),
        belowLayerId: 'hovered',
        filter: _countryContextFilter('country_id', const []),
      );
      stage = 'waterways';
      await c.addGeoJsonSource('waterways', waterways!);
      if (!mounted || generation != attempt || controller != c || failed) {
        return;
      }
      await c.addFillLayer(
        'waterways',
        'marine',
        const FillLayerProperties(
          // Natural Earth's marine extents include straight cartographic
          // divisions in open water. Keep those areas available for picking.
          fillColor: '#bbdce0',
          fillOpacity: 0,
          fillAntialias: false,
        ),
        belowLayerId: 'land',
        filter: [
          '==',
          ['get', 'kind'],
          'marine',
        ],
      );
      await c.addFillLayer(
        'waterways',
        'country-coasts',
        const FillLayerProperties(
          fillColor: '#618879',
          fillOpacity: 0.28,
          fillAntialias: false,
        ),
        belowLayerId: 'land',
        filter: _countryContextFilter('id', const []),
      );
      await c.addFillLayer(
        'waterways',
        'marine-highlight',
        const FillLayerProperties(
          fillColor: '#286da8',
          fillAntialias: false,
          fillOpacity: 0.72,
        ),
        belowLayerId: 'land',
        filter: [
          'in',
          ['get', 'id'],
          ['literal', <String>[]],
        ],
      );

      await c.addFillLayer(
        'waterways',
        'lakes',
        const FillLayerProperties(fillColor: '#bdd7e8'),
        filter: [
          '==',
          ['get', 'kind'],
          'lake',
        ],
      );
      await c.addFillLayer(
        'waterways',
        'country-lakes',
        const FillLayerProperties(fillColor: '#618879', fillOpacity: 0.34),
        filter: _countryContextFilter('id', const []),
      );
      await c.addFillLayer(
        'waterways',
        'lake-highlight',
        const FillLayerProperties(
          fillColor: '#286da8',
          fillAntialias: false,
          fillOpacity: 0.72,
        ),
        filter: [
          'in',
          ['get', 'id'],
          ['literal', <String>[]],
        ],
      );
      await c.addLineLayer(
        'waterways',
        'rivers',
        const LineLayerProperties(lineColor: '#5d8bb0', lineWidth: 1.2),
        filter: [
          '==',
          ['get', 'kind'],
          'river',
        ],
      );
      await c.addLineLayer(
        'waterways',
        'river-highlight',
        const LineLayerProperties(lineColor: '#1964aa', lineWidth: 4),
        filter: [
          'all',
          [
            '==',
            ['get', 'kind'],
            'river',
          ],
          [
            '==',
            ['get', 'id'],
            '',
          ],
        ],
      );

      await c.addGeoJsonSource('marine-focus', {
        'type': 'FeatureCollection',
        'features': <Object>[],
      });
      await c.addCircleLayer(
        'marine-focus',
        'marine-focus',
        const CircleLayerProperties(
          circleRadius: 10,
          circleColor: '#286da8',
          circleOpacity: 0.65,
          circleStrokeColor: '#f1fcff',
          circleStrokeWidth: 2,
        ),
      );
      stage = 'capitals';
      await c.addGeoJsonSource('capitals', capitals!);
      await c.addImage('capital-star', await renderCapitalMarker());
      await c.addSymbolLayer(
        'capitals',
        'capital-dots',
        const SymbolLayerProperties(iconImage: 'capital-star', iconPadding: 2),
        minzoom: 2.5,
      );
      stage = 'country markers';
      final localizedRu = ru;
      await c.addGeoJsonSource('country-markers', countryLabels!);
      appliedCountryLabels =
          jsonDecode(jsonEncode(countryLabels)) as Map<String, dynamic>;
      appliedThematic = 'none';
      // A name can be culled by a collision without removing its country's
      // flag. The larger composite covers the small flag at the same anchor.
      await c.addSymbolLayer(
        'country-markers',
        _smallFlagLayer,
        const SymbolLayerProperties(
          iconImage: ['get', 'small_flag'],
          iconSize: [
            'interpolate',
            ['linear'],
            ['zoom'],
            1,
            .34,
            4,
            .5,
          ],
          iconAllowOverlap: true,
          iconIgnorePlacement: true,
          symbolSortKey: ['get', 'label_priority'],
        ),
        filter: _smallFlagFilter(''),
      );
      if (kIsWeb) {
        for (final MapEntry(key: layer, value: (anchor, offset, padding))
            in _countryNamePlacements.entries) {
          await c.addSymbolLayer(
            'country-markers',
            layer,
            SymbolLayerProperties(
              iconImage: const ['get', 'name_sprite'],
              iconSize: _compactCountryIconScale,
              iconAnchor: anchor,
              iconOffset: offset,
              iconPadding: padding,
              symbolSortKey: const ['get', 'label_priority'],
            ),
            minzoom: 3,
            filter: _countryNameFilter(''),
          );
        }
      }
      // MapLibre tries higher layers first. The compact sprite shares its
      // anchor with the full label, so the two cannot appear together. Try the
      // compact sprite at world zoom too when there is room beside other labels.
      for (final (layer, major) in [
        (_compactCountryLabelLayer, false),
        (_countryMarkerLayer, false),
        (_majorCountryLabelLayer, true),
      ]) {
        final compact = layer == _compactCountryLabelLayer;
        await c.addSymbolLayer(
          'country-markers',
          layer,
          SymbolLayerProperties(
            iconImage: _countryLabelImage,
            iconPadding: compact ? 0 : 1,
            iconSize: compact ? _compactCountryIconScale : countryIconScale,
            iconAnchor: 'top',
            iconOffset: countryIconOffset,
            iconAllowOverlap: major,
            symbolSortKey: const ['get', 'label_priority'],
          ),
          filter: _countryLabelFilter('', major: major),
        );
      }
      await c.addSymbolLayer(
        'country-markers',
        _selectedLabelLayer,
        _selectedCountryLabelStyle,
        filter: _selectedCountryFilter(''),
      );
      await c.addSymbolLayer(
        'capitals',
        'selected-capital',
        const SymbolLayerProperties(
          iconImage: 'capital-star',
          iconSize: 1.22,
          iconAllowOverlap: true,
          iconIgnorePlacement: true,
        ),
        filter: _countryContextFilter('country_id', const []),
      );
      Future<void> addLabelLayer(
        String source,
        Map<String, dynamic> collection,
        double minZoom,
      ) async {
        await c.addGeoJsonSource(source, collection);
        await c.addSymbolLayer(
          source,
          source,
          SymbolLayerProperties(
            iconImage: const ['get', 'sprite'],
            iconSize: source == 'capital-labels'
                ? const [
                    'interpolate',
                    ['linear'],
                    ['zoom'],
                    4,
                    0.5,
                    7,
                    0.575,
                  ]
                : 0.5,
            iconAnchor: source == 'capital-labels'
                ? 'bottom'
                : source == 'landmarks'
                ? 'top'
                : 'center',
            iconOffset: source == 'capital-labels'
                ? const [0, -8]
                : source == 'landmarks'
                ? const [0, 8]
                : const [0, 0],
          ),
          belowLayerId: _smallFlagLayer,
          minzoom: minZoom,
        );
      }

      Future<void> drawLabels(
        String source,
        Map<String, dynamic> collection,
      ) async {
        final features = collection['features'] as List;
        for (var start = 0; start < features.length; start += 8) {
          if (!mounted || generation != attempt || controller != c || failed) {
            return;
          }
          final batch = features.skip(start).take(8).toList();
          final sprites = await Future.wait(
            batch.map((feature) {
              final p = feature['properties'] as Map<String, dynamic>;
              return renderCountryMarker(
                pixelScale: 2,
                name: p[localizedRu ? 'name_ru' : 'name_en'] as String,
                landmark: source == 'landmarks',
                wonder:
                    source == 'landmarks' &&
                    placeCategory(p['categories'] as List? ?? const []) ==
                        'wonders',
                capital: source == 'capital-labels',
                water: source == 'water-labels',
              );
            }),
          );
          if (!mounted || generation != attempt || controller != c || failed) {
            return;
          }
          for (var i = 0; i < batch.length; i++) {
            if (!mounted ||
                generation != attempt ||
                controller != c ||
                failed) {
              return;
            }
            final p = batch[i]['properties'] as Map<String, dynamic>;
            final id = p['id'] as String;
            await c.addImage('$source-$id', sprites[i]);
            p['sprite'] = '$source-$id';
          }
        }
        if (!mounted || generation != attempt || controller != c || failed) {
          return;
        }
        await c.setGeoJsonSource(source, collection);
      }

      stage = 'detail layers';
      if (_controlLines case final lines?) {
        await c.addGeoJsonSource('control-lines-2021', lines);
        await c.addLineLayer(
          'control-lines-2021',
          'control-lines-2021',
          const LineLayerProperties(
            lineColor: '#615c63',
            lineOpacity: .85,
            lineWidth: 1.35,
            lineDasharray: [3, 2],
          ),
          belowLayerId: _smallFlagLayer,
          minzoom: 2,
        );
      }
      await addLabelLayer('capital-labels', capitals!, 4);
      await addLabelLayer('water-labels', waterLabels!, 0);
      await addLabelLayer('landmarks', landmarks!, 3.5);
      var namesStarted = false;
      final started = <String>{};
      loadZoomLabels = () async {
        if (!mounted || generation != attempt || controller != c || failed)
          return;
        if (kIsWeb && !namesStarted) {
          namesStarted = true;
          unawaited(_installCountryNames(c, attempt, localizedRu));
        }
        for (final entry in <String, Map<String, dynamic>>{
          if (showLandmarks && landmarks != null) 'landmarks': landmarks!,
          if (showCapitals && capitals != null) 'capital-labels': capitals!,
        }.entries) {
          if (!started.add(entry.key)) continue;
          try {
            await drawLabels(entry.key, entry.value);
          } catch (error) {
            started.remove(entry.key);
            if (mounted && generation == attempt && controller == c) {
              debugPrint('Knowledge map: detail labels unavailable: $error');
            }
          }
        }
      };
      await c.addCircleLayer(
        'landmarks',
        'landmark-pins',
        const CircleLayerProperties(
          circleRadius: [
            'interpolate',
            ['linear'],
            ['zoom'],
            1.5,
            [
              'case',
              [
                '==',
                ['get', 'map_category'],
                'wonders',
              ],
              2.8,
              0,
            ],
            4,
            3,
            7,
            4,
          ],
          circleColor: [
            'match',
            ['get', 'map_category'],
            'mountains',
            '#7253ad',
            'depressions',
            '#397ab0',
            'deserts',
            '#cc8220',
            'reserves',
            '#258054',
            'wonders',
            '#bf4672',
            '#247a83',
          ],
          circleStrokeColor: '#ffffff',
          circleStrokeWidth: [
            'interpolate',
            ['linear'],
            ['zoom'],
            1.5,
            0,
            4,
            0.9,
            7,
            1.25,
          ],
        ),
        minzoom: 1.5,
      );
      await c.addGeoJsonSource('heritage-places', heritagePointSource());
      await c.addCircleLayer(
        'heritage-places',
        'heritage-pins',
        const CircleLayerProperties(
          circleColor: '#735c94',
          circleRadius: 3.5,
          circleStrokeColor: '#fffaf2',
          circleStrokeWidth: 1.15,
        ),
        minzoom: 4.5,
      );
      await Future.wait([
        for (final id in [
          if (!showCapitals) ...[
            'capital-labels',
            'capital-dots',
            'selected-capital',
          ],
          if (!showLandmarks) ...[
            'landmarks',
            'landmark-pins',
            'heritage-pins',
          ],
          if (!showWaterLabels) 'water-labels',
          if (!showRivers) ...['rivers', 'river-highlight'],
          if (!showLakes) ...['lakes', 'lake-highlight', 'country-lakes'],
          if (!showMarine) ...[
            'marine',
            'marine-highlight',
            'marine-focus',
            'country-coasts',
          ],
        ])
          c.setLayerVisibility(id, false),
        c.setFilter('water-labels', [
          'in',
          ['get', 'kind'],
          [
            'literal',
            [
              if (showMarine) 'marine',
              if (showRivers) 'river',
              if (showLakes) 'lake',
            ],
          ],
        ]),
      ]);
      if (!mounted || generation != attempt || controller != c || failed) {
        return;
      }
      // Make the local Natural Earth relief visible with the first ready
      // frame, rather than briefly exposing the flat fallback sea.
      await relief.install(c, belowLayerId: 'thematic-countries');
      if (!mounted || generation != attempt || c != controller || failed) {
        return;
      }
      startupTimer?.cancel();
      setState(() {
        ready = true;
        _landPainted = true;
      });
      notifyAtlasLandReady();
      if (!checkedAndroidRelease) {
        checkedAndroidRelease = true;
        unawaited(_checkAndroidRelease());
      }
      if (showGeographyLines) unawaited(toggleGeographyLines(true));
      if (showMajorCities) unawaited(toggleMajorCities(true));
      unawaited(_highlightCountryContext());
      if (!appliedInitialView && widget.initialView != null) {
        appliedInitialView = true;
        await _restoreAtlasView(widget.initialView!);
        if (!mounted || c != controller) return;
      }
      await _openInitialMapSection();
      if (!mounted || generation != attempt || c != controller) return;
      unawaited(_installCountryMarkers(c, attempt, localizedRu));
      // The first frame is ready. Water names need no camera gesture.
      unawaited(
        drawLabels('water-labels', waterLabels!).catchError((Object e) {
          debugPrint('Knowledge map: water names unavailable: $e');
        }),
      );
      if (thematic != 'none') unawaited(setThematic(thematic));
      onCameraSettled();
    } catch (error, stack) {
      debugPrint('Knowledge map: setup failed at $stage: $error\n$stack');
      if (mounted && generation == attempt) {
        notifyAtlasLandReady();
        setState(() => failed = true);
      }
    }
  }

  Future<void> toggleMajorCities(bool value) async {
    if (!mounted || !ready) return;
    final c = controller;
    if (c == null) return;
    final attempt = generation;
    bool current() => mounted && generation == attempt && controller == c;
    setState(() {
      showMajorCities = value;
      if (!value) selectedMajorCity = null;
    });
    try {
      if (value && !majorCitiesInstalled) {
        await (majorCitiesRequest ??= _installMajorCities(c, current));
      }
      for (final id in _majorCityLayers) {
        if (!current() || !majorCitiesInstalled) return;
        await c.setLayerVisibility(id, showMajorCities && !practice);
      }
    } catch (error) {
      debugPrint('Knowledge map: city layer failed: $error');
      if (current()) {
        majorCitiesRequest = null;
        setState(() => showMajorCities = false);
      }
    }
  }

  Future<void> _installMajorCities(
    MapLibreMapController c,
    bool Function() current,
  ) async {
    final data = await _readMajorCities();
    if (!current()) return;
    final features = data['features'] as List;
    const source = 'major-cities';
    final localizedName = ru ? 'name_ru' : 'name_en';
    await c.addGeoJsonSource(source, data);
    for (final (id, minZoom, lowestRank, highestRank) in _majorCityBands) {
      if (!current()) return;
      await c.addCircleLayer(
        source,
        id,
        const CircleLayerProperties(
          circleRadius: [
            'interpolate',
            ['linear'],
            ['zoom'],
            1.5,
            2.4,
            4,
            3.5,
            7,
            5.2,
          ],
          circleColor: '#ad5d3c',
          circleOpacity: .9,
          circleStrokeColor: '#fff8ea',
          circleStrokeWidth: 1.15,
          visibility: 'none',
        ),
        belowLayerId: 'capital-dots',
        minzoom: minZoom,
        filter: [
          'all',
          [
            '>=',
            ['get', 'rank'],
            lowestRank,
          ],
          [
            '<=',
            ['get', 'rank'],
            highestRank,
          ],
        ],
      );
      if (current()) {
        await c.setLayerVisibility(id, showMajorCities && !practice);
      }
    }
    for (final feature in features) {
      final p = feature['properties'] as Map<String, dynamic>;
      if ((p['rank'] as num) > 2) continue;
      final sprite = "major-${p['id']}";
      final bytes = await renderCountryMarker(
        name: p[localizedName] as String,
        capital: true,
        maxLines: 1,
        pixelScale: 2,
      );
      if (!current()) return;
      await c.addImage(sprite, bytes);
      p['sprite'] = sprite;
    }
    if (!current()) return;
    await c.setGeoJsonSource(source, data);
    await c.addSymbolLayer(
      source,
      _majorCityLabelLayer,
      const SymbolLayerProperties(
        iconImage: ['get', 'sprite'],
        iconAnchor: 'bottom',
        iconSize: .5,
        iconOffset: [0, -5],
        iconPadding: 1,
        visibility: 'none',
      ),
      belowLayerId: _smallFlagLayer,
      minzoom: 4.0,
      filter: ['has', 'sprite'],
    );
    if (current()) majorCitiesInstalled = true;
  }

  Future<Map<String, dynamic>> _readMajorCities() async {
    final text = await _readMapPart(
      'assets/quizipedia/map_v2/major_cities.geojson',
    );
    return jsonDecode(text) as Map<String, dynamic>;
  }

  void selectMajorCity(Map<String, dynamic> properties) {
    if (!mounted) return;
    setState(() {
      selectedMajorCity = Map<String, dynamic>.from(properties);
      selectedFeature = null;
      selectedFeatureKind = null;
      countryDetailsOpen = false;
      browserOpen = false;
      placesOpen = false;
    });
  }

  /// City chips belong to the regional guide, so selecting one must not close
  /// that guide. A dedicated GeoJSON point makes the chosen place obvious on
  /// the map even when it is not one of Natural Earth's major-city markers.
  Future<void> _focusGuideCity(Map city) async {
    final x = city['x'];
    final y = city['y'];
    if (x is! num || y is! num) return;
    final c = controller;
    if (!ready || c == null) return;
    final attempt = generation;
    bool current() => mounted && generation == attempt && controller == c;
    try {
      if (!guideCityFocusInstalled) {
        await (guideCityFocusRequest ??= _installGuideCityFocus(c, current));
      }
      if (!current() || !guideCityFocusInstalled) return;
      await c.setGeoJsonSource(_guideCityFocusSource, {
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': {'name': city[ru ? 'name_ru' : 'name_en']},
            'geometry': {
              'type': 'Point',
              'coordinates': [x.toDouble(), y.toDouble()],
            },
          },
        ],
      });
    } catch (error) {
      debugPrint('Knowledge map: guide city focus failed: $error');
      if (current()) {
        guideCityFocusInstalled = false;
        guideCityFocusRequest = null;
      }
    }
  }

  Future<void> _installGuideCityFocus(
    MapLibreMapController c,
    bool Function() current,
  ) async {
    await c.addGeoJsonSource(_guideCityFocusSource, {
      'type': 'FeatureCollection',
      'features': <Object>[],
    });
    if (!current()) return;
    await c.addCircleLayer(
      _guideCityFocusSource,
      _guideCityFocusLayer,
      const CircleLayerProperties(
        circleRadius: 11,
        circleColor: '#ffd166',
        circleOpacity: .96,
        circleStrokeColor: '#163d67',
        circleStrokeWidth: 2.5,
      ),
      belowLayerId: _smallFlagLayer,
    );
    if (current()) guideCityFocusInstalled = true;
  }

  /// A city label is a map target, not just decoration.  When the local guide
  /// knows the city, keep its richer text and photograph in the click card.
  /// This deliberately uses the existing guide packs: it does not make the
  /// atlas depend on a network image request.
  Widget _majorCityGuide(Map<String, dynamic> city) => FutureBuilder<GeoGuide>(
    future: _guide,
    builder: (_, guideSnapshot) {
      final guide = guideSnapshot.data;
      final countryId = city['country_id'] as String?;
      if (guide == null || countryId == null) return const SizedBox.shrink();
      return FutureBuilder<Map>(
        future: _locations,
        builder: (_, locationsSnapshot) {
          final entries = GeoGuide.combine(
            guide.regions[countryId] as List? ?? const [],
            locationsSnapshot.data?[countryId] as List? ?? const [],
          );
          final names = <String>{
            for (final key in ['name_ru', 'name_en'])
              if (city[key] is String)
                (city[key] as String).trim().toLowerCase(),
          };
          final matches = entries
              .where((entry) {
                if (entry['kind'] != 'city') return false;
                return ['name_ru', 'name_en'].any(
                  (key) => names.contains(
                    (entry[key] as String? ?? '').trim().toLowerCase(),
                  ),
                );
              })
              .toList(growable: false);
          return matches.isEmpty
              ? const SizedBox.shrink()
              : GuidePanel(
                  entries: matches,
                  ru: ru,
                  onCitySelected: (entry) => unawaited(_focusGuideCity(entry)),
                );
        },
      );
    },
  );

  Future<void> _installCountryMarkers(
    MapLibreMapController c,
    int attempt,
    bool localizedRu,
  ) async {
    bool current() =>
        mounted && generation == attempt && controller == c && !failed;
    try {
      final bounds = await c.getVisibleRegion();
      if (!current()) return;
      final viewport = GeoViewport(
        west: bounds.southwest.longitude,
        east: bounds.northeast.longitude,
        south: bounds.southwest.latitude,
        north: bounds.northeast.latitude,
      );
      final features = (countryLabels!['features'] as List)
          .cast<Map>()
          .toList();
      int visibilityRank(Map feature) {
        final coordinates = feature['geometry']['coordinates'] as List;
        return viewport.contains(
              (coordinates[0] as num).toDouble(),
              (coordinates[1] as num).toDouble(),
            )
            ? 0
            : 1;
      }

      features.sort((a, b) {
        final order = visibilityRank(a).compareTo(visibilityRank(b));
        if (order != 0) return order;
        return (a['properties']['label_priority'] as num).compareTo(
          b['properties']['label_priority'] as num,
        );
      });
      final awaitingPublication = <String>{};
      final smallFlags = <String>{};
      const batchSize = 8;
      for (var start = 0; start < features.length; start += batchSize) {
        if (!current()) return;
        final batch = features.skip(start).take(batchSize);
        await Future.wait(
          batch.map((feature) async {
            final properties = feature['properties'] as Map;
            final id = properties['country_id'] as String;
            try {
              final encoded = flags[id] as String?;
              final flag = encoded == null ? null : flagImageBytes(encoded);
              final name = mapCountryName(
                id,
                properties[localizedRu ? 'name_ru' : 'name_en'] as String,
                russian: localizedRu,
              );
              final sprite = await renderCountryMarker(
                name: name,
                flagBytes: flag,
                pixelScale: 2,
                compact: true,
                denseCountryLabel: true,
              );
              if (!current()) return;
              await c.addImage('country-$id', sprite);
              awaitingPublication.add(id);
              if (flag != null && current()) {
                await c.addImage(
                  'country-small-$id',
                  smallCountryFlagSprite(flag),
                );
                smallFlags.add(id);
              }
            } catch (error) {
              if (current()) {
                debugPrint(
                  'Knowledge map: country marker $id unavailable: $error',
                );
              }
            }
          }),
        );
        if (!current()) return;
        if (awaitingPublication.isNotEmpty &&
            (start == 0 ||
                awaitingPublication.length >= 32 ||
                start + batchSize >= features.length)) {
          thematicCommands = thematicCommands.catchError((Object _) {}).then((
            _,
          ) async {
            if (!current() || appliedCountryLabels == null) return;
            final labels = jsonDecode(
              jsonEncode(appliedCountryLabels),
            ) as Map<String, dynamic>;
            for (final feature in labels['features'] as List) {
              final properties = feature['properties'] as Map;
              final id = properties['country_id'] as String;
              if (!awaitingPublication.contains(id)) continue;
              properties['sprite'] ??= 'country-$id';
              if (smallFlags.contains(id)) {
                properties['small_flag'] = 'country-small-$id';
              }
            }
            await c.setGeoJsonSource('country-markers', labels);
            if (current()) appliedCountryLabels = labels;
          });
          await thematicCommands;
          awaitingPublication.clear();
        }
        await Future<void>.delayed(Duration.zero);
      }
    } catch (error) {
      debugPrint('Knowledge map: country markers unavailable: $error');
    }
  }

  Future<void> _installCountryNames(
    MapLibreMapController c,
    int attempt,
    bool localizedRu,
  ) async {
    bool current() => mounted && controller == c && generation == attempt;
    try {
      final labels = (countryLabels!['features'] as List)
          .map((feature) => feature['properties'] as Map)
          .where(
            (p) =>
                p['overview_label'] == false &&
                flags[p['country_id']] is String,
          )
          .toList();
      final names = <String, String>{};
      const batchSize = 8;
      for (var i = 0; i < labels.length; i += batchSize) {
        if (!current()) return;
        await Future.wait(
          labels.skip(i).take(batchSize).map((p) async {
            final id = p['country_id'] as String;
            try {
              final image = 'country-name-$id';
              final bytes = await renderCountryMarker(
                name: mapCountryName(
                  id,
                  p[localizedRu ? 'name_ru' : 'name_en'] as String,
                  russian: localizedRu,
                ),
                compact: true,
                denseCountryLabel: true,
                pixelScale: 2,
              );
              if (!current()) return;
              await c.addImage(image, bytes);
              names[id] = image;
            } catch (error) {
              if (current()) {
                debugPrint(
                  'Knowledge map: country name $id unavailable: $error',
                );
              }
            }
          }),
        );
        await Future<void>.delayed(Duration.zero);
      }
      if (!current()) return;
      thematicCommands = thematicCommands.catchError((Object _) {}).then((
        _,
      ) async {
        if (!current() || appliedCountryLabels == null) return;
        final source = jsonDecode(
          jsonEncode(appliedCountryLabels),
        ) as Map<String, dynamic>;
        for (final feature in source['features'] as List) {
          final p = feature['properties'] as Map;
          if (names[p['country_id']] case final image?) {
            p['name_sprite'] = image;
          }
        }
        await c.setGeoJsonSource('country-markers', source);
        if (current()) appliedCountryLabels = source;
      });
      await thematicCommands;
    } catch (error) {
      debugPrint('Knowledge map: alternate country names unavailable: $error');
    }
  }

  Future<void> _refreshDetails(
    MapLibreMapController c,
    int attempt,
    int ticket,
  ) async {
    bool current() =>
        mounted &&
        controller == c &&
        generation == attempt &&
        ticket == _detailTicket &&
        !failed;
    try {
      final bounds = await c.getVisibleRegion();
      if (!current()) return;
      final store = _mapPacks ??= MapDetailStore(
        widget.bundle ?? rootBundle,
        read: _readMapPart,
      );
      final plan = await store.plan(
        bounds.southwest.longitude,
        bounds.southwest.latitude,
        bounds.northeast.longitude,
        bounds.northeast.latitude,
        {
          'countries',
          if (showMarine) 'waterways',
          if (showRivers) 'rivers_detail',
          if (showLakes) 'lakes_detail',
        },
      );
      if (!current()) return;
      for (final entry in plan.entries) {
        final kind = entry.key;
        final signature = entry.value.join(',');
        if (_loadedAreas[kind] == signature) continue;
        final items = await store.fetch(entry.value, current);
        if (!current() || items == null) return;
        if (kind == 'countries' || kind == 'waterways') {
          final land = kind == 'countries';
          final base = land ? _overviewOutlines : _overviewWater;
          final lookup = {for (final f in items) f['properties']['id']: f};
          final data = <String, dynamic>{
            'type': 'FeatureCollection',
            'features': [
              for (final f in base) lookup[f['properties']['id']] ?? f,
            ],
          };
          if (land) {
            final byId = {
              for (final country in state!.countries) country.id: country,
            };
            for (final feature in items) {
              final p = feature['properties'] as Map;
              final country = byId[p['country_id']];
              if (country?.area case final area?) p['area'] = area;
              if (country?.population case final population?)
                p['population'] = population;
            }
          }
          await c.setGeoJsonSource(kind, data);
          if (!current()) return;
          if (land) {
            countries = data;
            unawaited(updateVisibleCountries());
          } else {
            waterways = data;
          }
        } else {
          final river = kind == 'rivers_detail';
          final guide = await _guide;
          if (!current()) return;
          for (final feature in items) {
            guide.identify(feature['properties'] as Map);
          }
          final data = <String, dynamic>{
            'type': 'FeatureCollection',
            'features': items,
          };
          if (river ? detailRiversReady : detailLakesReady) {
            await c.setGeoJsonSource(
              river ? 'rivers-detail' : 'lakes-detail',
              data,
            );
            if (!current()) return;
            if (river) riverDetails = data;
          } else if (items.isNotEmpty) {
            await installDetailedWater(
              c,
              attempt,
              river ? [data, null] : [null, data],
            );
            if (!(river ? detailRiversReady : detailLakesReady)) continue;
          }
        }
        if (!current()) return;
        _loadedAreas[kind] = signature;
      }
    } catch (error) {
      debugPrint('Knowledge map: viewport detail unavailable: $error');
    }
  }

  void _queueDetails(MapLibreMapController c) {
    _detailDelay?.cancel();
    final ticket = ++_detailTicket;
    if ((c.cameraPosition?.zoom ?? 0) < 4) return;
    final attempt = generation;
    _detailDelay = Timer(const Duration(milliseconds: 180), () {
      _detailQueue = _detailQueue.then((_) async {
        if (ticket == _detailTicket &&
            generation == attempt &&
            mounted &&
            controller == c) {
          await _refreshDetails(c, attempt, ticket);
        }
      });
    });
  }

  Future<void> installDetailedWater(
    MapLibreMapController c,
    int attempt,
    List<Map<String, dynamic>?> details,
  ) async {
    if (!mounted || generation != attempt || controller != c || failed) return;
    for (var i = 0; i < details.length; i++) {
      final data = details[i];
      if (data == null) continue;
      final id = i == 0 ? 'rivers-detail' : 'lakes-detail';
      try {
        await c.addGeoJsonSource(id, data);
        if (!mounted || generation != attempt || controller != c || failed) {
          return;
        }
        if (i == 0) {
          await c.addLineLayer(
            id,
            id,
            const LineLayerProperties(lineColor: '#5d8bb0', lineWidth: 1.2),
            minzoom: 4,
            belowLayerId: 'capital-dots',
          );
          await c.addLineLayer(
            id,
            'rivers-detail-highlight',
            const LineLayerProperties(lineColor: '#1964aa', lineWidth: 4),
            minzoom: 4,
            belowLayerId: 'capital-dots',
            filter: [
              '==',
              [
                'coalesce',
                ['get', 'water_id'],
                ['get', 'source_water_id'],
                ['get', 'id'],
              ],
              '',
            ],
          );
        } else {
          await c.addFillLayer(
            id,
            id,
            const FillLayerProperties(fillColor: '#bdd7e8'),
            minzoom: 4,
            belowLayerId: 'capital-dots',
          );
          await c.addFillLayer(
            id,
            'lakes-detail-highlight',
            const FillLayerProperties(
              fillColor: '#286da8',
              fillAntialias: false,
              fillOpacity: 0.72,
            ),
            minzoom: 4,
            belowLayerId: 'capital-dots',
            filter: [
              'in',
              [
                'coalesce',
                ['get', 'water_id'],
                ['get', 'id'],
              ],
              ['literal', <String>[]],
            ],
          );
        }
        if (!mounted || generation != attempt || controller != c || failed) {
          return;
        }
        if (i == 0) {
          detailRiversReady = true;
          riverDetails = data;
          if (!showRivers) await toggleWater('river', false);
          queueHoverFilter();
          await c.setLayerProperties(
            'rivers',
            const LineLayerProperties(
              lineColor: '#5d8bb0',
              lineWidth: 1.2,
              lineOpacity: [
                'step',
                ['zoom'],
                1,
                4,
                0,
              ],
            ),
          );
        } else {
          detailLakesReady = true;
          if (!showLakes) await toggleWater('lake', false);
          queueHoverFilter();
          await c.setLayerProperties(
            'lake-highlight',
            const FillLayerProperties(
              fillColor: '#286da8',
              fillAntialias: false,
              fillOpacity: [
                'step',
                ['zoom'],
                0.72,
                4,
                0,
              ],
            ),
          );
          await c.setLayerProperties(
            'lakes',
            const FillLayerProperties(
              fillColor: '#bdd7e8',
              fillOpacity: [
                'step',
                ['zoom'],
                1,
                4,
                0,
              ],
            ),
          );
        }
      } catch (error) {
        debugPrint('Knowledge map: $id unavailable: $error');
      }
    }
  }

  @override
  void dispose() {
    _closed = true;
    _progressDelay?.cancel();
    _downloads.dispose();
    _detailDelay?.cancel();
    notifyAtlasLandReady();
    _hint.dispose();
    if (kIsWeb) unawaited(BrowserContextMenu.enableContextMenu());
    startupTimer?.cancel();
    hoverTimer?.cancel();
    hover.clear();
    controller?.onMapMouseMove.remove(onMouseMove);
    super.dispose();
  }

  List<MapCountry> get practiceCountries {
    final mapped = (countries?['features'] as List? ?? const [])
        .map((f) => f['properties']['country_id'])
        .whereType<String>()
        .toSet();
    return (state?.countries ?? const <MapCountry>[])
        .where(
          (country) =>
              mapped.contains(country.id) &&
              (practiceMode != 1 && practiceMode != 3 ||
                  flags[country.id] is String),
        )
        .toList();
  }

  Future<void> _selectionCommands = Future<void>.value();
  int _selectionRequest = 0;

  Future<void> _setSelectedCountry(MapLibreMapController c, String id) {
    final request = ++_selectionRequest;
    final attempt = generation;
    bool current() =>
        mounted &&
        generation == attempt &&
        controller == c &&
        request == _selectionRequest;
    return _selectionCommands = _selectionCommands.catchError((Object _) {}).then((
      _,
    ) async {
      if (!current()) return;
      if (admin1Installed || (id.isNotEmpty && !practice)) {
        unawaited(_updateRegions(c, practice ? '' : id, attempt, request));
      }
      final filter = _selectedCountryFilter(id);
      await Future.wait([
        c.setFilter('selected', filter),
        c.setFilter(
          _selectedFillLayer,
          practice ? _selectedCountryFilter('') : filter,
        ),
        c.setFilter(_selectedLabelLayer, filter),
        c.setFilter(_smallFlagLayer, _smallFlagFilter(id)),
        for (final layer in [_countryMarkerLayer, _compactCountryLabelLayer])
          c.setFilter(layer, _countryLabelFilter(id, major: false)),
        if (kIsWeb)
          for (final layer in _countryNamePlacements.keys)
            c.setFilter(layer, _countryNameFilter(id)),
        c.setFilter(
          _majorCountryLabelLayer,
          _countryLabelFilter(id, major: true),
        ),
      ]);
      final country = practice ? null : state?.countryById(id);
      if (!current() || country == null) return;
      try {
        final properties =
            (appliedCountryLabels?['features'] as List? ?? const [])
                .map((feature) => feature['properties'] as Map)
                .firstWhere(
                  (properties) => properties['country_id'] == id,
                  orElse: () => const {},
                );
        final datum = properties['data_label'] as String?;
        final image =
            'selected-country-$id-${datum == null ? 'name' : appliedThematic}-${ru ? 'ru' : 'en'}';
        if (!thematicSprites.contains(image)) {
          final encoded = flags[id] as String?;
          final marker = await renderCountryMarker(
            name: mapCountryName(
              id,
              ru ? country.nameRu : country.nameEn.tr,
              russian: ru,
            ),
            flagBytes: encoded == null ? null : flagImageBytes(encoded),
            selected: true,
            compact: true,
            denseCountryLabel: datum == null,
            maxLines: datum == null ? null : 4,
            datum: datum,
            pixelScale: 2,
          );
          if (!current()) return;
          await c.addImage(image, marker);
          if (generation == attempt && controller == c) {
            thematicSprites.add(image);
          }
        }
        if (!current() || practice) return;
        await c.setLayerProperties(
          _selectedLabelLayer,
          _selectedCountryLabelStyle.copyWith(
            SymbolLayerProperties(
              iconImage: [
                'case',
                [
                  '==',
                  ['get', 'country_id'],
                  id,
                ],
                image,
                _countryLabelImage,
              ],
            ),
          ),
        );
      } catch (error) {
        debugPrint(
          'Knowledge map: selected marker styling unavailable: $error',
        );
      }
    });
  }

  Future<void> _regionQueue = Future.value();
  Future<void> _updateRegions(
    MapLibreMapController c,
    String id,
    int attempt,
    int request, {
    bool labelsOnly = false,
  }) {
    bool current() =>
        mounted &&
        generation == attempt &&
        controller == c &&
        request == _selectionRequest;
    // Camera idle can fire while the overview or its label sprites are
    // loading. Recheck the live camera before leaving the serial queue.
    void upgradeIfNeeded() {
      if (current() &&
          !practice &&
          regionalCountry == id &&
          _regionalGeneral &&
          (c.cameraPosition?.zoom ?? 0) >= 4) {
        unawaited(_updateRegions(c, id, attempt, request, labelsOnly: true));
      }
    }

    return _regionQueue = _regionQueue
        .then((_) async {
          if (!current()) return;
          const empty = {'type': 'FeatureCollection', 'features': <dynamic>[]};
          if (!admin1Installed) {
            await c.addGeoJsonSource('admin1', empty);
            await c.addFillLayer(
              'admin1',
              'admin1-hit',
              const FillLayerProperties(
                fillColor: '#FFFFFF',
                fillOpacity: 0.001,
              ),
              belowLayerId: 'borders',
              enableInteraction: false,
            );
            await c.addLineLayer(
              'admin1',
              'admin1-borders',
              const LineLayerProperties(
                lineColor: '#465863',
                lineOpacity: .78,
                lineWidth: [
                  'interpolate',
                  ['linear'],
                  ['zoom'],
                  2,
                  .6,
                  7,
                  1.25,
                ],
                lineJoin: 'round',
              ),
              belowLayerId: 'borders',
              enableInteraction: false,
            );
            await c.addLineLayer(
              'admin1',
              'admin1-selected',
              const LineLayerProperties(lineColor: '#d98a09', lineWidth: 2.1),
              filter: [
                '==',
                ['get', 'region_id'],
                '',
              ],
              belowLayerId: 'borders',
              enableInteraction: false,
            );
            if (generation != attempt || controller != c) return;
            await c.addGeoJsonSource('regional-centers', empty);
            await c.addSymbolLayer(
              'regional-centers',
              'regional-labels',
              const SymbolLayerProperties(
                iconImage: ['get', 'sprite'],
                iconSize: .5,
                iconPadding: 3,
                symbolSortKey: ['get', 'rank'],
              ),
              minzoom: 2.5,
              belowLayerId: _selectedLabelLayer,
              enableInteraction: false,
            );
            admin1Installed = true;
          }
          if (!current()) return;
          if (!labelsOnly)
            await c.setFilter('admin1-selected', [
              '==',
              ['get', 'region_id'],
              '',
            ]);
          if (id != regionalCountry || practice) {
            regionalCountry = null;
            regionalRows = {};
            _regionLabelsReady = false;
            _regionLabels = null;
            _regionProfiles = null;
            await c.setGeoJsonSource('regional-centers', empty);
            await c.setGeoJsonSource('admin1', empty);
            if (!current() || id.isEmpty || practice) return;
            if (regionCountries == null) {
              final index = jsonDecode(
                await _readMapPart(
                  'assets/quizipedia/map_v2/regions/index.json',
                ),
              );
              regionCountries = (index['countries'] as List)
                  .cast<String>()
                  .toSet();
              _generalRegions = (index['general'] as List)
                  .cast<String>()
                  .toSet();
            }
            if (!current() || !regionCountries!.contains(id)) return;
          }
          final upgrade =
              regionalCountry == id &&
              _regionalGeneral &&
              (c.cameraPosition?.zoom ?? 0) >= 4;
          if (regionalCountry != id || upgrade) {
            final general =
                _generalRegions.contains(id) &&
                (c.cameraPosition?.zoom ?? 0) < 4;
            final level = general ? 'general' : 'outlines';
            _upgradingRegions = true;
            try {
              final shapes = jsonDecode(
                await _readMapPart(
                  'assets/quizipedia/map_v2/regions/$level-$id.json',
                  cache: false,
                ),
              ) as Map<String, dynamic>;
              if (!current() || practice) return;
              await c.setGeoJsonSource('admin1', {
                'type': 'FeatureCollection',
                'features': [
                  for (final e in shapes.entries)
                    {
                      'type': 'Feature',
                      'geometry': e.value,
                      'properties': {'country_id': id, 'region_id': e.key},
                    },
                ],
              });
              if (!current() || practice) return;
              regionalRows = shapes;
              regionalCountry = id;
              _regionalGeneral = general;
            } finally {
              _upgradingRegions = false;
            }
          }
          if (_regionLabelsReady) {
            upgradeIfNeeded();
            return;
          }
          if ((c.cameraPosition?.zoom ?? 0) < 2.5 || practice || !current())
            return;
          _regionLabelsPending = true;
          try {
            final rows = await (_regionLabels ??= _loadRegionPart(
              'map_v2/regions/labels-$id',
            ));
            if (!current()) return;
            final points = <Map<String, dynamic>>[];
            final russian = ru;
            for (int start = 0; start < rows.length; start += 6) {
              if (!current() || practice) return;
              final batch = await Future.wait(
                rows.skip(start).take(6).map((r) async {
                  final sprite = 'reg-${r['id']}-$russian';
                  if (!thematicSprites.contains(sprite)) {
                    final bytes = await renderCountryMarker(
                      name: r[russian ? 'name_ru' : 'name_en'] as String,
                      flagBytes: r['flag'] == null
                          ? null
                          : base64Decode(r['flag'] as String),
                      compact: true,
                      denseCountryLabel: true,
                      maxLines: 2,
                      pixelScale: 2,
                    );
                    if (current() && !practice) {
                      await c.addImage(sprite, bytes);
                      if (controller == c && generation == attempt)
                        thematicSprites.add(sprite);
                    }
                  }
                  return <String, dynamic>{
                    'type': 'Feature',
                    'geometry': {'type': 'Point', 'coordinates': r['center']},
                    'properties': {
                      'sprite': sprite,
                      'region_id': r['id'],
                      'country_id': id,
                      'rank': -r['area'],
                    },
                  };
                }),
              );
              if (!current() || practice) return;
              points.addAll(batch);
              if (start == 0 ||
                  points.length % 30 == 0 ||
                  points.length == rows.length) {
                await c.setGeoJsonSource('regional-centers', {
                  'type': 'FeatureCollection',
                  'features': points.toList(),
                });
              }
            }
            if (current()) _regionLabelsReady = true;
          } finally {
            _regionLabelsPending = false;
            upgradeIfNeeded();
          }
        })
        .catchError((Object error) {
          debugPrint('Regional boundaries: $error');
        });
  }

  Future<void> practiceVisibility(bool show) async {
    final c = controller;
    if (c == null || !ready) return;
    for (final entry in <String, bool>{
      for (final layer in _unselectedCountryLabelLayers)
        layer: show && showCountryLabels,
      _selectedLabelLayer: show,
      'thematic-countries': show,
      'capital-labels': show && showCapitals,
      'capital-dots': show && showCapitals,
      'selected-capital': show && showCapitals,
      if (majorCitiesInstalled)
        for (final id in _majorCityLayers) id: show && showMajorCities,
      'country-neighbors': show,
      'country-coasts': show && showMarine,
      'country-lakes': show && showLakes,
      'landmarks': show && showLandmarks,
      'landmark-pins': show && showLandmarks,
      'heritage-pins': show && showLandmarks,
      'water-labels': show && showWaterLabels,
    }.entries) {
      await c.setLayerVisibility(entry.key, entry.value);
    }
    if (geographyLinesInstalled) {
      await setGeographyLinesVisibility(c, show && showGeographyLines);
    }
    await _setSelectedCountry(c, '');
    await c.setFilter('practice-excluded', [
      'in',
      ['get', 'country_id'],
      ['literal', <String>[]],
    ]);
    await c.setFilter('practice-region', [
      'in',
      ['get', 'country_id'],
      ['literal', <String>[]],
    ]);
  }

  bool get canUsePracticeHint {
    final target = state?.countryById(practiceTarget);
    if (!practice ||
        practiceBusy ||
        practiceSolved ||
        practiceMode >= 2 ||
        practiceHintLevel >= 5) {
      return false;
    }
    return target != null &&
        (practiceHintLevel < 4 || target.region?.trim().isNotEmpty == true);
  }

  Future<void> usePracticeHint() async {
    if (!canUsePracticeHint) return;
    setState(() {
      practiceHintLevel++;
      practiceBusy = true;
    });
    final coordinates = <String, List<double>>{};
    for (final feature in countryLabels?['features'] as List? ?? []) {
      final id = feature['properties']['country_id'];
      final point = feature['geometry']['coordinates'];
      if (id is String &&
          point is List &&
          point.length >= 2 &&
          point[0] is num &&
          point[1] is num) {
        coordinates[id] = [
          (point[0] as num).toDouble(),
          (point[1] as num).toDouble(),
        ];
      }
    }
    final excluded = practiceHintExcluded(
      state!.countries,
      practiceTarget,
      practiceHintLevel,
      coordinates: coordinates,
    ).toList();
    final c = controller;
    try {
      if (c != null && ready) {
        await c.setFilter('practice-excluded', [
          'in',
          ['get', 'country_id'],
          ['literal', excluded],
        ]);
        final candidates = practiceHintLevel == 5
            ? practiceHintRegion(state!.countries, practiceTarget)
            : coordinates.keys.toSet();
        final highlighted = candidates.difference(excluded.toSet()).toList();
        await c.setFilter('practice-region', [
          'in',
          ['get', 'country_id'],
          ['literal', highlighted],
        ]);
      }
    } catch (error) {
      debugPrint('Knowledge map: practice hint failed: $error');
      if (mounted) setState(() => practiceHintLevel--);
    } finally {
      if (mounted) setState(() => practiceBusy = false);
    }
  }

  void resetPracticeRound() {
    practiceRound = practiceCorrect = 0;
    practiceTarget = practiceAnswer = null;
    practiceFinished = false;
    practiceGuesses.clear();
    practiceResults.clear();
  }

  void recordPractice(MapCountry country, {required bool solved}) {
    practiceResults.add((
      country: country,
      attempts: practiceGuesses.length,
      solved: solved,
    ));
  }

  Future<void> nextPractice() async {
    if (practiceBusy || !mounted || !practice) return;
    setState(() => practiceBusy = true);
    try {
      if (practiceFinished) {
        resetPracticeRound();
      } else if (state?.countryById(practiceTarget) case final country?
          when !practiceSolved) {
        recordPractice(country, solved: false);
      }
      if (practiceRound >= practiceLength) {
        QuizOutcomeScope.report(context, practiceCorrect, practiceLength);
        setState(() => practiceFinished = true);
        final map = controller;
        if (map != null && ready) {
          await clearPracticeHints(map);
          await map.setFilter(
            'practice-guesses',
            _countryContextFilter('country_id', const []),
          );
          await _setSelectedCountry(map, '');
        }
        return;
      }
      final candidates = practiceCountries..shuffle();
      if (candidates.isEmpty) {
        setState(() {
          practiceTarget = null;
          practiceOptions = [];
          practiceAnswer = null;
          practiceHintLevel = 0;
        });
        return;
      }
      final target = candidates.firstWhere(
        (country) =>
            !practiceResults.any((row) => row.country.id == country.id),
        orElse: () => candidates.firstWhere(
          (country) => country.id != practiceTarget,
          orElse: () => candidates.first,
        ),
      );
      final options = [
        target,
        ...candidates.where((country) => country.id != target.id).take(3),
      ]..shuffle();
      setState(() {
        practiceTarget = target.id;
        practiceOptions = options;
        practiceGuesses.clear();
        practiceAnswer = null;
        practiceRound++;
        practiceHintLevel = 0;
      });
      final c = controller;
      if (c == null || !ready) return;
      await clearPracticeHints(c);
      await c.setFilter(
        'practice-guesses',
        _countryContextFilter('country_id', const []),
      );
      await _setSelectedCountry(c, practiceMode >= 2 ? target.id : '');
      if (!mounted || !practice || practiceMode < 2) return;
      final matches = (countryLabels?['features'] as List? ?? const []).where(
        (f) => f['properties']['country_id'] == target.id,
      );
      if (matches.isNotEmpty) {
        final coordinates = matches.first['geometry']['coordinates'] as List;
        await c.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(
              (coordinates[1] as num).toDouble(),
              (coordinates[0] as num).toDouble(),
            ),
            practiceOutlineZoom(target.area),
          ),
        );
      }
    } catch (error, stack) {
      debugPrint('Knowledge map: practice failed: $error\n$stack');
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => practiceBusy = false);
    }
  }

  Future<void> clearPracticeHints(MapLibreMapController controller) async {
    final filter = _countryContextFilter('country_id', const []);
    await controller.setFilter('practice-excluded', filter);
    await controller.setFilter('practice-region', filter);
  }

  Future<void> _openInitialMapSection() async {
    if (_initialPracticeStarted) return;
    _initialPracticeStarted = true;
    if (widget.initialPracticeMode case final mode?) {
      practiceMode = mode;
      await setPractice(true);
    } else if (widget.initialSection case final section?
        when atlasWorldMenuEntries(ru).any((entry) => entry.$1 == section)) {
      await _openMapSection(section);
    }
  }

  void _closePractice() {
    if (widget.initialPracticeMode != null && widget.onExit != null) {
      widget.onExit!();
    } else {
      unawaited(setPractice(false));
    }
  }

  Future<void> setPractice(bool value) async {
    if (!mounted || practiceBusy) return;
    clearHover();
    setState(() {
      practice = value;
      resetPracticeRound();
      practiceHintLevel = 0;
      practiceBusy = true;
      state?.select(null);
      selectedFeature = null;
      selectedFeatureKind = null;
      browserOpen = false;
      placesOpen = false;
      visibleOpen = false;
      mapMenuOpen = layersOpen = false;
      countryDetailsOpen = false;
    });
    queueHoverFilter();
    unawaited(_highlightCountryContext());
    try {
      final c = controller;
      if (!value && ready && c != null) {
        await clearPracticeHints(c);
        await c.setFilter(
          'practice-guesses',
          _countryContextFilter('country_id', const []),
        );
        await _setSelectedCountry(c, '');
      }
      await practiceVisibility(!value);
    } catch (error, stack) {
      debugPrint('Knowledge map: practice visibility failed: $error\n$stack');
      if (mounted) setState(() => failed = true);
    } finally {
      if (mounted) setState(() => practiceBusy = false);
    }
    if (value && mounted && practice && !failed) await nextPractice();
  }

  void changePracticeMode(int mode) {
    if (practiceBusy || practiceMode == mode) return;
    setState(() {
      practiceMode = mode;
      resetPracticeRound();
    });
    unawaited(nextPractice());
  }

  Future<void> answerPractice(String id) async {
    if (practiceBusy ||
        !practice ||
        practiceFinished ||
        practiceSolved ||
        practiceTarget == null ||
        practiceGuesses.contains(id)) {
      return;
    }
    final c = controller;
    final showOnMap = c != null && ready && practiceMode < 2;
    setState(() {
      practiceBusy = showOnMap;
      practiceAnswer = id;
      practiceGuesses.add(id);
      if (practiceSolved) {
        practiceCorrect++;
        final country = state?.countryById(id);
        if (country != null) recordPractice(country, solved: true);
      }
    });
    if (showOnMap) {
      try {
        await c.setFilter(
          'practice-guesses',
          _countryContextFilter(
            'country_id',
            practiceGuesses
                .where((guess) => guess != practiceTarget)
                .toSet()
                .toList(),
          ),
        );
        if (practiceSolved) {
          await c.setFilter('selected', _selectedCountryFilter(id));
        }
      } catch (error) {
        debugPrint('Knowledge map: practice outline unavailable: $error');
      } finally {
        if (mounted) setState(() => practiceBusy = false);
      }
    }
  }

  List<Object> _countryContextFilter(String property, List<String> ids) => [
    'in',
    ['get', property],
    ['literal', ids],
  ];

  Future<void> _countryContextCommands = Future<void>.value();
  int _countryContextRequest = 0;

  Future<void> _highlightCountryContext() {
    final request = ++_countryContextRequest;
    final attempt = generation;
    final c = controller;
    return _countryContextCommands = _countryContextCommands.then((_) async {
      if (request != _countryContextRequest ||
          attempt != generation ||
          c != controller ||
          c == null ||
          !ready ||
          !mounted) {
        return;
      }
      try {
        final country = practice ? null : state?.selected;
        final references = (waters[country?.id] as List? ?? const [])
            .whereType<Map>();
        final names = <String>{
          for (final row in references)
            for (final key in ['id', 'name_en'])
              if (row[key] is String) (row[key] as String).toLowerCase(),
        };
        final coasts = <String>[];
        final lakes = <String>[];
        if (names.isNotEmpty) {
          for (final item in waterways?['features'] as List? ?? const []) {
            final properties = item['properties'] as Map;
            final id = properties['id'] as String?;
            if (id == null ||
                !(names.contains(id.toLowerCase()) ||
                    names.contains(
                      (properties['name_en'] as String?)?.toLowerCase(),
                    ))) {
              continue;
            }
            if (properties['kind'] == 'marine' && coastalBasins.contains(id)) {
              coasts.add(id);
            } else if (properties['kind'] == 'lake') {
              lakes.add(id);
            }
          }
        }
        await Future.wait([
          c.setFilter(
            'selected-capital',
            _countryContextFilter('country_id', [
              if (country != null) country.id,
            ]),
          ),
          c.setFilter(
            'country-neighbors',
            _countryContextFilter('country_id', country?.neighbors ?? const []),
          ),
          c.setFilter('country-coasts', _countryContextFilter('id', coasts)),
          c.setFilter('country-lakes', _countryContextFilter('id', lakes)),
        ]);
      } catch (error) {
        debugPrint(
          'Knowledge map: country context could not be updated: $error',
        );
      }
    });
  }

  Future<void> select(String? id, {bool move = false}) async {
    if (!mounted) return;
    if (practice) {
      if (practiceMode < 2 && id != null) await answerPractice(id);
      return;
    }
    tapRequests.invalidate();
    FocusScope.of(context).unfocus();
    final c = controller;
    final attempt = generation;
    setState(() {
      state?.select(id);
      if (id != null) _requestExtras();
      placesOpen = false;
      if (id == null) countryDetailsOpen = false;
      if (id != null) {
        countryDetailsOpen =
            countryDetailsOpen || MediaQuery.sizeOf(context).width >= 1000;
        visibleOpen = false;
        browserOpen = false;
      }
      selectedFeature = null;
      selectedFeatureKind = null;
      selectedMajorCity = null;
    });
    queueHoverFilter();
    unawaited(_highlightCountryContext());
    if (!ready || c == null) return;
    try {
      await _setSelectedCountry(c, id ?? '');
      if (!mounted ||
          generation != attempt ||
          controller != c ||
          state?.selectedId != id) {
        return;
      }
      if (move &&
          id != null &&
          capitals != null &&
          (countries!['features'] as List).any(
            (f) => f['properties']['country_id'] == id,
          )) {
        final matches = (capitals!['features'] as List).where(
          (f) => f['properties']['country_id'] == id,
        );
        if (matches.isNotEmpty) {
          final coordinates = matches.first['geometry']['coordinates'] as List;
          await c.animateCamera(
            CameraUpdate.newLatLngZoom(
              LatLng(
                (coordinates[1] as num).toDouble(),
                (coordinates[0] as num).toDouble(),
              ),
              4,
            ),
          );
        }
      }
    } catch (error, stack) {
      debugPrint('Knowledge map: selection command failed: $error\n$stack');
      if (mounted && generation == attempt && controller == c) {
        setState(() => failed = true);
      }
    }
  }

  List<Widget> _regionDetails(Map<String, dynamic> r) {
    final lang = ru ? 0 : 1;
    String names(String key) =>
        (r[key] as List).map((pair) => pair[lang]).join(', ');
    final nearby = names('near');
    final area = r['area'].toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+$)'),
      (m) => '${m[1]} ',
    );
    final facts = r['facts'] as List;
    return [
      Row(
        children: [
          if (r['flag'] != null) ...[
            Image.memory(
              base64Decode(r['flag'] as String),
              width: 72,
              height: 50,
              fit: BoxFit.contain,
              semanticLabel: tr('Regional flag', 'Флаг региона'),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              tr('≈ $area km²', '≈ $area км²'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
      _guidePanel(r['id'] as String, facts: facts),
      if (facts.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Text(
            tr('More about the region', 'Ещё о регионе'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      for (final fact in facts) ...[
        const Divider(),
        Text(
          fact[lang + 3] as String,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(fact[lang] as String),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () => launchUrl(
              Uri.parse(fact[2] as String),
              mode: LaunchMode.externalApplication,
            ),
            child: Text(tr('Source', 'Источник')),
          ),
        ),
      ],
      if (r['nature'] case final List nature) ...[
        const Divider(),
        Text(
          tr('Climate and daylight', 'Климат и световой день'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(nature[lang] as String),
        Text(
          tr(
            'At the map label · 1991–2020 climate · approximate daylight',
            'В точке подписи на карте · климат за 1991–2020 годы · длина дня приблизительная',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Wrap(
          children: [
            for (final link in const {
              'Beck et al. · CC BY 4.0': 'https://www.gloh2o.org/koppen/',
              'NOAA': 'https://gml.noaa.gov/grad/solcalc/solareqns.PDF',
            }.entries)
              TextButton(
                onPressed: () => launchUrl(
                  Uri.parse(link.value),
                  mode: LaunchMode.externalApplication,
                ),
                child: Text(link.key),
              ),
          ],
        ),
        const Divider(),
      ],

      if (r['span'] > 0)
        Text(
          tr(
            'The region spans about ${r['span']} km from north to south.',
            'С севера на юг регион простирается примерно на ${r['span']} км.',
          ),
        ),
      if (names('rivers').isNotEmpty)
        Text(tr("Rivers · ${names('rivers')}", "Реки · ${names('rivers')}")),
      if (nearby.isNotEmpty)
        Text(
          tr('Neighbouring regions · $nearby', 'Соседние регионы · $nearby'),
        ),
      if (r['country_id'] != 'RU' &&
          r['local'] != '' &&
          r['local'] != r[ru ? 'name_ru' : 'name_en'])
        Text("${tr('Local name', 'Местное название')} · ${r['local']}"),
      if (r['iso'] != '' && !r['iso'].toString().contains('~'))
        Text("ISO 3166-2 · ${r['iso']}"),
      Text(
        tr(
          'Approximate measurements from Natural Earth outlines.',
          'Измерения приблизительные, по контурам Natural Earth.',
        ),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      if (r['flag'] != null)
        TextButton(
          onPressed: () => launchUrl(
            Uri.parse('https://github.com/amckenna41/iso3166-flags'),
            mode: LaunchMode.externalApplication,
          ),
          child: Text(tr('Flag · AJ McKenna', 'Флаг · AJ McKenna')),
        ),
    ];
  }

  Future<void> selectFeature(
    String kind,
    Map<String, dynamic> properties, [
    LatLng? position,
  ]) async {
    if (!mounted) return;
    tapRequests.invalidate();
    FocusScope.of(context).unfocus();
    _requestExtras();
    final waterId = waterFeatureId(properties);
    if (waterId is String && waterways != null) {
      final match = (waterways!['features'] as List)
          .map((f) => f['properties'] as Map)
          .where((p) => p['id'] == waterId && p['kind'] == kind)
          .firstOrNull;
      if (match != null) {
        properties = {
          ...properties,
          'fact_id': waterId,
          'name_en': properties['name_en'] ?? match['name_en'],
          'name_ru': properties['name_ru'] ?? match['name_ru'],
        };
      }
    }
    setState(() {
      selectedMajorCity = null;
      state?.select(null);
      visibleOpen = false;
      selectedMarinePoint = kind == 'marine' ? position : null;
      selectedFeatureKind = kind;
      selectedFeature = properties;
      placesOpen = false;
    });
    queueHoverFilter();
    unawaited(_highlightCountryContext());
    final c = controller;
    if (c != null && ready) {
      await _setSelectedCountry(c, '');
    }
  }

  Future<List> queryCountryMarkers(
    MapLibreMapController c,
    math.Point<double> point,
  ) async {
    return c.queryRenderedFeatures(point, _countryLabelLayers, null);
  }

  Future<void> tap(math.Point<double> point, LatLng position) async {
    final c = controller;
    final attempt = generation;
    if (!mounted || !ready || c == null) return;
    if (mapMenuOpen || layersOpen) {
      setState(() => mapMenuOpen = layersOpen = false);
    }
    final request = tapRequests.begin();
    bool current() =>
        mounted &&
        generation == attempt &&
        controller == c &&
        tapRequests.isCurrent(request);
    Future<bool> openRegion(Map props) async {
      final region = regionalRows[props['region_id']];
      if (region == null || props['country_id'] != state?.selected?.id)
        return false;
      await c.setFilter('admin1-selected', [
        '==',
        ['get', 'region_id'],
        props['region_id'],
      ]);
      if (!current() || state?.selected?.id != props['country_id']) return true;
      final code = props['country_id'];
      try {
        final parts = await Future.wait([
          _regionProfiles ??= _loadRegionPart('admin1-$code'),
          _regionLabels ??= _loadRegionPart('map_v2/regions/labels-$code'),
        ]);
        if (current() && state?.selected?.id == code) {
          final profile = parts.first.firstWhere(
            (r) => r['id'] == props['region_id'],
          );
          final label = parts.last.firstWhere(
            (r) => r['id'] == props['region_id'],
          );
          setState(() {
            selectedFeatureKind = 'region';
            selectedFeature = {
              ...profile as Map<String, dynamic>,
              ...label as Map<String, dynamic>,
              'country_id': code,
            };
          });
        }
      } catch (error) {
        if (current() && regionalCountry == code) {
          _regionProfiles = null;
          _regionLabels = null;
          debugPrint('Region profile unavailable: $error');
        }
      }
      return true;
    }

    try {
      if (practice) {
        if (practiceMode < 2) {
          final hits = await c.queryRenderedFeatures(point, ['land'], null);
          if (current() && hits.isNotEmpty) {
            await select(hits.first['properties']['country_id'] as String?);
          }
        }
        return;
      }
      if (admin1Installed && regionalRows.isNotEmpty) {
        final labels = await c.queryRenderedFeatures(point, [
          'regional-labels',
        ], null);
        if (!current()) return;
        if (labels.isNotEmpty &&
            await openRegion(labels.first['properties'] as Map))
          return;
        if (!current()) return;
      }
      var features = await queryCountryMarkers(c, point);
      if (features.isEmpty && showCountryLabels) {
        features = await c.queryRenderedFeaturesInRect(
          Rect.fromCenter(
            center: Offset(point.x, point.y),
            width: 14,
            height: 14,
          ),
          [_smallFlagLayer],
          null,
        );
      }
      if (!current()) return;
      final markerTapped = features.isNotEmpty;
      if (markerTapped) {
        final ids = features
            .map((f) => f['properties']['country_id'])
            .whereType<String>()
            .toSet();
        if (ids.length > 1) {
          final options =
              (state?.countries ?? <MapCountry>[])
                  .where((country) => ids.contains(country.id))
                  .toList()
                ..sort(
                  (a, b) => (ru ? a.nameRu : a.nameEn.tr).compareTo(
                    ru ? b.nameRu : b.nameEn.tr,
                  ),
                );
          if (!mounted) return;
          final choice = await showDialog<String>(
            context: context,
            builder: (context) => Dialog(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 400,
                  maxHeight: 500,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 20),
                            child: Text(
                              tr('Choose a country', 'Выберите страну'),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: tr('Close', 'Закрыть'),
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    Flexible(
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (final country in options)
                            ListTile(
                              title: Text(
                                ru ? country.nameRu : country.nameEn.tr,
                              ),
                              onTap: () => Navigator.pop(context, country.id),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
          if (current() && choice != null) await select(choice);
          return;
        }
      }
      if (!markerTapped) {
        if (showMajorCities && majorCitiesInstalled) {
          final cityFeatures = await c.queryRenderedFeatures(
            point,
            _majorCityLayers,
            null,
          );
          if (!current()) return;
          if (showMajorCities && cityFeatures.isNotEmpty) {
            selectMajorCity(
              Map<String, dynamic>.from(
                cityFeatures.first['properties'] as Map,
              ),
            );
            return;
          }
        }
        features = await c.queryRenderedFeatures(point, [
          'landmarks',
          'landmark-pins',
          'heritage-pins',
        ], null);
        if (!current()) return;
      }
      if (!markerTapped && features.isNotEmpty) {
        await openPlace(features.first['properties']['id'] as String);
        return;
      }
      for (final entry in <String, List<String>>{
        'capital': ['selected-capital', 'capital-labels', 'capital-dots'],
        'water': [
          if (showWaterLabels) 'water-labels',
          if (showLakes) 'lakes',
          if (showRivers) 'rivers',
          if (showLakes && detailLakesReady) 'lakes-detail',
          if (showRivers && detailRiversReady) 'rivers-detail',
        ],
      }.entries) {
        if (markerTapped) break;
        features = await c.queryRenderedFeatures(point, entry.value, null);
        if (!current()) return;
        if (features.isNotEmpty) {
          final p = Map<String, dynamic>.from(
            features.first['properties'] as Map,
          );
          await selectFeature(
            entry.key == 'water'
                ? (p['kind'] as String? ?? 'water')
                : entry.key,
            p,
            position,
          );
          return;
        }
      }
      if (features.isEmpty &&
          !markerTapped &&
          (showRivers || showLakes) &&
          mounted) {
        if (!mounted) return;
        final scale = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
            ? MediaQuery.devicePixelRatioOf(context)
            : 1.0;
        final nearby = await c.queryRenderedFeaturesInRect(
          Rect.fromCircle(center: Offset(point.x, point.y), radius: 8 * scale),
          [
            if (showRivers) 'rivers',
            if (showRivers && detailRiversReady) 'rivers-detail',
            if (showLakes) 'lakes',
            if (showLakes && detailLakesReady) 'lakes-detail',
          ],
          null,
        );
        if (!current()) return;
        if (nearby.isNotEmpty) {
          final feature = nearby.cast<Map>().firstWhere(
            (feature) =>
                waterFeatureId(feature['properties'] as Map)?.startsWith('Q') ==
                true,
            orElse: () => nearby.first as Map,
          );
          await selectFeature(
            feature['properties']['kind'] as String,
            Map<String, dynamic>.from(feature['properties'] as Map),
            position,
          );
          return;
        }
      }
      if (features.isEmpty) {
        features = await c.queryRenderedFeatures(point, ['land'], null);
        if (!current()) return;
        if (features.isEmpty && showMarine) {
          final marine = await c.queryRenderedFeatures(point, ['marine'], null);
          if (!current()) return;
          if (marine.isNotEmpty) {
            await selectFeature(
              'marine',
              Map<String, dynamic>.from(
                preferredMarineFeature(marine)!['properties'] as Map,
              ),
              position,
            );
            return;
          }
        }
      }
      final id = features.isEmpty
          ? null
          : features.first['properties']['country_id'] as String?;
      if (!practice &&
          !markerTapped &&
          admin1Installed &&
          id != null &&
          state?.selected?.id == id) {
        final regions = await c.queryRenderedFeatures(point, [
          'admin1-hit',
        ], null);
        if (!current()) return;
        if (regions.isNotEmpty) {
          if (await openRegion(regions.first['properties'] as Map) ||
              !current())
            return;
        }
      }
      if (id == null && countryDetailsOpen) return;
      await select(id);
    } catch (error, stack) {
      debugPrint('Knowledge map: tap failed: $error\n$stack');
      if (current()) {
        setState(() => failed = true);
      }
    }
  }

  Future<void> setThematic(String value) async {
    if (!mounted || !ready) return;
    if (const {'food', 'waters', 'neighbors', 'borders'}.contains(value))
      _requestExtras();
    setState(() => thematic = value);
    final request = ++thematicSequence;
    final c = controller;
    if (c == null || countryLabels == null || state == null) return;
    thematicCommands = thematicCommands
        .catchError((Object _) {})
        .then((_) => _applyThematic(value, request, c));
    await thematicCommands;
    if (mounted && request == thematicSequence) {
      unawaited(updateVisibleCountries());
    }
  }

  Future<void> _applyThematic(
    String value,
    int request,
    MapLibreMapController c,
  ) async {
    if (!mounted || request != thematicSequence || controller != c) return;
    final attempt = generation;
    final labels = jsonDecode(
      jsonEncode(appliedCountryLabels ?? countryLabels),
    ) as Map<String, dynamic>;
    try {
      await c.setLayerProperties(
        'thematic-countries',
        FillLayerProperties(
          fillColor: thematicFillExpression(value),
          fillOpacity: value == 'population' || value == 'area' ? 0.62 : 0,
          fillAntialias: false,
        ),
      );
      final countries = {
        for (final country in state!.countries) country.id: country,
      };
      final dishesByName = <String, List<String>>{};
      if (value == 'food') {
        final nameCounts = <String, int>{};
        for (final country in countries.values) {
          nameCounts.update(
            country.nameEn,
            (count) => count + 1,
            ifAbsent: () => 1,
          );
        }
        for (final dish in dishes.whereType<Map>()) {
          final name = dish['country_en'];
          final label = dish[ru ? 'name_ru' : 'name_en'];
          if (name is String && label is String && nameCounts[name] == 1) {
            (dishesByName[name] ??= []).add(label);
          }
        }
      }
      bool current() =>
          mounted &&
          generation == attempt &&
          controller == c &&
          request == thematicSequence;
      Future<void> updateLabel(Map p) async {
        p.remove('data_sprite');
        p.remove('data_label');
        if (!current() || value == 'none') return;
        final id = p['country_id'] as String;
        final country = countries[id];
        final datum = countryThematicDatum(
          country,
          value,
          russian: ru,
          border: (borders['countries'] as Map?)?[id] as Map? ?? const {},
          waters: waters[id] as List? ?? const [],
          dishes: dishesByName[country?.nameEn] ?? const [],
        );
        if (datum == null) return;
        final name = p[ru ? 'name_ru' : 'name_en'] as String;
        final sprite = 'country-$id-$value-${ru ? 'ru' : 'en'}';
        late Uint8List bytes;
        await ensureMapSprite(
          thematicSprites,
          sprite,
          () async {
            final encoded = flags[id] as String?;
            bytes = await renderCountryMarker(
              flagBytes: encoded == null ? null : flagImageBytes(encoded),
              pixelScale: 2,
              name: mapCountryName(id, name, russian: ru),
              datum: datum,
              maxLines: 4,
              compact: true,
            );
          },
          () async {
            if (!current()) throw StateError('Thematic request superseded');
            await c.addImage(sprite, bytes);
          },
        );
        if (current()) {
          p['data_sprite'] = sprite;
          p['data_label'] = datum;
        }
      }

      final features = labels['features'] as List;
      const batchSize = 12;
      for (var i = 0; i < features.length && current(); i += batchSize) {
        await Future.wait([
          for (final feature in features.skip(i).take(batchSize))
            updateLabel(feature['properties'] as Map),
        ]);
      }
      if (mounted &&
          generation == attempt &&
          controller == c &&
          request == thematicSequence) {
        final previous = appliedCountryLabels;
        if (previous == null) return;
        await commitCountryLabelsUpdate(
          update: () => c.setGeoJsonSource('country-markers', labels),
          commit: () {
            appliedCountryLabels = labels;
            appliedThematic = value;
          },
        );
        if (state?.selectedId case final id? when current() && !practice) {
          await _setSelectedCountry(c, id);
        }
      }
    } catch (error) {
      if (mounted && generation == attempt && request == thematicSequence) {
        setState(() => thematic = appliedThematic);
      }
      debugPrint('Knowledge map: thematic labels unavailable: $error');
    }
  }

  Future<void> toggleCapitals(bool value) async {
    if (!mounted || !ready) return;
    final c = controller;
    final attempt = generation;
    setState(() => showCapitals = value);
    if (value && (c?.cameraPosition?.zoom ?? 0) >= 3)
      unawaited(loadZoomLabels?.call());
    capitalCommands = capitalCommands.catchError((Object _) {}).then((_) async {
      if (!mounted ||
          generation != attempt ||
          controller != c ||
          c == null ||
          showCapitals != value) {
        return;
      }
      try {
        await c.setLayerVisibility('capital-dots', value);
        if (!mounted ||
            generation != attempt ||
            controller != c ||
            showCapitals != value) {
          return;
        }
        await c.setLayerVisibility('capital-labels', value);
        await c.setLayerVisibility('selected-capital', value);
      } catch (error, stack) {
        debugPrint('Knowledge map: layer command failed: $error\n$stack');
        if (mounted && generation == attempt && controller == c) {
          setState(() => failed = true);
        }
      }
    });
    await capitalCommands;
  }

  Future<void> setPlacesCategory(String value) async {
    setState(() => placesCategory = value);
    final c = controller;
    if (c == null || !ready || landmarks == null) return;
    final ids = (landmarks!['features'] as List)
        .where((f) {
          final categories = f['properties']['categories'] as List? ?? const [];
          return visiblePlaceCategories.contains(placeCategory(categories)) &&
              (value == 'all' || categories.contains(value));
        })
        .map((f) => f['properties']['id'] as String)
        .toList();
    final attempt = generation;
    placesCommands = placesCommands.catchError((Object _) {}).then((_) async {
      if (!mounted ||
          controller != c ||
          generation != attempt ||
          placesCategory != value) {
        return;
      }
      try {
        final filter = [
          'in',
          ['get', 'id'],
          ['literal', ids],
        ];
        await c.setFilter('landmarks', filter);
        if (mounted && controller == c && generation == attempt) {
          await c.setFilter('landmark-pins', filter);
          await c.setFilter('heritage-pins', [
            '==',
            1,
            visiblePlaceCategories.contains('landmark') &&
                    (value == 'all' || value == 'unesco')
                ? 1
                : 0,
          ]);
        }
      } catch (error) {
        debugPrint('Knowledge map: place filter failed: $error');
      }
    });
    await placesCommands;
  }

  void showPlaces() {
    setState(() {
      placesOpen = true;
      mapMenuOpen = layersOpen = false;
      visibleOpen = false;
      browserOpen = false;
      countryDetailsOpen = false;
    });
    unawaited(loadHeritagePlaces());
  }

  Map<String, dynamic> heritagePointSource() => {
    'type': 'FeatureCollection',
    'features': [
      for (final feature in heritagePlaces)
        {
          'type': 'Feature',
          'geometry': feature['geometry'],
          'properties': {'id': feature['properties']['id']},
        },
    ],
  };

  Future<void> loadHeritagePlaces() =>
      heritageRequest ??= _readHeritagePlaces(generation);

  Future<void> _readHeritagePlaces(int attempt) async {
    setState(() {
      heritageLoading = true;
      heritageFailed = false;
    });
    try {
      final text = await _readMapPart(
        'assets/quizipedia/map_v2/landmarks_world_heritage.geojson',
        cache: false,
      );
      if (!mounted || generation != attempt || state == null) return;
      final features =
          (jsonDecode(text) as Map<String, dynamic>)['features'] as List;
      final items = [
        for (final feature in features)
          MapLandmark.fromProperties(
            feature['properties'] as Map<String, dynamic>,
          ),
      ];
      setState(() {
        heritagePlaces = features;
        places = [...places, ...features];
        state!.landmarks.addAll(items);
      });
      final c = controller;
      if (c != null && ready) {
        await c.setGeoJsonSource('heritage-places', heritagePointSource());
      }
    } catch (error) {
      debugPrint('Knowledge map: heritage catalog unavailable: $error');
      if (mounted && generation == attempt && heritagePlaces.isEmpty) {
        setState(() => heritageFailed = true);
      }
    } finally {
      if (mounted && generation == attempt) {
        setState(() => heritageLoading = false);
        if (heritageFailed && heritagePlaces.isEmpty) heritageRequest = null;
      }
    }
  }

  Future<void> openPlace(String id) async {
    final matches = places.where((f) => f['properties']['id'] == id);
    if (matches.isEmpty) return;
    final coordinates = matches.first['geometry']['coordinates'] as List;
    setState(() => placesOpen = false);
    if (!showLandmarks) await toggleLandmarks(true);
    await selectLandmark(id);
    final c = controller;
    if (!mounted || !ready || c == null || state?.selectedLandmarkId != id) {
      return;
    }
    try {
      await c.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(
            (coordinates[1] as num).toDouble(),
            (coordinates[0] as num).toDouble(),
          ),
          math.max(5.5, c.cameraPosition?.zoom ?? 5.5),
        ),
      );
    } catch (error) {
      debugPrint('Knowledge map: place camera failed: $error');
    }
  }

  Future<void> selectLandmark(String? id) async {
    if (!mounted) return;
    tapRequests.invalidate();
    FocusScope.of(context).unfocus();
    final c = controller;
    final attempt = generation;
    setState(() {
      state?.selectLandmark(id);
      if (id != null) {
        visibleOpen = false;
        placesOpen = false;
      }
      selectedFeature = null;
      selectedFeatureKind = null;
    });
    clearHover();
    unawaited(_highlightCountryContext());
    if (!ready || c == null) return;
    try {
      await _setSelectedCountry(c, '');
    } catch (error, stack) {
      debugPrint('Knowledge map: landmark selection failed: $error\n$stack');
      if (mounted && generation == attempt && controller == c) {
        setState(() => failed = true);
      }
    }
  }

  Future<void> toggleLandmarks(bool value) async {
    if (!mounted || !ready) return;
    final c = controller;
    final attempt = generation;
    setState(() {
      showLandmarks = value;
      if (!value && state?.selectedLandmark != null) {
        state?.selectLandmark(null);
      }
    });
    if (value && (c?.cameraPosition?.zoom ?? 0) >= 3)
      unawaited(loadZoomLabels?.call());
    if (!value) clearHover();
    try {
      await c?.setLayerVisibility('landmarks', value);
      await c?.setLayerVisibility('landmark-pins', value);
      await c?.setLayerVisibility('heritage-pins', value);
    } catch (error, stack) {
      debugPrint('Knowledge map: landmark layer failed: $error\n$stack');
      if (mounted && generation == attempt && controller == c) {
        setState(() => failed = true);
      }
    }
  }

  Future<void> toggleWater(String kind, bool value) async {
    if (!mounted || !ready) return;
    setState(() {
      switch (kind) {
        case 'river':
          showRivers = value;
        case 'lake':
          showLakes = value;
        case 'marine':
          showMarine = value;
      }
      if (!value && selectedFeatureKind == kind) {
        selectedFeature = null;
        selectedFeatureKind = null;
        selectedMarinePoint = null;
      }
    });
    clearHover();
    final c = controller;
    if (c == null) return;
    final attempt = generation;
    waterCommands = waterCommands.catchError((Object _) {}).then((_) async {
      if (!mounted || generation != attempt || controller != c) return;
      final ids = switch (kind) {
        'river' => [
          'rivers',
          'river-highlight',
          if (detailRiversReady) ...[
            'rivers-detail',
            'rivers-detail-highlight',
          ],
        ],
        'lake' => [
          'lakes',
          'lake-highlight',
          'country-lakes',
          if (detailLakesReady) ...['lakes-detail', 'lakes-detail-highlight'],
        ],
        _ => ['marine', 'marine-highlight', 'marine-focus', 'country-coasts'],
      };
      for (final id in ids) {
        if (!mounted || generation != attempt || controller != c) return;
        await c.setLayerVisibility(id, switch (kind) {
          'river' => showRivers,
          'lake' => showLakes,
          _ => showMarine,
        });
      }
      if (!mounted || generation != attempt || controller != c) return;
      await c.setFilter('water-labels', [
        'in',
        ['get', 'kind'],
        [
          'literal',
          [
            if (showMarine) 'marine',
            if (showRivers) 'river',
            if (showLakes) 'lake',
          ],
        ],
      ]);
    });
    try {
      await waterCommands;
      if (mounted && controller == c && generation == attempt) {
        _queueDetails(c);
      }
    } catch (error) {
      debugPrint('Knowledge map: water layer update failed: $error');
    }
  }

  Future<void> togglePlaceCategory(String category, bool value) async {
    if (!mounted || !ready || landmarks == null) return;
    setState(() {
      if (value) {
        visiblePlaceCategories.add(category);
      } else {
        visiblePlaceCategories.remove(category);
      }
    });
    await setPlacesCategory(placesCategory);
  }

  Future<void> toggleLabels(String layer, bool value) async {
    if (!mounted || !ready) return;
    final c = controller;
    final attempt = generation;
    setState(() {
      if (layer == 'country-markers') {
        showCountryLabels = value;
      } else {
        showWaterLabels = value;
      }
    });
    bool current() => layer == 'country-markers'
        ? showCountryLabels == value
        : showWaterLabels == value;
    Future<void> applyVisibility() async {
      if (!mounted ||
          generation != attempt ||
          controller != c ||
          c == null ||
          !current()) {
        return;
      }
      try {
        for (final id
            in layer == 'country-markers'
                ? _unselectedCountryLabelLayers
                : [layer]) {
          if (!mounted ||
              generation != attempt ||
              controller != c ||
              !current()) {
            return;
          }
          await c.setLayerVisibility(id, value);
        }
      } catch (error, stack) {
        debugPrint('Knowledge map: label visibility failed: $error\n$stack');
        if (mounted && generation == attempt && controller == c) {
          setState(() => failed = true);
        }
      }
    }

    if (layer == 'country-markers') {
      thematicCommands = thematicCommands
          .catchError((Object _) {})
          .then((_) => applyVisibility());
      await thematicCommands;
    } else {
      labelCommands = labelCommands
          .catchError((Object _) {})
          .then((_) => applyVisibility());
      await labelCommands;
    }
  }

  void clearHover() {
    hoverTimer?.cancel();
    hover.clear();
    hoveredWaterId = null;
    queueHoverFilter();
  }

  Future<Set<String>> _visibleGlobeMarkers(
    MapLibreMapController c,
    List features,
    Set<String> landIds,
    Size screen,
    GeoViewport viewport,
  ) async {
    final anchors = <String, LatLng>{};
    for (final feature in features) {
      if (feature['geometry']?['type'] != 'Point') continue;
      final id = feature['properties']?['country_id'];
      final point = feature['geometry']?['coordinates'];
      if (id is String &&
          !landIds.contains(id) &&
          point is List &&
          point.length >= 2 &&
          point[0] is num &&
          point[1] is num &&
          viewport.contains(
            (point[0] as num).toDouble(),
            (point[1] as num).toDouble(),
          )) {
        anchors[id] = LatLng(
          (point[1] as num).toDouble(),
          (point[0] as num).toDouble(),
        );
      }
    }
    if (anchors.isEmpty) return {};

    final locations = anchors.entries.toList();
    final points = await c.toScreenLocationBatch(anchors.values);
    final visible = <String>{};
    await Future.wait([
      for (var i = 0; i < points.length; i++)
        if ((Offset.zero & screen).contains(
          Offset(points[i].x.toDouble(), points[i].y.toDouble()),
        ))
          c.toLatLng(points[i]).then((hit) {
            final location = locations[i];
            final latitude = location.value.latitude;
            final longitude = location.value.longitude;
            final longitudeError =
                ((hit.longitude - longitude + 180) % 360 - 180).abs() *
                math.cos(latitude * math.pi / 180);
            // A back-side point can project into the same pixels as the
            // visible surface, so confirm the location that pixel hits.
            if ((hit.latitude - latitude).abs() < 1 && longitudeError < 1) {
              visible.add(location.key);
            }
          }),
    ]);
    return visible;
  }

  Future<void> updateVisibleCountries() async {
    if (!mounted) return;
    final c = controller;
    final currentState = state;
    final size = mapViewport;
    if (!ready || c == null || currentState == null || size.isEmpty) return;
    final request = ++visibleRequest;
    try {
      bool current() => mounted && request == visibleRequest && controller == c;
      final scale = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? MediaQuery.devicePixelRatioOf(context)
          : 1.0;
      final features = await queryVisibleWithRetry(
        () => c.queryRenderedFeaturesInRect(Offset.zero & (size * scale), [
          'land',
          if (globeMode) ..._countryLabelLayers,
        ], null),
        current,
        () => Future<void>.delayed(const Duration(milliseconds: 500)),
      );
      if (!current()) return;
      final bounds = await c.getVisibleRegion();
      if (!current()) return;
      final viewport = GeoViewport(
        west: bounds.southwest.longitude,
        east: bounds.northeast.longitude,
        south: bounds.southwest.latitude,
        north: bounds.northeast.latitude,
      );
      final visibleIds = visibleCountryIds(
        globeMode
            ? features
                  .where((feature) => feature['geometry']?['type'] != 'Point')
                  .toList()
            : features,
      ).toSet();
      if (globeMode) {
        try {
          visibleIds.addAll(
            await _visibleGlobeMarkers(
              c,
              features,
              visibleIds,
              size * scale,
              viewport,
            ),
          );
        } catch (error) {
          debugPrint(
            'Knowledge map: globe markers could not be checked: $error',
          );
        }
        if (!current()) return;
      } else {
        for (final feature in countryLabels?['features'] as List? ?? const []) {
          final coordinates = feature['geometry']['coordinates'];
          if (coordinates is List &&
              coordinates.length >= 2 &&
              coordinates[0] is num &&
              coordinates[1] is num &&
              viewport.contains(
                (coordinates[0] as num).toDouble(),
                (coordinates[1] as num).toDouble(),
              )) {
            final id = feature['properties']['country_id'];
            if (id is String) visibleIds.add(id);
          }
        }
      }
      final nextVisible = currentState.countries
          .where((country) => visibleIds.contains(country.id))
          .toList();
      if (!listEquals(nextVisible, visible)) {
        setState(() => visible = nextVisible);
      }
      if (practice || countryLabels == null || appliedCountryLabels == null) {
        return;
      }
      final width = viewport.east >= viewport.west
          ? viewport.east - viewport.west
          : viewport.east + 360 - viewport.west;
      GeoViewport insetViewport(double horizontal, double vertical) {
        final x = width * math.min(0.3, horizontal / size.width);
        final y =
            (viewport.north - viewport.south) *
            math.min(0.3, vertical / size.height);
        return GeoViewport(
          west: viewport.west + x,
          east: viewport.west + width - x,
          south: viewport.south + y,
          north: viewport.north - y,
        );
      }

      final selectedId = currentState.selectedId;
      final anchors = globeMode
          ? <String, (double, double)>{}
          : visibleCountryLabelAnchors(
              countryLabels!['features'] as List,
              features,
              viewport,
              fullOutlines: (c.cameraPosition?.zoom ?? 0) < 4
                  ? _overviewOutlines
                  : countries!['features'] as List,
              centerClipped: true,
              previous: {..._countryCenters, ...labelOverrides},
              preferred: _regionalLabelAnchors,
              selectedId: selectedId,
              safeViewport: insetViewport(56, 32),
              retainViewport: insetViewport(28, 18),
            );
      anchors.removeWhere((id, point) => point == _countryCenters[id]);
      // Updating GeoJSON schedules another idle callback. Leave stable labels
      // in place so MapLibre can finish its collision and fade pass.
      if (mapEquals(anchors, labelOverrides)) return;
      thematicCommands = thematicCommands.catchError((Object _) {}).then((
        _,
      ) async {
        if (!current() ||
            appliedCountryLabels == null ||
            countryLabels == null) {
          return;
        }
        final labels = jsonDecode(
          jsonEncode(appliedCountryLabels),
        ) as Map<String, dynamic>;
        final originals = <String, dynamic>{
          for (final feature in countryLabels!['features'] as List)
            feature['properties']['country_id'] as String:
                feature['geometry']['coordinates'],
        };
        for (final feature in labels['features'] as List) {
          final id = feature['properties']['country_id'] as String;
          final anchor = anchors[id];
          feature['geometry']['coordinates'] = anchor == null
              ? originals[id]
              : [anchor.$1, anchor.$2];
        }
        await c.setGeoJsonSource('country-markers', labels);
        if (current()) {
          appliedCountryLabels = labels;
          labelOverrides = anchors;
        }
      });
      await thematicCommands;
    } catch (error) {
      if (mounted && request == visibleRequest && controller == c) {
        setState(() => visible = []);
      }
      debugPrint('Knowledge map: visible countries unavailable: $error');
    }
  }

  void queueHoverFilter() {
    if (mounted) {
      final country = state?.countryById(hover.countryId);
      final pos = hover.point;
      _hint.value =
          country != null &&
              !showCountryLabels &&
              pos != null &&
              pos != Offset.zero &&
              !practice
          ? (country, pos)
          : null;
    }
    if (!mounted || !ready || controller == null) return;
    final c = controller;
    final attempt = generation;
    final id = hover.countryId;
    final waterIds = <String>{
      ?hoveredWaterId,
      if (selectedFeature != null &&
          const {'lake', 'marine'}.contains(selectedFeatureKind) &&
          waterFeatureId(selectedFeature!) != null)
        waterFeatureId(selectedFeature!)!,
    }.toList();
    waterIds.sort();
    final selectedId = selectedFeature == null
        ? null
        : waterFeatureId(selectedFeature!);
    final riverId = selectedFeatureKind == 'river' ? selectedId : null;
    final points = <LatLng>[
      if (selectedFeatureKind == 'marine' &&
          !coastalBasins.contains(selectedId) &&
          selectedMarinePoint != null)
        selectedMarinePoint!,
      if (hoveredWaterId != null &&
          hoveredWaterId != selectedId &&
          !coastalBasins.contains(hoveredWaterId) &&
          hoveredMarinePoint != null)
        hoveredMarinePoint!,
    ].map((p) => [p.longitude, p.latitude]).toList();
    final key = jsonEncode([
      attempt,
      id,
      waterIds,
      detailLakesReady,
      detailRiversReady,
      riverId,
      points,
    ]);
    if (key == queuedHoverFilterKey) return;
    queuedHoverFilterKey = key;
    hoverFilter = hoverFilter.catchError((Object _) {}).then((_) async {
      if (!mounted ||
          !ready ||
          generation != attempt ||
          controller != c ||
          c == null ||
          key != queuedHoverFilterKey) {
        return;
      }
      try {
        final ids = [
          'in',
          ['get', 'id'],
          ['literal', waterIds],
        ];
        final marineFilter = [
          'all',
          [
            '==',
            ['get', 'kind'],
            'marine',
          ],
          ids,
          [
            'in',
            ['get', 'id'],
            ['literal', coastalBasins.toList()],
          ],
        ];
        final lakeFilter = [
          'all',
          [
            '==',
            ['get', 'kind'],
            'lake',
          ],
          ids,
        ];
        await c.setGeoJsonSource('marine-focus', {
          'type': 'FeatureCollection',
          'features': [
            for (final point in points)
              {
                'type': 'Feature',
                'properties': <String, dynamic>{},
                'geometry': {'type': 'Point', 'coordinates': point},
              },
          ],
        });
        await c.setFilter('marine-highlight', marineFilter);
        await c.setFilter('lake-highlight', lakeFilter);
        await c.setFilter('river-highlight', [
          'all',
          [
            '==',
            ['get', 'kind'],
            'river',
          ],
          [
            '==',
            ['get', 'id'],
            riverId ?? '',
          ],
        ]);
        if (detailRiversReady) {
          final hasDetailedRiver =
              riverId != null &&
              (riverDetails?['features'] as List? ?? const []).any(
                (feature) =>
                    waterFeatureId(feature['properties'] as Map) == riverId,
              );
          await c.setLayerProperties(
            'river-highlight',
            LineLayerProperties(
              lineColor: '#1964aa',
              lineWidth: 4,
              lineOpacity: hasDetailedRiver
                  ? const [
                      'step',
                      ['zoom'],
                      1,
                      4,
                      0,
                    ]
                  : 1,
            ),
          );
          await c.setFilter('rivers-detail-highlight', [
            '==',
            [
              'coalesce',
              ['get', 'water_id'],
              ['get', 'source_water_id'],
              ['get', 'id'],
            ],
            riverId ?? '',
          ]);
        }
        if (detailLakesReady) {
          final detailFilter = [
            'in',
            [
              'coalesce',
              ['get', 'water_id'],
              ['get', 'id'],
            ],
            ['literal', waterIds],
          ];
          await c.setFilter('lakes-detail-highlight', detailFilter);
        }
        await c.setFilter('hovered', [
          '==',
          ['get', 'country_id'],
          id ?? '',
        ]);
      } catch (error, stack) {
        if (queuedHoverFilterKey == key) queuedHoverFilterKey = null;
        debugPrint('Knowledge map: hover outline failed: $error\n$stack');
      }
    });
  }

  void setTestHover(String? id, Offset point) {
    if (!mounted) return;
    final request = hover.begin();
    hover.complete(request, id, point);
    setState(() {});
    queueHoverFilter();
  }

  void setTestLandmarkHover(String? id, Offset point) {
    if (!mounted) return;
    final request = hover.begin();
    if (id == null) {
      hover.complete(request, null, point);
    } else {
      hover.completeLandmark(request, id, point);
    }
    setState(() {});
    queueHoverFilter();
  }

  void onCameraSettled() {
    final c = controller;
    final didMove = cameraMoving;
    cameraMoving = false;
    if (!mounted || !ready || c == null) return;
    final zoom = c.cameraPosition?.zoom ?? 0;
    if (zoom >= 4.5 && showLandmarks && !heritageFailed) {
      unawaited(loadHeritagePlaces());
    }
    if (zoom >= 3) {
      final load = loadZoomLabels;
      if (load != null) unawaited(load());
    }
    _queueDetails(c);
    final regionId = regionalCountry;
    if (zoom >= 2.5 &&
        regionId != null &&
        (!_regionLabelsReady || (zoom >= 4 && _regionalGeneral)) &&
        !_upgradingRegions &&
        !_regionLabelsPending &&
        !practice) {
      unawaited(
        _updateRegions(
          c,
          regionId,
          generation,
          _selectionRequest,
          labelsOnly: true,
        ),
      );
    }
    unawaited(updateVisibleCountries());
    if (!didMove) return;
    final point = pointerOnMap;
    if (point == null) {
      clearHover();
    } else {
      unawaited(
        c
            .toLatLng(point)
            .then((coordinates) {
              if (mounted &&
                  controller == c &&
                  !cameraMoving &&
                  pointerOnMap == point) {
                onMouseMove(point, coordinates);
              }
            })
            .catchError((Object error) {
              debugPrint(
                'Knowledge map: pointer could not be restored: $error',
              );
            }),
      );
    }
  }

  void onMouseMove(math.Point<double> point, LatLng coordinates) {
    pointerOnMap = point;
    if (!mounted ||
        !ready ||
        controller == null ||
        cameraMoving ||
        (practice && practiceMode >= 2)) {
      return;
    }
    final request = hover.begin();
    final attempt = generation;
    final c = controller!;
    hoverTimer?.cancel();
    hoverTimer = Timer(const Duration(milliseconds: 40), () async {
      try {
        bool current() =>
            mounted &&
            generation == attempt &&
            controller == c &&
            hover.isCurrent(request);
        if (practice) {
          final land = await c.queryRenderedFeatures(point, ['land'], null);
          if (!current()) return;
          final id = land.firstOrNull?['properties']?['country_id'] as String?;
          if (hover.complete(request, id, Offset(point.x, point.y))) {
            queueHoverFilter();
          }
          return;
        }
        var features = await c.queryRenderedFeatures(point, [
          'landmarks',
          'landmark-pins',
          'heritage-pins',
        ], null);
        if (!current()) return;
        if (features.isNotEmpty) {
          final id = features.first['properties']['id'] as String;
          if (hover.completeLandmark(request, id, Offset(point.x, point.y))) {
            hoveredWaterId = null;
            queueHoverFilter();
          }
          return;
        }
        features = await queryCountryMarkers(c, point);
        if (!current()) return;
        String? waterId;
        LatLng? marinePoint;
        if (features.isEmpty) {
          final water = await c.queryRenderedFeatures(point, [
            'lakes',
            'rivers',
            if (detailRiversReady) 'rivers-detail',
            if (detailLakesReady) 'lakes-detail',
          ], null);
          if (!current()) return;
          if (water.isNotEmpty) {
            waterId = waterFeatureId(water.first['properties'] as Map);
          } else {
            features = await c.queryRenderedFeatures(point, ['land'], null);
            if (!current()) return;
            if (features.isEmpty && showMarine) {
              final marine = await c.queryRenderedFeatures(point, [
                'marine',
              ], null);
              if (!current()) return;
              if (marine.isNotEmpty) {
                marinePoint = coordinates;
                waterId = waterFeatureId(
                  preferredMarineFeature(marine)!['properties'] as Map,
                );
              }
            }
          }
        }
        final id = features.isEmpty
            ? null
            : features.first['properties']['country_id'] as String?;
        if (hover.complete(request, id, Offset(point.x, point.y))) {
          if (waterId != hoveredWaterId) hoveredMarinePoint = marinePoint;
          hoveredWaterId = waterId;
          queueHoverFilter();
        }
      } catch (error, stack) {
        debugPrint('Knowledge map: hover query failed: $error\n$stack');
        if (mounted &&
            generation == attempt &&
            controller == c &&
            hover.isCurrent(request)) {
          hover.complete(request, null, Offset(point.x, point.y));
          hoveredWaterId = null;
          queueHoverFilter();
        }
      }
    });
  }

  Future<void> _openAtlasSearch() async {
    if (practice || state == null) return;
    await loadHeritagePlaces();
    if (!mounted || practice || state == null) return;
    final waters = <String, Map>{};
    final guide = await _guide;
    if (!mounted || practice) return;
    for (final e in guide.waters.entries) {
      final info = e.value;
      if ((info['name_ru'] as String).isEmpty ||
          (info['name_en'] as String).isEmpty)
        continue;
      waters[e.key] = {
        'properties': {...info, 'id': e.key},
        'geometry': {
          'coordinates': [info['x'], info['y']],
        },
      };
    }
    for (final collection in [waterways, riverDetails]) {
      for (final feature in collection?['features'] as List? ?? const []) {
        final properties = feature['properties'];
        if (properties is! Map ||
            !const {'river', 'lake'}.contains(properties['kind']))
          continue;
        final id = waterFeatureId(properties);
        final name = properties[ru ? 'name_ru' : 'name_en'];
        if (id != null && name is String && name.trim().isNotEmpty) {
          waters.putIfAbsent(id, () => feature as Map);
        }
      }
    }
    final entries = <AtlasSearchEntry>[
      for (final country in state!.countries)
        AtlasSearchEntry(
          kind: 'country',
          id: country.id,
          name: ru ? country.nameRu : country.nameEn.tr,
          detail: tr('Country', 'Страна'),
          searchTerms: [ru ? country.nameEn : country.nameRu],
        ),
      for (final feature in capitals?['features'] as List? ?? const [])
        AtlasSearchEntry(
          kind: 'capital',
          id: feature['properties']['id'] as String,
          name: feature['properties'][ru ? 'name_ru' : 'name_en'] as String,
          detail: tr('Capital', 'Столица'),
          searchTerms: [
            feature['properties'][ru ? 'name_en' : 'name_ru'] as String,
          ],
        ),
      for (final feature in places)
        AtlasSearchEntry(
          kind: 'place',
          id: feature['properties']['id'] as String,
          name: feature['properties'][ru ? 'name_ru' : 'name_en'] as String,
          detail: tr('Place', 'Место'),
          searchTerms: [
            feature['properties'][ru ? 'name_en' : 'name_ru'] as String,
          ],
        ),
      for (final entry in waters.entries)
        AtlasSearchEntry(
          kind: entry.value['properties']['kind'] as String,
          id: entry.key,
          name: entry.value['properties'][ru ? 'name_ru' : 'name_en'] as String,
          detail: entry.value['properties']['kind'] == 'lake'
              ? tr('Lake', 'Озеро')
              : tr('River', 'Река'),
          searchTerms: [
            entry.value['properties'][ru ? 'name_en' : 'name_ru'] as String,
          ],
        ),
    ];
    entries.sort((a, b) => a.name.compareTo(b.name));
    final result = await showAtlasSearch(
      context,
      entries: entries,
      russian: ru,
    );
    if (!mounted || result == null || practice) return;
    if (result.kind == 'river' || result.kind == 'lake') {
      final feature = waters[result.id];
      if (feature == null) return;
      if (result.kind == 'lake' ? !showLakes : !showRivers)
        await toggleWater(result.kind, true);
      if (!mounted || practice) return;
      await selectFeature(
        result.kind,
        Map<String, dynamic>.from(feature['properties'] as Map),
      );
      if (!mounted) return;
      var coordinates = feature['geometry']['coordinates'];
      while (coordinates is List &&
          coordinates.isNotEmpty &&
          coordinates.first is List) {
        coordinates = coordinates[coordinates.length ~/ 2];
      }
      if (coordinates is List &&
          coordinates.length >= 2 &&
          coordinates[0] is num &&
          coordinates[1] is num) {
        await controller?.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(
              (coordinates[1] as num).toDouble(),
              (coordinates[0] as num).toDouble(),
            ),
            math.max(
              5.0,
              (feature['properties']['rank'] as num? ?? 4).toDouble() + 1,
            ),
          ),
        );
      }
      return;
    }
    if (result.kind == 'place') {
      await openPlace(result.id);
      return;
    }
    if (result.kind == 'country') {
      await select(result.id);
      final features = countryLabels?['features'] as List? ?? const [];
      final feature = features
          .where((f) => f['properties']['country_id'] == result.id)
          .firstOrNull;
      if (!mounted || feature == null) return;
      final coords = feature['geometry']['coordinates'] as List;
      await controller?.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng((coords[1] as num).toDouble(), (coords[0] as num).toDouble()),
          4,
        ),
      );
      return;
    }
    final feature = (capitals?['features'] as List? ?? const [])
        .where((f) => f['properties']['id'] == result.id)
        .firstOrNull;
    if (feature == null) return;
    await selectFeature(
      'capital',
      Map<String, dynamic>.from(feature['properties'] as Map),
    );
    if (!mounted) return;
    final coords = feature['geometry']['coordinates'] as List;
    await controller?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng((coords[1] as num).toDouble(), (coords[0] as num).toDouble()),
        5,
      ),
    );
  }

  CameraUpdate _fitGlobe(LatLng target) {
    final latitudeScale = math
        .cos(target.latitude * math.pi / 180)
        .clamp(0.35, 1.0);
    final zoom =
        math.log(mapViewport.shortestSide * latitudeScale / 170) / math.ln2;
    return CameraUpdate.newLatLngZoom(target, zoom.clamp(0.0, 2.4));
  }

  Future<void> _fitWorld() async {
    final c = controller;
    if (!ready || c == null) return;
    if (globeMode) {
      await c.animateCamera(
        _fitGlobe(c.cameraPosition?.target ?? const LatLng(20, 10)),
      );
      return;
    }
    await c.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: const LatLng(-80, -179.9),
          northeast: const LatLng(85, 179.9),
        ),
        left: 16,
        right: 16,
        top: 16,
        bottom: 16,
      ),
    );
  }

  AtlasView _currentAtlasView() {
    final position = controller?.cameraPosition;
    return (
      country: state?.selectedId,
      globe: globeMode,
      camera: position == null
          ? widget.initialView?.camera
          : (
              longitude: position.target.longitude,
              latitude: position.target.latitude,
              zoom: position.zoom,
            ),
    );
  }

  Future<AtlasView?> _openHistory(
    AtlasView view, {
    bool restoreBeforeReturn = false,
  }) async {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260);
    var returning = false;
    String? worldSection;
    final updatedView = await Navigator.of(context).push<AtlasView>(
      PageRouteBuilder(
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        pageBuilder: (routeContext, _, _) {
          Future<void> returnToWorld(
            AtlasView updated, {
            String? section,
          }) async {
            if (returning || ModalRoute.of(routeContext)?.isCurrent != true) {
              return;
            }
            returning = true;
            worldSection = section;
            var restored = false;
            try {
              if (restoreBeforeReturn) {
                await _restoreAtlasView(updated)
                    .timeout(const Duration(seconds: 2));
                restored = true;
              }
            } catch (error) {
              debugPrint(
                'Knowledge map: restoring after closing history: $error',
              );
            }
            if (routeContext.mounted &&
                ModalRoute.of(routeContext)?.isCurrent == true) {
              Navigator.pop(routeContext, restored ? null : updated);
            }
            returning = false;
          }

          return HistoryMap(
            countries: state!.countries,
            russian: ru,
            initialCountry: view.country,
            initialGlobe: view.globe,
            initialCamera: view.camera,
            onHome: widget.onHome,
            onWorld: returnToWorld,
            onWorldSection: (section, currentView) =>
                unawaited(returnToWorld(currentView, section: section)),
          );
        },
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: animation.drive(CurveTween(curve: Curves.easeInOut)),
          child: child,
        ),
      ),
    );
    if (worldSection case final section? when mounted) {
      if (ModalRoute.of(context)?.isCurrent != true) {
        Navigator.of(context).pop();
      }
      if (updatedView != null) {
        await _restoreAtlasView((
          country: updatedView.country,
          camera: updatedView.camera,
          globe: updatedView.globe && globeProjectionSupported,
        ));
      }
      if (mounted) await _openMapSection(section);
      return null;
    }
    return updatedView;
  }

  Future<void> _switchAtlas() async {
    if (atlasSwitching || state == null || projectionBusy) return;
    atlasSwitching = true;
    try {
      final restoreBeforeReturn =
          globeProjectionSupported && controller != null;
      final view = await _openHistory(
        _currentAtlasView(),
        restoreBeforeReturn: restoreBeforeReturn,
      );
      if (mounted && view != null) {
        await _restoreAtlasView(view);
      }
    } finally {
      atlasSwitching = false;
    }
  }

  Future<void> _restoreAtlasView(AtlasView view) async {
    final c = controller;
    if (view.globe != globeMode && c != null) {
      final applied = await setGlobeProjection(c, view.globe);
      if (!mounted || c != controller) return;
      if (applied) {
        setState(() => globeMode = view.globe);
        beforeGlobe = null;
      } else if (view.globe && !globeProjectionSupported) {
        await select(view.country);
        await _openWorldGlobe(view.camera);
        return;
      }
    }
    if (view.camera case final camera?) {
      await c?.moveCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(camera.latitude, camera.longitude),
          camera.zoom,
        ),
      );
    }
    if (mounted) await select(view.country);
  }

  Future<Map<String, dynamic>?> _loadControlLines(AssetBundle bundle) async {
    try {
      final text = await bundle.loadString(
        'assets/quizipedia/map_v2/control_lines_2021.geojson',
      );
      return jsonDecode(text) as Map<String, dynamic>;
    } catch (error) {
      debugPrint('Knowledge map: 2021 control lines unavailable: $error');
      return null;
    }
  }

  Future<void> _openWorldGlobe(AtlasCamera? camera) async {
    final id = await Navigator.of(context).push<Object>(
      MaterialPageRoute(
        builder: (_) => WorldGlobe(
          features: countries!['features'] as List,
          controlLines: _controlLines?['features'] as List? ?? const [],
          russian: ru,
          selectedId: state?.selectedId,
          initialCamera: camera,
          onHistory: _openHistory,
          onHome: widget.onHome,
          showGeographyLines: showGeographyLines,
          showMajorCities: showMajorCities,
          onGeographyChanged: toggleGeographyLines,
          onCitiesChanged: toggleMajorCities,
          loadMajorCities: () async =>
              ((await _readMajorCities())['features'] as List)
                  .cast<Map<String, dynamic>>(),
          names: {
            for (final country in state!.countries)
              country.id: ru ? country.nameRu : country.nameEn.tr,
          },
        ),
      ),
    );
    if (!mounted) return;
    if (id is String) {
      await select(id, move: true);
      if (mounted) setState(() => countryDetailsOpen = true);
    } else if (id is AtlasView) {
      await _restoreAtlasView(id);
    }
  }

  Future<void> _toggleProjection() async {
    if (projectionBusy || countries == null) return;
    setState(() => projectionBusy = true);
    final c = controller;
    try {
      final enable = !globeMode;
      final animate = !MediaQuery.disableAnimationsOf(context);
      final duration = animate
          ? const Duration(milliseconds: 420)
          : Duration.zero;
      final position = c?.cameraPosition;
      if (animate && globeProjectionSupported && c != null && ready) {
        setState(() => projectionVeil = true);
        await Future<void>.delayed(const Duration(milliseconds: 90));
        if (!mounted || c != controller) return;
      }
      if (globeProjectionSupported &&
          c != null &&
          ready &&
          await setGlobeProjection(c, enable)) {
        if (!mounted || c != controller) return;
        setState(() {
          globeMode = enable;
          projectionVeil = false;
          visible = [];
          visibleOpen = false;
          visibleRequest++;
        });
        if (enable) {
          beforeGlobe = position;
          if (position != null) {
            final target = _fitGlobe(position.target);
            if (animate) {
              await c.animateCamera(target, duration: duration);
            } else {
              await c.moveCamera(target);
            }
          }
        } else if (beforeGlobe != null) {
          final target = CameraUpdate.newCameraPosition(beforeGlobe!);
          if (animate) {
            await c.animateCamera(target, duration: duration);
          } else {
            await c.moveCamera(target);
          }
          beforeGlobe = null;
        }
        unawaited(updateVisibleCountries());
      } else if (mounted) {
        await _openWorldGlobe(
          position == null
              ? null
              : (
                  longitude: position.target.longitude,
                  latitude: position.target.latitude,
                  zoom: position.zoom,
                ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          projectionBusy = false;
          projectionVeil = false;
        });
      }
    }
  }

  Future<void> toggleGeographyLines(bool value) async {
    final c = controller;
    if (!mounted || !ready || c == null) return;
    setState(() => showGeographyLines = value);
    final attempt = generation;
    bool current() => mounted && generation == attempt && controller == c;
    geographyCommands = geographyCommands.then((_) async {
      if (!current()) return;
      try {
        if (showGeographyLines && !geographyLinesInstalled) {
          await installGeographyLines(
            c,
            russian: ru,
            belowLayerId: _smallFlagLayer,
          );
          if (!current()) return;
          geographyLinesInstalled = true;
        }
        if (geographyLinesInstalled) {
          await setGeographyLinesVisibility(c, showGeographyLines && !practice);
        }
      } catch (error) {
        debugPrint('Knowledge map: geographic lines unavailable: $error');
        if (current()) setState(() => showGeographyLines = false);
      }
    });
    await geographyCommands;
  }

  bool get anyLayers =>
      showCapitals ||
      showLandmarks ||
      showCountryLabels ||
      showWaterLabels ||
      showRivers ||
      showLakes ||
      showMarine ||
      showMajorCities ||
      showGeographyLines ||
      thematic != 'none';

  Future<void> clearOverlays({required bool keepCountryLabels}) async {
    await Future.wait([
      if (thematic != 'none') setThematic('none'),
      if (showCapitals) toggleCapitals(false),
      if (showLandmarks) toggleLandmarks(false),
      toggleLabels('country-markers', keepCountryLabels),
      if (showWaterLabels) toggleLabels('water-labels', false),
      if (showRivers) toggleWater('river', false),
      if (showLakes) toggleWater('lake', false),
      if (showMarine) toggleWater('marine', false),
      if (showMajorCities) toggleMajorCities(false),
      if (showGeographyLines) toggleGeographyLines(false),
    ]);
  }

  Widget _layerPanel() => AtlasLayerPanel(
    russian: ru,
    onClose: () => setState(() => layersOpen = false),
    actions: IconButton(
      icon: Icon(
        anyLayers ? Icons.layers_clear_outlined : Icons.layers_outlined,
      ),
      tooltip: anyLayers
          ? tr('Hide all layers', 'Снять все слои')
          : tr('Restore country names and flags', 'Вернуть страны и флаги'),
      onPressed: () => clearOverlays(keepCountryLabels: !anyLayers),
    ),
    children: [
      PopupMenuButton<String>(
        tooltip: tr('Country data on the map', 'Данные стран на карте'),
        initialValue: thematic,
        position: PopupMenuPosition.under,
        onSelected: (mode) async {
          if (mode != 'none' && !showCountryLabels) {
            await toggleLabels('country-markers', true);
          }
          await setThematic(mode);
        },
        itemBuilder: (_) => [
          for (final mode in countryThematicOptions.keys)
            CheckedPopupMenuItem(
              value: mode,
              checked: thematic == mode,
              child: Text(countryThematicTitle(mode, russian: ru)),
            ),
        ],
        child: ListTile(
          dense: true,
          visualDensity: VisualDensity.compact,
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.label_outline),
          title: Text(tr('Country data', 'Данные о странах')),
          subtitle: thematic == 'none'
              ? null
              : Text(countryThematicTitle(thematic, russian: ru)),
          trailing: const Icon(Icons.expand_more),
        ),
      ),
      const Divider(height: 8),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final (icon, label, enabled, change)
                in <(IconData, String, bool, ValueChanged<bool>)>[
                  (
                    Icons.flag_outlined,
                    tr('Country names and flags', 'Страны и флаги'),
                    showCountryLabels,
                    (v) => toggleLabels('country-markers', v),
                  ),
                  (
                    Icons.star_outline,
                    tr('Capitals', 'Столицы'),
                    showCapitals,
                    toggleCapitals,
                  ),
                  (
                    Icons.location_city_outlined,
                    tr('Major cities', 'Крупные города'),
                    showMajorCities,
                    toggleMajorCities,
                  ),
                  (
                    Icons.place_outlined,
                    tr('Places', 'Места'),
                    showLandmarks,
                    toggleLandmarks,
                  ),
                  (
                    Icons.waves,
                    tr('Seas and oceans', 'Моря и океаны'),
                    showMarine,
                    (v) => toggleWater('marine', v),
                  ),
                  (
                    Icons.water,
                    tr('Rivers', 'Реки'),
                    showRivers,
                    (v) => toggleWater('river', v),
                  ),
                  (
                    Icons.water_drop_outlined,
                    tr('Lakes', 'Озёра'),
                    showLakes,
                    (v) => toggleWater('lake', v),
                  ),
                  (
                    Icons.text_fields,
                    tr('Water labels', 'Названия водоёмов'),
                    showWaterLabels,
                    (v) => toggleLabels('water-labels', v),
                  ),
                  (
                    Icons.language_outlined,
                    tr('Geographic lines', 'Географические линии'),
                    showGeographyLines,
                    toggleGeographyLines,
                  ),
                ])
              FilterChip(
                avatar: Icon(icon, size: 16),
                label: Text(label),
                selected: enabled,
                showCheckmark: false,
                selectedColor: const Color(0xff29547e),
                side: BorderSide(
                  color: enabled
                      ? const Color(0xff87caff)
                      : const Color(0xff395574),
                ),
                onSelected: change,
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 2),
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
          ],
        ),
      ),
      if (showLandmarks)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: Text(tr('Place categories', 'Категории мест')),
          childrenPadding: const EdgeInsets.only(bottom: 6),
          children: [
            Wrap(
              spacing: 6,
              children: [
                for (final (id, en, ruLabel) in [
                  ('wonders', 'Wonders', 'Чудеса света'),
                  ('mountains', 'Mountains', 'Горы'),
                  ('deserts', 'Deserts', 'Пустыни'),
                  ('depressions', 'Depressions', 'Впадины'),
                  ('reserves', 'Reserves', 'Заповедники'),
                  ('landmark', 'Landmarks', 'Достопримечательности'),
                ])
                  FilterChip(
                    label: Text(tr(en, ruLabel)),
                    selected: visiblePlaceCategories.contains(id),
                    showCheckmark: false,
                    selectedColor: const Color(0xff29547e),
                    onSelected: (value) => togglePlaceCategory(id, value),
                  ),
              ],
            ),
          ],
        ),
    ],
  );

  Future<void> _openDataDialog(BuildContext context) async {
    final mode = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Row(
          children: [
            Expanded(child: Text(tr('Map data', 'Данные на карте'))),
            IconButton(
              tooltip: tr('Close map data', 'Закрыть данные карты'),
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(dialogContext),
            ),
          ],
        ),
        content: PointerInterceptor(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final mode in countryThematicOptions.keys)
                    ChoiceChip(
                      label: Text(countryThematicTitle(mode, russian: ru)),
                      selected: thematic == mode,
                      onSelected: ready
                          ? (_) => Navigator.pop(dialogContext, mode)
                          : null,
                    ),
                ],
              ),
              const Divider(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  tr('Map symbols', 'Условные обозначения'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 8,
                children: [
                  for (final (label, color, capital) in [
                    (
                      tr('Capital city', 'Столица страны'),
                      const Color(0xffb74832),
                      true,
                    ),
                    (
                      tr('Landmarks', 'Достопримечательности'),
                      placeCategoryColor('landmark'),
                      false,
                    ),
                    (
                      tr('Wonders', 'Чудеса света'),
                      placeCategoryColor('wonders'),
                      false,
                    ),
                    (
                      tr('Mountains', 'Горы'),
                      placeCategoryColor('mountains'),
                      false,
                    ),
                    (
                      tr('Depressions', 'Впадины'),
                      placeCategoryColor('depressions'),
                      false,
                    ),
                    (
                      tr('Deserts', 'Пустыни'),
                      placeCategoryColor('deserts'),
                      false,
                    ),
                    (
                      tr('Reserves', 'Заповедники'),
                      placeCategoryColor('reserves'),
                      false,
                    ),
                  ])
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          capital ? Icons.star : Icons.circle,
                          color: color,
                          size: capital ? 15 : 10,
                        ),
                        const SizedBox(width: 5),
                        Flexible(child: Text(label)),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (mode != null && mounted) await setThematic(mode);
  }

  Widget _mapMenu() => AtlasLayerPanel(
    russian: ru,
    title: tr('Atlas menu', 'Меню атласа'),
    closeLabel: tr('Close menu', 'Закрыть меню'),
    onClose: () => setState(() => mapMenuOpen = false),
    children: [
      for (final (id, label, icon) in [
        ...atlasWorldMenuEntries(ru),
        (
          'history',
          tr('Historical map', 'Историческая карта'),
          Icons.history_rounded,
        ),
      ])
        ListTile(
          dense: true,
          minTileHeight: 42,
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Icon(icon, size: 20),
          title: Text(label),
          enabled: id != 'visible' || visible.isNotEmpty,
          onTap: () => _openMapSection(id),
        ),
      if (androidRelease case final release?)
        ListTile(
          dense: true,
          minTileHeight: 42,
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: const Icon(Icons.android, size: 20),
          title: Text(_androidOfferLabel(release)),
          onTap: release.download,
        ),
    ],
  );

  Future<void> _openMapSection(String section) async {
    setState(() => mapMenuOpen = false);
    switch (section) {
      case 'search':
        await _openAtlasSearch();
      case 'history':
        await _switchAtlas();
      case 'data':
        await _openDataDialog(context);
      case 'places':
        showPlaces();
      case 'practice':
        await setPractice(true);
      default:
        setState(() {
          browserOpen = section == 'countries';
          placesOpen = false;
          visibleOpen = section == 'visible';
          countryDetailsOpen = false;
        });
    }
  }

  String _androidOfferLabel(AndroidInstallRelease release) => release.preview
      ? tr('Test Android app', 'Тестовое приложение Android')
      : tr('Install Android app', 'Установить приложение Android');

  Widget _androidOffer(AndroidInstallRelease release) {
    return PointerInterceptor(
      child: Material(
        color: const Color(0xff182840),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xff395574)),
        ),
        elevation: 2,
        child: Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: release.download,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xff87caff),
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.android, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        _androidOfferLabel(release),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: tr('Dismiss Android offer', 'Скрыть предложение'),
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => _dismissAndroidOffer(release),
            ),
          ],
        ),
      ),
    );
  }

  Future<Uint8List?> _captureMapFeedback(
    Future<Uint8List?> Function() captureUi,
  ) async {
    final map = controller;
    final viewport = mapViewport;
    if (map == null || viewport.isEmpty) return null;
    final elapsed = Stopwatch()..start();
    ui.Image? frame;
    Uint8List? mapOnly;
    try {
      // MapLibre takes a copy after rendering, without resizing or retaining
      // the WebGL drawing buffer during regular map use.
      final png = await map.takeSnapshot().timeout(
        const Duration(milliseconds: 1250),
      );
      final codec = await ui.instantiateImageCodec(png);
      try {
        frame = (await codec.getNextFrame()).image;
      } finally {
        codec.dispose();
      }
      if (png.lengthInBytes <= 2 * 1024 * 1024 &&
          frame.width * frame.height <= 4000000) {
        mapOnly = png;
      }
      if (!mounted ||
          controller != map ||
          mapViewport != viewport ||
          elapsed.elapsed >= const Duration(seconds: 2)) {
        return null;
      }
      setState(() => _feedbackMapFrame = frame);
      await WidgetsBinding.instance.endOfFrame.timeout(
        const Duration(milliseconds: 450),
      );
      return await captureUi().timeout(const Duration(milliseconds: 500)) ??
          mapOnly;
    } on Object catch (error) {
      debugPrint('Knowledge map: feedback screenshot unavailable: $error');
      return mapOnly;
    } finally {
      if (frame != null) {
        final capturedFrame = frame;
        if (mounted && identical(_feedbackMapFrame, capturedFrame)) {
          setState(() => _feedbackMapFrame = null);
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => capturedFrame.dispose(),
          );
        } else {
          capturedFrame.dispose();
        }
      }
    }
  }

  List<String> _feedbackDetails() {
    final camera = controller?.cameraPosition;
    return [
      'atlas:world',
      'projection:${globeMode ? '3d' : '2d'}',
      if (state?.selectedId case final id?) 'country:$id',
      if (camera != null) ...[
        'zoom:${camera.zoom.toStringAsFixed(2)}',
        'center:${camera.target.latitude.toStringAsFixed(2)},'
            '${camera.target.longitude.toStringAsFixed(2)}',
      ],
      'data:$thematic',
      if (practice) 'practice:$practiceMode',
      'layers:${[if (showCountryLabels) 'countries', if (showCapitals) 'capitals', if (!practice) 'neighbors', if (showMajorCities) 'cities', if (showRivers) 'rivers', if (showLakes) 'lakes', if (showMarine) 'seas', if (showWaterLabels) 'water-labels', if (showLandmarks) 'places', if (showGeographyLines) 'geographic-lines'].join(',')}',
    ];
  }

  void _zoom(CameraUpdate update) => controller?.animateCamera(update);

  Widget _bottomTools(
    bool showOverlayTools,
    double availableWidth, {
    required bool compact,
  }) {
    final practiceLabel = tr('Practice', 'Тренировка');
    final directPractice = !compact || availableWidth >= 6 * 44;
    final count =
        1 +
        (showOverlayTools ? (compact ? 1 : 2) : 0) +
        (directPractice ? 1 : 0) +
        (compact ? 3 : 0);
    final width = math.min(availableWidth, count * 74.0);
    final showCaptions = width >= count * (compact ? 42 : 54);
    return PointerInterceptor(
      child: Material(
        key: const ValueKey('atlas-bottom-tools'),
        color: const Color(0xff182840),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Color(0xff395574)),
        ),
        elevation: 2,
        child: SizedBox(
          width: width,
          height: _atlasToolbarHeight,
          child: Row(
            children: [
              for (final (icon, label, caption, active, action) in [
                (
                  Icons.grid_view_rounded,
                  tr('Map menu', 'Меню карты'),
                  tr('Menu', 'Меню'),
                  mapMenuOpen,
                  () => setState(() {
                    mapMenuOpen = !mapMenuOpen;
                    layersOpen = false;
                  }),
                ),
                if (showOverlayTools) ...[
                  (
                    Icons.tune_rounded,
                    tr('Map layers', 'Слои карты'),
                    tr('Layers', 'Слои'),
                    layersOpen,
                    () => setState(() {
                      layersOpen = !layersOpen;
                      mapMenuOpen = false;
                    }),
                  ),
                  if (!compact)
                    (
                      Icons.place_outlined,
                      tr('Browse places', 'Список мест'),
                      tr('Places', 'Места'),
                      false,
                      showPlaces,
                    ),
                ],
                if (directPractice)
                  (
                    Icons.school_outlined,
                    practiceLabel,
                    compact ? tr('Practice', 'Тренировка') : practiceLabel,
                    false,
                    () => setPractice(true),
                  ),
                if (compact) ...[
                  (
                    Icons.public_rounded,
                    tr('Whole map', 'Вся карта'),
                    tr('Overview', 'Обзор'),
                    false,
                    _fitWorld,
                  ),
                  (
                    Icons.remove_rounded,
                    tr('Zoom out', 'Уменьшить'),
                    '',
                    false,
                    () => _zoom(CameraUpdate.zoomOut()),
                  ),
                  (
                    Icons.add_rounded,
                    tr('Zoom in', 'Увеличить'),
                    '',
                    false,
                    () => _zoom(CameraUpdate.zoomIn()),
                  ),
                ],
              ])
                Expanded(
                  child: Tooltip(
                    message: label,
                    excludeFromSemantics: true,
                    child: TextButton(
                      onPressed: action,
                      style: TextButton.styleFrom(
                        backgroundColor: active
                            ? const Color(0xff29547e)
                            : null,
                        foregroundColor: icon == Icons.school_outlined
                            ? const Color(0xff87caff)
                            : const Color(0xfff3f8ff),
                        minimumSize: const Size(0, _atlasToolbarHeight),
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Semantics(
                        label: label,
                        selected: active,
                        excludeSemantics: true,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: 21),
                            if (showCaptions && caption.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    caption,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      height: 1.05,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _countryPreview(MapCountry country, String? capital) {
    final encoded = flags[country.id] as String?;
    final region = countryThematicDatum(country, 'region', russian: ru);
    final metadata = [
      if (country.population != null)
        '${formatCountryNumber(country.population, russian: ru)} ${tr('people', 'чел.')}',
      if (country.area != null)
        thematicNumberLabel(country.area, russian: ru, area: true),
    ].join(' · ');
    return PointerInterceptor(
      child: Material(
        key: const ValueKey('atlas-country-preview'),
        color: const Color(0xff182840),
        elevation: 2,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: Tooltip(
          message: tr('Country details', 'О стране'),
          child: InkWell(
            onTap: () => setState(() => countryDetailsOpen = true),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
              child: Row(
                children: [
                  if (encoded != null) ...[
                    Image.memory(
                      flagImageBytes(encoded),
                      width: 28,
                      height: 19,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ru ? country.nameRu : country.nameEn.tr,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (capital != null)
                          Text(
                            "${tr('Capital', 'Столица')}: $capital",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                        if (region != null)
                          Text(
                            region,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xffbed1e9),
                              fontSize: 13,
                            ),
                          ),
                        if (metadata.isNotEmpty)
                          Text(
                            metadata,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13),
                          ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailCard({
    required Size viewport,
    required String title,
    String? subtitle,
    Widget? leading,
    required VoidCallback onClose,
    required List<Widget> children,
    bool countryPanel = false,
    bool waterPanel = false,
    Widget? story,
    Widget? headerAction,
    Widget? trailingAction,
  }) {
    return PointerInterceptor(
      child: ConstrainedBox(
        key: countryPanel ? const ValueKey('country-bottom-panel') : null,
        constraints: BoxConstraints(
          maxWidth: countryPanel
              ? viewport.width
              : math.min(
                  waterPanel ? 392 : 320,
                  math.max(0, viewport.width - 76),
                ),
          maxHeight: countryPanel
              ? viewport.height
              : math.max(
                  0,
                  math.min(
                    waterPanel
                        ? math.min(570, viewport.height * .54)
                        : math.min(260, viewport.height * .45),
                    viewport.height - (viewport.width < 520 ? 178 : 134),
                  ),
                ),
        ),
        child: Material(
          elevation: 4,
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xff182840)
              : Theme.of(context).colorScheme.surface,
          borderRadius: countryPanel
              ? (countryPanelOnSide
                    ? const BorderRadius.horizontal(left: Radius.circular(20))
                    : const BorderRadius.vertical(top: Radius.circular(20)))
              : BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: countryPanel ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (countryPanel && countryPanelOnSide)
                MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onHorizontalDragUpdate: (event) => setState(
                      () => _sideInset = (_sideInset - event.delta.dx).clamp(
                        0.0,
                        viewport.width -
                            (_sideWidth ??
                                    (viewport.width >= 1200 ? 420.0 : 340.0))
                                .clamp(0.0, viewport.width * .52),
                      ),
                    ),
                    onDoubleTap: () => setState(() => _sideInset = 0),
                    child: const SizedBox(
                      height: 24,
                      child: Center(
                        child: Icon(Icons.drag_handle_rounded, size: 22),
                      ),
                    ),
                  ),
                ),
              if (countryPanel && !countryPanelOnSide)
                GestureDetector(
                  key: const ValueKey('country-panel-resize'),
                  onTap: () => setState(() {
                    countryPanelHeight =
                        (countryPanelHeight ??
                                _initialCountryPanelHeight(viewport)) <
                            viewport.height * .6
                        ? viewport.height * .78
                        : viewport.height * .36;
                  }),
                  onVerticalDragEnd: (details) {
                    if ((details.primaryVelocity ?? 0) > 550)
                      setState(() {
                        countryDetailsOpen = false;
                        countryPanelHeight = null;
                      });
                  },
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragUpdate: (details) => setState(() {
                    countryPanelHeight =
                        ((countryPanelHeight ??
                                    _initialCountryPanelHeight(viewport)) -
                                details.delta.dy)
                            .clamp(
                              viewport.height * 0.2,
                              viewport.height * 0.8,
                            );
                  }),
                  child: SizedBox(
                    height: 28,
                    width: double.infinity,
                    child: Center(
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: const Color(0xffbed1e9),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final compact =
                        countryPanel &&
                        countryPanelOnSide &&
                        box.maxWidth < 190;
                    final actions = <Widget>[
                      ?trailingAction,
                      IconButton(
                        tooltip: tr('Close', 'Закрыть'),
                        onPressed: onClose,
                        icon: const Icon(Icons.close),
                      ),
                    ];
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (compact)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Wrap(children: actions),
                          ),
                        Row(
                          children: [
                            if (leading != null) ...[
                              leading,
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xfff3f8ff),
                                    ),
                                  ),
                                  if (subtitle != null)
                                    Text(
                                      subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  if (headerAction != null && !compact)
                                    headerAction,
                                ],
                              ),
                            ),
                            if (!compact) ...actions,
                          ],
                        ),
                        if (compact && headerAction != null) headerAction,
                      ],
                    );
                  },
                ),
              ),
              Flexible(
                child: LayoutBuilder(
                  builder: (context, space) {
                    final wide =
                        countryPanel && story != null && space.maxWidth >= 760;
                    final reference = Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: children,
                    );
                    return SingleChildScrollView(
                      key: countryPanel
                          ? ValueKey((state?.selectedId, title))
                          : ValueKey(title),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: wide ? 1000 : 620,
                          ),
                          child: wide
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(flex: 5, child: story),
                                    const SizedBox(width: 26),
                                    Expanded(flex: 6, child: reference),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (story != null) ...[
                                      story,
                                      const SizedBox(height: 18),
                                    ],
                                    if (countryPanel)
                                      Material(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(14),
                                        child: Padding(
                                          padding: const EdgeInsets.all(14),
                                          child: reference,
                                        ),
                                      )
                                    else
                                      reference,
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

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final selected = selectedFeatureKind == 'region' ? null : state?.selected;
    final selectedLandmark = state?.selectedLandmark;
    final selectedCapital = capitalThematicLabel(selected, russian: ru);
    final visibleSorted = [...visible]
      ..sort(
        (a, b) => (ru ? a.nameRu : a.nameEn.tr).compareTo(
          ru ? b.nameRu : b.nameEn.tr,
        ),
      );
    final feature = selectedFeature;
    final featureKind = selectedFeatureKind;
    String countryName(String id) {
      final country = state?.countries.where((c) => c.id == id).firstOrNull;
      return country == null ? id : (ru ? country.nameRu : country.nameEn.tr);
    }

    final unsupported =
        widget.mapBuilder == null &&
        !kIsWeb &&
        defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS;
    return Theme(
      data: Theme.of(context),
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final viewport = Size(
                constraints.maxWidth,
                constraints.maxHeight,
              );
              final panelOpen =
                  (selected != null ||
                      feature != null ||
                      selectedLandmark != null) &&
                  countryDetailsOpen &&
                  !visibleOpen &&
                  !browserOpen &&
                  !placesOpen;
              final panelHeight = panelOpen && !countryPanelOnSide
                  ? (countryPanelHeight ?? _initialCountryPanelHeight(viewport))
                        .clamp(viewport.height * 0.2, viewport.height * 0.8)
                  : 0.0;
              final practiceOnSide =
                  practice &&
                  viewport.width >= 570 &&
                  viewport.width > viewport.height;
              final panelWidth = practiceOnSide
                  ? math.min(330.0, viewport.width * .42) + 12
                  : panelOpen && countryPanelOnSide
                  ? (_sideWidth ??
                            math.min(
                              viewport.width * .4,
                              viewport.width >= 1200 ? 420.0 : 340.0,
                            ))
                        .clamp(
                          math.min(290.0, viewport.width * .4),
                          viewport.width * .52,
                        )
                        .toDouble()
                  : 0.0;
              final mapInset = panelOpen && selected != null && _sideInset > 0
                  ? 0.0
                  : panelWidth;
              final compactDirectory = viewport.width <= 520 && !keyboardOpen;
              final menuBottom = math.min(
                panelHeight + _aboveAtlasToolbar,
                viewport.height - 120,
              );
              final practiceHeight = math.min(
                viewport.height * .48,
                MediaQuery.textScalerOf(context)
                    .scale(practiceMode < 2 ? 212 : 228),
              );
              final mapBottom = practice && !practiceOnSide
                  ? practiceHeight + 12
                  : panelHeight;
              final currentMapViewport = Size(
                viewport.width - mapInset,
                viewport.height - mapBottom,
              );
              final cameraBounds = AtlasCameraControls.bounds(
                currentMapViewport,
                search: false,
              );
              final compactTools =
                  ready && !practice && currentMapViewport.width < 600;
              final toolbarWidth = math.max(
                0.0,
                (compactTools ? currentMapViewport.width : cameraBounds.left) -
                    24,
              );
              if (currentMapViewport != mapViewport) {
                mapViewport = currentMapViewport;
                visibleRequest++;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted || mapViewport != currentMapViewport) return;
                  if (kIsWeb && ready) controller?.resizeWebMap();
                  updateVisibleCountries();
                });
              }
              Widget positionFeatureDetails(Widget card) => Positioned(
                left: panelOpen ? (countryPanelOnSide ? null : 0) : 12,
                right: panelOpen ? 0 : 12,
                top: panelOpen && countryPanelOnSide ? 0 : null,
                bottom: panelOpen ? 0 : _aboveAtlasToolbar,
                width: panelOpen && countryPanelOnSide ? panelWidth : null,
                height: panelOpen && !countryPanelOnSide ? panelHeight : null,
                child: panelOpen
                    ? card
                    : Align(alignment: Alignment.bottomLeft, child: card),
              );
              return Stack(
                fit: StackFit.expand,
                children: [
                  // MapLibre clears pixels outside the globe. Keep this sibling
                  // mounted so projection changes never replace the platform view.
                  Positioned(
                    left: 0,
                    right: mapInset,
                    top: 0,
                    bottom: mapBottom,
                    child: globeMode
                        ? const RepaintBoundary(
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: Color(0xff030c19),
                                  image: DecorationImage(
                                    image: AssetImage(
                                      'assets/quizipedia/globe-night.webp',
                                    ),
                                    fit: BoxFit.cover,
                                    alignment: Alignment(-.48, 0),
                                  ),
                                ),
                              ),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  if ((widget.mapBuilder == null
                          ? countries != null
                          : state != null) &&
                      !failed &&
                      !unsupported)
                    Positioned(
                      left: 0,
                      right: mapInset,
                      top: 0,
                      bottom: mapBottom,
                      child:
                          widget.featureMapBuilder?.call(
                            context,
                            selectFeature,
                          ) ??
                          widget.landmarkMapBuilder?.call(
                            context,
                            selectLandmark,
                            setTestLandmarkHover,
                          ) ??
                          widget.hoverMapBuilder?.call(
                            context,
                            select,
                            setTestHover,
                            clearHover,
                          ) ??
                          widget.mapBuilder?.call(context, select) ??
                          Listener(
                            onPointerDown: (event) {
                              if (event.buttons == 2)
                                unawaited(
                                  _countryMenu(
                                    event.localPosition,
                                    event.position,
                                  ),
                                );
                            },
                            child: MouseRegion(
                              onEnter: (_) {
                                if (kIsWeb)
                                  unawaited(
                                    BrowserContextMenu.disableContextMenu(),
                                  );
                              },
                              onExit: (_) {
                                if (kIsWeb)
                                  unawaited(
                                    BrowserContextMenu.enableContextMenu(),
                                  );
                                pointerOnMap = null;
                                if (!cameraMoving) clearHover();
                              },
                              child: MapLibreMap(
                                key: ValueKey(generation),
                                trackCameraPosition: true,
                                styleString: '{"version":8,"sources":{},"layers":[{"id":"sea","type":"background","paint":{"background-color":"#9ec6df"}}]}',
                                initialCameraPosition:
                                    switch (widget.initialView?.camera) {
                                      final camera? => CameraPosition(
                                        target: LatLng(
                                          camera.latitude,
                                          camera.longitude,
                                        ),
                                        zoom: camera.zoom,
                                      ),
                                      null => const CameraPosition(
                                        target: LatLng(20, 10),
                                        zoom: 1.6,
                                      ),
                                    },
                                onMapCreated: (c) {
                                  controller = c;
                                  c.onMapMouseMove.add(onMouseMove);
                                },
                                onStyleLoadedCallback: setup,
                                onCameraMove: (_) {
                                  visibleRequest++;
                                  if (!cameraMoving) {
                                    cameraMoving = true;
                                    _hint.value = null;
                                    hoverTimer?.cancel();
                                    hover.begin();
                                    if (visibleOpen) {
                                      setState(() => visibleOpen = false);
                                    }
                                  }
                                },
                                onCameraIdle: onCameraSettled,
                                onMapIdle: _onMapIdle,
                                onMapClick: tap,
                                featureTapsTriggersMapClick: true,
                                compassEnabled: false,
                                attributionButtonPosition:
                                    AttributionButtonPosition.bottomRight,
                              ),
                            ),
                          ),
                    ),
                  if (!practice)
                    Positioned(
                      left: 0,
                      right: mapInset,
                      top: 0,
                      bottom: mapBottom,
                      child: IgnorePointer(
                        child: ValueListenableBuilder<(MapCountry, Offset)?>(
                          valueListenable: _hint,
                          builder: (_, entry, _) {
                            if (entry == null || cameraMoving)
                              return const SizedBox.shrink();
                            final (country, pt) = entry;
                            final origin = clampHoverTooltip(
                              pt + const Offset(16, 18),
                              currentMapViewport,
                              const Size(238, 94),
                            );
                            return Stack(
                              children: [
                                Positioned(
                                  left: origin.dx,
                                  top: origin.dy,
                                  child: Material(
                                    color: const Color(0xf0122842),
                                    borderRadius: BorderRadius.circular(12),
                                    elevation: 4,
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        maxWidth: 230,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 10,
                                      ),
                                      child: Text(
                                        [
                                          ru
                                              ? country.nameRu
                                              : country.nameEn.tr,
                                          ?capitalThematicLabel(
                                            country,
                                            russian: ru,
                                          ),
                                        ].join(' · '),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),

                  if (_feedbackMapFrame case final frame?)
                    Positioned(
                      left: 0,
                      right: mapInset,
                      top: 0,
                      bottom: mapBottom,
                      child: IgnorePointer(
                        child: RawImage(image: frame, fit: BoxFit.fill),
                      ),
                    ),
                  if (ready && !failed && globeProjectionSupported)
                    Positioned(
                      left: 0,
                      right: mapInset,
                      top: 0,
                      bottom: mapBottom,
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 130),
                          curve: Curves.easeOut,
                          opacity: projectionVeil ? .4 : 0,
                          child: const ColoredBox(color: Color(0xff203551)),
                        ),
                      ),
                    ),
                  if (!_landPainted && !ready && !failed && !unsupported)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: ColoredBox(
                          color: const Color(0xff9ec6df),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                'assets/quizipedia/atlas-home-preview.webp',
                                fit: BoxFit.cover,
                                excludeFromSemantics: true,
                              ),
                              PositionedDirectional(
                                start: 12,
                                bottom: 12,
                                child: Material(
                                  color: const Color(0xff182840),
                                  borderRadius: BorderRadius.circular(15),
                                  elevation: 3,
                                  child: Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.public_rounded,
                                          color: Color(0xff87caff),
                                          size: 22,
                                        ),
                                        const SizedBox(width: 8),
                                        SizedBox(
                                          width: 124,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                tr(
                                                  'Loading the map…',
                                                  'Загружаем карту…',
                                                ),
                                                style: const TextStyle(
                                                  color: Color(0xfff3f8ff),
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              LinearProgressIndicator(
                                                color: const Color(0xff87caff),
                                                backgroundColor: const Color(
                                                  0xff516050,
                                                ),
                                                minHeight: 3,
                                                value:
                                                    MediaQuery.disableAnimationsOf(
                                                      context,
                                                    )
                                                    ? .35
                                                    : null,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (!practice && visibleOpen && visible.isNotEmpty)
                    Positioned(
                      right: panelWidth + 12,
                      top: 64,
                      child: PointerInterceptor(
                        child: Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: math.max(
                              0,
                              math.min(280, viewport.width - 24),
                            ),
                            height: math.max(
                              0,
                              math.min(300, viewport.height - 220),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        tr(
                                          'Visible countries',
                                          'Страны на карте',
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: tr(
                                        'Close visible countries',
                                        'Закрыть список стран',
                                      ),
                                      onPressed: () =>
                                          setState(() => visibleOpen = false),
                                      icon: const Icon(Icons.close),
                                    ),
                                  ],
                                ),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: visibleSorted.length,
                                    itemBuilder: (context, index) {
                                      final country = visibleSorted[index];
                                      final encoded =
                                          flags[country.id] as String?;
                                      return MouseRegion(
                                        onEnter: (_) {
                                          final request = hover.begin();
                                          hover.complete(
                                            request,
                                            country.id,
                                            Offset.zero,
                                          );
                                          queueHoverFilter();
                                        },
                                        onExit: (_) => clearHover(),
                                        child: ListTile(
                                          dense: true,
                                          leading: encoded == null
                                              ? null
                                              : Image.memory(
                                                  flagImageBytes(encoded),
                                                  width: 30,
                                                  height: 20,
                                                ),
                                          title: Text(
                                            ru
                                                ? country.nameRu
                                                : country.nameEn.tr,
                                          ),
                                          onTap: () {
                                            setState(() => visibleOpen = false);
                                            clearHover();
                                            select(country.id);
                                          },
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (ready && !failed && !unsupported)
                    Positioned(
                      top: 54,
                      left: 8,
                      right: 8,
                      child: IgnorePointer(
                        child: Center(
                          child: ValueListenableBuilder<(int, int)>(
                            valueListenable: _downloads,
                            builder: (context, counts, _) {
                              final (finished, total) = counts;
                              if (total == 0) return const SizedBox.shrink();
                              return Material(
                                elevation: 2,
                                borderRadius: BorderRadius.circular(18),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      SizedBox.square(
                                        dimension: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          value: finished == 0
                                              ? null
                                              : finished / total,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          tr('Loading map', 'Загрузка карты') +
                                              (total > 1
                                                  ? ' · $finished/$total'
                                                  : ''),
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  if (failed || unsupported)
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(tr('Map unavailable', 'Карта недоступна')),
                          if (!unsupported)
                            TextButton(
                              onPressed: load,
                              child: Text(tr('Retry', 'Повторить')),
                            ),
                        ],
                      ),
                    ),
                  if (currentMapViewport.height >= 134 || practice)
                    Positioned(
                      top: 10,
                      left: 12,
                      child: PointerInterceptor(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: math.max(
                              0,
                              currentMapViewport.width - 24,
                            ),
                          ),
                          child: AtlasHeader(
                            russian: ru,
                            title: practice
                                ? ''
                                : tr('World atlas', 'Атлас мира'),
                            onBack: practice
                                ? _closePractice
                                : widget.onExit ??
                                      () => Navigator.maybePop(context),
                            onHome: practice ? null : widget.onHome,
                            feedbackDetails: _feedbackDetails,
                            feedbackCapture: kIsWeb && ready
                                ? _captureMapFeedback
                                : null,
                            globe: globeMode,
                            onBoundaryLegend: !practice && _controlLines != null
                                ? () => showWorldBoundaryLegend(context, ru)
                                : null,
                            showAtlasSwitch: !practice,
                            onAtlasSwitch: !practice && ready
                                ? _switchAtlas
                                : null,
                            showProjection: !practice,
                            onProjection:
                                projectionBusy ||
                                    (globeProjectionSupported &&
                                        !ready &&
                                        !failed)
                                ? null
                                : _toggleProjection,
                          ),
                        ),
                      ),
                    ),
                  if (!practice &&
                      state != null &&
                      ready &&
                      !failed &&
                      !unsupported)
                    Positioned(
                      bottom: panelHeight + 12,
                      left: 12,
                      child: _bottomTools(
                        selectedLandmark == null &&
                            feature == null &&
                            !panelOpen &&
                            !browserOpen &&
                            !placesOpen &&
                            !visibleOpen,
                        toolbarWidth,
                        compact: compactTools,
                      ),
                    ),
                  if (androidRelease case final release?
                      when !androidOfferDismissed &&
                          ready &&
                          !failed &&
                          !practice &&
                          !mapMenuOpen &&
                          !layersOpen &&
                          !browserOpen &&
                          !placesOpen &&
                          !visibleOpen &&
                          selected == null &&
                          feature == null &&
                          selectedLandmark == null &&
                          toolbarWidth >= 230)
                    Positioned(
                      left: 12,
                      bottom: _aboveAtlasToolbar,
                      width: math.min(315, toolbarWidth),
                      child: _androidOffer(release),
                    ),
                  if (layersOpen &&
                      ready &&
                      !practice &&
                      !panelOpen &&
                      !browserOpen &&
                      !placesOpen &&
                      !visibleOpen &&
                      selectedLandmark == null &&
                      feature == null &&
                      viewport.height >= 180)
                    Positioned(
                      left: 12,
                      bottom: _aboveAtlasToolbar,
                      width: math.min(
                        390,
                        viewport.width - (compactTools ? 24 : 76),
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: math.min(
                            350,
                            viewport.height - _aboveAtlasToolbar - 61,
                          ),
                        ),
                        child: _layerPanel(),
                      ),
                    ),
                  if (mapMenuOpen &&
                      !practice &&
                      ready &&
                      viewport.height >= 180)
                    Positioned(
                      left: 12,
                      bottom: menuBottom,
                      width: math.min(250, viewport.width - 24),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: math.min(
                            320,
                            viewport.height - menuBottom - 64,
                          ),
                        ),
                        child: _mapMenu(),
                      ),
                    ),
                  if (landmarks != null)
                    Positioned(
                      key: const ValueKey('places-browser'),
                      top: keyboardOpen
                          ? 8
                          : compactDirectory && viewport.height >= 480
                          ? viewport.height * .49
                          : 64,
                      left: 12,
                      bottom: 8,
                      width: math.min(340, math.max(0, viewport.width - 24)),
                      child: Offstage(
                        offstage: !placesOpen,
                        child: PointerInterceptor(
                          child: LandmarksBrowser(
                            features: places,
                            countryName: countryName,
                            loading: heritageLoading,
                            retry: heritageFailed ? loadHeritagePlaces : null,
                            category: placesCategory,
                            russian: ru,
                            onClose: () {
                              FocusScope.of(context).unfocus();
                              setState(() => placesOpen = false);
                            },
                            onCategory: setPlacesCategory,
                            onSelect: openPlace,
                          ),
                        ),
                      ),
                    ),
                  if (ready &&
                      thematic != 'none' &&
                      !layersOpen &&
                      !browserOpen &&
                      !placesOpen)
                    Positioned(
                      right: panelWidth + 12,
                      top: 116,
                      child: ThematicLegend(
                        mode: thematic,
                        russian: ru,
                        onClear: () => setThematic('none'),
                      ),
                    ),
                  if (!practice &&
                      selected != null &&
                      !panelOpen &&
                      !visibleOpen &&
                      !browserOpen &&
                      !placesOpen &&
                      !layersOpen &&
                      !mapMenuOpen)
                    Positioned(
                      bottom: _aboveAtlasToolbar,
                      left: 12,
                      width: math.min(315, toolbarWidth),
                      child: _countryPreview(selected, selectedCapital),
                    ),
                  if (practice)
                    Positioned(
                      left: practiceOnSide ? null : 12,
                      right: 12,
                      top: practiceOnSide ? 12 : null,
                      bottom: 12,
                      width: practiceOnSide ? panelWidth - 12 : null,
                      height: practiceOnSide ? null : practiceHeight,
                      child: PointerInterceptor(
                        child: Material(
                          color: const Color(0xff182840),
                          elevation: 3,
                          borderRadius: BorderRadius.circular(16),
                          clipBehavior: Clip.antiAlias,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: practiceOnSide
                                  ? viewport.height - 24
                                  : practiceHeight,
                            ),
                            child: AtlasPracticePanel(
                              key: const ValueKey('atlas-practice-panel'),
                              russian: ru,
                              mode: practiceMode,
                              target: state?.countryById(practiceTarget),
                              options: practiceOptions,
                              flagBytes: (id) =>
                                  flagImageBytes(flags[id] as String),
                              answer: practiceAnswer,
                              round: practiceRound,
                              correct: practiceCorrect,
                              total: practiceLength,
                              guesses: practiceGuesses,
                              guessCountry: state?.countryById(practiceAnswer),
                              results: practiceResults,
                              finished: practiceFinished,
                              hintLevel: practiceHintLevel,
                              canUseHint: canUsePracticeHint,
                              busy: practiceBusy,
                              onModeChanged: changePracticeMode,
                              onAnswer: answerPractice,
                              onHint: usePracticeHint,
                              onNext: nextPractice,
                              onClose: _closePractice,
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (browserOpen && state != null)
                    Positioned(
                      left: 12,
                      width: math.min(480, math.max(0, viewport.width - 24)),
                      bottom: viewport.height < 400 ? 0 : 68,
                      top: compactDirectory
                          ? viewport.height * .3
                          : (viewport.height < 400 ? 0 : 64),
                      child: PointerInterceptor(
                        child: Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: CountriesBrowser(
                            readingLists: readingLists,
                            factRotation: factRotation,
                            onClose: () => setState(() => browserOpen = false),
                            countries: state!.countries,
                            selectedId: state!.selectedId,
                            flags: flags,
                            mappedIds: (countryLabels!['features'] as List)
                                .map((f) => f['properties']['country_id'])
                                .whereType<String>()
                                .toSet(),
                            onSelect: (country) =>
                                select(country.id, move: true),
                          ),
                        ),
                      ),
                    ),
                  if (!compactTools &&
                      state != null &&
                      !failed &&
                      !unsupported &&
                      !browserOpen &&
                      !placesOpen &&
                      !visibleOpen)
                    Positioned(
                      bottom: mapBottom + 12,
                      right: panelWidth + 12,
                      child: PointerInterceptor(
                        child: AtlasCameraControls(
                          russian: ru,
                          viewport: currentMapViewport,
                          onFit: ready ? _fitWorld : null,
                          onZoomIn: ready
                              ? () => _zoom(CameraUpdate.zoomIn())
                              : null,
                          onZoomOut: ready
                              ? () => _zoom(CameraUpdate.zoomOut())
                              : null,
                        ),
                      ),
                    ),
                  if (!practice &&
                      state != null &&
                      !failed &&
                      !unsupported) ...[
                    if (!visibleOpen &&
                        !browserOpen &&
                        !placesOpen &&
                        feature != null &&
                        featureKind != null)
                      positionFeatureDetails(
                        _detailCard(
                          countryPanel: panelOpen,
                          waterPanel:
                              featureKind == 'river' || featureKind == 'lake',
                          viewport: viewport,
                          title:
                              (feature[ru ? 'name_ru' : 'name_en']
                                  as String?) ??
                              switch (featureKind) {
                                'lake' => tr(
                                  'Unnamed lake',
                                  'Озеро без названия',
                                ),
                                'river' => tr(
                                  'Unnamed river',
                                  'Река без названия',
                                ),
                                _ => tr('Unnamed feature', 'Без названия'),
                              },
                          subtitle: switch (featureKind) {
                            'region' =>
                              "${tr('Region', 'Регион')} · ${countryName(feature['country_id'] as String)}",
                            'capital' =>
                              '${tr('Capital', 'Столица')} · ${countryName(feature['country_id'] as String? ?? '')}',
                            'lake' => tr('Lake', 'Озеро'),
                            'marine' => tr('Water body', 'Акватория'),
                            'river' => tr('River', 'Река'),
                            _ => tr('Water', 'Водоём'),
                          },
                          onClose: () => select(
                            featureKind == 'region'
                                ? feature['country_id'] as String
                                : null,
                          ),
                          children: [
                            if (featureKind == 'region')
                              ..._regionDetails(feature),
                            if ((featureKind == 'lake' ||
                                    featureKind == 'river') &&
                                waterFeatureId(feature) != null)
                              _guidePanel(
                                waterFeatureId(feature)!,
                                water: true,
                              ),
                            for (final fact
                                in ((featureFacts[featureKind == 'capital'
                                                    ? 'capitals'
                                                    : 'waterways']
                                                as Map?)?[feature['fact_id'] ??
                                                feature['id']]
                                            as List? ??
                                        const [])
                                    .map(MapInterestingFact.fromJson)
                                    .whereType<MapInterestingFact>()) ...[
                              Text(ru ? fact.textRu : fact.textEn),
                              TextButton(
                                onPressed: () => launchUrl(
                                  fact.source,
                                  mode: LaunchMode.externalApplication,
                                ),
                                child: Text(tr('Source', 'Источник')),
                              ),
                            ],
                          ],
                        ),
                      ),
                    if (!visibleOpen &&
                        !browserOpen &&
                        !placesOpen &&
                        selectedLandmark != null)
                      positionFeatureDetails(
                        _detailCard(
                          countryPanel: panelOpen,
                          viewport: viewport,
                          title: ru
                              ? selectedLandmark.nameRu
                              : selectedLandmark.nameEn,
                          subtitle: countryName(selectedLandmark.countryId),
                          onClose: () => select(null),
                          trailingAction: IconButton(
                            tooltip: tr('Back to places', 'К списку мест'),
                            onPressed: showPlaces,
                            icon: const Icon(Icons.list_alt_outlined),
                          ),
                          children: [
                            Text(
                              ru
                                  ? selectedLandmark.explanationRu
                                  : selectedLandmark.explanationEn,
                            ),
                            if (selectedLandmark.thumbnailAsset != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.asset(
                                    selectedLandmark.thumbnailAsset!,
                                    height: 110,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) =>
                                        const SizedBox.shrink(),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            if (selectedLandmark.dataAttribution
                                case final credit?)
                              Text(
                                '$credit · ${selectedLandmark.dataLicense ?? ''}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            if (selectedLandmark.thumbnailAsset != null &&
                                selectedLandmark.imageAttribution != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  '${selectedLandmark.imageAttribution} · ${selectedLandmark.imageLicense ?? ''}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            Wrap(
                              spacing: 4,
                              children: [
                                if (selectedLandmark.dataLicenseUrl
                                    case final license?)
                                  TextButton(
                                    onPressed: () =>
                                        launchUrl(Uri.parse(license)),
                                    child: Text(
                                      tr('Data licence', 'Лицензия данных'),
                                    ),
                                  ),
                                if (selectedLandmark.dataSourceUrl
                                    case final source?)
                                  TextButton(
                                    onPressed: () =>
                                        launchUrl(Uri.parse(source)),
                                    child: Text(tr('Dataset', 'Набор данных')),
                                  ),
                                TextButton(
                                  onPressed: () => launchUrl(
                                    Uri.parse(selectedLandmark.sourceUrl),
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  child: Text(tr('Source', 'Источник')),
                                ),
                                TextButton(
                                  onPressed: () => launchUrl(
                                    Uri.parse(
                                      selectedLandmark.coordinateSourceUrl,
                                    ),
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  child: Text(tr('Coordinates', 'Координаты')),
                                ),
                                if (selectedLandmark.thumbnailAsset != null &&
                                    selectedLandmark.imageSourceUrl != null)
                                  TextButton(
                                    onPressed: () => launchUrl(
                                      Uri.parse(
                                        selectedLandmark.imageSourceUrl!,
                                      ),
                                      mode: LaunchMode.externalApplication,
                                    ),
                                    child: Text(
                                      tr('Image source', 'Источник фото'),
                                    ),
                                  ),
                                if (selectedLandmark.thumbnailAsset != null &&
                                    selectedLandmark.imageLicenseUrl != null)
                                  TextButton(
                                    onPressed: () => launchUrl(
                                      Uri.parse(
                                        selectedLandmark.imageLicenseUrl!,
                                      ),
                                      mode: LaunchMode.externalApplication,
                                    ),
                                    child: Text(
                                      tr('Image licence', 'Лицензия фото'),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    if (!visibleOpen &&
                        !browserOpen &&
                        !placesOpen &&
                        selectedMajorCity != null)
                      positionFeatureDetails(
                        _detailCard(
                          viewport: viewport,
                          title:
                              (selectedMajorCity![ru ? 'name_ru' : 'name_en']
                                  as String?) ??
                              tr('Major city', 'Крупный город'),
                          subtitle: countryName(
                            selectedMajorCity!['country_id'] as String? ?? '',
                          ),
                          onClose: () =>
                              setState(() => selectedMajorCity = null),
                          children: [
                            if (flags[selectedMajorCity!['country_id']]
                                is String)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  children: [
                                    Image.memory(
                                      flagImageBytes(
                                        flags[selectedMajorCity!['country_id']]
                                            as String,
                                      ),
                                      width: 30,
                                      height: 20,
                                      fit: BoxFit.cover,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      tr(
                                        'Tap another city marker to compare places.',
                                        'Нажмите другую метку города, чтобы сравнить места.',
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            if (selectedMajorCity!['population_approx'] is num)
                              Text(
                                '${tr('Population', 'Население')} ${formatCountryNumber(selectedMajorCity!['population_approx'] as num, russian: ru)}',
                              ),
                            const SizedBox(height: 6),
                            Text(
                              tr(
                                'Natural Earth estimates population for the city or its urban area.',
                                'Natural Earth приводит оценку для города или его агломерации.',
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            _majorCityGuide(selectedMajorCity!),
                          ],
                        ),
                      ),
                    if (panelOpen && countryPanelOnSide && selected != null)
                      Positioned(
                        right:
                            panelWidth +
                            _sideInset.clamp(0.0, viewport.width - panelWidth),
                        top: 0,
                        bottom: 0,
                        width: 12,
                        child: PointerInterceptor(
                          child: MouseRegion(
                            cursor: SystemMouseCursors.resizeColumn,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onHorizontalDragUpdate: (event) => setState(
                                () => _sideWidth = (panelWidth - event.delta.dx)
                                    .clamp(
                                      math.min(290.0, viewport.width * .4),
                                      viewport.width * .52,
                                    ),
                              ),
                              onDoubleTap: () =>
                                  setState(() => _sideWidth = null),
                              child: Center(
                                child: Container(
                                  width: 5,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    color: const Color(0xff85bcec),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (panelOpen && selected != null)
                      Positioned(
                        left: countryPanelOnSide ? null : 0,
                        right: countryPanelOnSide
                            ? _sideInset.clamp(0.0, viewport.width - panelWidth)
                            : 0,
                        top: countryPanelOnSide ? 0 : null,
                        bottom: 0,
                        child: SizedBox(
                          width: countryPanelOnSide ? panelWidth : null,
                          height: countryPanelOnSide
                              ? viewport.height
                              : panelHeight,
                          child: _detailCard(
                            countryPanel: true,
                            viewport: viewport,
                            title: ru ? selected.nameRu : selected.nameEn.tr,
                            headerAction: FilledButton.tonalIcon(
                              key: const ValueKey('country-connections'),
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              icon: const Icon(Icons.public, size: 16),
                              label: Text(
                                tr('Neighbours and waters', 'Соседи и водоёмы'),
                              ),
                              onPressed: () async {
                                final id = await showCountryConnections(
                                  context,
                                  country: selected,
                                  countries: state!.countries,
                                  borders: borders,
                                  waters: waters,
                                  russian: ru,
                                );
                                if (mounted && id != null) {
                                  await select(id, move: true);
                                }
                              },
                            ),
                            subtitle: [
                              ?selectedCapital,
                              if ((selected.subregion ?? selected.region)
                                  case final region?)
                                ru ? (regionRu[region] ?? region) : region,
                            ].join(' · '),
                            leading: flags[selected.id] == null
                                ? null
                                : Image.memory(
                                    flagImageBytes(flags[selected.id]),
                                    width: countryPanelOnSide ? 62 : 48,
                                    height: countryPanelOnSide ? 42 : 32,
                                  ),
                            onClose: () =>
                                setState(() => countryDetailsOpen = false),
                            story:
                                (readingLists[selected.id] ?? const []).isEmpty
                                ? null
                                : CountryFactReader(
                                    key: panelStoryKey,
                                    countryId: selected.id,
                                    facts: readingLists[selected.id]!,
                                    rotation: factRotation,
                                    russian: ru,
                                    expandInPanel: countryPanelOnSide,
                                    compact: viewport.width < 700,
                                  ),
                            children: [
                              Text(
                                tr('Overview', 'Общие сведения'),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (final (icon, label, value) in [
                                (
                                  Icons.star_outline,
                                  tr('Capital', 'Столица'),
                                  capitalThematicLabel(selected, russian: ru) ??
                                      '—',
                                ),
                                (
                                  Icons.aspect_ratio,
                                  tr('Area', 'Площадь'),
                                  thematicNumberLabel(
                                    selected.area,
                                    russian: ru,
                                    area: true,
                                  ),
                                ),
                                if (selected.population != null)
                                  (
                                    Icons.people_outline,
                                    "${tr('Population', 'Население')}${selected.populationYear == null ? '' : ' (${selected.populationYear})'}",
                                    formatCountryNumber(
                                      selected.population,
                                      russian: ru,
                                    ),
                                  ),
                                if (selected.region != null)
                                  (
                                    Icons.public,
                                    tr('Region', 'Регион'),
                                    [selected.region, selected.subregion]
                                        .whereType<String>()
                                        .map(
                                          (value) => ru
                                              ? (regionRu[value] ?? value)
                                              : value,
                                        )
                                        .join(' · '),
                                  ),
                                if (selected.currencies.isNotEmpty)
                                  (
                                    Icons.payments_outlined,
                                    tr('Currency', 'Валюта'),
                                    selected.currencies.join(', '),
                                  ),
                                if (selected.languages.isNotEmpty)
                                  (
                                    Icons.translate,
                                    tr('Languages', 'Языки'),
                                    selected.languages
                                        .map(
                                          (value) => ru
                                              ? russianCountryLabel(value)
                                              : value,
                                        )
                                        .join(', '),
                                  ),
                                if (selected.neighbors.isNotEmpty)
                                  (
                                    Icons.border_outer,
                                    tr('Neighbours', 'Соседи'),
                                    selected.neighbors
                                        .map(countryName)
                                        .join(', '),
                                  ),
                              ])
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 5,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        icon,
                                        size: 17,
                                        color: const Color(0xffbed1e9),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text: '$label: ',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              TextSpan(text: value),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              const Divider(height: 24),
                              if (state!.landmarks.any(
                                    (item) => item.countryId == selected.id,
                                  ) ||
                                  (waters[selected.id] as List? ?? const [])
                                      .isNotEmpty ||
                                  dishes.any(
                                    (dish) =>
                                        dish is Map &&
                                        dish['country_en'] == selected.nameEn,
                                  ))
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.explore_outlined),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            tr(
                                              'Places and culture',
                                              'Места и культура',
                                            ),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    if (state!.landmarks.any(
                                      (item) => item.countryId == selected.id,
                                    ))
                                      Text(
                                        tr(
                                          'Landmarks',
                                          'Достопримечательности',
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    for (final landmark
                                        in state!.landmarks.where(
                                          (item) =>
                                              item.countryId == selected.id,
                                        ))
                                      TextButton(
                                        onPressed: () => openPlace(landmark.id),
                                        child: Text(
                                          ru
                                              ? landmark.nameRu
                                              : landmark.nameEn,
                                        ),
                                      ),
                                    if ((waters[selected.id] as List? ??
                                            const [])
                                        .isNotEmpty)
                                      Text(
                                        tr('Waters', 'Водоёмы'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    for (final water
                                        in (waters[selected.id] as List? ??
                                                const [])
                                            .where(
                                              (water) =>
                                                  water is Map &&
                                                  water[ru
                                                          ? 'name_ru'
                                                          : 'name_en']
                                                      is String,
                                            )) ...[
                                      Text(
                                        water[ru ? 'name_ru' : 'name_en']
                                            as String,
                                      ),
                                      for (final source in waterSources.where(
                                        (source) =>
                                            source['id'] == water['source_id'],
                                      ))
                                        TextButton(
                                          onPressed: () => launchUrl(
                                            Uri.parse(source['url']),
                                            mode:
                                                LaunchMode.externalApplication,
                                          ),
                                          child: Text(
                                            '${tr('Water source', 'Источник о водоёме')}: ${water[ru ? 'name_ru' : 'name_en']}',
                                          ),
                                        ),
                                    ],
                                    if (dishes.any(
                                      (dish) =>
                                          dish is Map &&
                                          dish['country_en'] ==
                                              selected.nameEn &&
                                          dish[ru ? 'name_ru' : 'name_en']
                                              is String,
                                    ))
                                      Text(
                                        tr('Dishes', 'Блюда'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    for (final dish in dishes.where(
                                      (dish) =>
                                          dish is Map &&
                                          dish['country_en'] ==
                                              selected.nameEn &&
                                          dish[ru ? 'name_ru' : 'name_en']
                                              is String,
                                    )) ...[
                                      Text(
                                        dish[ru ? 'name_ru' : 'name_en']
                                            as String,
                                      ),
                                      for (final source in foodSources.where(
                                        (source) =>
                                            (dish['source_ids'] as List? ??
                                                    const [])
                                                .contains(source['id']),
                                      ))
                                        TextButton(
                                          onPressed: () => launchUrl(
                                            Uri.parse(source['url']),
                                            mode:
                                                LaunchMode.externalApplication,
                                          ),
                                          child: Text(
                                            '${tr('Dish source', 'Источник блюда')}: ${dish[ru ? 'name_ru' : 'name_en']}',
                                          ),
                                        ),
                                    ],
                                  ],
                                ),
                              ExpansionTile(
                                title: Text(
                                  tr('Data sources', 'Источники данных'),
                                ),
                                leading: const Icon(Icons.menu_book_outlined),
                                tilePadding: EdgeInsets.zero,
                                children: [
                                  TextButton(
                                    onPressed: () => launchUrl(
                                      Uri.parse(
                                        'https://github.com/mledoze/countries/blob/master/countries.json',
                                      ),
                                      mode: LaunchMode.externalApplication,
                                    ),
                                    child: Text(
                                      tr(
                                        'Country data source',
                                        'Источник данных о стране',
                                      ),
                                    ),
                                  ),
                                  if (selected.population != null)
                                    TextButton(
                                      onPressed: () => launchUrl(
                                        Uri.parse(
                                          'https://api.worldbank.org/v2/country/all/indicator/SP.POP.TOTL?date=2024&format=json&per_page=400',
                                        ),
                                        mode: LaunchMode.externalApplication,
                                      ),
                                      child: Text(
                                        tr(
                                          'Population source',
                                          'Источник населения',
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
