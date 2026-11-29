/// Geometry helpers for placing country labels in the visible outline.
/// Coordinates are GeoJSON [longitude, latitude].
class GeoViewport {
  const GeoViewport({
    required this.west,
    required this.east,
    required this.south,
    required this.north,
  });
  final double west, east, south, north;
  bool contains(double lon, double lat) =>
      lat >= south && lat <= north && _x(lon) >= 0 && _x(lon) <= _width;
  double get _width => east >= west ? east - west : east + 360 - west;
  bool changedSubstantiallySince(GeoViewport previous) {
    const change = .25;
    final height = north - south;
    final previousHeight = previous.north - previous.south;
    final moveX = _normalize(
      west + _width / 2 - previous.west - previous._width / 2,
    ).abs();
    final moveY = ((south + north - previous.south - previous.north) / 2).abs();
    return moveX > previous._width * change ||
        moveY > previousHeight * change ||
        (_width - previous._width).abs() > previous._width * change ||
        (height - previousHeight).abs() > previousHeight * change;
  }

  double _x(double lon) {
    var x = lon;
    while (x < west) {
      x += 360;
    }
    while (x > west + 360) {
      x -= 360;
    }
    return x - west;
  }
}

/// Finds a point inside the visible portion of a GeoJSON Polygon/MultiPolygon.
/// Returns null for malformed or non-polygon geometry.
({double longitude, double latitude})? countryLabelAnchor(
  Map feature,
  GeoViewport viewport,
) {
  final geometry = feature['geometry'];
  if (geometry is! Map) return null;
  final type = geometry['type'];
  final raw = geometry['coordinates'];
  if (raw is! List) return null;
  final polygons = type == 'Polygon'
      ? [raw]
      : type == 'MultiPolygon'
      ? raw
      : const [];
  ({double longitude, double latitude})? best;
  var bestArea = -1.0;
  for (final polygon in polygons) {
    if (polygon is! List || polygon.isEmpty) continue;
    final rings = polygon.whereType<List>().map(_points).toList();
    if (rings.isEmpty || rings.first.length < 3) continue;
    final projected = <List<(double, double)>>[];
    for (final ring in rings) {
      if (ring.isEmpty) continue;
      final points = <(double, double)>[];
      var previous = viewport._x(ring.first.$1);
      if (projected.isNotEmpty) {
        previous = _continuousX(previous, projected.first.first.$1);
      }
      for (final p in ring) {
        final x = _continuousX(viewport._x(p.$1), previous);
        points.add((x, p.$2));
        previous = x;
      }
      projected.add(points);
    }
    for (final shift in [-360.0, 0.0, 360.0]) {
      var clipped = projected.first.map((p) => (p.$1 + shift, p.$2)).toList();
      for (var edge = 0; edge < 4; edge++) {
        clipped = _clipPolygon(clipped, edge, viewport);
      }
      if (clipped.isEmpty) continue;
      var area = 0.0, cx = 0.0, cy = 0.0;
      for (var i = 0; i < clipped.length; i++) {
        final a = clipped[i], b = clipped[(i + 1) % clipped.length];
        final cross = a.$1 * b.$2 - b.$1 * a.$2;
        area += cross;
        cx += (a.$1 + b.$1) * cross;
        cy += (a.$2 + b.$2) * cross;
      }
      final size = area.abs();
      if (size <= bestArea) continue;
      final minX = clipped.map((p) => p.$1).reduce((a, b) => a < b ? a : b);
      final maxX = clipped.map((p) => p.$1).reduce((a, b) => a > b ? a : b);
      final minY = clipped.map((p) => p.$2).reduce((a, b) => a < b ? a : b);
      final maxY = clipped.map((p) => p.$2).reduce((a, b) => a > b ? a : b);
      final targetX = area.abs() > 1e-12 ? cx / (3 * area) : (minX + maxX) / 2;
      final targetY = area.abs() > 1e-12 ? cy / (3 * area) : (minY + maxY) / 2;
      bool inside(double x, double y) {
        if (!_insideXY(x, y, clipped)) return false;
        for (final hole in projected.skip(1)) {
          final shifted = hole.map((p) => (p.$1 + shift, p.$2)).toList();
          if (_insideXY(x, y, shifted)) return false;
        }
        return true;
      }

      double? x, y;
      if (inside(targetX, targetY)) {
        x = targetX;
        y = targetY;
      } else {
        var distance = double.infinity;
        for (var iy = 0; iy < 9; iy++) {
          for (var ix = 0; ix < 9; ix++) {
            final px = minX + (maxX - minX) * (ix + .5) / 9;
            final py = minY + (maxY - minY) * (iy + .5) / 9;
            final d =
                (px - targetX) * (px - targetX) +
                (py - targetY) * (py - targetY);
            if (d < distance && inside(px, py)) {
              x = px;
              y = py;
              distance = d;
            }
          }
        }
      }
      if (x != null && y != null) {
        bestArea = size;
        best = (longitude: _normalize(viewport.west + x), latitude: y);
      }
    }
  }
  return best;
}

