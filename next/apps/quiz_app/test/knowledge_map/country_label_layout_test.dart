import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/knowledge_map/country_label_layout.dart';

import 'dart:convert';
import 'dart:io';

void main() {
  const view = GeoViewport(west: 0, east: 10, south: 0, north: 10);
  test(
    'keeps a visible anchor across pans and moves it away from the edge',
    () {
      final label = {
        'properties': {'country_id': 'FR'},
        'geometry': {
          'coordinates': [5, 5],
        },
      };
      final outline = {
        'properties': {'country_id': 'FR'},
        'geometry': {
          'type': 'Polygon',
          'coordinates': [
            [
              [0, 2],
              [12, 2],
              [12, 8],
              [0, 8],
              [0, 2],
            ],
          ],
        },
      };
      const small = GeoViewport(west: 0.5, east: 10.5, south: 0, north: 10);
      const large = GeoViewport(west: 3.5, east: 13.5, south: 0, north: 10);
      Map<String, (double, double)> labelsIn(
        GeoViewport next, {
        Map<String, (double, double)> preferred = const {},
      }) => visibleCountryLabelAnchors(
        [label],
        [outline],
        next,
        previous: const {'FR': (5, 5)},
        preferred: preferred,
        safeViewport: GeoViewport(
          west: next.west + 2,
          east: next.east - 2,
          south: 1,
          north: 9,
        ),
        retainViewport: GeoViewport(
          west: next.west + 1,
          east: next.east - 1,
          south: 1,
          north: 9,
        ),
      );
      expect(labelsIn(small)['FR'], (5.0, 5.0));
      expect(labelsIn(large)['FR'], (5.0, 5.0));
      const preferred = {'FR': (8.0, 5.0)};
      expect(labelsIn(large, preferred: preferred)['FR'], (5.0, 5.0));
      const shifted = GeoViewport(west: 6, east: 16, south: 0, north: 10);
      expect(labelsIn(shifted, preferred: preferred)['FR'], (8.0, 5.0));
      expect(labelsIn(shifted)['FR'], (10.0, 5.0));
    },
  );

  test('retention bounds work on both sides of the date line', () {
    const next = GeoViewport(west: 172, east: -168, south: 0, north: 15);
    expect(next.contains(178, 5), isTrue);
    expect(next.contains(-178, 5), isTrue);
    expect(next.contains(-160, 5), isFalse);
  });

  test('keeps visible anchors until they approach the viewport edge', () {
    final labels = [
      for (final id in ['a', 'b', 'new'])
        {
          'properties': {'country_id': id},
          'geometry': {
            'coordinates': [3, 3],
          },
        },
    ];
    final outlines = [
      for (final label in labels)
        {
          'properties': label['properties'],
          'geometry': {
            'type': 'Polygon',
            'coordinates': [
              [
                [1, 4],
                [3, 4],
                [3, 6],
                [1, 6],
                [1, 4],
              ],
            ],
          },
        },
    ];
    final result = visibleCountryLabelAnchors(
      labels,
      outlines,
      view,
      previous: {'a': (5.0, 5.0), 'b': (0.5, 5.0), 'gone': (4.0, 4.0)},
      safeViewport: const GeoViewport(west: 1, east: 9, south: 1, north: 9),
    );
    expect(result, {'a': (5.0, 5.0), 'b': (2.0, 5.0), 'new': (2.0, 5.0)});
    final selected = visibleCountryLabelAnchors(
      labels,
      outlines,
      view,
      selectedId: 'b',
      previous: const {'b': (0.5, 5.0)},
      safeViewport: const GeoViewport(west: 1, east: 9, south: 1, north: 9),
    )['b']!;
    expect(selected.$1, closeTo(1, .001));
    expect(selected.$2, closeTo(5, .001));
    final clipped = visibleCountryLabelAnchors(
      labels,
      outlines,
      const GeoViewport(west: 2.5, east: 12.5, south: 0, north: 10),
      previous: const {'b': (2.8, 5.0)},
      safeViewport: const GeoViewport(west: 4, east: 11, south: 1, north: 9),
    );
    expect(clipped['b'], (2.8, 5.0));
  });
  test(
    'anchors near the edge move into the visible interior when possible',
    () {
      final shape = {
        'properties': {'country_id': 'FR'},
        'geometry': {
          'type': 'Polygon',
          'coordinates': [
            [
              [0, 3],
              [3, 3],
              [3, 7],
              [0, 7],
              [0, 3],
            ],
          ],
        },
      };
      final labels = [
        {
          'properties': {'country_id': 'FR'},
          'geometry': {
            'coordinates': [0.2, 5],
          },
        },
      ];
      const safe = GeoViewport(west: 2, east: 8, south: 2, north: 8);
      final anchor = visibleCountryLabelAnchors(
        labels,
        [shape],
        view,
        safeViewport: safe,
      )['FR']!;
      expect(anchor.$1, inInclusiveRange(2, 3));
      expect(anchor.$2, inInclusiveRange(3, 7));
    },
  );
  test('keeps an antimeridian island at the edge of a world view', () {
    const world = GeoViewport(west: -180, east: 180, south: -30, north: 30);
    final point = countryLabelAnchor({
      'geometry': {
        'type': 'Polygon',
        'coordinates': [
          [
            [175, -5],
            [-175, -5],
            [-175, 5],
            [175, 5],
            [175, -5],
          ],
        ],
      },
    }, world);
    expect(point, isNotNull);
    expect(point!.longitude.abs(), greaterThanOrEqualTo(175));
  });
  test(
    'does not move Canada onto Russia when the view crosses the date line',
    () {
      final data = jsonDecode(
        File('assets/quizipedia/map_v2/countries.geojson').readAsStringSync(),
      ) as Map;
      final features = data['features'] as List;
      final canada = features.firstWhere((f) => f['id'] == 'CA') as Map;
      const cross = GeoViewport(west: -40, east: -140, south: 0, north: 80);
      final point = countryLabelAnchor(canada, cross);
      if (point != null) expect(point.longitude, inInclusiveRange(-180, -140));
      final russia = features.firstWhere((f) => f['id'] == 'RU') as Map;
      final russiaPoint = countryLabelAnchor(russia, cross);
      expect(russiaPoint, isNotNull);
      expect(russiaPoint!.longitude, inInclusiveRange(20, 180));
    },
  );
  test('uses the full outline instead of the first rendered tile fragment', () {
    final label = {
      'properties': {'country_id': 'RU'},
      'geometry': {
        'coordinates': [1, 1],
      },
    };
    Map polygon(List<List<int>> ring) => {
      'properties': {'country_id': 'RU'},
      'geometry': {
        'type': 'Polygon',
        'coordinates': [ring],
      },
    };
    final fragment = polygon([
      [0, 0],
      [1, 0],
      [1, 1],
      [0, 1],
      [0, 0],
    ]);
    final full = polygon([
      [0, 0],
      [8, 0],
      [8, 8],
      [0, 8],
      [0, 0],
    ]);
    final result = visibleCountryLabelAnchors(
      [label],
      [fragment],
      view,
      fullOutlines: [full],
    );
    expect(result['RU']!.$1, closeTo(4, .01));
  });
  test(
    'centers the label on the largest visible part, not its first island',
    () {
      final p = countryLabelAnchor({
        'geometry': {
          'type': 'MultiPolygon',
          'coordinates': [
            [
              [
                [0, 0],
                [1, 0],
                [1, 1],
                [0, 1],
                [0, 0],
              ],
            ],
            [
              [
                [2, 2],
                [8, 2],
                [8, 8],
                [2, 8],
                [2, 2],
              ],
            ],
          ],
        },
      }, view)!;
      expect(p.longitude, closeTo(5, .01));
      expect(p.latitude, closeTo(5, .01));
    },
  );

  test('places a new country label inside its visible outline', () {
    final labels = [
      {
        'properties': {'country_id': 'RU'},
        'geometry': {
          'coordinates': [1, 1],
        },
      },
    ];
    final visible = [
      {
        'properties': {'country_id': 'RU'},
        'geometry': {
          'type': 'Polygon',
          'coordinates': [
            [
              [0, 0],
              [8, 0],
              [8, 8],
              [0, 8],
              [0, 0],
            ],
          ],
        },
      },
    ];
    final point = visibleCountryLabelAnchors(labels, visible, view)['RU']!;
    expect(point.$1, closeTo(4, .01));
    expect(point.$2, closeTo(4, .01));
  });
  test('relocates an offscreen label to the visible country fragment', () {
    final labels = [
      {
        'properties': {'country_id': 'FR'},
        'geometry': {
          'type': 'Point',
          'coordinates': [-10.0, 5.0],
        },
      },
    ];
    final visible = [
      {
        'properties': {'country_id': 'FR'},
        'geometry': {
          'type': 'Polygon',
          'coordinates': [
            [
              [-20, 2],
              [2, 2],
              [2, 8],
              [-20, 8],
              [-20, 2],
            ],
          ],
        },
      },
    ];
    final anchors = visibleCountryLabelAnchors(labels, visible, view);
    expect(anchors.keys, contains('FR'));
    expect(anchors['FR']!.$1, inInclusiveRange(0, 2));
    expect(anchors['FR']!.$2, inInclusiveRange(2, 8));
  });

  test('clips a country edge when centroid is outside viewport', () {
    final p = countryLabelAnchor({
      'geometry': {
        'type': 'Polygon',
        'coordinates': [
          [
            [-5, 2],
            [5, 2],
            [5, 8],
            [-5, 8],
            [-5, 2],
          ],
        ],
      },
    }, view);
    expect(p, isNotNull);
    expect(p!.longitude, inInclusiveRange(0, 10));
    expect(p.latitude, inInclusiveRange(0, 10));
  });

  test('uses viewport center when viewport is inside a polygon', () {
    final p = countryLabelAnchor({
      'geometry': {
        'type': 'Polygon',
        'coordinates': [
          [
            [-20, -20],
            [20, -20],
            [20, 20],
            [-20, 20],
            [-20, -20],
          ],
        ],
      },
    }, view);
    expect(p!.longitude, closeTo(5, 0.001));
    expect(p.latitude, closeTo(5, 0.001));
  });

  test('handles antimeridian viewport', () {
    const v = GeoViewport(west: 170, east: -170, south: -10, north: 10);
    final p = countryLabelAnchor({
      'geometry': {
        'type': 'Polygon',
        'coordinates': [
          [
            [175, -5],
            [-175, -5],
            [-175, 5],
            [175, 5],
            [175, -5],
          ],
        ],
      },
    }, v);
    expect(p, isNotNull);
    expect(v.contains(p!.longitude, p.latitude), isTrue);
  });

  test('does not average separate islands into ocean', () {
    final p = countryLabelAnchor({
      'geometry': {
        'type': 'MultiPolygon',
        'coordinates': [
          [
            [
              [1, 1],
              [2, 1],
              [2, 2],
              [1, 2],
              [1, 1],
            ],
          ],
          [
            [
              [8, 8],
              [9, 8],
              [9, 9],
              [8, 9],
              [8, 8],
            ],
          ],
        ],
      },
    }, view);
    expect(p, isNotNull);
    expect(p!.longitude, inInclusiveRange(1, 2));
  });

  test('does not use a point inside a polygon hole', () {
    final p = countryLabelAnchor({
      'geometry': {
        'type': 'Polygon',
        'coordinates': [
          [
            [-20, -20],
            [20, -20],
            [20, 20],
            [-20, 20],
            [-20, -20],
          ],
          [
            [-2, -2],
            [2, -2],
            [2, 2],
            [-2, 2],
            [-2, -2],
          ],
        ],
      },
    }, view);
    expect(p, isNotNull);
    expect(p!.longitude.abs() >= 2 || p.latitude.abs() >= 2, isTrue);
  });
}
