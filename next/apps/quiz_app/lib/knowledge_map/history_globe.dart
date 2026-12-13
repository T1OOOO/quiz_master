import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import 'atlas_controls.dart';
import 'atlas_view.dart';
import 'history_event_symbol.dart';
import 'history_map_pins.dart';

class GlobePolity {
  const GlobePolity({required this.name, required this.polygons});
  final String name;

  /// GeoJSON MultiPolygon coordinates: polygons, rings, [longitude, latitude].
  final List polygons;
}

/// Unit-disc orthographic projection; points on the back are not visible.
Offset? projectGlobePoint(
  double longitude,
  double latitude,
  double centerLongitude,
  double centerLatitude,
) {
  final phi = latitude * math.pi / 180;
  final delta = (longitude - centerLongitude) * math.pi / 180;
  final center = centerLatitude * math.pi / 180;
  final depth =
      math.sin(phi) * math.sin(center) +
      math.cos(phi) * math.cos(center) * math.cos(delta);
  if (depth < -1e-10) return null;
  return Offset(
    math.cos(phi) * math.sin(delta),
    math.cos(phi) * math.cos(delta) * math.sin(center) -
        math.sin(phi) * math.cos(center),
  );
}

class HistoryGlobe extends StatefulWidget {
  const HistoryGlobe({
    super.key,
    required this.land,
    required this.polities,
    required this.year,
    required this.onSelect,
    this.onContext,
    this.selectedName,
    this.focus,
    this.focusRequest = 0,
    this.focusRegion,
    this.focusCaption,
    this.topControlsHeight = 0,
    this.onGroupTap,
    this.onSearch,
    this.russian,
    this.eventPins = const [],
    this.polityLabels = const [],
    this.showPolityNames = true,
    this.onEventTap,
    this.relief,
    this.initialCamera,
    this.onCamera,
    this.onHover,
    this.controlLines = const [],
    this.worldOverlays,
  });
  final VoidCallback? onSearch;
  final AtlasCamera? initialCamera;
  final ValueChanged<AtlasCamera>? onCamera;
  final ValueChanged<String?>? onHover;
  final List land;
  final List<GlobePolity> polities;
  final List<List> controlLines;
  final Widget Function(
    Size viewport,
    double zoom,
    Offset? Function(double longitude, double latitude) project,
  )?
  worldOverlays;
  final int year;
  final ValueChanged<String?> onSelect;
  final void Function(String?, Offset)? onContext;
  final String? selectedName;
  final HistoryEventPin? focus;
  final int focusRequest;
  final String? focusRegion, focusCaption;
  final double topControlsHeight;
  final bool? russian;
  final ValueChanged<List<HistoryEventPin>>? onGroupTap;
  final List<HistoryEventPin> eventPins;
  final List<HistoryPolityLabel> polityLabels;
  final bool showPolityNames;
  final ValueChanged<HistoryEventPin>? onEventTap;
  final ui.Image? relief;
  @override
  State<HistoryGlobe> createState() => _HistoryGlobeState();
}

class _Vector {
  const _Vector(this.x, this.y, this.z);
  final double x, y, z;
}

List<List<List<_Vector>>> _prepare(List polygons) => [
  for (final polygon in polygons)
    if (polygon is List)
      [
        for (final ring in polygon)
          if (ring is List)
            [
              for (final point in ring)
                if (point is List &&
                    point.length >= 2 &&
                    point[0] is num &&
                    point[1] is num)
                  _coordinate(
                    (point[0] as num).toDouble(),
                    (point[1] as num).toDouble(),
                  ),
            ],
      ],
];
_Vector _coordinate(double lon, double lat) {
  final a = lon * math.pi / 180, b = lat * math.pi / 180;
  return _Vector(
    math.cos(b) * math.sin(a),
    math.sin(b),
    math.cos(b) * math.cos(a),
  );
}

class _Projected {
  const _Projected(this.x, this.y, this.depth);
  final double x, y, depth;
}

