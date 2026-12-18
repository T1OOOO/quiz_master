import 'dart:async';
import 'dart:ui';

/// True for failures where repeating an asset read is useful.  Web assets can
/// briefly be served through a proxy/CDN that returns 503 while a new release
/// is becoming available; treating that as a permanent map failure made the
/// atlas appear unavailable until the user found the retry button.
bool isTransientMapLoadFailure(Object error) {
  if (error is TimeoutException) return true;
  final message = error.toString().toLowerCase();
  if (RegExp(r'\b(408|429|500|502|503|504)\b').hasMatch(message)) {
    return true;
  }
  return const [
    'timeout',
    'timed out',
    'temporarily unavailable',
    'network error',
    'failed to fetch',
    'connection reset',
  ].any(message.contains);
}

/// Reads a map asset with small, bounded recovery for transient web failures.
///
/// The callback is injected so this stays usable for both [AssetBundle] reads
/// and focused tests. Permanent malformed/missing assets surface immediately.
Future<T> loadMapAssetWithRetry<T>(
  Future<T> Function() read, {
  int attempts = 3,
  Duration perAttemptTimeout = const Duration(seconds: 12),
  Future<void> Function(Duration delay)? wait,
}) async {
  assert(attempts > 0);
  Object? lastError;
  StackTrace? lastStack;
  for (var attempt = 0; attempt < attempts; attempt++) {
    try {
      return await read().timeout(perAttemptTimeout);
    } on Object catch (error, stack) {
      lastError = error;
      lastStack = stack;
      if (!isTransientMapLoadFailure(error) || attempt == attempts - 1) {
        Error.throwWithStackTrace(error, stack);
      }
      final delay = Duration(milliseconds: 250 * (attempt + 1));
      await (wait?.call(delay) ?? Future<void>.delayed(delay));
    }
  }
  Error.throwWithStackTrace(lastError!, lastStack!);
}

/// Process-lifetime cache for immutable map assets.
///
/// Recreating the atlas route must not start a second fetch for the same
/// bundled GeoJSON while the first map is still being displayed (or loading).
/// Failed reads are deliberately evicted: a temporary CDN error should still
/// be eligible for the normal retry path on the next visit.
final Map<String, Future<String>> _mapAssetCache = {};

Future<String> loadCachedMapAsset(
  String path,
  Future<String> Function() read, {
  int attempts = 3,
  Duration perAttemptTimeout = const Duration(seconds: 12),
  Future<void> Function(Duration delay)? wait,
}) {
  final cached = _mapAssetCache[path];
  if (cached != null) return cached;

  final result = loadMapAssetWithRetry(
    read,
    attempts: attempts,
    perAttemptTimeout: perAttemptTimeout,
    wait: wait,
  );
  _mapAssetCache[path] = result;
  return result.catchError((Object error, StackTrace stack) {
    if (identical(_mapAssetCache[path], result)) {
      _mapAssetCache.remove(path);
    }
    Error.throwWithStackTrace(error, stack);
  });
}

/// Test seam for asserting that a failed read is not retained forever.
void clearMapAssetCache() => _mapAssetCache.clear();

Future<List> queryVisibleWithRetry(
  Future<List> Function() query,
  bool Function() current,
  Future<void> Function() wait,
) async {
  for (var attempt = 0; attempt < 10; attempt++) {
    final features = await query();
    if (features.isNotEmpty || !current() || attempt == 9) return features;
    await wait();
    if (!current()) return [];
  }
  return [];
}

/// Returns country ids represented by rendered land features, in render order.
///
/// The map renderer returns a feature when any part of its polygon intersects
/// the query rectangle. Keeping this derived from rendered features (rather
/// than centroid labels) means a country remains available to the info card
/// even when only a sliver of its contour is on screen.
List<String> visibleCountryIds(List features) {
  final ids = <String>{};
  final ordered = <String>[];
  for (final feature in features) {
    if (feature is Map && feature['properties'] is Map) {
      final id = feature['properties']['country_id'];
      if (id is String && ids.add(id)) ordered.add(id);
    }
  }
  return ordered;
}

List<MapCountry> visibleCountries(List<MapCountry> countries, List features) {
  final ids = visibleCountryIds(features).toSet();
  return countries.where((country) => ids.contains(country.id)).toList();
}

class MapCountry {
  const MapCountry({
    required this.id,
    required this.nameRu,
    required this.nameEn,
    this.capital,
    this.region,
    this.subregion,
    this.neighbors = const [],
    this.area,
    this.population,
    this.populationYear,
    this.currencies = const [],
    this.languages = const [],
    this.interestingFacts = const [],
  });
  final String id, nameRu, nameEn;
  final String? capital, region, subregion;
  final List<String> neighbors;
  final num? area, population;
  final int? populationYear;
  final List<String> currencies, languages;
  final List<MapInterestingFact> interestingFacts;
}

