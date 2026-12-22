import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show kIsWeb, listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'country_label_layout.dart' show GeoViewport, countryLabelAnchor;

import 'package:url_launcher/url_launcher.dart';

import 'atlas_controls.dart';
import 'atlas_view.dart';
import 'map_state.dart';
import 'history_globe.dart';
import 'history_event_symbol.dart';
import 'history_map_pins.dart';
import 'history_timeline.dart';
import 'history_period.dart';
import 'history_event_index.dart';
import 'history_relief.dart';
import '../ui_text.dart';

export 'history_period.dart' show historyPeriod;

const _root = 'assets/quizipedia/map_v2/';

// Each entry uses a bundled flag only for the polity and era it represents.
String? historicalFlagCode(String polity, int year) => switch (polity) {
  // The atlas data uses the old entity names for later Denmark and Britain.
  // https://um.dk/estland/en/denmark-and-estonia/national-symbols/danish-national-flag/
  'Denmark-Norway' => 'dk',
  // https://www.royal.uk/union-jack
  'Kingdom of Great Britain' when year >= 1801 => 'gb',
  // https://www.museu.presidencia.pt/pt/conhecer/simbolos-nacionais/bandeira-nacional/
  'Portuguese Republic' when year >= 1911 => 'pt',
  // https://www.prlib.ru/news/1301206
  'Russian Empire' when year >= 1896 && year <= 1917 => 'ru',
  // https://www.mofa.go.jp/mofaj/annai/honsho/shiryo/qa/sonota_02.html
  'Empire of Japan' when year >= 1870 => 'jp',
  // https://www.elysee.fr/la-presidence/le-drapeau-francais
  'French Third Republic' when year >= 1870 => 'fr',
  'French Fourth Republic' when year >= 1946 => 'fr',
  'French Fifth Republic' when year >= 1958 => 'fr',
  // https://new.quirinale.it/page/tricolore_en
  'Republic of Italy' when year >= 1948 => 'it',
  // https://www.canada.ca/en/canadian-heritage/services/flag-canada-history.html
  'Canada' when year >= 1965 => 'ca',
  // https://www.aboutswitzerland.eda.admin.ch/en/swiss-flag
  'Swiss Confederation' when year >= 1848 => 'ch',
  // https://www.stortinget.no/en/In-English/About-the-Storting/the-norwegian-flag/
  'Kingdom of Norway' when year >= 1905 => 'no',
  // https://poland.diplomatie.belgium.be/sites/default/files/files/les_symboles_du_royaume_de_belgique.pdf
  'Kingdom of Belgium' when year >= 1832 => 'be',
  // https://www.royal-house.nl/topics/monarchy/flags/flag-of-the-netherlands
  'Netherlands' when year >= 1937 => 'nl',
  // https://www.archives.gov/federal-register/codification/executive-order/10834.html
  'United States of America' when year >= 1960 => 'us',
  _ => null,
};
int historyCentury(int year) => (year - 1) ~/ 100 + 1;
List<Map> historyEventsFor(
  List<Map> events,
  int start,
  int end,
  String? country, [
  String category = 'all',
]) {
  return events
      .where(
        (e) =>
            historyEventOverlaps(e, start, end) &&
            (country == null || (e['countries'] as List).contains(country)) &&
            historyEventMatchesCategory(e, category),
      )
      .toList()
    ..sort((a, b) => (a['start'] as int).compareTo(b['start'] as int));
}

class HistoryMap extends StatefulWidget {
  const HistoryMap({
    super.key,
    this.countries = const [],
    required this.russian,
    this.initialCountry,
    this.initialYear = 1914,
    this.initialGlobe = false,
    this.onExit,
    this.onHome,
    this.initialCamera,
    this.onWorld,
    this.onWorldSection,
  });
  final List<MapCountry> countries;
  final bool russian;
  final String? initialCountry;
  final int initialYear;
  final bool initialGlobe;
  final VoidCallback? onExit;
  final VoidCallback? onHome;
  final AtlasCamera? initialCamera;
  final ValueChanged<AtlasView>? onWorld;
  final void Function(String, AtlasView)? onWorldSection;
  @override
  State<HistoryMap> createState() => _HistoryMapState();
}

class _HistoryMapState extends State<HistoryMap> {
  late int year = widget.initialYear.clamp(1501, 2000);
  int periodLength = 1;
  bool customRange = false;
  (int, int) get period => historyPeriod(year, periodLength);
  String get periodLabel =>
      period.$1 == period.$2 ? '${period.$1}' : '${period.$1}–${period.$2}';

  final dateButton = GlobalKey();
  final countryButton = GlobalKey();
  final eventsButton = GlobalKey();
  final categoryButton = GlobalKey();
  String eventCategory = 'all';
  bool readerOpen = false;
  bool layersOpen = false;
  bool showEventMarkers = false;
  bool showRelief = false;
  bool showPolityNames = true;
  bool showPolityFlags = true;
  Map? reading;
  List<Map>? nearbyRows;
  void resetReader() {
    reading = null;
    nearbyRows = null;
  }

  void applyEventCategory(String category) => setState(() {
    eventCategory = category;
    resetReader();
    selectedEvent = null;
  });

  void closeReader() => setState(() {
    readerOpen = false;
    resetReader();
  });

  Future<void> choosePeriod(List<Map> scoped) async {
    final choice = await showHistoryPeriodMenu(
      dateButton.currentContext!,
      HistoryPeriodMenu(
        year: year,
        step: periodLength,
        customRange: customRange,
        events: scoped,
        russian: widget.russian,
      ),
    );
    if (!mounted || choice == null) return;
    applyPeriod(choice);
  }