class _Scene {
  _Scene(
    this.land,
    this.polities,
    this.radius,
    this.center,
    this.grid,
    this.controlLines,
  );
  final Path grid, controlLines;
  final Path land;
  final List<(String, Path, Color)> polities;
  final double radius;
  final Offset center;
}

class _HistoryGlobeState extends State<HistoryGlobe>
    with SingleTickerProviderStateMixin {
  late final flight = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 440),
  )..addListener(_advanceFlight);
  double fromLon = 0, fromLat = 0, travelLon = 0, travelLat = 0;

  void _advanceFlight() {
    final t = Curves.easeInOutCubic.transform(flight.value);
    setState(() {
      _longitude = fromLon + travelLon * t;
      _latitude = fromLat + travelLat * t;
      _invalidate();
    });
  }

  @override
  void dispose() {
    flight.dispose();
    _terrainShader?.dispose();
    super.dispose();
  }

  late List<List<List<_Vector>>> _land;
  late List<List<_Vector>> _controlLines;
  late List<(String, List<List<List<_Vector>>>)> _polities;
  final _prepared = Expando<List<List<List<_Vector>>>>();
  static final _graticule = [
    for (double lon = -180; lon < 180; lon += 30)
      [for (double lat = -90; lat <= 90; lat += 4) _coordinate(lon, lat)],
    for (double lat = -60; lat <= 60; lat += 30)
      [for (double lon = -180; lon <= 180; lon += 4) _coordinate(lon, lat)],
  ];
  double _longitude = 15, _latitude = 30, _zoom = 1;
  double _startZoom = 1;
  int? _scalePointerCount;
  String? _selected;
  _Scene? _scene;
  ui.FragmentShader? _terrainShader;
  Size? _sceneSize;
  bool _restoredZoom = false;
  double _minimumZoom = .64, _maximumZoom = 3;

  @override
  void initState() {
    super.initState();
    _loadShader();
    _selected = widget.selectedName;
    if (widget.initialCamera case final camera?) {
      _longitude = camera.longitude;
      _latitude = camera.latitude;
    } else if (widget.focus case final target?) {
      _longitude = target.longitude;
      _latitude = target.latitude;
    }
    _prepareData();
  }

  Future<void> _loadShader() async {
    try {
      final program = await ui.FragmentProgram.fromAsset(
        'shaders/history_globe.frag',
      );
      if (mounted) setState(() => _terrainShader = program.fragmentShader());
    } catch (error) {
      debugPrint('Historical terrain shader unavailable: $error');
    }
  }

  void _prepareData() {
    _land = _prepared[widget.land] ??= _prepare(widget.land);
    _controlLines = _prepare([widget.controlLines]).single;
    _polities = [
      for (final p in widget.polities)
        (p.name, _prepared[p.polygons] ??= _prepare(p.polygons)),
    ];
    _scene = null;
  }

  @override
  void didUpdateWidget(covariant HistoryGlobe oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focus != oldWidget.focus ||
        widget.focusRequest != oldWidget.focusRequest) {
      flight.stop();
      if (widget.focus case final target?) {
        fromLon = _longitude;
        fromLat = _latitude;
        travelLon = (target.longitude - fromLon + 180) % 360 - 180;
        travelLat = target.latitude - fromLat;
        if (MediaQuery.disableAnimationsOf(context)) {
          _longitude = target.longitude;
          _latitude = target.latitude;
          _invalidate();
        } else {
          flight.forward(from: 0);
        }
      }
    }
    if (!identical(oldWidget.land, widget.land) ||
        !identical(oldWidget.polities, widget.polities) ||
        !identical(oldWidget.controlLines, widget.controlLines)) {
      _prepareData();
    }
    if (widget.year != oldWidget.year ||
        widget.selectedName != oldWidget.selectedName) {
      _selected = widget.selectedName;
    }
  }

  void _invalidate() {
    _scene = null;
  }

  void _reportCamera(double side) {
    if (side > 0) {
      widget.onCamera?.call(
        atlasGlobeCamera(_longitude, _latitude, side * .47 * _zoom),
      );
    }
  }

  void _changeZoom(double value) => setState(() {
    _zoom = value.clamp(_minimumZoom, _maximumZoom);
    _invalidate();
  });

  void _onPointerSignal(PointerSignalEvent event) {
    // Flutter Web delivers trackpad pinch as incremental scale signals.
    if (event is PointerScaleEvent) {
      if (event.scale.isFinite && event.scale > 0 && event.scale != 1) {
        _changeZoom(_zoom * event.scale);
      }
      return;
    }
    if (event is! PointerScrollEvent) return;
    // Browsers report wheel deltas in logical pixels.  Keep the response
    // deliberately small so a trackpad does not jump across the globe.
    final amount = event.scrollDelta.dy;
    if (amount == 0) return;
    _changeZoom(_zoom * math.pow(0.999, amount).toDouble());
  }

  void _beginScale() {
    _startZoom = _zoom;
    _scalePointerCount = null;
  }

  void _endScale() {
    _scalePointerCount = null;
    _startZoom = _zoom;
  }

  void _panZoomUpdate(Offset delta, double scale, {int? pointerCount}) {
    final size = _sceneSize;
    if (size == null || size.isEmpty || !scale.isFinite || scale <= 0) return;
    // On 1→2→1 transitions Flutter may re-base ScaleUpdateDetails.scale.
    // Re-base our origin as well so the globe does not jump back to the
    // beginning of the gesture.
    if (pointerCount != null &&
        _scalePointerCount != null &&
        pointerCount != _scalePointerCount) {
      _startZoom = _zoom / scale;
    }
    _scalePointerCount = pointerCount ?? _scalePointerCount;
    final radius = size.shortestSide * .47 * _zoom;
    setState(() {
      if (delta != Offset.zero) {
        _longitude = (_longitude - delta.dx / radius * 180 / math.pi) % 360;
        _latitude = (_latitude + delta.dy / radius * 180 / math.pi).clamp(
          -85,
          85,
        );
      }
      final requested = _startZoom * scale;
      _zoom = requested.clamp(_minimumZoom, _maximumZoom);
      if (requested != _zoom) _startZoom = _zoom / scale;
      _invalidate();
    });
  }

  _Scene _getScene(Size size) {
    if (_scene != null && _sceneSize == size) return _scene!;
    final radius = math.min(size.width, size.height) * 0.47 * _zoom;
    final center = Offset(size.width / 2, size.height / 2);
    final lon = _longitude * math.pi / 180, lat = _latitude * math.pi / 180;
    final sl = math.sin(lon),
        cl = math.cos(lon),
        sp = math.sin(lat),
        cp = math.cos(lat);
    _Projected project(_Vector p) {
      final x = p.x * cl - p.z * sl;
      final z = p.x * sl + p.z * cl;
      return _Projected(x, z * sp - p.y * cp, z * cp + p.y * sp);
    }

    Offset point(_Projected p) => center + Offset(p.x * radius, p.y * radius);
    Offset horizon(_Projected a, _Projected b) {
      final t = a.depth / (a.depth - b.depth);
      final x = a.x + (b.x - a.x) * t, y = a.y + (b.y - a.y) * t;
      final length = math.sqrt(x * x + y * y);
      if (length < 1e-12) return center + Offset(radius, 0);
      return center + Offset(x / length * radius, y / length * radius);
    }

    Path geometry(List<List<List<_Vector>>> polygons) {
      final result = Path()..fillType = PathFillType.evenOdd;
      for (final polygon in polygons) {
        for (final ring in polygon) {
          if (ring.length < 3) continue;
          final points = [for (final v in ring) project(v)];
          final firstBack = points.indexWhere((p) => p.depth < 0);
          if (firstBack < 0) {
            final start = point(points.first);
            result.moveTo(start.dx, start.dy);
            for (final p in points.skip(1)) {
              final v = point(p);
              result.lineTo(v.dx, v.dy);
            }
            result.close();
            continue;
          }
          Offset? entry;
          for (var step = 1; step <= points.length; step++) {
            final a = points[(firstBack + step - 1) % points.length];
            final b = points[(firstBack + step) % points.length];
            if (a.depth < 0 && b.depth >= 0) {
              entry = horizon(a, b);
              result.moveTo(entry.dx, entry.dy);
              final v = point(b);
              result.lineTo(v.dx, v.dy);
            } else if (a.depth >= 0 && b.depth >= 0 && entry != null) {
              final v = point(b);
              result.lineTo(v.dx, v.dy);
            } else if (a.depth >= 0 && b.depth < 0 && entry != null) {
              final exit = horizon(a, b);
              result.lineTo(exit.dx, exit.dy);
              final startAngle = math.atan2(
                exit.dy - center.dy,
                exit.dx - center.dx,
              );
              final endAngle = math.atan2(
                entry.dy - center.dy,
                entry.dx - center.dx,
              );
              var sweep = endAngle - startAngle;
              while (sweep > math.pi) {
                sweep -= 2 * math.pi;
              }
              while (sweep < -math.pi) {
                sweep += 2 * math.pi;
              }
              result.arcTo(
                Rect.fromCircle(center: center, radius: radius),
                startAngle,
                sweep,
                false,
              );
              result.close();
              entry = null;
            }
          }
        }
      }
      return result;
    }

    const colors = [
      Color(0xff9fc9bd),
      Color(0xffe0b77c),
      Color(0xff9bb8cd),
      Color(0xffc8b0cb),
      Color(0xffbdd09a),
      Color(0xffd5a69a),
    ];
    final grid = Path();
    for (final arc in _graticule) {
      var first = true;
      for (final v in arc) {
        final projected = project(v);
        if (projected.depth < 0) {
          first = true;
          continue;
        }
        final screen = point(projected);
        if (first) {
          grid.moveTo(screen.dx, screen.dy);
        } else {
          grid.lineTo(screen.dx, screen.dy);
        }
        first = false;
      }
    }
    final controlLines = Path();
    for (final line in _controlLines) {
      final points = line.map(project).toList();
      final segment = Path();
      for (var i = 1; i < points.length; i++) {
        final previous = points[i - 1], current = points[i];
        if (previous.depth < 0 && current.depth < 0) continue;
        if (i == 1 || previous.depth < 0) {
          final start = previous.depth < 0
              ? horizon(previous, current)
              : point(previous);
          segment.moveTo(start.dx, start.dy);
        }
        final end = current.depth < 0
            ? horizon(previous, current)
            : point(current);
        segment.lineTo(end.dx, end.dy);
      }
      for (final metric in segment.computeMetrics()) {
        for (var start = 0.0; start < metric.length; start += 6) {
          controlLines.addPath(
            metric.extractPath(start, math.min(start + 3.6, metric.length)),
            Offset.zero,
          );
        }
      }
    }
    _sceneSize = size;
    return _scene = _Scene(
      geometry(_land),
      [
        for (final item in _polities)
          (
            item.$1,
            geometry(item.$2),
            colors[item.$1.codeUnits.fold<int>(
              0,
              (n, c) => (n * 31 + c) % colors.length,
            )],
          ),
      ],
      radius,
      center,
      grid,
      controlLines,
    );
  }

  @override
  Widget build(BuildContext context) {
    final russian =
        widget.russian ??
        (Localizations.localeOf(context).languageCode == 'ru');
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        if (!_restoredZoom && !size.isEmpty) {
          _restoredZoom = true;
          if (widget.initialCamera case final camera?) {
            _zoom = atlasGlobeRadius(camera) / (size.shortestSide * .47);
            _minimumZoom = math.min(_minimumZoom, _zoom);
            _maximumZoom = math.max(_maximumZoom, _zoom);
          }
        }
        _reportCamera(size.shortestSide);
        final scene = _getScene(size);
        String? polityAt(Offset point) {
          if ((point - scene.center).distance > scene.radius) return null;
          String? overlay;
          for (final (name, path, _) in scene.polities.reversed) {
            if (!path.contains(point)) continue;
            if (!name.startsWith('(')) return name;
            overlay ??= name;
          }
          return overlay;
        }

        Offset? screenPoint(double longitude, double latitude) {
          final point = projectGlobePoint(
            longitude,
            latitude,
            _longitude,
            _latitude,
          );
          return point == null ? null : scene.center + point * scene.radius;
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            // Keep the sky out of the moving sphere's clip and shader pass.
            const RepaintBoundary(
              key: ValueKey('globe-sky'),
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xff030c19),
                    image: DecorationImage(
                      image: AssetImage('assets/quizipedia/globe-night.webp'),
                      fit: BoxFit.cover,
                      alignment: Alignment(-.48, 0),
                    ),
                  ),
                ),
              ),
            ),
            Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (_) => flight.stop(),
              onPointerSignal: _onPointerSignal,
              onPointerPanZoomStart: (_) => _beginScale(),
              onPointerPanZoomUpdate: (d) =>
                  _panZoomUpdate(d.panDelta, d.scale),
              child: RawGestureDetector(
                behavior: HitTestBehavior.opaque,
                gestures: {
                  _GlobeScaleRecognizer:
                      GestureRecognizerFactoryWithHandlers<
                        _GlobeScaleRecognizer
                      >(_GlobeScaleRecognizer.new, (recognizer) {
                        recognizer.onStart = (_) => _beginScale();
                        recognizer.onUpdate = (details) => _panZoomUpdate(
                          details.focalPointDelta,
                          details.scale,
                          pointerCount: details.pointerCount,
                        );
                        recognizer.onEnd = (_) => _endScale();
                      }),
                },
                child: MouseRegion(
                  onHover: widget.onHover == null
                      ? null
                      : (event) =>
                            widget.onHover!(polityAt(event.localPosition)),
                  onExit: widget.onHover == null
                      ? null
                      : (_) => widget.onHover!(null),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    excludeFromSemantics: true,
                    onSecondaryTapUp: (event) => widget.onContext?.call(
                      polityAt(event.localPosition),
                      event.globalPosition,
                    ),
                    onTapUp: (details) {
                      final selection = polityAt(details.localPosition);
                      setState(() => _selected = selection);
                      widget.onSelect(selection);
                    },
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRect(
                          child: CustomPaint(
                            painter: _GlobePainter(
                              scene,
                              _selected,
                              relief: widget.relief,
                              shader: _terrainShader,
                              longitude: _longitude,
                              latitude: _latitude,
                            ),
                            size: Size.infinite,
                          ),
                        ),
                        if (widget.worldOverlays case final overlays?)
                          overlays(
                            size,
                            atlasGlobeCamera(
                              _longitude,
                              _latitude,
                              scene.radius,
                            ).zoom,
                            screenPoint,
                          ),
                        HistoryMapPins(
                          size: size,
                          pins: widget.eventPins,
                          polityLabels: widget.polityLabels,
                          showPolityNames: widget.showPolityNames,
                          projectPolity: screenPoint,
                          obstacles: [
                            Rect.fromLTWH(
                              0,
                              0,
                              size.width,
                              widget.topControlsHeight,
                            ),
                            AtlasCameraControls.bounds(
                              size,
                              search: widget.onSearch != null,
                            ).inflate(3),
                          ],
                          focus: widget.focus,
                          russian: widget.russian ?? russian,
                          caption: widget.focusCaption ?? widget.focusRegion,
                          project: (pin) =>
                              screenPoint(pin.longitude, pin.latitude),
                          onOpen: (pins) {
                            if (pins.length > 1 && widget.onGroupTap != null) {
                              widget.onGroupTap!(pins);
                            } else {
                              widget.onEventTap?.call(pins.first);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: AtlasCameraControls(
                russian: russian,
                viewport: size,
                showSearch: widget.onSearch != null,
                onSearch: widget.onSearch,
                onFit: () {
                  flight.stop();
                  setState(() {
                    _longitude = widget.focus?.longitude ?? 15;
                    _latitude = widget.focus?.latitude ?? 30;
                    _zoom = 1;
                    _invalidate();
                  });
                },
                onZoomIn: () => _changeZoom(_zoom * 1.25),
                onZoomOut: () => _changeZoom(_zoom / 1.25),
              ),
            ),
          ],
        );
      },
    );
  }
}