class MapInterestingFact {
  const MapInterestingFact({
    required this.textRu,
    required this.textEn,
    required this.source,
    this.subjectRu,
    this.subjectEn,
  });
  final String textRu, textEn;
  final String? subjectRu, subjectEn;
  final Uri source;

  static MapInterestingFact? fromJson(
    Object? value, {
    String? subjectRu,
    String? subjectEn,
  }) {
    if (value is! Map) return null;
    final ru = value['text_ru'];
    final en = value['text_en'];
    final raw = value['source_url'];
    if (ru is! String ||
        ru.trim().isEmpty ||
        en is! String ||
        en.trim().isEmpty ||
        raw is! String) {
      return null;
    }
    final uri = Uri.tryParse(raw);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) return null;
    return MapInterestingFact(
      textRu: ru,
      textEn: en,
      source: uri,
      subjectRu: subjectRu,
      subjectEn: subjectEn,
    );
  }
}

class MapLandmark {
  MapLandmark.fromProperties(Map<String, dynamic> p)
    : id = p['id'] as String,
      countryId = p['country_id'] as String,
      nameRu = p['name_ru'] as String,
      nameEn = p['name_en'] as String,
      explanationRu = p['explanation_ru'] as String,
      explanationEn = p['explanation_en'] as String,
      sourceUrl = p['source_url'] as String,
      coordinateSourceUrl = p['coordinate_source_url'] as String,
      thumbnailAsset = p['thumbnail_asset'] as String?,
      imageAttribution = p['image_attribution'] as String?,
      imageLicense = p['image_license'] as String?,
      imageLicenseUrl = p['image_license_url'] as String?,
      imageSourceUrl = p['image_source_url'] as String?,
      dataAttribution = p['data_attribution'] as String?,
      dataLicense = p['data_license'] as String?,
      dataLicenseUrl = p['data_license_url'] as String?,
      dataSourceUrl = p['data_source_url'] as String?;
  final String id,
      countryId,
      nameRu,
      nameEn,
      explanationRu,
      explanationEn,
      sourceUrl,
      coordinateSourceUrl;
  final String? thumbnailAsset,
      imageAttribution,
      imageLicense,
      imageLicenseUrl,
      imageSourceUrl,
      dataAttribution,
      dataLicense,
      dataLicenseUrl,
      dataSourceUrl;
}

class MapState {
  MapState(this.countries, {this.landmarks = const []});
  final List<MapLandmark> landmarks;
  String? selectedLandmarkId;
  MapLandmark? get selectedLandmark =>
      landmarks.where((l) => l.id == selectedLandmarkId).firstOrNull;
  void selectLandmark(String? id) {
    selectedLandmarkId = id;
    selectedId = null;
  }

  final List<MapCountry> countries;
  String? selectedId;
  MapCountry? countryById(Object? id) =>
      countries.where((c) => c.id == id).firstOrNull;
  MapCountry? get selected => countryById(selectedId);
  void select(String? id) {
    selectedId = id;
    selectedLandmarkId = null;
  }

  List<MapCountry> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    return countries
        .where(
          (c) => [
            c.id,
            c.nameRu,
            c.nameEn,
          ].any((s) => s.toLowerCase().contains(q)),
        )
        .toList();
  }
}

class MapHoverState {
  int _sequence = 0;
  String? countryId;
  String? landmarkId;
  Offset? point;

  int begin() => ++_sequence;
  bool isCurrent(int request) => request == _sequence;
  bool complete(int request, String? id, Offset location) {
    if (!isCurrent(request)) return false;
    countryId = id;
    landmarkId = null;
    point = id == null ? null : location;
    return true;
  }

  bool completeLandmark(int request, String id, Offset location) {
    if (!isCurrent(request)) return false;
    countryId = null;
    landmarkId = id;
    point = location;
    return true;
  }

  void clear() {
    _sequence++;
    landmarkId = null;
    countryId = null;
    point = null;
  }
}

Offset clampHoverTooltip(Offset desired, Size viewport, Size tooltip) => Offset(
  desired.dx.clamp(
    0.0,
    (viewport.width - tooltip.width).clamp(0.0, double.infinity),
  ),
  desired.dy.clamp(
    0.0,
    (viewport.height - tooltip.height).clamp(0.0, double.infinity),
  ),
);

class MapTapRequests {
  int _sequence = 0;
  int begin() => ++_sequence;
  bool isCurrent(int request) => request == _sequence;
  void invalidate() => _sequence++;
}

Future<void> ensureMapSprite(
  Set<String> cache,
  String key,
  Future<void> Function() render,
  Future<void> Function() register,
) async {
  if (cache.contains(key)) return;
  await render();
  await register();
  cache.add(key);
}
