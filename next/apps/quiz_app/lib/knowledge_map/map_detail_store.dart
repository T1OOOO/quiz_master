import 'dart:convert';

import 'package:flutter/services.dart';

/// Each pack owns whole features, not clipped geometry. This preserves islands,
/// holes, hit tests and continuous borders when crossing a grid line.
class MapDetailStore {
  MapDetailStore(this.assets, {this.read});
  final Future<String> Function(String path, {bool cache})? read;
  Future<String> _read(String path) =>
      (read ?? assets.loadString)(path, cache: false);
  final AssetBundle assets;
  static const prefix = 'assets/quizipedia/map_v2/detail/';
  Map<String, dynamic>? _index;
  final _cache = <String, List>{};
  final _pending = <String, Future<List>>{};

  static bool intersects(
    List box,
    double west,
    double south,
    double east,
    double north,
  ) {
    if (box[3] < south || box[1] > north) return false;
    if ((east - west).abs() >= 360) return true;
    final w = (west + 180) % 360 - 180;
    final e = (east + 180) % 360 - 180;
    return w <= e ? box[2] >= w && box[0] <= e : box[2] >= w || box[0] <= e;
  }

  Future<Map<String, List<String>>> plan(
    double west,
    double south,
    double east,
    double north,
    Set<String> kinds,
  ) async {
    final index = _index ??=
        jsonDecode(await _read('${prefix}index.json')) as Map<String, dynamic>;
    final result = {for (final k in kinds) k: <String>[]};
    for (final e in index.entries) {
      final group = result[e.value[0]];
      if (group != null &&
          (e.value[1] as List).any(
            (b) => intersects(b as List, west, south, east, north),
          )) {
        group.add(e.key);
      }
    }
    return result;
  }

  Future<List> _get(String key) async {
    final hit = _cache.remove(key);
    if (hit != null) return _cache[key] = hit;
    return _pending.putIfAbsent(key, () async {
      try {
        final data = jsonDecode(await _read('$prefix$key.json')) as List;
        if (_cache.length >= 48) _cache.remove(_cache.keys.first);
        return _cache[key] = data;
      } finally {
        _pending.remove(key);
      }
    });
  }

  Future<List?> fetch(List<String> keys, bool Function() current) async {
    final all = [];
    for (var i = 0; i < keys.length; i += 5) {
      if (!current()) return null;
      final groups = await Future.wait(keys.skip(i).take(5).map(_get));
      for (final rows in groups) {
        all.addAll(rows);
      }
    }
    return current() ? all : null;
  }
}
