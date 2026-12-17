import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/knowledge_map/map_state.dart';

void main() {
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
}