List<(double, double)> _clipPolygon(
  List<(double, double)> input,
  int edge,
  GeoViewport v,
) {
  if (input.isEmpty) return input;
  bool inside((double, double) p) => switch (edge) {
    0 => p.$1 >= 0,
    1 => p.$1 <= v._width,
    2 => p.$2 >= v.south,
    _ => p.$2 <= v.north,
  };
  (double, double) intersect((double, double) a, (double, double) b) {
    if (edge < 2) {
      final x = edge == 0 ? 0.0 : v._width;
      return (x, a.$2 + (b.$2 - a.$2) * (x - a.$1) / (b.$1 - a.$1));
    }
    final y = edge == 2 ? v.south : v.north;
    return (a.$1 + (b.$1 - a.$1) * (y - a.$2) / (b.$2 - a.$2), y);
  }

  final result = <(double, double)>[];
  var previous = input.last;
  for (final current in input) {
    if (inside(current)) {
      if (!inside(previous)) result.add(intersect(previous, current));
      result.add(current);
    } else if (inside(previous)) {
      result.add(intersect(previous, current));
    }
    previous = current;
  }
  return result;
}

List<(double, double)> _points(List ring) => ring
    .map<(double, double)>((p) {
      if (p is List && p.length >= 2 && p[0] is num && p[1] is num) {
        return (p[0].toDouble(), p[1].toDouble());
      }
      return (double.nan, double.nan);
    })
    .where((p) => p.$1.isFinite && p.$2.isFinite)
    .toList();

bool _insideXY(double x, double y, List<(double, double)> ring) {
  if (ring.length < 3) return false;
  var inside = false;
  for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final a = ring[i], b = ring[j];
    if (((a.$2 > y) != (b.$2 > y)) &&
        x < (b.$1 - a.$1) * (y - a.$2) / (b.$2 - a.$2) + a.$1) {
      inside = !inside;
    }
  }
  return inside;
}

double _continuousX(double value, double reference) {
  var x = value;
  while (x - reference > 180) {
    x -= 360;
  }
  while (reference - x > 180) {
    x += 360;
  }
  return x;
}

double _normalize(double lon) => ((lon + 180) % 360 + 360) % 360 - 180;

({double longitude, double latitude})? _fitSelectedAnchor(
  Map outline,
  (double, double) anchor,
  GeoViewport safe,
) {
  const guard = .000002;
  if (safe._width <= 2 * guard || safe.north - safe.south <= 2 * guard) {
    return null;
  }
  final middle = safe.west + safe._width / 2;
  final lon = _normalize(
    middle +
        _normalize(anchor.$1 - middle)
            .clamp(guard - safe._width / 2, safe._width / 2 - guard),
  );
  final lat = anchor.$2.clamp(safe.south + guard, safe.north - guard);
  // Keep the nearest on-screen position only if it is still on this country.
  return countryLabelAnchor(
    outline,
    GeoViewport(
      west: lon - guard / 2,
      east: lon + guard / 2,
      south: lat - guard / 2,
      north: lat + guard / 2,
    ),
  );
}

Map<String, (double, double)> visibleCountryLabelAnchors(
  List<dynamic> labels,
  List<dynamic> visible,
  GeoViewport viewport, {
  List<dynamic>? fullOutlines,
  GeoViewport? safeViewport,
  Map<String, (double, double)> previous = const {},
  Map<String, (double, double)> preferred = const {},
  bool recenter = false,
  String? selectedId,
}) {
  final outlines = <String, Map>{};
  for (final item in visible) {
    if (item is! Map || item['properties'] is! Map) continue;
    final id = (item['properties'] as Map)['country_id'];
    if (id is String) outlines.putIfAbsent(id, () => item);
  }
  if (fullOutlines != null) {
    for (final item in fullOutlines) {
      if (item is! Map || item['properties'] is! Map) continue;
      final id = (item['properties'] as Map)['country_id'];
      if (id is String && outlines.containsKey(id)) outlines[id] = item;
    }
  }
  final result = <String, (double, double)>{};
  for (final item in labels) {
    if (item is! Map ||
        item['properties'] is! Map ||
        item['geometry'] is! Map) {
      continue;
    }
    final id = (item['properties'] as Map)['country_id'];
    final coords = (item['geometry'] as Map)['coordinates'];
    if (id is! String ||
        coords is! List ||
        coords.length < 2 ||
        coords[0] is! num ||
        coords[1] is! num ||
        !outlines.containsKey(id)) {
      continue;
    }
    // Preferred points have already been checked against the full outline.
    final fixed = preferred[id];
    if (fixed != null &&
        (safeViewport ?? viewport).contains(fixed.$1, fixed.$2)) {
      result[id] = fixed;
      continue;
    }
    final anchor = previous[id];
    final fits =
        anchor != null && safeViewport?.contains(anchor.$1, anchor.$2) == true;
    if (fits && !recenter) {
      result[id] = anchor;
      continue;
    }
    final outline = outlines[id]!;
    if (id == selectedId && !fits && anchor != null && safeViewport != null) {
      final point = _fitSelectedAnchor(outline, anchor, safeViewport);
      if (point != null) {
        result[id] = (point.longitude, point.latitude);
        continue;
      }
    }
    final interior = safeViewport == null
        ? null
        : countryLabelAnchor(outline, safeViewport);
    final point = interior ?? countryLabelAnchor(outline, viewport);
    if (fits &&
        (point == null ||
            (_normalize(point.longitude - anchor.$1).abs() <
                    viewport._width * .08 &&
                (point.latitude - anchor.$2).abs() <
                    (viewport.north - viewport.south) * .08))) {
      result[id] = anchor;
    } else if (point != null) {
      result[id] = (point.longitude, point.latitude);
    }
  }
  return result;
}
