import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/knowledge_map/map_state.dart';

import 'package:quiz_app/knowledge_map/landmarks_browser.dart';

void main() {
  test('map setup accepts immutable reference landmark properties twice', () {
    const source = <String, dynamic>{
      'properties': {
        'name': 'Landmark',
        'categories': ['museum'],
      },
    };
    for (var i = 0; i < 2; i++) {
      final feature = categorizedLandmark(source);
      expect(feature['properties']['name'], 'Landmark');
      expect(feature['properties']['map_category'], placeCategory(['museum']));
      expect(source['properties'], isNot(contains('map_category')));
    }
  });
  test('retries a temporary 503 map asset failure and recovers', () async {
    var calls = 0;
    final delays = <Duration>[];

    final value = await loadMapAssetWithRetry(() async {
      calls++;
      if (calls == 1) throw StateError('HTTP 503 Service Unavailable');
      return 'map-data';
    }, wait: (delay) async => delays.add(delay));

    expect(value, 'map-data');
    expect(calls, 2);
    expect(delays, [const Duration(milliseconds: 250)]);
  });

  test('recognises status codes with non-space separators as transient', () {
    expect(isTransientMapLoadFailure(StateError('statusCode:503')), isTrue);
  });

  test('retries a timeout map asset failure and recovers', () async {
    var calls = 0;

    final value = await loadMapAssetWithRetry(() async {
      calls++;
      if (calls == 1) throw TimeoutException('asset request timed out');
      return 7;
    }, wait: (_) async {});

    expect(value, 7);
    expect(calls, 2);
  });

  test('does not retry permanent map asset failures', () async {
    var calls = 0;

    await expectLater(
      loadMapAssetWithRetry<String>(() async {
        calls++;
        throw FormatException('invalid map GeoJSON');
      }, wait: (_) async {}),
      throwsA(isA<FormatException>()),
    );

    expect(calls, 1);
  });

  test(
    'shares an in-flight immutable map asset between atlas visits',
    () async {
      clearMapAssetCache();
      var calls = 0;
      final first = loadCachedMapAsset('map.geojson', () async {
        calls++;
        await Future<void>.delayed(Duration.zero);
        return 'map-data';
      });
      final second = loadCachedMapAsset('map.geojson', () async {
        calls++;
        return 'other-data';
      });

      expect(await Future.wait([first, second]), ['map-data', 'map-data']);
      expect(calls, 1);
    },
  );

  test('evicts failed cached map assets for a later visit', () async {
    clearMapAssetCache();
    var calls = 0;
    await expectLater(
      loadCachedMapAsset('retry.geojson', () async {
        calls++;
        throw FormatException('invalid map GeoJSON');
      }),
      throwsA(isA<FormatException>()),
    );

    expect(
      await loadCachedMapAsset('retry.geojson', () async {
        calls++;
        return 'recovered';
      }),
      'recovered',
    );
    expect(calls, 2);
  });
}
