import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'atlas_controls.dart';
import 'atlas_view.dart';
import 'country_number_format.dart';
import 'geography_lines.dart';
import 'history_globe.dart';
import 'history_relief.dart';
import '../ui_text.dart';

/// MapLibre Native currently offers only a flat projection. Use the atlas's
/// orthographic renderer with modern outlines on those devices.
class WorldGlobe extends StatefulWidget {
  const WorldGlobe({
    super.key,
    required this.features,
    this.controlLines = const [],
    required this.names,
    required this.russian,
    this.selectedId,
    this.initialCamera,
    this.onHistory,
    this.onHome,
    this.showGeographyLines = false,
    this.showMajorCities = false,
    this.loadMajorCities,
    this.onGeographyChanged,
    this.onCitiesChanged,
  });

  final List features;
  final List controlLines;
  final Map<String, String> names;
  final bool russian;
  final String? selectedId;
  final AtlasCamera? initialCamera;
  final Future<AtlasView?> Function(AtlasView)? onHistory;
  final VoidCallback? onHome;
  final bool showGeographyLines;
  final bool showMajorCities;
  final Future<List<Map<String, dynamic>>> Function()? loadMajorCities;
  final ValueChanged<bool>? onGeographyChanged;
  final ValueChanged<bool>? onCitiesChanged;

  @override
  State<WorldGlobe> createState() => _WorldGlobeState();
}

// Keep tiny islands intact while bounding the work on each drag frame.
List _overviewRing(List ring) {
  if (ring.length <= 5) return ring;
  final result = [ring.first];
  for (final point in ring.skip(1).take(ring.length - 2)) {
    final dx = point[0] - result.last[0];
    final dy = point[1] - result.last[1];
    if (dx * dx + dy * dy >= 0.16) result.add(point);
  }
  return result.length >= 3 ? (result..add(ring.last)) : ring;
}

class _WorldGlobeState extends State<WorldGlobe> {
  late final controlLines = [
    for (final feature in widget.controlLines)
      feature['geometry']['coordinates'] as List,
  ];
  late final geography = (geographyLinesGeoJson()['features'] as List);
  late bool showGeography = widget.showGeographyLines;
  late bool showCities = widget.showMajorCities;
  bool layersOpen = false;
  bool loadingCities = false;
  List<Map<String, dynamic>>? majorCities;
  Map<String, dynamic>? selectedCity;

  late final polities = <GlobePolity>[
    for (final feature in widget.features)
      if (feature['geometry']['type'] == 'Polygon' ||
          feature['geometry']['type'] == 'MultiPolygon')
        GlobePolity(
          name: feature['properties']['country_id'] as String,
          polygons: [
            for (final polygon
                in feature['geometry']['type'] == 'Polygon'
                    ? [feature['geometry']['coordinates']]
                    : feature['geometry']['coordinates'] as List)
              [for (final ring in polygon as List) _overviewRing(ring as List)],
          ],
        ),
  ];
  late String? selected = widget.selectedId;
  late AtlasCamera? camera = widget.initialCamera;
  int viewRevision = 0;
  bool switching = false;

  Future<void> switchToHistory() async {
    if (switching) return;
    switching = true;
    try {
      final result = await widget.onHistory?.call((
        country: selected,
        globe: true,
        camera: camera,
      ));
      if (!mounted || result == null) return;
      if (!result.globe) {
        Navigator.pop(context, result);
        return;
      }
      setState(() {
        selected = result.country;
        camera = result.camera;
        viewRevision++;
      });
    } finally {
      switching = false;
    }
  }

  ui.Image? relief;

  @override
  void initState() {
    super.initState();
    _loadRelief();
    if (showCities) _loadCities();
  }

  Future<void> _loadCities() async {
    final load = widget.loadMajorCities;
    if (load == null || loadingCities || majorCities != null) return;
    loadingCities = true;
    try {
      final cities = await load();
      if (mounted) setState(() => majorCities = cities);
    } catch (error) {
      debugPrint('World globe cities unavailable: $error');
      if (mounted) setState(() => showCities = false);
    } finally {
      loadingCities = false;
    }
  }

  Future<void> _loadRelief() async {
    try {
      final image = await loadHistoryRelief();
      if (mounted) {
        setState(() => relief = image);
      } else {
        image.dispose();
      }
    } catch (error) {
      debugPrint('World globe relief unavailable: $error');
    }
  }

