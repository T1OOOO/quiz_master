import 'package:maplibre_gl/maplibre_gl.dart';

import 'country_marker.dart';

/// Stable identifiers for the optional graticule/reference-line layer.
const geographyLinesSourceId = 'geography-reference-lines';
const geographyLinesLayerId = 'geography-reference-lines';
const geographyLineLabelsLayerId = 'geography-reference-labels';

/// The generated geometry follows Natural Earth 5.0.0's geographic-line
/// convention.  It is kept local so the first map frame never waits on a
/// network request.
const geographyLinesDatasetVersion = 'natural-earth-5.0.0-standard-parallels';
const geographyLinesSourceUrl =
    'https://www.naturalearthdata.com/downloads/50m-physical-vectors/';

class GeographyLineDefinition {
  const GeographyLineDefinition({
    required this.id,
    required this.latitude,
    required this.labelRu,
    required this.labelEn,
  });

  final String id;
  final double latitude;
  final String labelRu;
  final String labelEn;
}

const geographyLineDefinitions = <GeographyLineDefinition>[
  GeographyLineDefinition(
    id: 'equator',
    latitude: 0,
    labelRu: 'Экватор',
    labelEn: 'Equator',
  ),
  GeographyLineDefinition(
    id: 'tropic-of-cancer',
    latitude: 23.4366,
    labelRu: 'Тропик Рака',
    labelEn: 'Tropic of Cancer',
  ),
  GeographyLineDefinition(
    id: 'tropic-of-capricorn',
    latitude: -23.4366,
    labelRu: 'Тропик Козерога',
    labelEn: 'Tropic of Capricorn',
  ),
  GeographyLineDefinition(
    id: 'arctic-circle',
    latitude: 66.5634,
    labelRu: 'Северный полярный круг',
    labelEn: 'Arctic Circle',
  ),
  GeographyLineDefinition(
    id: 'antarctic-circle',
    latitude: -66.5634,
    labelRu: 'Южный полярный круг',
    labelEn: 'Antarctic Circle',
  ),
];

/// Sample each parallel for projection onto the globe and split it at the seam.
Map<String, dynamic> geographyLinesGeoJson() => {
  'type': 'FeatureCollection',
  'features': [
    for (final line in geographyLineDefinitions)
      {
        'type': 'Feature',
        'id': line.id,
        'properties': {
          'id': line.id,
          'kind': 'geographic-reference-line',
          'latitude': line.latitude,
          'label_ru': line.labelRu,
          'label_en': line.labelEn,
          'dataset_version': geographyLinesDatasetVersion,
        },
        'geometry': {
          'type': 'MultiLineString',
          'coordinates': [
            for (final start in [-180.0, 0.0])
              [
                for (var lon = start; lon <= start + 180; lon += 5)
                  [lon, line.latitude],
              ],
          ],
        },
      },
  ],
};

/// A label repeats on each parallel so it can be read from different angles.
Map<String, dynamic> geographyLineLabelsGeoJson() => {
  'type': 'FeatureCollection',
  'features': [
    for (final line in geographyLineDefinitions)
      for (var lon = -175; lon < 180; lon += 10)
        {
          'type': 'Feature',
          'id': '${line.id}-$lon',
          'properties': {
            'sprite': 'geography-${line.id}',
            'label_ru': line.labelRu,
            'label_en': line.labelEn,
          },
          'geometry': {
            'type': 'Point',
            'coordinates': [lon, line.latitude],
          },
        },
  ],
};

/// Installs the two style layers when the user enables geographic lines.
Future<void> installGeographyLines(
  MapLibreMapController controller, {
  required bool russian,
  String? belowLayerId,
}) async {
  for (final line in geographyLineDefinitions) {
    final image = await renderCountryMarker(
      name: russian ? line.labelRu : line.labelEn,
      water: true,
      pixelScale: 2,
    );
    await controller.addImage('geography-${line.id}', image);
  }
  await controller.addGeoJsonSource(
    geographyLinesSourceId,
    geographyLinesGeoJson(),
  );
  await controller.addLineLayer(
    geographyLinesSourceId,
    geographyLinesLayerId,
    const LineLayerProperties(
      lineColor: '#426860',
      lineOpacity: 0.68,
      lineWidth: 1.1,
      lineDasharray: [2.0, 2.0],
      lineCap: 'round',
      lineJoin: 'round',
    ),
    belowLayerId: belowLayerId,
  );
  await controller.addGeoJsonSource(
    geographyLineLabelsLayerId,
    geographyLineLabelsGeoJson(),
  );
  await controller.addSymbolLayer(
    geographyLineLabelsLayerId,
    geographyLineLabelsLayerId,
    const SymbolLayerProperties(
      iconImage: ['get', 'sprite'],
      iconSize: .5,
      iconAnchor: 'bottom',
      iconPadding: 5,
    ),
    belowLayerId: belowLayerId,
    minzoom: 1.5,
  );
}

Future<void> setGeographyLinesVisibility(
  MapLibreMapController controller,
  bool visible,
) async {
  await controller.setLayerVisibility(geographyLinesLayerId, visible);
  await controller.setLayerVisibility(geographyLineLabelsLayerId, visible);
}