// Two contacts on the map explicitly request zoom. Claim the scale gesture
// immediately so small, deliberate pinches also move the globe.
class _GlobeScaleRecognizer extends ScaleGestureRecognizer {
  _GlobeScaleRecognizer()
    : super(
        supportedDevices: const {
          PointerDeviceKind.touch,
          PointerDeviceKind.mouse,
          PointerDeviceKind.stylus,
          PointerDeviceKind.invertedStylus,
        },
      );
  @override
  void handleEvent(PointerEvent event) {
    super.handleEvent(event);
    if (event is PointerDownEvent && pointerCount == 2) {
      resolve(GestureDisposition.accepted);
    }
  }
}

class _GlobePainter extends CustomPainter {
  const _GlobePainter(
    this.scene,
    this.selected, {
    this.relief,
    this.shader,
    required this.longitude,
    required this.latitude,
  });
  final _Scene scene;
  final String? selected;
  final ui.Image? relief;
  final ui.FragmentShader? shader;
  final double longitude, latitude;
  @override
  void paint(Canvas canvas, Size size) {
    final halo = scene.radius + 38;
    canvas.drawCircle(
      scene.center,
      halo,
      Paint()
        ..shader = ui.Gradient.radial(
          scene.center,
          halo,
          const [Color(0x00085492), Color(0x8858bef2), Color(0x00085492)],
          [0.0, scene.radius / halo, 1.0],
        ),
    );
    final globe = Path()
      ..addOval(Rect.fromCircle(center: scene.center, radius: scene.radius));
    canvas.save();
    canvas.clipPath(globe);
    final surface = shader;
    final textured = surface != null && relief != null;
    if (textured) {
      surface
        ..setFloat(0, scene.center.dx)
        ..setFloat(1, scene.center.dy)
        ..setFloat(2, scene.radius)
        ..setFloat(3, longitude * math.pi / 180)
        ..setFloat(4, latitude * math.pi / 180)
        ..setImageSampler(0, relief!);
      canvas.drawCircle(scene.center, scene.radius, Paint()..shader = surface);
    } else {
      canvas.drawCircle(
        scene.center,
        scene.radius,
        Paint()
          ..shader = ui.Gradient.radial(
            scene.center - Offset(scene.radius * .3, scene.radius * .3),
            scene.radius * 1.5,
            [const Color(0xffc9d4bd), const Color(0xff647d67)],
          ),
      );
    }
    canvas.drawPath(
      scene.grid,
      Paint()
        ..color = const Color(0x46647864)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .7,
    );
    if (!textured) {
      canvas.drawPath(scene.land, Paint()..color = const Color(0xffe6dfca));
    }
    final border = Paint()
      ..color = const Color(0xff557c75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .55;
    for (final (name, path, color) in scene.polities) {
      canvas.drawPath(
        path,
        Paint()..color = color.withValues(alpha: textured ? .30 : 1),
      );
      if (name != selected) canvas.drawPath(path, border);
    }
    if (selected != null) {
      border.color = const Color(0xff783e1f);
      for (final (name, path, _) in scene.polities) {
        if (name == selected) canvas.drawPath(path, border);
      }
    }
    canvas.drawPath(
      scene.controlLines,
      Paint()
        ..color = const Color(0xff615c63)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.35,
    );
    canvas.drawCircle(
      scene.center,
      scene.radius,
      Paint()
        ..shader = ui.Gradient.radial(
          scene.center - Offset(scene.radius * .26, scene.radius * .3),
          scene.radius * 1.35,
          const [Color(0x10ffffff), Color(0x00ffffff), Color(0x463e4534)],
          const [0.0, .52, 1.0],
        ),
    );
    canvas.restore();
    canvas.drawCircle(
      scene.center,
      scene.radius,
      Paint()
        ..color = const Color(0xff9ed3dd)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant _GlobePainter oldDelegate) =>
      !identical(scene, oldDelegate.scene) ||
      selected != oldDelegate.selected ||
      shader != oldDelegate.shader ||
      !identical(relief, oldDelegate.relief);
}