  void applyPeriod(PeriodChoice choice) {
    setState(() {
      year = choice.$1;
      periodLength = choice.$2;
      customRange = choice.$3;
      resetReader();
      selectedEvent = null;
      hovered = null;
    });
    unawaited(refreshPolityFilter());
  }

  late bool globe = widget.initialGlobe;
  Map? selectedEvent;
  int focusRequest = 0;
  final regionAnchors = <String, Offset>{};
  late List landPolygons;
  Map<String, dynamic> polityNames = {};
  late String? country = widget.initialCountry;
  late List<MapCountry> countryNames = widget.countries;
  _Polity? selected, hovered;
  Set<Map>? selectedPolityEvents;
  final transform = TransformationController();
  final packs = <int, Future<List<_Polity>>>{};
  ui.Image? relief;
  late final base = _loadBase();
  String t(String ru, String en) => widget.russian ? ru : en.tr;
  String name(MapCountry c) => widget.russian ? c.nameRu : c.nameEn.tr;
  String polityName(String id) =>
      widget.russian ? (polityNames[id] as String? ?? id) : id;
  String get regionName {
    if (selected case final polity?) return polityName(polity.name);
    final r = countryNames.where((c) => c.id == country).firstOrNull;
    return r == null ? t('Все страны', 'All countries') : name(r);
  }

  String? countryCodeOf(_Polity polity) {
    final flagCode = historicalFlagCode(polity.name, year)?.toUpperCase();
    return countryNames
        .where((c) => c.nameEn == polity.name || c.id == flagCode)
        .firstOrNull
        ?.id;
  }

  Offset? regionInsidePolity(Map event, _Polity polity) =>
      (event['countries'] as List)
          .map((id) => regionAnchors[id])
          .whereType<Offset>()
          .where(polity.contains)
          .firstOrNull;

  double? _readerWidth;
  Future<void> _polityMenu(
    _Polity? polity,
    List<Map> events,
    Offset position,
  ) async {
    if (polity == null) return;
    final box = Overlay.of(context).context.findRenderObject() as RenderBox;
    final result = await showMenu<int>(
      context: context,
      position: RelativeRect.fromRect(
        box.globalToLocal(position) & const Size(1, 1),
        Offset.zero & box.size,
      ),
      items: [
        PopupMenuItem<int>(
          enabled: false,
          child: Text(polityName(polity.name)),
        ),
        PopupMenuItem(
          value: 0,
          child: Text(
            widget.russian
                ? 'События на этой территории'
                : 'Events in this territory'.tr,
          ),
        ),
        PopupMenuItem(
          value: 1,
          child: Text(
            widget.russian ? 'Снять выделение' : 'Clear selection'.tr,
          ),
        ),
      ],
    );
    if (!mounted || result == null) return;
    selectPolity(result == 0 ? polity : null, events);
  }

  void selectPolity(_Polity? polity, List<Map> events) {
    if (selected == polity && country == null && (polity == null || readerOpen))
      return;
    setState(() {
      updatePolityFilter(polity, events);
      if (MediaQuery.sizeOf(context).width >= 900) {
        readerOpen = polity != null;
      } else if (polity == null) {
        readerOpen = false;
      }
      if (kIsWeb && hovered != null) {
        unawaited(BrowserContextMenu.enableContextMenu());
      }
      hovered = null;
      country = null;
      resetReader();
      selectedEvent = null;
    });
  }

  void updatePolityFilter(_Polity? polity, List<Map> events) {
    final countryCode = polity == null ? null : countryCodeOf(polity);
    selected = polity;
    selectedPolityEvents = polity == null
        ? null
        : events.where((event) {
            if (countryCode != null &&
                (event['countries'] as List).contains(countryCode)) {
              return true;
            }
            final xy = event['location'];
            if (xy is List) {
              return polity.contains(
                Offset((xy[0] as num).toDouble(), (xy[1] as num).toDouble()),
              );
            }
            return regionInsidePolity(event, polity) != null;
          }).toSet();
  }

  Future<void> refreshPolityFilter() async {
    final previous = selected;
    if (previous == null) return;
    final targetYear = year;
    try {
      final pack = await _load(historyCentury(targetYear));
      final (_, events) = await base;
      if (!mounted || year != targetYear || selected != previous) return;
      bool activeInYear(_Polity p) =>
          p.start <= targetYear && p.end >= targetYear;
      final active = pack.contains(previous) && activeInYear(previous)
          ? previous
          : pack.reversed
                .where((p) => p.name == previous.name && activeInYear(p))
                .firstOrNull;
      setState(() => updatePolityFilter(active, events));
    } catch (_) {
      // The map's FutureBuilder displays a boundary loading error.
    }
  }

  @override
  void dispose() {
    if (kIsWeb) unawaited(BrowserContextMenu.enableContextMenu());
    relief?.dispose();
    transform.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Start the first century alongside the base map. Its builder reports errors.
    unawaited(
      _load(historyCentury(year)).then<void>((_) {}, onError: (Object _) {}),
    );
    loadHistoryRelief().then(
      (image) {
        if (!mounted) {
          image.dispose();
          return;
        }
        setState(() => relief = image);
      },
      onError: (Object error) =>
          debugPrint('Historical terrain image unavailable: $error'),
    );
  }

