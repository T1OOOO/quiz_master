import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:quiz_app/knowledge_map/map_detail_store.dart';

class PackBundle extends CachingAssetBundle {
  final reads = <String>[];
  @override
  Future<ByteData> load(String key) async {
    reads.add(key);
    return ByteData.sublistView(File(key).readAsBytesSync());
  }
}

void main() {
  test('only requested visible packs are fetched, with reuse', () async {
    final bundle = PackBundle();
    final store = MapDetailStore(bundle);
    final plan = await store.plan(7, 45, 14, 50, {'countries'});
    expect(plan.keys, ['countries']);
    expect(bundle.reads, hasLength(1));
    final keys = plan['countries']!;
    expect(keys.length, inInclusiveRange(1, 15));
    final features = await store.fetch(keys, () => true);
    expect(features!.any((f) => f['properties']['id'] == 'DE'), isTrue);
    expect(
      bundle.reads.any((k) => k.contains('rivers') || k.contains('lakes')),
      isFalse,
    );
    await store.fetch(keys, () => true);
    expect(bundle.reads.length, keys.length + 1);
    expect(await store.fetch(keys, () => false), isNull);
  });
  test('packs conserve IDs and geometry including island chains', () {
    const base = 'assets/quizipedia/map_v2/';
    dynamic read(String key) =>
        jsonDecode(File('$base$key').readAsStringSync());
    final index = read('detail/index.json') as Map;
    for (final kind in [
      'countries',
      'lakes_detail',
      'rivers_detail',
      'waterways',
    ]) {
      final actual = [
        for (final e in index.entries)
          if (e.value[0] == kind) ...read('detail/${e.key}.json') as List,
      ];
      final original = read('$kind.geojson')['features'] as List;
      expect(actual.length, original.length);
      final lookup = {for (final f in original) f['properties']['id']: f};
      for (final f in actual) {
        expect(jsonEncode(f), jsonEncode(lookup[f['properties']['id']]));
      }
    }
  });
  test('date line and wrapped longitudes', () {
    for (final w in [170.0, -190.0]) {
      expect(
        MapDetailStore.intersects([174, -3, 179, 4], w, -10, -170, 10),
        isTrue,
      );
      expect(
        MapDetailStore.intersects([-179, -3, -174, 4], w, -10, -170, 10),
        isTrue,
      );
      expect(
        MapDetailStore.intersects([13, -3, 20, 4], w, -10, -170, 10),
        isFalse,
      );
    }
  });
}