  @override
  void dispose() {
    relief?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ru = widget.russian;
    final name = widget.names[selected];
    final viewport = MediaQuery.sizeOf(context);
    final city = selectedCity;
    return Scaffold(
      backgroundColor: const Color(0xff17353e),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            HistoryGlobe(
              key: ValueKey(viewRevision),
              land: const [],
              initialCamera: camera,
              onCamera: (value) => camera = value,
              polities: polities,
              controlLines: controlLines,
              year: 0,
              relief: relief,
              russian: ru,
              selectedName: selected,
              topControlsHeight: 65,
              worldOverlays: showGeography || showCities ? _overlays : null,
              onSelect: (id) => setState(() {
                selected = id;
                selectedCity = null;
              }),
            ),
            Positioned(
              top: 10,
              left: 12,
              right: 12,
              child: Align(
                alignment: Alignment.topLeft,
                child: AtlasHeader(
                  russian: ru,
                  title: ru ? 'Глобус мира' : 'World globe'.tr,
                  globe: true,
                  onBoundaryLegend: controlLines.isEmpty
                      ? null
                      : () => showWorldBoundaryLegend(context, ru),
                  onAtlasSwitch: widget.onHistory == null
                      ? null
                      : switchToHistory,
                  onBack: () => Navigator.pop(context),
                  onHome: widget.onHome,
                  onProjection: () => Navigator.pop(context),
                ),
              ),
            ),
            Positioned(
              left: 12,
              bottom: 12,
              child: FloatingActionButton.small(
                heroTag: null,
                tooltip: ru ? 'Слои карты' : 'Map layers'.tr,
                backgroundColor: const Color(0xfffff9e9),
                foregroundColor: const Color(0xff725134),
                onPressed: () => setState(() => layersOpen = !layersOpen),
                child: const Icon(Icons.layers_outlined),
              ),
            ),
            if (name != null && city == null && !layersOpen)
              Positioned(
                left: 60,
                bottom: 12,
                right: 76,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: FilledButton.tonalIcon(
                    icon: const Icon(Icons.info_outline),
                    onPressed: () => Navigator.pop(context, selected),
                    label: Text(name),
                  ),
                ),
              ),
            if (layersOpen)
              Positioned(
                left: 12,
                right: 68,
                bottom: 64,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 292,
                      maxHeight: (viewport.height - 130).clamp(68, 184),
                    ),
                    child: AtlasLayerPanel(
                      russian: ru,
                      onClose: () => setState(() => layersOpen = false),
                      children: [
                        if (widget.loadMajorCities != null)
                          atlasLayerSwitch(
                            Icons.location_city_outlined,
                            ru ? 'Крупные города' : 'Major cities'.tr,
                            showCities,
                            (value) {
                              setState(() {
                                showCities = value;
                                if (!value) selectedCity = null;
                              });
                              if (value) _loadCities();
                              widget.onCitiesChanged?.call(value);
                            },
                          ),
                        atlasLayerSwitch(
                          Icons.language_outlined,
                          ru ? 'Географические линии' : 'Geographic lines'.tr,
                          showGeography,
                          (value) {
                            setState(() => showGeography = value);
                            widget.onGeographyChanged?.call(value);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (!layersOpen && city != null)
              Positioned(
                left: 12,
                right: 68,
                bottom: 64,
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: SizedBox(
                    width: 292,
                    child: Card(
                      child: ListTile(
                        title: Text(_cityName(city)),
                        subtitle: Text(
                          [
                            widget.names[city['country_id']],
                            if (city['population_approx'] is num)
                              '${ru ? 'Население' : 'Population'.tr} '
                                  '${formatCountryNumber(city['population_approx'] as num, russian: ru)}',
                            'Natural Earth',
                          ].whereType<String>().join('\n'),
                        ),
                        trailing: IconButton(
                          tooltip: ru ? 'Закрыть' : 'Close'.tr,
                          onPressed: () => setState(() => selectedCity = null),
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _cityName(Map city) =>
      (city[widget.russian ? 'name_ru' : 'name_en'] ?? city['name_en'])
          as String;

  Widget _overlays(
    Size viewport,
    double zoom,
    Offset? Function(double, double) project,
  ) {
    final mapArea = Rect.fromLTRB(
      20,
      64,
      viewport.width - 20,
      viewport.height - 60,
    );
    final lines = Path();
    final labels = <(Offset, String)>[];
    if (showGeography) {
      for (final item in geography) {
        final segments = item['geometry']['coordinates'] as List;
        Offset? label;
        for (final segment in segments) {
          var drawing = false;
          for (final coordinate in segment as List) {
            final point = project(
              coordinate[0] as double,
              coordinate[1] as double,
            );
            if (point == null) {
              drawing = false;
              continue;
            }
            if (drawing) {
              lines.lineTo(point.dx, point.dy);
            } else {
              lines.moveTo(point.dx, point.dy);
              drawing = true;
            }
            if (mapArea.contains(point) &&
                (label == null || point.dx < label.dx)) {
              label = point;
            }
          }
        }
        if (label != null) {
          labels.add((
            label,
            item['properties'][widget.russian ? 'label_ru' : 'label_en']
                as String,
          ));
        }
      }
    }
    final pins = <(Offset, Map<String, dynamic>)>[];
    if (showCities) {
      final maxRank = zoom < 3.5 ? 1 : (zoom < 5 ? 3 : 10);
      for (final feature in majorCities ?? const <Map<String, dynamic>>[]) {
        final city = feature['properties'] as Map<String, dynamic>;
        if ((city['rank'] as num) > maxRank) continue;
        final coordinate = feature['geometry']['coordinates'] as List;
        final point = project(
          (coordinate[0] as num).toDouble(),
          (coordinate[1] as num).toDouble(),
        );
        if (point != null &&
            mapArea.contains(point) &&
            !pins.any((pin) => (pin.$1 - point).distanceSquared < 26 * 26)) {
          pins.add((point, city));
        }
      }
    }
    return Stack(
      children: [
        if (showGeography)
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(painter: _ParallelPainter(lines)),
            ),
          ),
        for (final (point, label) in labels)
          Positioned(
            left: point.dx,
            top: point.dy - 16,
            right: 16,
            child: IgnorePointer(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xff294b44),
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  shadows: [Shadow(color: Colors.white, blurRadius: 2)],
                ),
              ),
            ),
          ),
        for (final (point, city) in pins)
          Positioned(
            left: point.dx - 20,
            top: point.dy - 20,
            child: Tooltip(
              message: _cityName(city),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => selectedCity = city),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(
                    child: Icon(
                      Icons.circle,
                      size: 8,
                      color: Color(0xffa95a3a),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ParallelPainter extends CustomPainter {
  const _ParallelPainter(this.lines);

  final Path lines;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    lines,
    Paint()
      ..color = const Color(0xaa426860)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15,
  );

  @override
  bool shouldRepaint(_ParallelPainter oldDelegate) =>
      oldDelegate.lines != lines;
}
