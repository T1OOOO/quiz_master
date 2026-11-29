import 'dart:math' as math;
import 'dart:ui';

import 'country_marker.dart';

Rect countryLabelBounds(Offset anchor, Size artwork, double scale) =>
    Rect.fromLTWH(
      anchor.dx - artwork.width * scale / 2,
      anchor.dy - 2 * compactCountryFlagCenterY * scale,
      artwork.width * scale,
      artwork.height * scale,
    ).inflate(1);

Iterable<Offset> nearbyCountryLabelCenters(
  Offset anchor,
  Size artwork,
  double scale,
  Rect viewport,
  List<Rect> occupied,
) sync* {
  for (var distance = 4.0; distance <= 32; distance += 4) {
    for (var direction = 0; direction < 16; direction++) {
      final angle = math.pi * direction / 8;
      final center = anchor + Offset.fromDirection(angle, distance);
      final bounds = countryLabelBounds(center, artwork, scale);
      if (viewport.contains(bounds.topLeft) &&
          viewport.contains(bounds.bottomRight) &&
          !occupied.any(bounds.overlaps)) {
        yield center;
      }
    }
  }
}
