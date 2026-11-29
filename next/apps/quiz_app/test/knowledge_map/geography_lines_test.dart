import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/knowledge_map/geography_lines.dart';

void main() {
  test('contains standard parallels with localized labels', () {
    expect(geographyLineDefinitions, hasLength(5));
    expect(
      geographyLineDefinitions.map((line) => line.id),
      containsAll(<String>[
        'equator',
        'tropic-of-cancer',
        'tropic-of-capricorn',
        'arctic-circle',
        'antarctic-circle',
      ]),
    );
    for (final line in geographyLineDefinitions) {
      expect(line.labelRu, isNotEmpty);
      expect(line.labelEn, isNotEmpty);
      expect(line.latitude, inInclusiveRange(-90, 90));
    }
  });

  test('splits every line at the antimeridian', () {
    final geoJson = geographyLinesGeoJson();
    final features = geoJson['features']! as List<Object?>;
    expect(features, hasLength(5));
    for (final raw in features) {
      final feature = raw! as Map<String, dynamic>;
      final geometry = feature['geometry']! as Map<String, dynamic>;
      expect(geometry['type'], 'MultiLineString');
      final segments = geometry['coordinates']! as List<Object?>;
      expect(segments, hasLength(2));
      for (var index = 0; index < segments.length; index++) {
        final segment = segments[index];
        final points = segment! as List<Object?>;
        expect(points.length, greaterThan(2));
        final longitudes = points.map((point) {
          final coordinate = point! as List<Object?>;
          return coordinate[0]! as double;
        }).toList();
        expect(longitudes.first, index == 0 ? -180 : 0);
        expect(longitudes.last, index == 0 ? 0 : 180);
        for (var i = 1; i < longitudes.length; i++) {
          expect(longitudes[i] - longitudes[i - 1], inInclusiveRange(1, 5));
        }
      }
    }
  });

  test('each parallel can be labelled in every longitude sector', () {
    final features = geographyLineLabelsGeoJson()['features']! as List<Object?>;
    expect(features, hasLength(geographyLineDefinitions.length * 36));
    for (final raw in features) {
      final feature = raw! as Map<String, dynamic>;
      expect(feature['geometry'], containsPair('type', 'Point'));
      final properties = feature['properties']! as Map<String, dynamic>;
      expect(properties['label_ru'], isNotEmpty);
      expect(properties['label_en'], isNotEmpty);
    }
    final ids = features.cast<Map>().map((feature) => feature['id']).toSet();
    expect(ids, hasLength(features.length));
  });
}
