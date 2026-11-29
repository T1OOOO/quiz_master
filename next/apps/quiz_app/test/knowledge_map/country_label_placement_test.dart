import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/knowledge_map/country_label_placement.dart';

void main() {
  test(
    'offers nearby centers that leave existing map labels and flags clear',
    () {
      const viewport = Rect.fromLTWH(0, 0, 361, 682);
      const artwork = Size(94, 80);
      const anchor = Offset(217, 284);
      final occupied = [
        countryLabelBounds(const Offset(166, 275), const Size(170, 80), .5),
        Rect.fromCenter(center: const Offset(218, 330), width: 12, height: 12),
      ];
      expect(
        occupied.first.overlaps(countryLabelBounds(anchor, artwork, .5)),
        isTrue,
      );
      final candidates = nearbyCountryLabelCenters(
        anchor,
        artwork,
        .5,
        viewport,
        occupied,
      ).toList();
      expect(candidates, isNotEmpty);
      for (final center in candidates) {
        final bounds = countryLabelBounds(center, artwork, .5);
        expect((center - anchor).distance, lessThanOrEqualTo(32));
        expect(viewport.contains(bounds.topLeft), isTrue);
        expect(viewport.contains(bounds.bottomRight), isTrue);
        expect(occupied.any(bounds.overlaps), isFalse);
      }
      expect(
        nearbyCountryLabelCenters(anchor, artwork, .5, viewport, [viewport]),
        isEmpty,
      );
    },
  );
}