  Future<(Path, List<Map>)> _loadBase() async {
    final texts = await Future.wait([
      for (final name in [
        'historical_land',
        'history_events',
        'historical_polity_names_ru',
      ])
        rootBundle.loadString('$_root$name.json'),
      rootBundle.loadString('${_root}country_labels.geojson'),
      if (countryNames.isEmpty)
        rootBundle.loadString('assets/quizipedia/country_facts.json'),
    ]);
    if (texts.length == 5) {
      final raw = jsonDecode(texts[4]);
      countryNames = [
        for (final r in raw['countries'])
          MapCountry(id: r['id'], nameRu: r['name_ru'], nameEn: r['name_en']),
      ];
    }
    polityNames = jsonDecode(texts[2]) as Map<String, dynamic>;
    final labels = jsonDecode(texts[3]);
    for (final feature in labels['features']) {
      final xy = feature['geometry']['coordinates'];
      regionAnchors[feature['properties']['country_id']] = Offset(
        (xy[0] as num).toDouble(),
        (xy[1] as num).toDouble(),
      );
    }
    landPolygons = jsonDecode(texts[0]) as List;
    return (
      _shape(landPolygons),
      (jsonDecode(texts[1])['records'] as List).cast<Map>(),
    );
  }

  Future<List<_Polity>> _load(int c) {
    if (!packs.containsKey(c) && packs.length >= 2) {
      packs.remove(packs.keys.first);
    }
    return packs.putIfAbsent(c, () async {
      final obj = jsonDecode(
        await rootBundle.loadString('${_root}historical_shapes_$c.json'),
      );
      return (obj['polities'] as List)
          .map((r) => _Polity(r[0], r[1], r[2], r[3]))
          .toList();
    });
  }

  int? visibleYear;
  List<_Polity>? visiblePack;
  List<_Polity> visiblePolities = [];
  List<GlobePolity> globePolities = [];
  List<HistoryPolityLabel> polityLabels = [];
  void updateVisible(List<_Polity> pack) {
    if (visibleYear == year && identical(visiblePack, pack)) return;
    visibleYear = year;
    visiblePack = pack;
    final matching = pack
        .where((p) => p.start <= year && p.end >= year)
        .toList();
    if (!listEquals(matching, visiblePolities)) {
      visiblePolities = matching;
      globePolities = [for (final p in visiblePolities) p.globePolity];
    }
    final ordered = [...matching]
      ..sort((a, b) => b.labelArea.compareTo(a.labelArea));
    polityLabels = [
      for (final polity in ordered)
        if (!polity.name.startsWith('(')) ?_polityLabel(polity),
    ];
  }

  HistoryPolityLabel? _polityLabel(_Polity polity) {
    final flag = historicalFlagCode(polity.name, year);
    final center = flag == null ? null : regionAnchors[flag.toUpperCase()];
    // A historical multipolygon can include much larger overseas possessions.
    final atHome =
        center != null &&
        polity.path.contains(Offset(180 + center.dx, 90 - center.dy));
    final anchor = atHome
        ? (longitude: center.dx, latitude: center.dy)
        : polity.labelAnchor;
    if (anchor == null) return null;
    return (
      name: polityName(polity.name),
      longitude: anchor.longitude,
      latitude: anchor.latitude,
      flag: center == null || atHome ? flag : null,
    );
  }

  void changeYear(int v) {
    if (v == year && selectedEvent == null) return;
    setState(() {
      year = v;
      hovered = null;
      resetReader();
      selectedEvent = null;
    });
    unawaited(refreshPolityFilter());
  }

  int? lastFlatFocus;

