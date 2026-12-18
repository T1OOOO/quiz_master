import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

/// Installs a small, fully local relief underlay below the map's data layers.
///
/// The four images are deliberately coarse and contain no labels. They are
/// useful for orientation at world and regional zooms, while the normal map
/// layers remain responsible for country, river, and place detail. Calling
/// [install] is safe to fire-and-forget after the first frame. A later call
/// supersedes an earlier one, so a disposed or rapidly recreated map cannot
/// receive stale layers.
class ReliefBasemap {
  ReliefBasemap();

  // The images are static application assets. Sharing the pending read also
  // prevents a quick leave-and-return from issuing four duplicate web fetches.
  static final Map<String, Future<Uint8List>> _assetCache = {};

  int _generation = 0;

  Future<void> install(
    MapLibreMapController controller, {
    String? belowLayerId,
  }) async {
    final generation = ++_generation;
    // LatLng wraps +180 to -180. Keep each image on its own hemisphere.
    const edge = 179.999999;
    final quadrants = <_ReliefQuadrant>[
      _ReliefQuadrant(
        'nw',
        const LatLngQuad(
          topLeft: LatLng(85.0511287798, -edge),
          topRight: LatLng(85.0511287798, 0),
          bottomRight: LatLng(0, 0),
          bottomLeft: LatLng(0, -edge),
        ),
      ),
      _ReliefQuadrant(
        'ne',
        const LatLngQuad(
          topLeft: LatLng(85.0511287798, 0),
          topRight: LatLng(85.0511287798, edge),
          bottomRight: LatLng(0, edge),
          bottomLeft: LatLng(0, 0),
        ),
      ),
      _ReliefQuadrant(
        'sw',
        const LatLngQuad(
          topLeft: LatLng(0, -edge),
          topRight: LatLng(0, 0),
          bottomRight: LatLng(-85.0511287798, 0),
          bottomLeft: LatLng(-85.0511287798, -edge),
        ),
      ),
      _ReliefQuadrant(
        'se',
        const LatLngQuad(
          topLeft: LatLng(0, 0),
          topRight: LatLng(0, edge),
          bottomRight: LatLng(-85.0511287798, edge),
          bottomLeft: LatLng(-85.0511287798, 0),
        ),
      ),
    ];
    late final List<Uint8List> bytes;
    try {
      bytes = await Future.wait(quadrants.map(_read));
    } catch (_) {
      // Relief is optional. Missing assets or a platform decoder failure
      // must never delay or break the normal vector map.
      return;
    }
    if (generation != _generation) return;

    for (var i = 0; i < quadrants.length; i++) {
      if (generation != _generation) return;
      final quadrant = quadrants[i];
      final sourceId = 'quiz-relief-${quadrant.id}';
      final layerId = 'quiz-relief-layer-${quadrant.id}';
      try {
        final imageBytes = bytes[i];
        if (kIsWeb) {
          await controller.addSource(
            sourceId,
            ImageSourceProperties(
              url: 'data:image/jpeg;base64,${base64Encode(imageBytes)}',
              coordinates: [
                for (final corner in [
                  quadrant.coordinates.topLeft,
                  quadrant.coordinates.topRight,
                  quadrant.coordinates.bottomRight,
                  quadrant.coordinates.bottomLeft,
                ])
                  [corner.longitude, corner.latitude],
              ],
            ),
          );
        } else {
          await controller.addImageSource(
            sourceId,
            imageBytes,
            quadrant.coordinates,
          );
        }
        await controller.addRasterLayer(
          sourceId,
          layerId,
          const RasterLayerProperties(
            rasterOpacity: [
              'interpolate',
              ['linear'],
              ['zoom'],
              3.5,
              0.32,
              5.8,
              0.0,
            ],
            rasterFadeDuration: 250,
          ),
          belowLayerId: belowLayerId,
          maxzoom: 8.0,
        );
      } catch (_) {
        // A map style may already contain the source during a hot reload.
        // Keep the normal vector map usable when an optional underlay fails.
      }
    }
  }

  Future<Uint8List> _read(_ReliefQuadrant quadrant) {
    final path = 'assets/quizipedia/relief/relief_${quadrant.id}.jpg';
    return _assetCache.putIfAbsent(path, () => _readAndCache(path));
  }

  static Future<Uint8List> _readAndCache(String path) async {
    try {
      final data = await rootBundle.load(path);
      return Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
    } catch (_) {
      // Do not retain an unsuccessful transient web read.
      _assetCache.remove(path);
      rethrow;
    }
  }
}

class _ReliefQuadrant {
  const _ReliefQuadrant(this.id, this.coordinates);

  final String id;
  final LatLngQuad coordinates;
}