  void revealFlatPin(
    HistoryEventPin? pin,
    Size size,
    Offset origin,
    double scale,
  ) {
    if (pin == null) {
      lastFlatFocus = null;
      return;
    }
    final focus = focusRequest;
    if (focus == lastFlatFocus) return;
    lastFlatFocus = focus;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || globe || lastFlatFocus != focus) return;
      final matrix = transform.value;
      final zoom = matrix.getMaxScaleOnAxis();
      final scene =
          origin + Offset(180 + pin.longitude, 90 - pin.latitude) * scale;
      final translation = size.center(Offset.zero) - scene * zoom;
      transform.value = matrix.clone()
        ..setTranslationRaw(translation.dx, translation.dy, 0);
    });
  }

  Widget close(BuildContext d) => TextButton(
    onPressed: () => Navigator.pop(d),
    child: Text(t('Закрыть', 'Close')),
  );
  Future<void> chooseCountry(List<Map> events) async {
    var query = '';
    final ids = events
        .expand((r) => (r['countries'] as List).cast<String>())
        .toSet();
    final choices = countryNames.where((c) => ids.contains(c.id)).toList()
      ..sort((a, b) => name(a).compareTo(name(b)));
    final anchor = countryButton.currentContext;
    if (anchor == null) return;
    final choice = await showHistoryMenu<String>(
      anchor,
      label: t('Выбор страны', 'Choose country'),
      child: StatefulBuilder(
        builder: (context, refresh) => Column(
          children: [
            ListTile(
              title: Text(t('События по стране', 'Events by country')),
              trailing: IconButton(
                tooltip: t('Закрыть', 'Close'),
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                onChanged: (s) => refresh(() => query = s.toLowerCase().trim()),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: t('Название страны', 'Country name'),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                children: [
                  ListTile(
                    title: Text(t('Все страны', 'All countries')),
                    selected: country == null && selected == null,
                    onTap: () => Navigator.pop(context, ''),
                  ),
                  for (final c in choices.where(
                    (c) => name(c).toLowerCase().contains(query),
                  ))
                    ListTile(
                      title: Text(name(c)),
                      selected: country == c.id,
                      onTap: () => Navigator.pop(context, c.id),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (mounted && choice != null) {
      setState(() {
        country = choice.isEmpty ? null : choice;
        selected = hovered = null;
        selectedPolityEvents = null;
        resetReader();
        selectedEvent = null;
      });
    }
  }

  void about() => showDialog<void>(
    context: context,
    builder: (d) => AlertDialog(
      title: Text(t('Исторические границы', 'Historical boundaries')),
      content: Text(
        t(
          'Реконструкции из Cliopatria v0.0.1 (Bennett и др., Seshat). Контуры упрощены. На светлых участках источник не указывает государство. Фильтр событий использует современные названия стран. Рельеф: Natural Earth I with Shaded Relief and Water, public domain.',
          'Reconstructions from Cliopatria v0.0.1 (Bennett et al., Seshat). Shapes are simplified. Pale land means no polity shown in the source. Event filters use modern country names. Relief: Natural Earth I with Shaded Relief and Water, public domain.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () =>
              launchUrl(Uri.parse('https://doi.org/10.5281/zenodo.13363121')),
          child: const Text('Cliopatria'),
        ),
        TextButton(
          onPressed: () => launchUrl(
            Uri.parse('https://creativecommons.org/licenses/by/4.0/'),
          ),
          child: const Text('CC BY 4.0'),
        ),
        close(d),
      ],
    ),
  );
  late AtlasCamera? globeCamera = widget.initialGlobe
      ? widget.initialCamera
      : null;
  Size flatViewport = Size.zero;
  bool restoredFlatCamera = false;
  double flatMinScale = 1, flatMaxScale = 18;

  AtlasCamera? flatCamera() {
    if (flatViewport.isEmpty) return widget.initialCamera;
    final scale = math.min(flatViewport.width / 360, flatViewport.height / 180);
    final center = flatViewport.center(Offset.zero);
    return atlasFlatCamera(
      transform.toScene(center),
      center - Offset(180 * scale, 90 * scale),
      scale,
      transform.value.getMaxScaleOnAxis(),
    );
  }

  AtlasView get currentView => (
    country: selected == null ? country : countryCodeOf(selected!),
    globe: globe,
    camera: globe ? globeCamera : flatCamera(),
  );

  void switchToWorld() => widget.onWorld?.call(currentView);

  void toggleProjection() => setState(() {
    if (!globe) globeCamera ??= flatCamera();
    globe = !globe;
    hovered = null;
  });

  void hoverPolity(_Polity? polity) {
    if (kIsWeb && (hovered == null) != (polity == null)) {
      if (polity == null) {
        unawaited(BrowserContextMenu.enableContextMenu());
      } else {
        unawaited(BrowserContextMenu.disableContextMenu());
      }
    }
    if (mounted && hovered != polity) {
      setState(() => hovered = polity);
    }
  }

  String eventCountries(Map event) => countryNames
      .where((c) => (event['countries'] as List).contains(c.id))
      .map(name)
      .join(', ');

  void focusEvent(Map event, bool jump) {
    setState(() {
      showEventMarkers = true;
      if (jump) {
        year = event['start'];
        nearbyRows = null;
      }
      selectedEvent = event;
      focusRequest++;
      lastFlatFocus = null;
      reading = event;
      readerOpen = false;
    });
    if (jump) unawaited(refreshPolityFilter());
  }

  void toggleReader() {
    if (readerOpen) {
      closeReader();
    } else {
      setState(() => readerOpen = true);
    }
  }

  void zoomFlat(Size size, double factor) {
    final center = size.center(Offset.zero);
    final scene = transform.toScene(center);
    final zoom = (transform.value.getMaxScaleOnAxis() * factor).clamp(
      flatMinScale,
      flatMaxScale,
    );
    transform.value = Matrix4.diagonal3Values(zoom, zoom, zoom)
      ..setTranslationRaw(
        (center.dx - scene.dx * zoom).clamp(
          math.min(size.width * (1 - 1.5 * zoom), size.width * .5 * zoom),
          math.max(size.width * (1 - 1.5 * zoom), size.width * .5 * zoom),
        ),
        (center.dy - scene.dy * zoom).clamp(
          math.min(size.height * (1 - 1.5 * zoom), size.height * .5 * zoom),
          math.max(size.height * (1 - 1.5 * zoom), size.height * .5 * zoom),
        ),
        0,
      );
  }

  Widget frame(
    Widget map, {
    bool loaded = false,
    VoidCallback? onSearch,
  }) => LayoutBuilder(
    builder: (context, box) => Stack(
      fit: StackFit.expand,
      children: [
        map,
        if (box.maxHeight >= 60)
          Positioned(
            top: 10,
            left: 12,
            right: 12,
            child: Align(
              alignment: Alignment.topLeft,
              child: AtlasHeader(
                russian: widget.russian,
                title: box.maxWidth < 460
                    ? t('История', 'History')
                    : t('Исторический атлас', 'Historical atlas'),
                globe: globe,
                onBack: readerOpen
                    ? closeReader
                    : widget.onExit ?? () => Navigator.maybePop(context),
                onHome: readerOpen ? null : widget.onHome,
                feedbackDetails: () => [
                  'atlas:history',
                  'projection:${globe ? '3d' : '2d'}',
                  'year:$year',
                  'period:${period.$1}-${period.$2}',
                  if (country case final code?
                      when RegExp(r'^[A-Z]{2}$').hasMatch(code))
                    'country:$code',
                  'events:$eventCategory',
                  'layers:${[if (showEventMarkers) 'events', if (showRelief) 'relief', if (showPolityNames) 'names', if (showPolityFlags) 'flags'].join(',')}',
                ],
                history: true,
                showAtlasSwitch: widget.onWorld != null,
                onAtlasSwitch: loaded && widget.onWorld != null
                    ? switchToWorld
                    : null,
                onProjection: loaded ? toggleProjection : null,
              ),
            ),
          ),
        if (loaded && box.maxWidth >= 120 && box.maxHeight >= 116)
          Positioned(
            left: 12,
            bottom: 12,
            child: Material(
              key: const ValueKey('history-bottom-tools'),
              color: const Color(0xff182840),
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: Color(0xff395574)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onSearch != null)
                    PopupMenuButton<String>(
                      tooltip: t('Меню карты', 'Map menu'),
                      color: const Color(0xff182840),
                      icon: const Icon(
                        Icons.grid_view_rounded,
                        color: Color(0xfff3f8ff),
                        size: 20,
                      ),
                      onSelected: (id) {
                        if (id == 'search') {
                          onSearch();
                        } else if (id == 'events') {
                          toggleReader();
                        } else {
                          widget.onWorldSection?.call(id, currentView);
                        }
                      },
                      itemBuilder: (context) => [
                        for (final (id, title, icon) in [
                          ...atlasWorldMenuEntries(widget.russian).where(
                            (item) =>
                                item.$1 == 'search' ||
                                widget.onWorldSection != null,
                          ),
                          (
                            'events',
                            t('События', 'Events'),
                            Icons.history_rounded,
                          ),
                        ])
                          PopupMenuItem(
                            value: id,
                            child: Row(
                              children: [
                                Icon(
                                  icon,
                                  color: const Color(0xfff3f8ff),
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    title,
                                    style: const TextStyle(
                                      color: Color(0xfff3f8ff),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  IconButton(
                    tooltip: t('Об источнике', 'About the data'),
                    onPressed: about,
                    color: const Color(0xfff3f8ff),
                    icon: const Icon(Icons.info_outline, size: 21),
                  ),
                  if (box.maxWidth >= 216 && box.maxHeight >= 148)
                    IconButton(
                      tooltip: t('Слои карты', 'Map layers'),
                      onPressed: () => setState(() => layersOpen = !layersOpen),
                      color: const Color(0xfff3f8ff),
                      icon: Icon(
                        layersOpen ? Icons.layers : Icons.layers_outlined,
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (loaded && layersOpen && box.maxWidth >= 216 && box.maxHeight >= 148)
          Positioned(
            left: 12,
            bottom: 62,
            width: math.min(280, box.maxWidth - 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: box.maxHeight - 74),
              child: AtlasLayerPanel(
                russian: widget.russian,
                onClose: () => setState(() => layersOpen = false),
                children: [
                  atlasLayerSwitch(
                    Icons.flag_outlined,
                    t('Флаги', 'Flags'),
                    showPolityFlags,
                    (visible) => setState(() => showPolityFlags = visible),
                  ),
                  atlasLayerSwitch(
                    Icons.label_outline,
                    t('Названия', 'Country names'),
                    showPolityNames,
                    (visible) => setState(() => showPolityNames = visible),
                  ),
                  atlasLayerSwitch(
                    Icons.place_outlined,
                    t('Отметки событий', 'Event markers'),
                    showEventMarkers,
                    (visible) => setState(() => showEventMarkers = visible),
                  ),
                  atlasLayerSwitch(
                    Icons.terrain,
                    t('Рельеф', 'Terrain'),
                    showRelief,
                    (visible) => setState(() => showRelief = visible),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context),
    child: _historyScaffold(MediaQuery.viewInsetsOf(context).bottom > 0),
  );

  Widget _historyScaffold(bool keyboardOpen) => Scaffold(
    body: SafeArea(
      child: FutureBuilder<(Path, List<Map>)>(
        future: base,
        builder: (context, snap) {
          if (snap.hasError) {
            return frame(
              Center(
                child: Text(
                  t('Не удалось загрузить атлас', 'Could not load atlas'),
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return frame(const Center(child: CircularProgressIndicator()));
          }
          final (land, events) = snap.data!;
          final categoryEvents = events
              .where(
                (event) => historyEventMatchesCategory(event, eventCategory),
              )
              .toList();
          final calendarEvents = [
            for (final event in categoryEvents)
              if ((selectedPolityEvents?.contains(event) ?? true) &&
                  (country == null ||
                      (event['countries'] as List).contains(country)))
                event,
          ];
          final rows = historyEventsFor(
            calendarEvents,
            period.$1,
            period.$2,
            null,
          );
          final lang = widget.russian ? 'ru' : 'en';
          final topControlsHeight = selected == null ? 60.0 : 108.0;
          HistoryEventPin pinFor(Map row, Offset point) => (
            longitude: point.dx,
            latitude: point.dy,
            title: row['title_$lang'] as String,
            kind: row['kind'] as String,
          );
          // A missing location represents the country's region, not its capital.
          final pinRecords = <HistoryEventPin, Map>{};
          HistoryEventPin? focus;
          String? focusCaption;
          for (final r in rows) {
            if (!showEventMarkers && r != selectedEvent) continue;
            final xy = r['location'];
            final region = country ?? r['countries'].first as String;
            final point = xy is List
                ? Offset((xy[0] as num).toDouble(), (xy[1] as num).toDouble())
                : (selected == null
                          ? null
                          : regionInsidePolity(r, selected!)) ??
                      regionAnchors[region];
            if (point == null) continue;
            final pin = pinFor(r, point);
            pinRecords[pin] = r;
            if (r == selectedEvent) {
              focus = pin;
              final regionHint = xy is List
                  ? ''
                  : ' · ${t("регион", "region")}';
              focusCaption = '${historyEventDate(r)} · ${pin.title}$regionHint';
            }
          }
          void openPins(List<HistoryEventPin> pins) {
            if (pins.isEmpty) return;
            setState(() {
              readerOpen = true;
              nearbyRows = pins.length > 1
                  ? [for (final pin in pins) pinRecords[pin]!]
                  : null;
              reading = pins.length == 1 ? pinRecords[pins.first] : null;
              if (reading != null) {
                selectedEvent = reading;
                focusRequest++;
                lastFlatFocus = null;
              }
            });
          }

          final map = ColoredBox(
            color: globe ? const Color(0xff39362a) : const Color(0xffbdcabe),
            child: FutureBuilder<List<_Polity>>(
              future: _load(historyCentury(year)),
              builder: (context, pack) {
                if (pack.hasError) {
                  return Center(
                    child: Text(
                      t(
                        'Не удалось загрузить границы',
                        'Could not load boundaries',
                      ),
                    ),
                  );
                }
                updateVisible(pack.data ?? const []);
                final visible = visiblePolities;
                final labels = [
                  for (final label in polityLabels)
                    if (showPolityNames ||
                        showPolityFlags && label.flag != null)
                      if (showPolityFlags)
                        label
                      else
                        (
                          name: label.name,
                          longitude: label.longitude,
                          latitude: label.latitude,
                          flag: null,
                        ),
                ];
                final active = visible.reversed
                    .where((p) => p.name == selected?.name)
                    .firstOrNull;
                final highlighted = visible.contains(hovered)
                    ? hovered
                    : active;
                final flag =
                    highlighted == null ||
                        (!showPolityFlags && highlighted != active)
                    ? null
                    : historicalFlagCode(highlighted.name, year);
                return Stack(
                  children: [
                    if (globe)
                      Positioned.fill(
                        child: HistoryGlobe(
                          onSearch: () => chooseCountry(categoryEvents),
                          initialCamera: globeCamera,
                          onCamera: (camera) => globeCamera = camera,
                          land: landPolygons,
                          polities: globePolities,
                          year: year,
                          focus: focus,
                          focusRequest: focusRequest,
                          focusCaption: focusCaption,
                          topControlsHeight: topControlsHeight,
                          russian: widget.russian,
                          eventPins: pinRecords.keys.toList(),
                          polityLabels: labels,
                          showPolityNames: showPolityNames,
                          relief: showRelief ? relief : null,
                          onEventTap: (pin) => openPins([pin]),
                          onGroupTap: openPins,
                          selectedName: active?.name,
                          onHover: (id) => hoverPolity(
                            visible.reversed
                                .where((polity) => polity.name == id)
                                .firstOrNull,
                          ),
                          onContext: (name, position) => _polityMenu(
                            visible.reversed
                                .where((p) => p.name == name)
                                .firstOrNull,
                            events,
                            position,
                          ),
                          onSelect: (name) => selectPolity(
                            visible.reversed
                                .where((p) => p.name == name)
                                .firstOrNull,
                            events,
                          ),
                        ),
                      )
                    else
                      Positioned.fill(
                        child: LayoutBuilder(
                          builder: (context, box) {
                            if (box.biggest.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            final s = math.min(
                              box.maxWidth / 360,
                              box.maxHeight / 180,
                            );
                            final offset = Offset(
                              (box.maxWidth - 360 * s) / 2,
                              (box.maxHeight - 180 * s) / 2,
                            );
                            flatViewport = box.biggest;
                            if (!restoredFlatCamera) {
                              restoredFlatCamera = true;
                              final incoming = widget.initialGlobe
                                  ? globeCamera
                                  : widget.initialCamera;
                              if (incoming != null) {
                                final scale =
                                    atlasPixelsPerDegree(incoming.zoom) / s;
                                flatMinScale = math.min(1.0, scale);
                                flatMaxScale = math.max(18.0, scale);
                                final scene =
                                    offset +
                                    Offset(
                                          180 + incoming.longitude,
                                          90 - incoming.latitude,
                                        ) *
                                        s;
                                final translation =
                                    box.biggest.center(Offset.zero) -
                                    scene * scale;
                                transform.value =
                                    Matrix4.diagonal3Values(scale, scale, scale)
                                      ..setTranslationRaw(
                                        translation.dx,
                                        translation.dy,
                                        0,
                                      );
                              }
                            }
                            revealFlatPin(focus, box.biggest, offset, s);
                            _Polity? polityAt(Offset position) {
                              final point = (position - offset) / s;
                              _Polity? overlay;
                              for (final polity in visible.reversed) {
                                if (!polity.path.contains(point)) continue;
                                if (!polity.name.startsWith('(')) return polity;
                                overlay ??= polity;
                              }
                              return overlay;
                            }

                            return Stack(
                              fit: StackFit.expand,
                              children: [
                                InteractiveViewer(
                                  transformationController: transform,
                                  minScale: flatMinScale,
                                  maxScale: flatMaxScale,
                                  boundaryMargin: EdgeInsets.symmetric(
                                    horizontal: box.maxWidth / 2,
                                    vertical: box.maxHeight / 2,
                                  ),
                                  child: MouseRegion(
                                    onHover: (event) => hoverPolity(
                                      polityAt(event.localPosition),
                                    ),
                                    onExit: (_) => hoverPolity(null),
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      excludeFromSemantics: true,
                                      onSecondaryTapUp: (tap) => _polityMenu(
                                        polityAt(tap.localPosition),
                                        events,
                                        tap.globalPosition,
                                      ),
                                      onTapUp: (tap) => selectPolity(
                                        polityAt(tap.localPosition),
                                        events,
                                      ),
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          CustomPaint(
                                            painter: _Painter(
                                              land,
                                              visible,
                                              active,
                                              offset,
                                              s,
                                              transform,
                                              relief: showRelief
                                                  ? relief
                                                  : null,
                                            ),
                                          ),
                                          AnimatedBuilder(
                                            animation: transform,
                                            builder: (context, _) => Transform(
                                              transform: Matrix4.inverted(
                                                transform.value,
                                              ),
                                              child: HistoryMapPins(
                                                size: box.biggest,
                                                pins: pinRecords.keys,
                                                polityLabels: labels,
                                                showPolityNames:
                                                    showPolityNames,
                                                obstacles: [
                                                  Rect.fromLTWH(
                                                    0,
                                                    0,
                                                    box.maxWidth,
                                                    topControlsHeight,
                                                  ),
                                                  AtlasCameraControls.bounds(
                                                    box.biggest,
                                                    search: true,
                                                  ).inflate(3),
                                                ],
                                                focus: focus,
                                                caption: focusCaption,
                                                russian: widget.russian,
                                                onOpen: openPins,
                                                projectPolity: (lon, lat) =>
                                                    MatrixUtils.transformPoint(
                                                      transform.value,
                                                      offset +
                                                          Offset(
                                                                180 + lon,
                                                                90 - lat,
                                                              ) *
                                                              s,
                                                    ),
                                                project: (p) =>
                                                    MatrixUtils.transformPoint(
                                                      transform.value,
                                                      offset +
                                                          Offset(
                                                                180 +
                                                                    p.longitude,
                                                                90 - p.latitude,
                                                              ) *
                                                              s,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  right: 12,
                                  bottom: 12,
                                  child: AtlasCameraControls(
                                    russian: widget.russian,
                                    viewport: box.biggest,
                                    showSearch: true,
                                    onSearch: () =>
                                        chooseCountry(categoryEvents),
                                    onFit: () =>
                                        transform.value = Matrix4.identity(),
                                    onZoomIn: () => zoomFlat(box.biggest, 1.5),
                                    onZoomOut: () =>
                                        zoomFlat(box.biggest, 1 / 1.5),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    if (pack.connectionState == ConnectionState.waiting)
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: LinearProgressIndicator(),
                      ),
                    if (highlighted != null)
                      Positioned(
                        top: 64,
                        left: 8,
                        right: 8,
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: Chip(
                            avatar: flag == null
                                ? null
                                : Image.asset(
                                    'assets/quizipedia/flag-$flag.png',
                                    width: 22,
                                    excludeFromSemantics: true,
                                  ),
                            label: Text(
                              polityName(highlighted.name),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            onDeleted: highlighted == active
                                ? () => selectPolity(null, events)
                                : null,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          );
          final timeline = HistoryTimeline(
            dateButton: dateButton,
            countryButton: countryButton,
            eventsButton: eventsButton,
            categoryButton: categoryButton,
            eventCategory: eventCategory,
            step: periodLength,
            russian: widget.russian,
            countryName: regionName,
            eventCount: rows.length,
            period: period,
            onYear: changeYear,
            onCentury: (start) =>
                applyPeriod((start, periodLength, customRange)),
            onStep: (step) => applyPeriod((year, step, false)),
            openCalendar: () => choosePeriod(calendarEvents),
            pickCountry: () => chooseCountry(categoryEvents),
            openEvents: toggleReader,
            onCategory: applyEventCategory,
          );
          final reader = HistoryEventIndex(
            key: ValueKey((period, country, nearbyRows)),
            rows: nearbyRows ?? rows,
            nearby: nearbyRows != null,
            period: periodLabel,
            region: regionName,
            russian: widget.russian,
            detail: reading,
            year: year,
            countriesOf: eventCountries,
            onClose: closeReader,
            onRead: (event) => setState(() => reading = event),
            onMap: focusEvent,
          );
          return PopScope(
            canPop: !readerOpen,
            onPopInvokedWithResult: (popped, _) {
              if (popped || !readerOpen) return;
              if (reading != null) {
                setState(() => reading = null);
              } else {
                closeReader();
              }
            },
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final wide =
                          box.maxWidth >= 760 ||
                          (box.maxWidth >= 560 && box.maxHeight <= 440);
                      final sideWidth = math.min(
                        _readerWidth ?? 420.0,
                        box.maxWidth * (box.maxWidth < 1000 ? .39 : .49),
                      );
                      final sheetHeight = keyboardOpen
                          ? box.maxHeight * .9
                          : math.min(
                              reading == null ? 370.0 : 310.0,
                              box.maxHeight * (reading == null ? .54 : .48),
                            );
                      return Stack(
                        children: [
                          Positioned.fill(
                            right: readerOpen && wide ? sideWidth : 0,
                            bottom: readerOpen && !wide ? sheetHeight : 0,
                            child: frame(
                              TweenAnimationBuilder<double>(
                                key: ValueKey(globe),
                                duration:
                                    MediaQuery.disableAnimationsOf(context)
                                    ? Duration.zero
                                    : const Duration(milliseconds: 220),
                                tween: Tween(begin: .76, end: 1),
                                builder: (context, opacity, child) =>
                                    Opacity(opacity: opacity, child: child),
                                child: map,
                              ),
                              loaded: true,
                              onSearch: () => chooseCountry(categoryEvents),
                            ),
                          ),
                          if (readerOpen && wide)
                            Positioned(
                              right: sideWidth,
                              top: 0,
                              bottom: 0,
                              width: 14,
                              child: MouseRegion(
                                cursor: SystemMouseCursors.resizeColumn,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onHorizontalDragUpdate: (event) => setState(
                                    () => _readerWidth =
                                        (sideWidth - event.delta.dx).clamp(
                                          math.min(280.0, box.maxWidth * .45),
                                          box.maxWidth * .49,
                                        ),
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 5,
                                      height: 80,
                                      color: const Color(0xff85bcec),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (readerOpen || reading != null)
                            Positioned(
                              top: wide ? 0 : null,
                              left: wide ? null : 0,
                              right: 0,
                              bottom: 0,
                              width: wide ? sideWidth : null,
                              height: wide ? null : sheetHeight,
                              child: Offstage(
                                offstage: !readerOpen,
                                child: Material(
                                  elevation: 8,
                                  clipBehavior: Clip.antiAlias,
                                  borderRadius: wide
                                      ? const BorderRadius.horizontal(
                                          left: Radius.circular(20),
                                        )
                                      : const BorderRadius.vertical(
                                          top: Radius.circular(20),
                                        ),
                                  child: reader,
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                timeline,
              ],
            ),
          );
        },
      ),
    ),
  );
}

Path _shape(List polygons) {
  final path = Path()..fillType = PathFillType.evenOdd;
  for (final polygon in polygons) {
    for (final ring in polygon) {
      for (var i = 0; i < ring.length; i++) {
        final p = ring[i],
            x = 180 + (p[0] as num).toDouble(),
            y = 90 - (p[1] as num).toDouble();
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
    }
  }
  return path;
}

class _Polity {
  _Polity(this.name, this.start, this.end, this.polygons);
  final String name;
  final int start, end;
  final List polygons;
  late final path = _shape(polygons);
  bool contains(Offset point) =>
      path.contains(Offset(180 + point.dx, 90 - point.dy));
  late final labelArea = path.getBounds().width * path.getBounds().height;
  late final labelAnchor = countryLabelAnchor({
    'geometry': {'type': 'MultiPolygon', 'coordinates': polygons},
  }, const GeoViewport(west: -180, east: 180, south: -90, north: 90));
  late final globePolity = GlobePolity(name: name, polygons: polygons);
}

class _Painter extends CustomPainter {
  _Painter(
    this.land,
    this.rows,
    this.selected,
    this.offset,
    this.scale,
    this.transform, {
    this.relief,
  }) : super(repaint: transform);
  final TransformationController transform;
  final Path land;
  final List<_Polity> rows;
  final _Polity? selected;
  final Offset offset;
  final double scale;
  final ui.Image? relief;
  static const tones = [
    Color(0xffa1c5a9),
    Color(0xffe7bf89),
    Color(0xffbcadd1),
    Color(0xff8ec3bc),
    Color(0xffdfaca3),
    Color(0xffc7c991),
    Color(0xffb2c9e0),
  ];
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.scale(scale);
    if (relief case final image?) {
      canvas.drawImageRect(
        image,
        Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
        const Rect.fromLTWH(0, 0, 360, 180),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = const ColorFilter.matrix([
            0.72,
            0,
            0.28,
            0,
            9,
            0,
            1,
            0,
            0,
            -2,
            0.43,
            0,
            0.57,
            0,
            -18,
            0,
            0,
            0,
            1,
            0,
          ]),
      );
    }
    final fill = Paint()..color = const Color(0xfff3e8cc);
    final screenScale = scale * transform.value.getMaxScaleOnAxis();
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .52 / screenScale
      ..strokeJoin = StrokeJoin.round
      ..color = const Color(0xb3556254);
    final grid = Paint()
      ..color = const Color(0x40697d6a)
      ..strokeWidth = .45 / screenScale;
    for (double x = 30; x < 360; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, 180), grid);
    }
    for (double y = 30; y < 180; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(360, y), grid);
    }
    if (relief == null) canvas.drawPath(land, fill);
    for (final p in rows) {
      final index = p.name.codeUnits.fold<int>(
        0,
        (a, b) => (31 * a + b) % tones.length,
      );
      fill.color = tones[index].withValues(alpha: relief == null ? 1 : .30);
      canvas.drawPath(p.path, fill);
      canvas.drawPath(p.path, line);
    }
    if (selected != null) {
      line.color = const Color(0xff783e1f);
      line.strokeWidth = 1.15 / screenScale;
      canvas.drawPath(selected!.path, line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Painter old) =>
      old.land != land ||
      old.transform != transform ||
      old.rows != rows ||
      old.selected != selected ||
      old.offset != offset ||
      old.scale != scale ||
      !identical(old.relief, relief);
}
