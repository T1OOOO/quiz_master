/// Local, unranked visual practice. Answers stay outside ranked API models.
library;

import 'fact_practice.dart';

import 'russian_learning_text.dart';

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'question_articles.dart';
import 'photo_thumbnails.dart';
import 'waterways_models.dart';
import 'country_learning.dart';
import 'country_labels_ru.dart';
import 'map_interaction.dart';
import 'constellation_atlas.dart';
import 'knowledge_atlas.dart';
import 'brand_atlas.dart';
import 'food_atlas.dart';
import 'belief_atlas.dart';
import 'organ_atlas.dart';
import 'music_learning.dart';
import 'animal_atlas.dart';
import 'vascular_atlas.dart';
import 'periodic_table.dart';

const _catalogAsset = 'assets/quizipedia/catalog.json';

class QuizipediaPoint {
  const QuizipediaPoint(this.x, this.y);
  final double x;
  final double y;
  @override
  bool operator ==(Object other) =>
      other is QuizipediaPoint && x == other.x && y == other.y;
  @override
  int get hashCode => Object.hash(x, y);
}

/// For callers holding viewport coordinates. Child-local InteractiveViewer
/// callbacks are already in scene coordinates and must not call this again.
QuizipediaPoint scenePoint(
  QuizipediaPoint point, {
  required double scale,
  required QuizipediaPoint translation,
}) => QuizipediaPoint(
  (point.x - translation.x) / scale,
  (point.y - translation.y) / scale,
);

class QuizipediaFeature {
  const QuizipediaFeature({
    required this.id,
    required this.nameRu,
    required this.nameEn,
    required this.polygons,
    this.flag,
  });
  final String id;
  final String nameRu;
  final String nameEn;
  final List<List<List<QuizipediaPoint>>> polygons;
  final String? flag;

  bool contains(QuizipediaPoint point) => polygons.any(
    (polygon) =>
        polygon.isNotEmpty &&
        _inRing(point, polygon.first) &&
        !polygon.skip(1).any((hole) => _inRing(point, hole)),
  );
}

bool _inRing(QuizipediaPoint point, List<QuizipediaPoint> ring) {
  var inside = false;
  for (var i = 0, j = ring.length - 1; i < ring.length; j = i++) {
    final a = ring[i], b = ring[j];
    if ((a.y > point.y) != (b.y > point.y) &&
        point.x < (b.x - a.x) * (point.y - a.y) / (b.y - a.y) + a.x) {
      inside = !inside;
    }
  }
  return inside;
}

Map<String, dynamic> _record(Object? value, String label) {
  if (value is! Map || value.keys.any((key) => key is! String)) {
    throw FormatException('$label object');
  }
  return Map<String, dynamic>.from(value);
}

List<Map<String, dynamic>> _records(
  Object? value,
  String label, {
  int minimum = 1,
}) {
  if (value is! List || value.length < minimum) {
    throw FormatException('$label list');
  }
  return [for (final row in value) _record(row, label)];
}

String _string(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$key required');
  }
  return value;
}

double _number(
  Map<String, dynamic> row,
  String key, {
  double? min,
  double? max,
  bool positive = false,
}) {
  final value = row[key];
  if (value is! num || !value.isFinite) throw FormatException('$key number');
  final n = value.toDouble();
  if ((min != null && n < min) ||
      (max != null && n > max) ||
      (positive && n <= 0)) {
    throw FormatException('$key range');
  }
  return n;
}

void _uniqueIds(List<Map<String, dynamic>> rows, String label) {
  final ids = rows.map((row) => _string(row, 'id')).toList();
  if (ids.toSet().length != ids.length) throw FormatException('$label ids');
}

void _target(Map<String, dynamic> row) {
  for (final key in [
    'id',
    'name_ru',
    'name_en',
    'explanation_ru',
    'explanation_en',
    'source_url',
  ]) {
    _string(row, key);
  }
  final level = row['difficulty_level'];
  if (level is! int || level < 1 || level > 10) {
    throw const FormatException('difficulty_level');
  }
  final tags = row['tag_ids'];
  if (tags is! List ||
      tags.isEmpty ||
      tags.any((tag) => tag is! String || tag.trim().isEmpty) ||
      tags.toSet().length != tags.length) {
    throw const FormatException('tag_ids');
  }
}

class QuizipediaCatalog {
  const QuizipediaCatalog({
    required this.countries,
    required this.countryRows,
    required this.mapTargetIds,
    required this.anatomy,
    required this.landmarks,
    required this.constellations,
    required this.credits,
  });
  final List<QuizipediaFeature> countries;
  final List<Map<String, dynamic>> countryRows;
  final List<String> mapTargetIds;
  final Map<String, dynamic> anatomy;
  final List<Map<String, dynamic>> landmarks;
  final List<Map<String, dynamic>> constellations;
  final List<Map<String, dynamic>> credits;

  factory QuizipediaCatalog.fromJson(Map<String, dynamic> json) {
    if (json['schema_version'] != 'qm-quizipedia/v1') {
      throw const FormatException('quizipedia schema');
    }
    final credits = _records(json['credits'], 'credits');
    _uniqueIds(credits, 'credits');
    final creditIds = credits.map((row) => row['id']).toSet();
    for (final credit in credits) {
      for (final key in [
        'attribution',
        'source_url',
        'license',
        'license_url',
      ]) {
        _string(credit, key);
      }
    }
    void checkCredit(Map<String, dynamic> row) {
      if (!creditIds.contains(_string(row, 'credit_id'))) {
        throw const FormatException('credit reference');
      }
    }

    final countryRows = _records(json['countries'], 'countries', minimum: 4);
    _uniqueIds(countryRows, 'countries');
    final rawTargets = json['map_target_ids'];
    if (rawTargets is! List ||
        rawTargets.length < 4 ||
        rawTargets.any((id) => id is! String || id.trim().isEmpty) ||
        rawTargets.toSet().length != rawTargets.length) {
      throw const FormatException('map_target_ids');
    }
    final mapTargetIds = rawTargets.cast<String>();
    final targetIds = mapTargetIds.toSet();
    final countries = <QuizipediaFeature>[];
    for (final row in countryRows) {
      final id = _string(row, 'id');
      final nameRu = _string(row, 'name_ru');
      final nameEn = _string(row, 'name_en');
      if (targetIds.contains(id)) {
        _target(row);
        _string(row, 'flag');
      }
      final rawPolygons = row['polygons'];
      if (rawPolygons is! List || rawPolygons.isEmpty) {
        throw const FormatException('polygons');
      }
      final polygons = <List<List<QuizipediaPoint>>>[];
      for (final rawPolygon in rawPolygons) {
        if (rawPolygon is! List || rawPolygon.isEmpty) {
          throw const FormatException('polygon');
        }
        final rings = <List<QuizipediaPoint>>[];
        for (final rawRing in rawPolygon) {
          if (rawRing is! List || rawRing.length < 4) {
            throw const FormatException('ring');
          }
          final ring = <QuizipediaPoint>[];
          for (final rawPoint in rawRing) {
            if (rawPoint is! List ||
                rawPoint.length != 2 ||
                rawPoint[0] is! num ||
                rawPoint[1] is! num ||
                !(rawPoint[0] as num).isFinite ||
                !(rawPoint[1] as num).isFinite) {
              throw const FormatException('polygon point');
            }
            final x = (rawPoint[0] as num).toDouble();
            final y = (rawPoint[1] as num).toDouble();
            if (x < 0 || x > 1 || y < 0 || y > 1) {
              throw const FormatException('polygon coordinate');
            }
            ring.add(QuizipediaPoint(x, y));
          }
          if (ring.first != ring.last) throw const FormatException('open ring');
          rings.add(ring);
        }
        polygons.add(rings);
      }
      countries.add(
        QuizipediaFeature(
          id: id,
          nameRu: nameRu,
          nameEn: nameEn,
          polygons: polygons,
          flag: row['flag'] as String?,
        ),
      );
    }
    if (!targetIds.every(
      (id) => countries.any((country) => country.id == id),
    )) {
      throw const FormatException('map target reference');
    }

    final anatomy = _record(json['anatomy'], 'anatomy');
    _string(anatomy, 'image_asset');
    _number(anatomy, 'width', positive: true);
    _number(anatomy, 'height', positive: true);
    checkCredit(anatomy);
    final anatomyTargets = _records(
      anatomy['targets'],
      'anatomy targets',
      minimum: 4,
    );
    _uniqueIds(anatomyTargets, 'anatomy targets');
    for (final row in anatomyTargets) {
      _target(row);
      final hotspots = _records(row['hotspots'], 'hotspots');
      for (final spot in hotspots) {
        _number(spot, 'x', min: 0, max: 1);
        _number(spot, 'y', min: 0, max: 1);
        _number(spot, 'radius', positive: true, max: 1);
      }
    }
    anatomy['targets'] = anatomyTargets;

    final landmarks = _records(json['landmarks'], 'landmarks', minimum: 4);
    _uniqueIds(landmarks, 'landmarks');
    for (final row in landmarks) {
      _target(row);
      _string(row, 'image_asset');
      checkCredit(row);
      final iso = _string(row, 'country_iso2');
      if (!RegExp(r'^[A-Z]{2}$').hasMatch(iso)) {
        throw const FormatException('country_iso2');
      }
      _string(row, 'city_ru');
      _string(row, 'city_en');
    }
    for (final key in ['city_ru', 'city_en']) {
      if (landmarks.map((row) => row[key]).toSet().length < 4) {
        throw FormatException('$key needs four distinct cities');
      }
    }

    final constellations = _records(
      json['constellations'],
      'constellations',
      minimum: 4,
    );
    _uniqueIds(constellations, 'constellations');
    for (final row in constellations) {
      _target(row);
      checkCredit(row);
      final stars = _records(row['stars'], 'stars', minimum: 2);
      _uniqueIds(stars, 'stars');
      final starIds = stars.map((star) => star['id']).toSet();
      for (final star in stars) {
        _string(star, 'name');
        final ra = _number(star, 'ra_hours', min: 0, max: 24);
        if (ra == 24) throw const FormatException('ra_hours');
        _number(star, 'dec_degrees', min: -90, max: 90);
        _number(star, 'magnitude');
      }
      final lines = row['lines'];
      if (lines is! List ||
          lines.isEmpty ||
          lines.any(
            (line) =>
                line is! List ||
                line.length != 2 ||
                line[0] == line[1] ||
                !starIds.contains(line[0]) ||
                !starIds.contains(line[1]),
          )) {
        throw const FormatException('constellation lines');
      }
    }
    final allTargetIds = [
      ...mapTargetIds,
      ...anatomyTargets.map((row) => row['id'] as String),
      ...landmarks.map((row) => row['id'] as String),
      ...constellations.map((row) => row['id'] as String),
    ];
    if (allTargetIds.toSet().length != allTargetIds.length) {
      throw const FormatException('duplicate target id');
    }
    return QuizipediaCatalog(
      countries: countries,
      countryRows: countryRows,
      mapTargetIds: mapTargetIds,
      anatomy: anatomy,
      landmarks: landmarks,
      constellations: constellations,
      credits: credits,
    );
  }
}

class QuizipediaSession {
  QuizipediaSession(
    List<String> targets,
    this.optionFactory, {
    math.Random? random,
    this.choiceCount = 4,
  }) : targets = List.unmodifiable(targets),
       _random = random ?? math.Random() {
    if (targets.isEmpty || targets.toSet().length != targets.length) {
      throw ArgumentError('unique targets required');
    }
    if (choiceCount < 4 || choiceCount > 6) {
      throw ArgumentError('four to six choices required');
    }
    restart();
  }
  final List<String> targets;
  final int choiceCount;
  final List<String> Function(String correct) optionFactory;
  final math.Random _random;
  final List<String> seen = [];
  late List<String> _remaining;
  late String current;
  late List<String> options;
  int score = 0;
  bool submitted = false;

  void _advance() {
    current = _remaining.removeLast();
    seen.add(current);
    final candidates = optionFactory(current).toSet()..remove(current);
    if (candidates.length < 3) throw ArgumentError('four choices required');
    final distractors = candidates.toList()..shuffle(_random);
    options = [current, ...distractors.take(choiceCount - 1)]..shuffle(_random);
    submitted = false;
  }

  bool submit(String answer) {
    if (submitted) return false;
    submitted = true;
    if (answer == current) score++;
    return answer == current;
  }

  bool get finished => submitted && _remaining.isEmpty;
  void next() {
    if (!submitted || _remaining.isEmpty) return;
    _advance();
  }

  void restart() {
    _remaining = List<String>.from(targets)..shuffle(_random);
    seen.clear();
    score = 0;
    _advance();
  }
}

/// Fixed J2000 educational projection. Largest RA gap is placed outside the
/// shape, RA increases left, and x/y use the same angular scale.
Map<String, Offset> projectConstellation(
  List<Map<String, dynamic>> stars,
  Size size,
) {
  if (stars.isEmpty) return {};
  final sorted =
      stars.map((star) => (star['ra_hours'] as num).toDouble()).toList()
        ..sort();
  var largestGap = -1.0;
  var start = sorted.first;
  for (var i = 0; i < sorted.length; i++) {
    final next = i == sorted.length - 1 ? sorted.first + 24 : sorted[i + 1];
    final gap = next - sorted[i];
    if (gap > largestGap) {
      largestGap = gap;
      start = next % 24;
    }
  }
  final centerDec =
      stars
          .map((star) => (star['dec_degrees'] as num).toDouble())
          .reduce((a, b) => a + b) /
      stars.length;
  final cosine = math
      .cos(centerDec * math.pi / 180)
      .abs()
      .clamp(.01, 1.0)
      .toDouble();
  final raw = <String, Offset>{};
  for (final star in stars) {
    var ra = (star['ra_hours'] as num).toDouble();
    if (ra < start) ra += 24;
    raw[star['id'] as String] = Offset(
      -ra * 15 * cosine,
      -(star['dec_degrees'] as num).toDouble(),
    );
  }
  final xs = raw.values.map((point) => point.dx);
  final ys = raw.values.map((point) => point.dy);
  final minX = xs.reduce((a, b) => a < b ? a : b);
  final maxX = raw.values.map((p) => p.dx).reduce((a, b) => a > b ? a : b);
  final minY = ys.reduce((a, b) => a < b ? a : b);
  final maxY = raw.values.map((p) => p.dy).reduce((a, b) => a > b ? a : b);
  final padding = math.min(24.0, math.min(size.width, size.height) * .1);
  final availableW = math.max(1.0, size.width - padding * 2).toDouble();
  final availableH = math.max(1.0, size.height - padding * 2).toDouble();
  final spanX = math.max(.0001, maxX - minX).toDouble();
  final spanY = math.max(.0001, maxY - minY).toDouble();
  final scale = math.min(availableW / spanX, availableH / spanY).toDouble();
  return {
    for (final entry in raw.entries)
      entry.key: Offset(
        size.width / 2 + (entry.value.dx - (minX + maxX) / 2) * scale,
        size.height / 2 + (entry.value.dy - (minY + maxY) / 2) * scale,
      ),
  };
}

String _t(BuildContext context, String en, String ru) =>
    Localizations.localeOf(context).languageCode == 'ru'
    ? russianLearningText(ru)
    : en;

String _localized(
  BuildContext context,
  Map<String, dynamic> row,
  String stem,
) => _t(context, row['${stem}_en'] as String, row['${stem}_ru'] as String);

enum _Module { map, anatomy, landmarks, sky }

String _moduleTitle(BuildContext context, _Module module) => switch (module) {
  _Module.map => _t(context, 'Countries of the world', 'Страны мира'),
  _Module.anatomy => _t(context, 'Endocrine system', 'Эндокринная система'),
  _Module.landmarks => _t(
    context,
    'Landmark photographs',
    'Фотографии достопримечательностей',
  ),
  _Module.sky => _t(
    context,
    'J2000 constellation atlas',
    'Атлас созвездий J2000',
  ),
};

class QuizipediaPage extends StatefulWidget {
  const QuizipediaPage({super.key, this.bundle, this.onExit, this.onOpenMap});
  final VoidCallback? onExit;
  final VoidCallback? onOpenMap;
  final AssetBundle? bundle;
  @override
  State<QuizipediaPage> createState() => _QuizipediaPageState();
}

class _QuizipediaPageState extends State<QuizipediaPage> {
  bool _challenge = false;

  Future<QuizipediaCatalog> _load() async {
    final source = await (widget.bundle ?? rootBundle).loadString(
      _catalogAsset,
    );
    return QuizipediaCatalog.fromJson(_record(jsonDecode(source), 'catalog'));
  }

  Widget _homeHighlights(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final split = widget.onOpenMap != null && box.maxWidth >= 680;
      final atlas = widget.onOpenMap == null
          ? null
          : Material(
              key: const Key('world-atlas-preview'),
              color: const Color(0xff203e38),
              borderRadius: BorderRadius.circular(22),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/quizipedia/atlas-home-preview.webp',
                      fit: BoxFit.cover,
                      alignment: Alignment.centerRight,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xf019302a), Color(0x7519302a)],
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    container: true,
                    button: true,
                    label: _t(
                      context,
                      'Open the world atlas',
                      'Открыть атлас мира',
                    ),
                    onTap: widget.onOpenMap,
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: widget.onOpenMap,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: split ? 190 : 154,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                _t(context, 'World atlas', 'Атлас мира'),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _t(
                                  context,
                                  'Countries, places and history',
                                  'Страны, места и история',
                                ),
                                style: const TextStyle(
                                  color: Color(0xfff5f4e8),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 7,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    _t(
                                      context,
                                      'Open the map',
                                      'Открыть карту',
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
      final colors = Theme.of(context).colorScheme;
      final dark = Theme.of(context).brightness == Brightness.dark;
      final quizInk = dark ? colors.onSurface : const Color(0xff553c27);
      final quizzes = Container(
        constraints: BoxConstraints(minHeight: split ? 190 : 0),
        padding: const EdgeInsets.fromLTRB(20, 15, 16, 12),
        decoration: BoxDecoration(
          color: dark ? colors.surfaceContainerHigh : const Color(0xfff2e4ce),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.quiz_outlined, color: quizInk),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    _t(context, 'Quizzes', 'Квизы'),
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(color: quizInk, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (widget.onExit != null)
                  FilledButton(
                    key: const Key('home-quiz-library'),
                    style: dark
                        ? null
                        : FilledButton.styleFrom(backgroundColor: quizInk),
                    onPressed: widget.onExit,
                    child: Text(_t(context, 'All quizzes', 'Все викторины')),
                  ),
                TextButton(
                  key: const Key('quizipedia-all-facts'),
                  style: TextButton.styleFrom(foregroundColor: quizInk),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          FactPracticePage(scope: 'all', bundle: widget.bundle),
                    ),
                  ),
                  child: Text(
                    _t(
                      context,
                      'Questions for every fact',
                      'Вопросы по всем фактам',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
      if (atlas == null) return quizzes;
      if (!split) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [atlas, const SizedBox(height: 12), quizzes],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: atlas),
          const SizedBox(width: 14),
          Expanded(flex: 2, child: quizzes),
        ],
      );
    },
  );

  Widget _topicSection(
    BuildContext context,
    String title,
    List<Widget> cards,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, box) {
            final scale = math.max(
              1.0,
              MediaQuery.textScalerOf(context).scale(16) / 16,
            );
            final columns = box.maxWidth >= 950 * scale
                ? 3
                : box.maxWidth >= 640 * scale
                ? 2
                : 1;
            final width = (box.maxWidth - 10 * (columns - 1)) / columns;
            return Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final card in cards) SizedBox(width: width, child: card),
              ],
            );
          },
        ),
      ],
    ),
  );

  Widget _themeCard({
    required String title,
    required IconData icon,
    String? image,
    BoxFit? imageFit,
    String? subtitle,
    String? practiceScope,
    VoidCallback? practiceOnTap,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: .6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 72),
                child: Padding(
                  padding: const EdgeInsets.all(9),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox.square(
                          dimension: 48,
                          child: image == null
                              ? ColoredBox(
                                  color: colors.secondaryContainer,
                                  child: Icon(icon, size: 23),
                                )
                              : Image.asset(
                                  image,
                                  fit: imageFit ?? BoxFit.cover,
                                  excludeFromSemantics: true,
                                ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (subtitle != null) ...[
                              const SizedBox(height: 3),
                              Text(
                                subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (practiceScope == null)
                        const Icon(Icons.chevron_right_rounded, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (practiceScope != null)
            IconButton(
              key: Key('practice-$practiceScope'),
              tooltip: _t(context, 'Practise', 'Тренироваться'),
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.quiz_outlined, size: 19),
              onPressed:
                  practiceOnTap ??
                  () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => FactPracticePage(
                        scope: practiceScope,
                        bundle: widget.bundle,
                      ),
                    ),
                  ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final background = theme.brightness == Brightness.dark
        ? theme.colorScheme.surface
        : const Color(0xfff6f5ef);
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        backgroundColor: background,
        scrolledUnderElevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_stories_outlined, size: 23),
            const SizedBox(width: 10),
            Flexible(child: Text(_t(context, 'Quizipedia', 'Квизипедия'))),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _t(context, 'Credits', 'Источники'),
            icon: const Icon(Icons.info_outline),
            onPressed: () async {
              try {
                final catalog = await _load();
                if (context.mounted) _showCredits(context, catalog);
              } catch (_) {
                // The topic screen displays the load error and its retry action.
              }
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, box) => ListView(
          scrollCacheExtent: const ScrollCacheExtent.pixels(0),
          padding: EdgeInsets.symmetric(
            horizontal: math.max(16.0, (box.maxWidth - 1120) / 2),
            vertical: 12,
          ),
          children: [
            _homeHighlights(context),
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                onPressed: () => setState(() => _challenge = !_challenge),
                icon: Icon(
                  _challenge ? Icons.menu_book_outlined : Icons.quiz_outlined,
                ),
                label: Text(
                  _challenge
                      ? _t(context, 'Explore', 'Изучение')
                      : _t(context, 'Training', 'Тренировка'),
                ),
              ),
            ),
            const SizedBox(height: 6),
            _topicSection(
              context,
              _t(context, 'World and space', 'Мир и космос'),
              [
                for (final module in _Module.values.where(
                  (module) => module != _Module.anatomy,
                ))
                  _themeCard(
                    title: _moduleTitle(context, module),
                    practiceScope: switch (module) {
                      _Module.map => 'countries',
                      _Module.anatomy => 'endocrine',
                      _Module.landmarks => 'landmarks',
                      _Module.sky => 'sky',
                    },
                    icon: switch (module) {
                      _Module.map => Icons.public,
                      _Module.anatomy => Icons.accessibility_new,
                      _Module.landmarks => Icons.photo,
                      _Module.sky => Icons.nightlight,
                    },
                    image: switch (module) {
                      _Module.map => 'assets/quizipedia/preview-geography-countries-hero.webp',
                      _Module.anatomy =>
                        'assets/quizipedia/preview-endocrine.webp',
                      _Module.landmarks =>
                        'assets/quizipedia/preview-eiffel.webp',
                      _Module.sky => null,
                    },
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _CatalogModulePage(
                          load: _load,
                          builder: (catalog) => module == _Module.map
                              ? CountryAtlasPage(
                                  catalog: catalog,
                                  challenge: _challenge,
                                  locationTrainingBuilder: (_, facts) =>
                                      quizipediaLocationTraining(
                                        catalog,
                                        countryFacts: facts,
                                      ),
                                )
                              : module == _Module.sky
                              ? ConstellationAtlasPage(
                                  catalog: catalog,
                                  challenge: _challenge,
                                  trainingBuilder: (_) => _QuizGame(
                                    catalog: catalog,
                                    module: _Module.sky,
                                    challenge: true,
                                    bundle: widget.bundle ?? rootBundle,
                                  ),
                                )
                              : _QuizGame(
                                  catalog: catalog,
                                  module: module,
                                  challenge: _challenge,
                                  bundle: widget.bundle ?? rootBundle,
                                ),
                        ),
                      ),
                    ),
                  ),
                _themeCard(
                  icon: Icons.pets,
                  practiceScope: 'animals',
                  title: _t(
                    context,
                    'Animals: species and breeds',
                    'Животные: виды и породы',
                  ),
                  subtitle: _t(
                    context,
                    'Dogs, cats, fish, birds and wild animals',
                    'Собаки, кошки, рыбы, птицы и дикие животные',
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _challenge
                          ? FactPracticePage(
                              scope: 'animals',
                              bundle: widget.bundle,
                            )
                          : AnimalsPage(bundle: widget.bundle),
                    ),
                  ),
                ),
              ],
            ),
            _topicSection(
              context,
              _t(context, 'Science and the body', 'Наука и человек'),
              [
                _themeCard(
                  icon: Icons.science_outlined,
                  title: _t(context, 'Periodic table', 'Таблица Менделеева'),
                  subtitle: _t(
                    context,
                    'Explore the elements',
                    'Изучайте химические элементы',
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const PeriodicTablePage(),
                    ),
                  ),
                ),
                for (final anatomyCard in [
                  (
                    OrganAtlasScope.organs,
                    Icons.accessibility_new,
                    'Human organs and glands',
                    'Органы и железы',
                  ),
                  (
                    OrganAtlasScope.bones,
                    Icons.accessibility,
                    'Bones and skeleton',
                    'Кости и скелет',
                  ),
                  (
                    OrganAtlasScope.brain,
                    Icons.psychology,
                    'Brain',
                    'Головной мозг',
                  ),
                  (
                    OrganAtlasScope.systems,
                    Icons.hub_outlined,
                    'Body systems',
                    'Системы организма',
                  ),
                ])
                  _themeCard(
                    icon: anatomyCard.$2,
                    image: switch (anatomyCard.$1) {
                      OrganAtlasScope.bones =>
                        'assets/quizipedia/preview-skeleton-display.png',
                      OrganAtlasScope.brain =>
                        'assets/quizipedia/preview-brain-display.png',
                      _ => 'assets/quizipedia/preview-anatomy-orientation.webp',
                    },
                    imageFit: switch (anatomyCard.$1) {
                      OrganAtlasScope.bones ||
                      OrganAtlasScope.brain => BoxFit.contain,
                      _ => null,
                    },
                    practiceScope: anatomyCard.$1.name,
                    practiceOnTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => OrganAtlasPage(
                          bundle: widget.bundle,
                          training: true,
                          initialScope: anatomyCard.$1,
                        ),
                      ),
                    ),
                    title: _t(context, anatomyCard.$3, anatomyCard.$4),
                    subtitle: _t(
                      context,
                      'Explore and practise',
                      'Изучение и тренировка',
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => OrganAtlasPage(
                          bundle: widget.bundle,
                          training: _challenge,
                          initialScope: anatomyCard.$1,
                        ),
                      ),
                    ),
                  ),
                _themeCard(
                  icon: Icons.route,
                  title: _t(context, 'Arteries and veins', 'Артерии и вены'),
                  subtitle: _t(
                    context,
                    'Body map and major vessels',
                    'Карта тела и основные сосуды',
                  ),
                  practiceScope: 'vascular',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => _challenge
                          ? FactPracticePage(
                              scope: 'vascular',
                              bundle: widget.bundle,
                            )
                          : VascularAtlasPage(bundle: widget.bundle),
                    ),
                  ),
                ),
              ],
            ),
            _topicSection(
              context,
              _t(context, 'History and culture', 'История и культура'),
              [
                _themeCard(
                  icon: Icons.music_note,
                  image: 'assets/quizipedia/preview-music.webp',
                  practiceScope: 'music',
                  title: _t(
                    context,
                    'Music: notes, signs and instruments',
                    'Музыка: ноты, знаки и инструменты',
                  ),
                  subtitle: _t(
                    context,
                    'Read music, explore terms and practise',
                    'Чтение нот, термины и проверочные вопросы',
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => MusicLearningPage(
                        bundle: widget.bundle,
                        training: _challenge,
                      ),
                    ),
                  ),
                ),
                for (final section in [
                  'history',
                  'culture',
                  'people',
                  'brands',
                  'food',
                  'greek',
                  'religions',
                ])
                  _themeCard(
                    practiceScope: section == 'culture' ? 'works' : section,
                    icon: switch (section) {
                      'history' => Icons.timeline,
                      'culture' => Icons.theaters,
                      'brands' => Icons.business,
                      'food' => Icons.restaurant_menu,
                      'greek' => Icons.account_tree,
                      'religions' => Icons.public,
                      _ => Icons.people,
                    },
                    image: switch (section) {
                      'history' => 'assets/quizipedia/preview-history.webp',
                      'culture' ||
                      'people' => 'assets/quizipedia/preview-cinema.webp',
                      'brands' => 'assets/quizipedia/preview-history.webp',
                      'food' => 'assets/quizipedia/preview-food.webp',
                      'greek' || 'religions' =>
                        'assets/quizipedia/preview-mythology-greece-cover.webp',
                      _ => null,
                    },
                    title: switch (section) {
                      'history' => _t(
                        context,
                        'World history',
                        'История человечества',
                      ),
                      'culture' => _t(
                        context,
                        'Films, books and opera',
                        'Фильмы, книги и опера',
                      ),
                      'brands' => _t(
                        context,
                        'Brands and companies',
                        'Бренды и компании',
                      ),
                      'greek' => _t(
                        context,
                        'Greek gods',
                        'Древнегреческие боги',
                      ),
                      'religions' => _t(
                        context,
                        'Religions and traditions',
                        'Религии и традиции',
                      ),
                      'food' => _t(
                        context,
                        'Food and regional cuisines',
                        'Блюда и кухни мира',
                      ),
                      _ => _t(
                        context,
                        'People and their works',
                        'Люди и их произведения',
                      ),
                    },
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => switch (section) {
                          'brands' => BrandAtlasPage(bundle: widget.bundle),
                          'food' => FoodAtlasPage(bundle: widget.bundle),
                          'greek' || 'religions' => BeliefAtlasPage(
                            bundle: widget.bundle,
                            initialSection: section,
                          ),
                          _ => KnowledgeAtlasPage(
                            section: section,
                            bundle: widget.bundle,
                            historyEventMapBuilder: section == 'history'
                                ? (
                                    context, {
                                    required countryIds,
                                    required selectedCountryId,
                                    required onCountrySelected,
                                  }) => _LazyHistoryEventMap(
                                    load: _load,
                                    countryIds: countryIds,
                                    selectedCountryId: selectedCountryId,
                                    onCountrySelected: onCountrySelected,
                                  )
                                : null,
                          ),
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CatalogModulePage extends StatefulWidget {
  const _CatalogModulePage({required this.load, required this.builder});
  final Future<QuizipediaCatalog> Function() load;
  final Widget Function(QuizipediaCatalog) builder;
  @override
  State<_CatalogModulePage> createState() => _CatalogModulePageState();
}

class _CatalogModulePageState extends State<_CatalogModulePage> {
  late Future<QuizipediaCatalog> future = widget.load();
  @override
  Widget build(BuildContext context) => FutureBuilder<QuizipediaCatalog>(
    future: future,
    builder: (context, snapshot) {
      if (snapshot.hasData) return widget.builder(snapshot.data!);
      return Scaffold(
        appBar: AppBar(
          title: Text(_t(context, 'Loading section', 'Загружаем раздел')),
        ),
        body: snapshot.hasError
            ? _LoadError(onRetry: () => setState(() => future = widget.load()))
            : const Center(child: CircularProgressIndicator()),
      );
    },
  );
}

/// Created only after the history atlas switches to its map tab.  This keeps
/// the country geometry out of the initial timeline request.
class _LazyHistoryEventMap extends StatefulWidget {
  const _LazyHistoryEventMap({
    required this.load,
    required this.countryIds,
    required this.selectedCountryId,
    required this.onCountrySelected,
  });

  final Future<QuizipediaCatalog> Function() load;
  final Set<String> countryIds;
  final String? selectedCountryId;
  final ValueChanged<String?> onCountrySelected;

  @override
  State<_LazyHistoryEventMap> createState() => _LazyHistoryEventMapState();
}

class _LazyHistoryEventMapState extends State<_LazyHistoryEventMap> {
  late Future<QuizipediaCatalog> _future = widget.load();
  final TransformationController _controller = TransformationController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<QuizipediaCatalog>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return SizedBox(
          height: 260,
          child: Center(
            child: FilledButton.icon(
              onPressed: () => setState(() => _future = widget.load()),
              icon: const Icon(Icons.refresh),
              label: Text(_t(context, 'Retry map', 'Повторить загрузку карты')),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const SizedBox(
          height: 260,
          child: Center(child: CircularProgressIndicator()),
        );
      }
      final countries = snapshot.data!.countries;
      final knownIds = countries.map((country) => country.id).toSet();
      final selectableIds = widget.countryIds.intersection(knownIds);
      final selected = selectableIds.contains(widget.selectedCountryId)
          ? widget.selectedCountryId
          : null;
      return SizedBox(
        height: 300,
        child: QuizipediaWorldMap(
          features: countries,
          controller: _controller,
          selected: selected,
          highlighted: selected,
          showLabels: false,
          showSelectionLabel: false,
          labelPriorityIds: selectableIds,
          overlayLabels: {
            for (final country in countries)
              if (selectableIds.contains(country.id))
                country.id: Localizations.localeOf(context).languageCode == 'ru'
                    ? country.nameRu
                    : country.nameEn,
          },
          onSelect: (id) => widget.onCountrySelected(
            id != null && selectableIds.contains(id) ? id : null,
          ),
        ),
      );
    },
  );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _t(
              context,
              'Quizipedia image or catalog could not load.',
              'Не удалось загрузить изображение или каталог Quizipedia.',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onRetry,
            child: Text(_t(context, 'Retry', 'Повторить')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).maybePop(),
            child: Text(_t(context, 'Exit', 'Выйти')),
          ),
        ],
      ),
    ),
  );
}

Future<void> _showCredits(BuildContext context, QuizipediaCatalog catalog) =>
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_t(context, 'Credits', 'Источники')),
        content: SizedBox(
          width: 460,
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final credit in catalog.credits)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _t(
                            context,
                            credit['attribution'] as String,
                            russianCreditAttribution(credit),
                          ),
                        ),
                        Text(
                          _t(
                            context,
                            credit['license'] as String,
                            russianLearningText(credit['license'] as String),
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          children: [
                            TextButton(
                              onPressed: () => launchUrl(
                                Uri.parse(credit['source_url'] as String),
                                mode: LaunchMode.externalApplication,
                              ),
                              child: Text(_t(context, 'Source', 'Источник')),
                            ),
                            TextButton(
                              onPressed: () => launchUrl(
                                Uri.parse(credit['license_url'] as String),
                                mode: LaunchMode.externalApplication,
                              ),
                              child: Text(_t(context, 'License', 'Лицензия')),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_t(context, 'Close', 'Закрыть')),
          ),
        ],
      ),
    );

/// Reuse the geographic hit-testing round from the country topic picker.
Widget quizipediaLocationTraining(
  QuizipediaCatalog catalog, {
  AssetBundle? bundle,
  List<CountryFact> countryFacts = const [],
}) => _QuizGame(
  catalog: catalog,
  module: _Module.map,
  challenge: true,
  bundle: bundle ?? rootBundle,
  countryFacts: countryFacts,
);

class _QuizGame extends StatefulWidget {
  const _QuizGame({
    required this.catalog,
    required this.module,
    required this.challenge,
    required this.bundle,
    this.countryFacts = const [],
  });
  final QuizipediaCatalog catalog;
  final _Module module;
  final bool challenge;
  final AssetBundle bundle;
  final List<CountryFact> countryFacts;
  @override
  State<_QuizGame> createState() => _QuizGameState();
}

class _QuizGameState extends State<_QuizGame> {
  final _scroll = ScrollController();
  void _top() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
  });
  late final List<Map<String, dynamic>> _targets = switch (widget.module) {
    _Module.map =>
      widget.catalog.countryRows
          .where((row) => widget.catalog.mapTargetIds.contains(row['id']))
          .map(
            (row) => <String, dynamic>{
              ...row,
              'explanation_en': row['explanation_en'] ?? '',
              'explanation_ru': row['explanation_ru'] ?? '',
            },
          )
          .toList(),
    _Module.anatomy =>
      (widget.catalog.anatomy['targets'] as List).cast<Map<String, dynamic>>(),
    _Module.landmarks => widget.catalog.landmarks,
    _Module.sky => widget.catalog.constellations,
  };
  late QuizipediaSession _session;
  final TransformationController _controller = TransformationController();
  final Map<String, Future<ui.Image>> _images = {};
  final Map<String, Future<ui.Image>> _thumbnailImages = {};
  Future<PhotoThumbnails>? _thumbnailFuture;
  String? _selected;
  String? _exploreId;
  String _landmarkQuery = '', _landmarkCountryFilter = '', _landmarkTopic = '';
  String? _starInfo;
  int _questionIndex = 0;
  bool _wasCorrect = false;
  bool _showResult = false;

  @override
  void initState() {
    super.initState();
    final ids = _targets.map((row) => row['id'] as String).toList();
    final roundIds = List<String>.from(ids)..shuffle();
    _session = QuizipediaSession(roundIds.take(10).toList(), (correct) {
      if (widget.module != _Module.landmarks || !_reverse) return ids;
      final correctRow = _row(correct);
      final en = {correctRow['city_en'] as String};
      final ru = {correctRow['city_ru'] as String};
      final candidates = <String>[correct];
      for (final row in _targets) {
        final cityEn = row['city_en'] as String;
        final cityRu = row['city_ru'] as String;
        if (!en.contains(cityEn) && !ru.contains(cityRu)) {
          en.add(cityEn);
          ru.add(cityRu);
          candidates.add(row['id'] as String);
        }
      }
      return candidates;
    }, choiceCount: 6);
    _exploreId = widget.module == _Module.landmarks ? null : ids.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    for (final future in [..._images.values, ..._thumbnailImages.values]) {
      future.then((image) => image.dispose(), onError: (Object _) {});
    }
    super.dispose();
  }

  Map<String, dynamic> _row(String id) =>
      _targets.firstWhere((row) => row['id'] == id);
  String _name(String id) => _localized(context, _row(id), 'name');
  String _optionLabel(String id) =>
      widget.module == _Module.landmarks && _reverse
      ? _localized(context, _row(id), 'city')
      : _name(id);
  String get _currentId => widget.challenge ? _session.current : _exploreId!;
  Map<String, dynamic> get _current => _row(_currentId);
  String get _articleDomain => switch (widget.module) {
    _Module.map => 'country',
    _Module.anatomy => 'anatomy',
    _Module.landmarks => 'landmark',
    _Module.sky => 'constellation',
  };
  Widget _articleLink() =>
      QuestionArticleLink(domain: _articleDomain, targetId: _currentId);
  bool get _reverse => _questionIndex.isOdd;
  bool get _submitted => widget.challenge && _session.submitted;

  Future<ui.Image> _loadImage(String asset, {bool thumbnail = false}) {
    final images = thumbnail ? _thumbnailImages : _images;
    final limit = thumbnail ? 8 : 2;
    if (widget.module == _Module.landmarks &&
        !images.containsKey(asset) &&
        images.length >= limit) {
      final old = images.remove(images.keys.first)!;
      // Dispose after the old RawImage has left the rendered frame.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        old.then((image) => image.dispose(), onError: (Object _) {});
      });
    }
    return images.putIfAbsent(asset, () async {
      final data = await widget.bundle.load(asset);
      final bytes = Uint8List.fromList(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      final codec = await ui.instantiateImageCodec(bytes);
      try {
        final frame = await codec.getNextFrame();
        return frame.image;
      } finally {
        codec.dispose();
      }
    });
  }

  void _retryImage(String asset) => setState(() {
    _images.remove(asset);
    _thumbnailImages.remove(asset);
  });

  void _select(String? id) {
    if (_submitted) return;
    setState(() {
      if (widget.challenge) {
        _selected = id;
      } else {
        _exploreId = id ?? _exploreId;
      }
    });
  }

  void _submit() {
    if (_selected == null || _submitted) return;
    setState(() {
      _wasCorrect = _session.submit(_selected!);
    });
    _top();
    SemanticsService.sendAnnouncement(
      View.of(context),
      _wasCorrect
          ? _t(context, 'Correct', 'Верно')
          : _t(context, 'Incorrect', 'Неверно'),
      Directionality.of(context),
    );
  }

  void _next() {
    setState(() {
      if (_session.finished) {
        _showResult = true;
        return;
      }
      _questionIndex++;
      _session.next();
      _selected = null;
      _starInfo = null;
      _controller.value = Matrix4.identity();
    });
    _top();
  }

  void _restart() {
    setState(() {
      _questionIndex = 0;
      _session.restart();
      _showResult = false;
      _selected = null;
      _starInfo = null;
      _controller.value = Matrix4.identity();
    });
    _top();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.module == _Module.landmarks &&
        !widget.challenge &&
        _exploreId == null) {
      return _landmarkCatalogPage();
    }
    final row = _current;
    final imageAsset = switch (widget.module) {
      _Module.anatomy => widget.catalog.anatomy['image_asset'] as String,
      _Module.landmarks => row['image_asset'] as String,
      _ => null,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.module == _Module.landmarks
              ? _t(context, 'Photo catalog', 'Фотокаталог')
              : _moduleTitle(context, widget.module),
        ),
        actions: [
          FactPracticeAction(
            scope: switch (widget.module) {
              _Module.anatomy => 'endocrine',
              _Module.landmarks => 'landmarks',
              _Module.sky => 'sky',
              _Module.map => 'countries',
            },
            bundle: widget.bundle,
          ),
          IconButton(
            tooltip: _t(context, 'Credits', 'Источники'),
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showCredits(context, widget.catalog),
          ),
        ],
      ),
      body: SafeArea(
        child: imageAsset == null
            ? _content(null)
            : FutureBuilder<ui.Image>(
                future: _loadImage(imageAsset),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError || !snapshot.hasData) {
                    return _LoadError(onRetry: () => _retryImage(imageAsset));
                  }
                  return _content(snapshot.data);
                },
              ),
      ),
      bottomNavigationBar: _submitted && !_showResult
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton(
                  onPressed: _next,
                  child: Text(_t(context, 'Next', 'Далее')),
                ),
              ),
            )
          : null,
    );
  }

  Widget _content(ui.Image? image) {
    if (_showResult) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _t(context, 'Round complete', 'Раунд завершён'),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Text(
              _t(
                context,
                'Score: ${_session.score} / ${_session.targets.length}',
                'Счёт: ${_session.score} / ${_session.targets.length}',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _restart,
              child: Text(_t(context, 'Restart', 'Начать заново')),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(_t(context, 'Exit', 'Выйти')),
            ),
          ],
        ),
      );
    }
    if (widget.module == _Module.map) return _mapContent();
    return MapScrollView(
      controller: _scroll,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.challenge
                ? _t(
                    context,
                    'Training · local unranked',
                    'Тренировка · без рейтинга',
                  )
                : _t(
                    context,
                    'Explore · local unranked',
                    'Изучение · без рейтинга',
                  ),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          if (widget.challenge)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                _t(
                  context,
                  'Question ${_questionIndex + 1} of ${_session.targets.length} · Score ${_session.score}',
                  'Вопрос ${_questionIndex + 1} из ${_session.targets.length} · Счёт ${_session.score}',
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(_prompt(), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (_submitted) _feedback(),
          _visual(image),
          if (widget.module == _Module.sky)
            Text(
              _t(
                context,
                'Fixed J2000 learning atlas; patterns are not IAU boundaries or the current sky.',
                'Учебный атлас J2000: рисунки не являются границами МАС или текущим небом.',
              ),
            ),
          if (_starInfo != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_starInfo!),
            ),
          const SizedBox(height: 12),
          if (widget.challenge) _challengeControls() else _exploreControls(),
          const SizedBox(height: 8),
          if (widget.challenge)
            TextButton(
              onPressed: _restart,
              child: Text(_t(context, 'Restart', 'Начать заново')),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(_t(context, 'Exit', 'Выйти')),
          ),
        ],
      ),
    );
  }

  Widget _mapContent() => LayoutBuilder(
    builder: (context, constraints) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.challenge
                    ? _t(
                        context,
                        'Training · local unranked',
                        'Тренировка · без рейтинга',
                      )
                    : _t(
                        context,
                        'Explore · local unranked',
                        'Изучение · без рейтинга',
                      ),
              ),
              if (widget.challenge)
                Text(
                  _t(
                    context,
                    'Question ${_questionIndex + 1} of ${_session.targets.length} · Score ${_session.score}',
                    'Вопрос ${_questionIndex + 1} из ${_session.targets.length} · Счёт ${_session.score}',
                  ),
                ),
              Text(_prompt(), style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
        Expanded(child: _mapView()),
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: constraints.maxHeight * .38),
          child: SingleChildScrollView(
            key: const Key('map-details'),
            controller: _scroll,
            // Keep wrapped text and controls clear of the global feedback FAB.
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 72, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_submitted) _feedback(),
                if (widget.challenge)
                  _challengeControls()
                else
                  _mapExploreControls(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(_t(context, 'Exit', 'Выйти')),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _mapExploreControls() {
    final description =
        _current['explanation_${Localizations.localeOf(context).languageCode == 'ru' ? 'ru' : 'en'}'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(_name(_currentId), style: Theme.of(context).textTheme.titleMedium),
        if (description is String && description.isNotEmpty) Text(description),
        _articleLink(),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('map-country-search'),
          onPressed: _findCountry,
          icon: const Icon(Icons.search),
          label: Text(_t(context, 'Find a country', 'Найти страну')),
        ),
      ],
    );
  }

  Future<void> _findCountry() async {
    var query = '';
    final chosen = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: Text(_t(context, 'Find a country', 'Найти страну')),
          content: SizedBox(
            width: 400,
            height: MediaQuery.sizeOf(context).height * .5,
            child: Column(
              children: [
                TextField(
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: _t(context, 'Country name', 'Название страны'),
                  ),
                  onChanged: (value) =>
                      update(() => query = value.trim().toLowerCase()),
                ),
                Expanded(
                  child: ListView(
                    children: [
                      for (final row in _targets)
                        if ((row['name_ru'] as String).toLowerCase().contains(
                              query,
                            ) ||
                            (row['name_en'] as String).toLowerCase().contains(
                              query,
                            ))
                          ListTile(
                            title: Text(_localized(context, row, 'name')),
                            selected: row['id'] == _exploreId,
                            onTap: () => Navigator.pop(
                              dialogContext,
                              row['id'] as String,
                            ),
                          ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(_t(context, 'Cancel', 'Отмена')),
            ),
          ],
        ),
      ),
    );
    if (mounted && chosen != null) _select(chosen);
  }

  String _prompt() {
    if (!widget.challenge) {
      return _t(
        context,
        'Choose an item to explore',
        'Выберите объект для изучения',
      );
    }
    if (widget.module == _Module.map) {
      return _reverse
          ? _t(
              context,
              'Which country is highlighted?',
              'Какая страна выделена?',
            )
          : _t(
              context,
              'Find ${_name(_currentId)} on the map',
              'Найдите на карте: ${_name(_currentId)}',
            );
    }
    if (widget.module == _Module.anatomy) {
      return _reverse
          ? _t(context, 'Which gland is highlighted?', 'Какая железа выделена?')
          : _t(
              context,
              'Tap the spot for ${_name(_currentId)}',
              'Нажмите на точку: ${_name(_currentId)}',
            );
    }
    if (widget.module == _Module.landmarks) {
      return _reverse
          ? _t(
              context,
              'Where is this landmark located?',
              'Где находится эта достопримечательность?',
            )
          : _t(context, 'Name this landmark', 'Назовите достопримечательность');
    }
    return _t(
      context,
      'Name this constellation pattern',
      'Назовите рисунок созвездия',
    );
  }

  Widget _visual(ui.Image? image) => switch (widget.module) {
    _Module.map => _mapView(),
    _Module.anatomy => _anatomyView(image!),
    _Module.landmarks => _photoView(image!),
    _Module.sky => _skyView(),
  };

  Widget _challengeControls() {
    final tapMode =
        (widget.module == _Module.map || widget.module == _Module.anatomy) &&
        !_reverse;
    final options = _session.options;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tapMode)
          Text(
            _t(
              context,
              'Tap the picture or use a numbered choice. Then press Check.',
              'Нажмите на рисунок или выберите номер. Затем нажмите «Проверить».',
            ),
          ),
        if (tapMode)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < options.length; i++)
                _choiceButton(
                  id: options[i],
                  label: _t(
                    context,
                    'Spot ${widget.module == _Module.anatomy ? _targets.indexWhere((row) => row['id'] == options[i]) + 1 : i + 1}',
                    'Точка ${widget.module == _Module.anatomy ? _targets.indexWhere((row) => row['id'] == options[i]) + 1 : i + 1}',
                  ),
                  semantic: _t(context, 'Choice ${i + 1}', 'Вариант ${i + 1}'),
                ),
            ],
          )
        else
          for (final id in options)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: _choiceButton(
                id: id,
                label: _optionLabel(id),
                semantic: _optionLabel(id),
              ),
            ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _selected == null || _submitted ? null : _submit,
          child: Text(_t(context, 'Check', 'Проверить')),
        ),
      ],
    );
  }

  Widget _choiceButton({
    required String id,
    required String label,
    required String semantic,
  }) {
    final selected = _selected == id;
    final correct = id == _currentId;
    final selectedWrong = _submitted && selected && !correct;
    final colors = Theme.of(context).colorScheme;
    final background = !_submitted
        ? (selected ? colors.secondaryContainer : null)
        : correct
        ? colors.primaryContainer
        : selectedWrong
        ? colors.errorContainer
        : colors.surfaceContainerHighest;
    final status = correct
        ? _t(context, 'Correct answer', 'Правильный ответ')
        : selectedWrong
        ? _t(context, 'Your answer: incorrect', 'Ваш ответ: неверно')
        : _t(context, 'Not selected', 'Не выбран');
    return Semantics(
      label: semantic,
      child: OutlinedButton(
        key: Key('quizipedia-option-$id'),
        onPressed: _submitted ? null : () => _select(id),
        style: OutlinedButton.styleFrom(
          disabledForegroundColor: colors.onSurface,
          disabledBackgroundColor: background,
          minimumSize: const Size(48, 48),
          backgroundColor: background,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (_submitted)
                  Icon(
                    correct
                        ? Icons.check_circle_outline
                        : selectedWrong
                        ? Icons.cancel_outlined
                        : Icons.circle_outlined,
                  ),
                if (_submitted) const SizedBox(width: 8),
                Expanded(child: Text(label)),
              ],
            ),
            if (_submitted)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 32, top: 2),
                child: Text(
                  status,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _landmarkCountry(Map<String, dynamic> row) {
    if (row['country_name_ru'] is String && row['country_name_en'] is String) {
      return _localized(context, row, 'country_name');
    }
    final countries = widget.catalog.countryRows.where(
      (c) => c['id'] == row['country_iso2'],
    );
    return countries.isEmpty
        ? row['country_iso2'] as String
        : _localized(context, countries.first, 'name');
  }

  void _chooseLandmark(String id) => setState(() {
    _exploreId = id;
    _controller.value = Matrix4.identity();
  });

  Widget _landmarkCatalogPage() {
    String normal(String value) => value.toLowerCase().replaceAll('ё', 'е');
    String topicOf(Map<String, dynamic> row) {
      final tags = row['tag_ids'];
      if (tags is List) {
        final topic = tags
            .whereType<String>()
            .where((tag) => tag.startsWith('topic:'))
            .firstOrNull;
        return topic?.substring('topic:'.length) ?? '';
      }
      return tags is Map ? tags['topic'] as String? ?? '' : '';
    }

    final topics =
        _targets
            .map(topicOf)
            .where((value) => value.isNotEmpty)
            .toSet()
            .toList()
          ..sort();
    final countries =
        _targets.map((row) => row['country_iso2'] as String).toSet().toList()
          ..sort();
    final rows = _targets.where((row) {
      final topic = topicOf(row);
      final searchable =
          '${_localized(context, row, 'name')} ${_localized(context, row, 'city')} ${_landmarkCountry(row)}';
      return (_landmarkQuery.isEmpty ||
              normal(searchable).contains(normal(_landmarkQuery))) &&
          (_landmarkCountryFilter.isEmpty ||
              row['country_iso2'] == _landmarkCountryFilter) &&
          (_landmarkTopic.isEmpty || topic == _landmarkTopic);
    }).toList();
    return Scaffold(
      appBar: AppBar(title: Text(_t(context, 'Photo catalog', 'Фотокаталог'))),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                key: const Key('landmark-catalog-search'),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: _t(context, 'Search photos', 'Найти фотографию'),
                ),
                onChanged: (value) => setState(() => _landmarkQuery = value),
              ),
            ),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(42),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  ChoiceChip(
                    key: const Key('landmark-country-all'),
                    label: Text(_t(context, 'All countries', 'Все страны')),
                    selected: _landmarkCountryFilter.isEmpty,
                    onSelected: (_) =>
                        setState(() => _landmarkCountryFilter = ''),
                  ),
                  for (final country in countries)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 6),
                      child: ChoiceChip(
                        key: Key('landmark-country-$country'),
                        label: Text(
                          _landmarkCountry(
                            _targets.firstWhere(
                              (row) => row['country_iso2'] == country,
                            ),
                          ),
                        ),
                        selected: _landmarkCountryFilter == country,
                        onSelected: (_) =>
                            setState(() => _landmarkCountryFilter = country),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(42),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  ChoiceChip(
                    key: const Key('landmark-topic-all'),
                    label: Text(_t(context, 'All types', 'Все типы')),
                    selected: _landmarkTopic.isEmpty,
                    onSelected: (_) => setState(() => _landmarkTopic = ''),
                  ),
                  for (final topic in topics)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(start: 6),
                      child: ChoiceChip(
                        key: Key('landmark-topic-$topic'),
                        label: Text(
                          topic == 'architecture'
                              ? _t(context, 'Architecture', 'Архитектура')
                              : russianLearningText(topic),
                        ),
                        selected: _landmarkTopic == topic,
                        onSelected: (_) =>
                            setState(() => _landmarkTopic = topic),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: rows.isEmpty
                  ? Center(
                      child: Text(
                        _t(
                          context,
                          'No matching photographs',
                          'Фотографий по запросу нет',
                        ),
                      ),
                    )
                  : GridView.builder(
                      key: const Key('landmark-catalog-grid'),
                      scrollCacheExtent: const ScrollCacheExtent.pixels(0),
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: .85,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                      itemCount: rows.length,
                      itemBuilder: (context, index) {
                        final row = rows[index];
                        return Semantics(
                          button: true,
                          label: _localized(context, row, 'name'),
                          child: InkWell(
                            key: Key('landmark-catalog-${row['id']}'),
                            onTap: () => _chooseLandmark(row['id'] as String),
                            child: Card(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: row['thumbnail_asset'] is String
                                        ? Image.asset(
                                            row['thumbnail_asset'] as String,
                                            bundle: widget.bundle,
                                            fit: BoxFit.cover,
                                            cacheWidth: _thumbnailDecodeWidth(
                                              context,
                                              (MediaQuery.sizeOf(context)
                                                          .width -
                                                      34) /
                                                  2,
                                            ),
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                                  Icons.photo_outlined,
                                                ),
                                          )
                                        : const Icon(Icons.photo_outlined),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(8),
                                    child: Text(
                                      _localized(context, row, 'name'),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  int _thumbnailDecodeWidth(BuildContext context, double logicalWidth) => math
      .min(
        512,
        math.max(
          1,
          (logicalWidth * MediaQuery.devicePixelRatioOf(context)).ceil(),
        ),
      )
      .toInt();

  Future<void> _pickLandmark() async {
    var query = '';
    final individualPreviews = _targets.every(
      (row) => row['thumbnail_asset'] is String,
    );
    String normalized(String text) => text.toLowerCase().replaceAll('ё', 'е');
    final id = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final rows = _targets
              .where(
                (row) => normalized(
                  '${_localized(context, row, 'name')} ${_localized(context, row, 'city')} ${_landmarkCountry(row)}',
                ).contains(normalized(query)),
              )
              .toList();
          return FutureBuilder<PhotoThumbnails>(
            future: individualPreviews
                ? null
                : (_thumbnailFuture ??= PhotoThumbnails.load(widget.bundle)),
            builder: (context, thumbs) => SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 16,
                  bottom: MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: SizedBox(
                  height: MediaQuery.sizeOf(context).height * .8,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              _t(context, 'Photo catalog', 'Фотокаталог'),
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          IconButton(
                            tooltip: _t(context, 'Close', 'Закрыть'),
                            onPressed: () => Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      TextField(
                        key: const Key('landmark-search'),
                        onChanged: (value) =>
                            setSheetState(() => query = value),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          labelText: _t(
                            context,
                            'Name, city or country',
                            'Название, город или страна',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (!individualPreviews &&
                          thumbs.connectionState != ConnectionState.done)
                        LinearProgressIndicator(
                          semanticsLabel: _t(
                            context,
                            'Loading previews',
                            'Загрузка превью',
                          ),
                        ),
                      if (!individualPreviews && thumbs.hasError)
                        TextButton.icon(
                          key: const Key('landmark-thumbnails-retry'),
                          onPressed: () =>
                              setSheetState(() => _thumbnailFuture = null),
                          icon: const Icon(Icons.refresh),
                          label: Text(
                            _t(
                              context,
                              'Retry previews',
                              'Повторить загрузку превью',
                            ),
                          ),
                        ),
                      Expanded(
                        child: rows.isEmpty
                            ? Center(
                                child: Text(
                                  _t(
                                    context,
                                    'No matching photographs',
                                    'Фотографий по запросу нет',
                                  ),
                                ),
                              )
                            : ListView.builder(
                                scrollCacheExtent:
                                    const ScrollCacheExtent.pixels(0),
                                itemCount: rows.length,
                                itemBuilder: (context, index) {
                                  final row = rows[index];
                                  final preview =
                                      thumbs.data?.photos[row['id']];
                                  return ListTile(
                                    key: Key('landmark-choice-${row['id']}'),
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    leading: SizedBox(
                                      width: 64,
                                      height: 56,
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: individualPreviews
                                            ? Image.asset(
                                                row['thumbnail_asset']
                                                    as String,
                                                bundle: widget.bundle,
                                                fit: BoxFit.cover,
                                                cacheWidth:
                                                    _thumbnailDecodeWidth(
                                                      context,
                                                      64,
                                                    ),
                                                errorBuilder: (_, _, _) =>
                                                    const Icon(
                                                      Icons.photo_outlined,
                                                    ),
                                              )
                                            : preview == null
                                            ? const Icon(Icons.photo_outlined)
                                            : Image.memory(
                                                preview,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) =>
                                                    const Icon(
                                                      Icons.photo_outlined,
                                                    ),
                                              ),
                                      ),
                                    ),
                                    title: Text(
                                      _localized(context, row, 'name'),
                                    ),
                                    subtitle: Text(
                                      '${_localized(context, row, 'city')} · ${_landmarkCountry(row)}',
                                    ),
                                    selected: row['id'] == _exploreId,
                                    onTap: () => Navigator.pop(
                                      sheetContext,
                                      row['id'] as String,
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
    if (mounted && id != null) _chooseLandmark(id);
  }

  Widget _landmarkControls() {
    final index = _targets.indexWhere((r) => r['id'] == _exploreId);
    return Row(
      children: [
        IconButton(
          tooltip: _t(context, 'Previous photograph', 'Предыдущее фото'),
          onPressed: () => _chooseLandmark(
            _targets[(index - 1 + _targets.length) % _targets.length]['id']
                as String,
          ),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: FilledButton.tonalIcon(
            key: const Key('landmark-picker'),
            onPressed: _pickLandmark,
            icon: const Icon(Icons.photo_library_outlined),
            label: Text(
              _t(
                context,
                'Catalog: ${_targets.length} photos',
                'Каталог: ${_targets.length} фото',
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: _t(context, 'Next photograph', 'Следующее фото'),
          onPressed: () => _chooseLandmark(
            _targets[(index + 1) % _targets.length]['id'] as String,
          ),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _exploreControls() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(_name(_currentId), style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      Text(_localized(context, _current, 'explanation')),
      _articleLink(),
      if (widget.module == _Module.landmarks)
        Text(
          _t(
            context,
            'Location: ${_localized(context, _current, 'city')}',
            'Место: ${_localized(context, _current, 'city')}',
          ),
        ),
      const SizedBox(height: 8),
      if (widget.module == _Module.landmarks) ...[
        _landmarkControls(),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const Key('landmark-photo-training'),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => _QuizGame(
                catalog: widget.catalog,
                module: _Module.landmarks,
                challenge: true,
                bundle: widget.bundle,
              ),
            ),
          ),
          icon: const Icon(Icons.quiz_outlined),
          label: Text(_t(context, 'Recognize photographs', 'Узнавать по фото')),
        ),
      ] else
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final row in _targets)
              OutlinedButton(
                onPressed: () {
                  setState(() {
                    _exploreId = row['id'] as String;
                    _starInfo = null;
                    _controller.value = Matrix4.identity();
                  });
                },
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 44),
                ),
                child: Text(_localized(context, row, 'name')),
              ),
          ],
        ),
    ],
  );

  List<Widget> _countryFeedback() {
    final fact = widget.countryFacts
        .where((f) => f.id == _currentId)
        .firstOrNull;
    if (fact == null) return const [];
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final neighbors =
        fact.neighbors
            .map(
              (id) => widget.countryFacts.where((f) => f.id == id).firstOrNull,
            )
            .nonNulls
            .map((f) => ru ? f.nameRu : f.nameEn)
            .toList()
          ..sort();
    return [
      if (fact.capital.isNotEmpty)
        Text(
          _t(
            context,
            'Capital: ${fact.capital}',
            'Столица: ${russianCountryLabel(fact.capital)}',
          ),
        ),
      if (neighbors.isNotEmpty)
        Text(
          _t(
            context,
            'Land neighbours: ${neighbors.join(', ')}',
            'Соседи по суше: ${neighbors.join(', ')}',
          ),
        ),
    ];
  }

  Widget _feedback() {
    final correct = _current;
    final answer = _optionLabel(_currentId);
    return Semantics(
      liveRegion: true,
      child: Card(
        key: const Key('quizipedia-feedback'),
        color: _wasCorrect
            ? Theme.of(context).colorScheme.primaryContainer
            : Theme.of(context).colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _wasCorrect
                    ? _t(context, 'Correct', 'Верно')
                    : _t(context, 'Incorrect', 'Неверно'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (_selected != null && !_wasCorrect)
                Text(
                  _t(
                    context,
                    'Your answer: ${_optionLabel(_selected!)}',
                    'Ваш ответ: ${_optionLabel(_selected!)}',
                  ),
                ),
              Text(
                _t(
                  context,
                  'Correct answer: $answer',
                  'Правильный ответ: $answer',
                ),
              ),
              if (widget.module == _Module.landmarks)
                Text(
                  _t(
                    context,
                    'Location: ${_localized(context, correct, 'city')}',
                    'Место: ${_localized(context, correct, 'city')}',
                  ),
                ),
              if (_localized(context, correct, 'explanation').isNotEmpty)
                Text(_localized(context, correct, 'explanation')),
              if (widget.module == _Module.sky)
                ExpansionTile(
                  key: const Key('native-option-explanations'),
                  title: Text(
                    _t(
                      context,
                      'Every option explained',
                      'Пояснения ко всем вариантам',
                    ),
                  ),
                  children: [
                    for (final id in _session.options)
                      ListTile(
                        leading: Icon(
                          id == _currentId
                              ? Icons.check_circle_outline
                              : id == _selected
                              ? Icons.cancel_outlined
                              : Icons.circle_outlined,
                        ),
                        title: Text(_name(id)),
                        subtitle: Text(
                          _localized(context, _row(id), 'explanation'),
                        ),
                      ),
                  ],
                ),
              if (widget.module == _Module.map) ..._countryFeedback(),
              if (widget.module == _Module.landmarks)
                ExpansionTile(
                  key: const Key('landmark-other-options'),
                  title: Text(
                    _t(
                      context,
                      'Other options explained',
                      'Объяснения остальных вариантов',
                    ),
                  ),
                  children: [
                    for (final id in _session.options.where(
                      (id) => id != _currentId,
                    ))
                      ListTile(
                        title: Text(_name(id)),
                        subtitle: Text(
                          '${_localized(context, _row(id), 'city')} · ${_landmarkCountry(_row(id))}\n${_localized(context, _row(id), 'explanation')}',
                        ),
                      ),
                  ],
                ),
              _articleLink(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sceneViewport(double ratio, Widget Function(Size) scene) =>
      LayoutBuilder(
        builder: (context, constraints) {
          final width = math.min(constraints.maxWidth, 700.0).toDouble();
          final height = width / ratio;
          final size = Size(width, height);
          return MapInteraction(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: width,
                    height: height,
                    child: ClipRect(
                      child: InteractiveViewer(
                        key: const Key('quizipedia-viewport'),
                        transformationController: _controller,
                        constrained: false,
                        boundaryMargin: const EdgeInsets.all(100),
                        minScale: 1,
                        maxScale: 6,
                        child: SizedBox(
                          width: width,
                          height: height,
                          child: scene(size),
                        ),
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        tooltip: _t(context, 'Zoom in', 'Увеличить'),
                        icon: const Icon(Icons.zoom_in),
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        onPressed: () => _zoom(1.5),
                      ),
                      IconButton(
                        tooltip: _t(context, 'Zoom out', 'Уменьшить'),
                        icon: const Icon(Icons.zoom_out),
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        onPressed: () => _zoom(1 / 1.5),
                      ),
                      IconButton(
                        tooltip: _t(context, 'Reset view', 'Сбросить вид'),
                        icon: const Icon(Icons.center_focus_strong),
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        onPressed: () => _controller.value = Matrix4.identity(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );

  void _zoom(double factor) {
    final current = _controller.value.getMaxScaleOnAxis();
    final next = (current * factor).clamp(1.0, 6.0);
    final ratio = next / current;
    _controller.value = _controller.value.clone()
      ..scaleByDouble(ratio, ratio, ratio, 1);
  }

  Widget _mapView() {
    final highlight = widget.challenge
        ? (_reverse || _submitted ? _currentId : null)
        : _exploreId;
    return QuizipediaWorldMap(
      features: widget.catalog.countries,
      controller: _controller,
      selected: widget.challenge ? _selected : _exploreId,
      highlighted: highlight,
      correct: _submitted ? _currentId : null,
      numbers: widget.challenge && !_reverse ? _session.options : const [],
      showLabels: !widget.challenge,
      selectionEnabled: !_submitted && (!widget.challenge || !_reverse),
      onSelect: _select,
    );
  }

  Widget _anatomyView(ui.Image image) {
    final anatomy = widget.catalog.anatomy;
    final ratio =
        (anatomy['width'] as num).toDouble() /
        (anatomy['height'] as num).toDouble();
    final allSpots = <_Hotspot>[];
    for (var i = 0; i < _targets.length; i++) {
      final row = _targets[i];
      for (final spot
          in (row['hotspots'] as List).cast<Map<String, dynamic>>()) {
        allSpots.add(
          _Hotspot(
            row['id'] as String,
            i + 1,
            (spot['x'] as num).toDouble(),
            (spot['y'] as num).toDouble(),
            (spot['radius'] as num).toDouble(),
          ),
        );
      }
    }
    return _sceneViewport(
      ratio,
      (size) => Semantics(
        label: _t(
          context,
          'Endocrine diagram with numbered spots',
          'Схема эндокринной системы с пронумерованными точками',
        ),
        child: GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            if (_submitted) return;
            final p = Offset(
              details.localPosition.dx / size.width,
              details.localPosition.dy / size.height,
            );
            final hits = allSpots
                .where((spot) {
                  final dx = (p.dx - spot.x) * size.width;
                  final dy = (p.dy - spot.y) * size.height;
                  final radius = math.max(
                    22.0,
                    spot.radius * math.min(size.width, size.height),
                  );
                  return dx * dx + dy * dy <= radius * radius;
                })
                .map((spot) => spot.id)
                .toSet()
                .toList();
            if (hits.isEmpty) {
              if (widget.challenge) _select(null);
            } else if (hits.length == 1) {
              _select(hits.first);
            } else {
              showModalBottomSheet<void>(
                context: context,
                builder: (sheetContext) => SafeArea(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _t(
                            context,
                            'Choose the intended numbered spot',
                            'Выберите нужную пронумерованную точку',
                          ),
                        ),
                      ),
                      for (final id in hits)
                        ListTile(
                          title: Text(
                            widget.challenge
                                ? _t(
                                    context,
                                    'Spot ${_targets.indexWhere((row) => row['id'] == id) + 1}',
                                    'Точка ${_targets.indexWhere((row) => row['id'] == id) + 1}',
                                  )
                                : _name(id),
                          ),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            _select(id);
                          },
                        ),
                    ],
                  ),
                ),
              );
            }
          },
          child: CustomPaint(
            key: const Key('quizipedia-anatomy'),
            size: size,
            painter: _AnatomyPainter(
              image: image,
              spots: allSpots,
              numbers: {for (final spot in allSpots) spot.id: spot.number},
              highlighted: widget.challenge
                  ? (_reverse || _submitted ? _currentId : null)
                  : _exploreId,
              selected: _selected,
              correct: _submitted ? _currentId : null,
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoView(ui.Image image) {
    final width = image.width.toDouble(), height = image.height.toDouble();
    return Semantics(
      label: _t(context, 'Photograph', 'Фотография'),
      child: SizedBox(
        height: 320,
        child: Center(
          child: RawImage(
            image: image,
            fit: BoxFit.contain,
            width: math.min(600.0, width).toDouble(),
            height: math.min(320.0, height).toDouble(),
          ),
        ),
      ),
    );
  }

  Widget _skyView() {
    final row = _current;
    final stars = (row['stars'] as List).cast<Map<String, dynamic>>();
    final lines = (row['lines'] as List).cast<List>();
    final canInspect = !widget.challenge || _submitted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sceneViewport(1.2, (size) {
          final points = projectConstellation(stars, size);
          return Semantics(
            label: _t(
              context,
              'Constellation star pattern',
              'Звёздный рисунок созвездия',
            ),
            child: GestureDetector(
              excludeFromSemantics: true,
              behavior: HitTestBehavior.opaque,
              onTapUp: canInspect
                  ? (details) {
                      Map<String, dynamic>? nearest;
                      var distance = double.infinity;
                      for (final star in stars) {
                        final at = points[star['id']]!;
                        final d = (details.localPosition - at).distance;
                        if (d < distance) {
                          distance = d;
                          nearest = star;
                        }
                      }
                      if (nearest != null && distance <= 24) {
                        setState(() => _starInfo = _starDescription(nearest!));
                      }
                    }
                  : null,
              child: CustomPaint(
                key: const Key('quizipedia-sky'),
                size: size,
                painter: _SkyPainter(stars, lines, points),
              ),
            ),
          );
        }),
        if (canInspect)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final star in stars)
                OutlinedButton(
                  onPressed: () =>
                      setState(() => _starInfo = _starDescription(star)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(44, 44),
                  ),
                  child: Text(
                    Localizations.localeOf(context).languageCode == 'ru'
                        ? star['name_ru'] as String? ?? star['name'] as String
                        : star['name'] as String,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  String _starDescription(Map<String, dynamic> star) => _t(
    context,
    '${star['name']} · magnitude ${star['magnitude']}',
    '${star['name_ru'] ?? star['name']} · звёздная величина ${star['magnitude']}',
  );
}

class _Hotspot {
  const _Hotspot(this.id, this.number, this.x, this.y, this.radius);
  final String id;
  final int number;
  final double x, y, radius;
}

/// A map has its own gesture area and controls; the page does not intercept pan.
class QuizipediaWorldMap extends StatefulWidget {
  const QuizipediaWorldMap({
    super.key,
    required this.features,
    required this.controller,
    required this.onSelect,
    this.selected,
    this.highlighted,
    this.correct,
    this.numbers = const [],
    this.showLabels = true,
    this.selectionEnabled = true,
    this.focusTarget,
    this.focusRequest = 0,
    this.labelPriorityIds = const {},
    this.neighborIds = const {},
    this.overlayLabels = const {},
    this.capitalPoints = const {},
    this.capitalLabels = const {},
    this.showFlags = false,
    this.alwaysShowCountryNames = false,
    this.showSelectionLabel = true,
    this.waters = const [],
    this.selectedWater,
    this.showWaterLabels = true,
    this.onWaterSelect,
  });
  final List<QuizipediaFeature> features;
  final TransformationController controller;
  final ValueChanged<String?> onSelect;
  final String? selected, highlighted, correct;
  final List<String> numbers;
  final bool showLabels, selectionEnabled;

  /// A search result can request camera focus without revealing a quiz answer.
  final String? focusTarget;
  final int focusRequest;
  final Set<String> labelPriorityIds;

  /// Land neighbours of the selected country get a separate outline.
  final Set<String> neighborIds;
  final Map<String, String> overlayLabels;

  /// Normalised world coordinates for capital dots (west→east, north→south).
  /// Labels remain owned by the caller so they use verified local fact text.
  final Map<String, Offset> capitalPoints;
  final Map<String, String> capitalLabels;
  final bool showFlags, showSelectionLabel, alwaysShowCountryNames;
  final List<WaterShape> waters;
  final String? selectedWater;
  final bool showWaterLabels;
  final ValueChanged<String>? onWaterSelect;

  @override
  State<QuizipediaWorldMap> createState() => _QuizipediaWorldMapState();
}

class _QuizipediaWorldMapState extends State<QuizipediaWorldMap>
    with SingleTickerProviderStateMixin {
  // A full-screen route keeps the compact map mounted below it.  The two map
  // states deliberately share one controller, so retain the active viewport
  // with the controller rather than with either state.
  static final Expando<Size> _cameraViewports = Expando<Size>(
    'quizipedia map viewport',
  );
  late final AnimationController _camera = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  Animation<Matrix4>? _cameraFrames;
  Offset _doubleTapAt = Offset.zero;
  bool _cameraActive = false;
  int _viewportRevision = 0;

  bool get _ownsCamera =>
      _cameraActive && (ModalRoute.of(context)?.isCurrent ?? true);

  @override
  void initState() {
    super.initState();
    _camera.addListener(() {
      if (_ownsCamera && _cameraFrames != null) {
        widget.controller.value = _cameraFrames!.value;
      }
    });
    if (widget.focusTarget != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus(widget.focusTarget);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (active == _cameraActive) return;
    _cameraActive = active;
    if (!active) {
      _camera.stop();
    } else {
      _syncCameraViewport();
    }
  }

  @override
  void didUpdateWidget(covariant QuizipediaWorldMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusTarget != null &&
        (widget.focusTarget != oldWidget.focusTarget ||
            widget.focusRequest != oldWidget.focusRequest)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus(widget.focusTarget);
      });
    }
  }

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _moveCamera(Matrix4 target) {
    if (!_ownsCamera) return;
    _camera.stop();
    if (MediaQuery.disableAnimationsOf(context)) {
      widget.controller.value = target;
      return;
    }
    _cameraFrames = Matrix4Tween(
      begin: widget.controller.value.clone(),
      end: target,
    ).animate(CurvedAnimation(parent: _camera, curve: Curves.easeOutCubic));
    _camera.forward(from: 0);
  }

  Size _view = Size.zero;
  Size get _scene => Size(
    math.min(_view.width, _view.height * 2),
    math.min(_view.width, _view.height * 2) / 2,
  );
  QuizipediaFeature? get _selected => widget.features
      .where((feature) => feature.id == widget.selected)
      .firstOrNull;

  static Size _sceneFor(Size view) {
    final width = math.min(view.width, view.height * 2);
    return Size(width, width / 2);
  }

  /// Reframe a manual transform around the same normalised world point when
  /// the route changes the viewport's size or centred map origin.
  Matrix4 _reframeCamera(Size previous, Size next) {
    final previousScene = _sceneFor(previous);
    final nextScene = _sceneFor(next);
    final oldCenter = Offset(previous.width / 2, previous.height / 2);
    final oldFocal = widget.controller.toScene(oldCenter);
    final world = Offset(
      (oldFocal.dx - (previous.width - previousScene.width) / 2) /
          previousScene.width,
      (oldFocal.dy - (previous.height - previousScene.height) / 2) /
          previousScene.height,
    );
    final nextFocal = Offset(
      (next.width - nextScene.width) / 2 + world.dx * nextScene.width,
      (next.height - nextScene.height) / 2 + world.dy * nextScene.height,
    );
    final scale = widget.controller.value.getMaxScaleOnAxis();
    return Matrix4.identity()
      ..translateByDouble(
        next.width / 2 - nextFocal.dx * scale,
        next.height / 2 - nextFocal.dy * scale,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, scale, 1);
  }

  void _syncCameraViewport() {
    final revision = ++_viewportRevision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          !_ownsCamera ||
          _view.isEmpty ||
          revision != _viewportRevision) {
        return;
      }
      final previous = _cameraViewports[widget.controller];
      if (previous != null && previous != _view && !previous.isEmpty) {
        _camera.stop();
        widget.controller.value = _reframeCamera(previous, _view);
      }
      _cameraViewports[widget.controller] = _view;
    });
  }

  void _zoom(double factor, [Offset? focalPoint]) {
    final scale = widget.controller.value.getMaxScaleOnAxis();
    final next = (scale * factor).clamp(1.0, 16.0).toDouble();
    if (next == 1) {
      _moveCamera(Matrix4.identity());
      return;
    }
    final center = focalPoint ?? Offset(_view.width / 2, _view.height / 2);
    final scene = widget.controller.toScene(center);
    _moveCamera(
      Matrix4.identity()
        ..translateByDouble(
          center.dx - scene.dx * next,
          center.dy - scene.dy * next,
          0,
          1,
        )
        ..scaleByDouble(next, next, next, 1),
    );
  }

  void _focus([String? id]) {
    final feature = id == null
        ? _selected
        : widget.features.where((f) => f.id == id).firstOrNull;
    if (feature == null || _view.isEmpty) return;
    // Use the largest part, avoiding distant islands stretching the camera.
    Rect? bounds;
    for (final polygon in feature.polygons) {
      final ring = polygon.first;
      final xs = ring.map((p) => p.x), ys = ring.map((p) => p.y);
      final rect = Rect.fromLTRB(
        xs.reduce(math.min),
        ys.reduce(math.min),
        xs.reduce(math.max),
        ys.reduce(math.max),
      );
      if (bounds == null ||
          rect.width * rect.height > bounds.width * bounds.height) {
        bounds = rect;
      }
    }
    _focusBounds(bounds!);
  }

  void _focusBounds(Rect bounds) {
    final worldWidth = _scene.width;
    final worldHeight = _scene.height;
    final scale = math
        .min(
          _view.width * .7 / math.max(1, bounds.width * worldWidth),
          _view.height * .7 / math.max(1, bounds.height * worldHeight),
        )
        .clamp(1.0, 16.0)
        .toDouble();
    final center = Offset(
      bounds.center.dx * worldWidth + (_view.width - worldWidth) / 2,
      bounds.center.dy * worldHeight + (_view.height - worldHeight) / 2,
    );
    _moveCamera(
      Matrix4.identity()
        ..translateByDouble(
          _view.width / 2 - center.dx * scale,
          _view.height / 2 - center.dy * scale,
          0,
          1,
        )
        ..scaleByDouble(scale, scale, scale, 1),
    );
  }

  void _focusWater() {
    final water = widget.waters
        .where((f) => f.id == widget.selectedWater)
        .firstOrNull;
    if (water == null || _view.isEmpty) return;
    final parts = [...water.polygons.map((p) => p.first), ...water.lines];
    // Focus the part containing its real label anchor; do not span the date line.
    final anchor = Offset(water.anchor.x, water.anchor.y);
    final bounds = parts
        .map(
          (points) => Rect.fromLTRB(
            points.map((p) => p.x).reduce(math.min),
            points.map((p) => p.y).reduce(math.min),
            points.map((p) => p.x).reduce(math.max),
            points.map((p) => p.y).reduce(math.max),
          ),
        )
        .toList();
    final matching = bounds.where((b) => b.contains(anchor)).toList()
      ..sort((a, b) => (a.width * a.height).compareTo(b.width * b.height));
    var target = matching.isEmpty ? bounds.first : matching.first;
    // Polar oceans cover all longitudes. Inspect a region around the water anchor.
    if (target.width > .6) {
      target = Rect.fromCenter(
        center: anchor,
        width: .4,
        height: math.min(.25, target.height),
      );
    }
    _focusBounds(target);
  }

  Widget _factLabels(Size scene) => IgnorePointer(
    child: ValueListenableBuilder<Matrix4>(
      valueListenable: widget.controller,
      builder: (context, transform, _) {
        final occupied = <Rect>[];
        final capitalMarkers = <Rect>[];
        final labels = <Widget>[];
        final countryNames = <Widget>[];
        Rect? selectedFlagRect;
        final scale = transform.getMaxScaleOnAxis();
        // At the whole-world view, a dense row of individual flag image
        // widgets is both unreadable and an eager asset load in disguise.
        // Keep the selected/priority countries first and reveal more as the
        // learner zooms, while the collision rectangles still handle local
        // overlap.
        final flagMarkerBudget = scale >= 2.25
            ? 40
            : scale >= 1.5
            ? 16
            : 8;
        final capitalIds =
            widget.capitalPoints.keys
                .where(widget.capitalLabels.containsKey)
                .toList()
              ..sort(
                (a, b) => (a == widget.selected ? 1 : 0).compareTo(
                  b == widget.selected ? 1 : 0,
                ),
              );
        for (final id in capitalIds.reversed) {
          final point = widget.capitalPoints[id]!;
          final at = MatrixUtils.transformPoint(
            transform,
            Offset(
              point.dx * scene.width + (_view.width - scene.width) / 2,
              point.dy * scene.height + (_view.height - scene.height) / 2,
            ),
          );
          final marker = Rect.fromCenter(center: at, width: 18, height: 18);
          final visible =
              id == widget.selected ||
              scale >= 2.25 ||
              !capitalMarkers.any(
                (other) => other.overlaps(marker.inflate(12)),
              );
          if (!visible) continue;
          capitalMarkers.add(marker);
          if ((id == widget.selected || scale >= 2.25) && !widget.showFlags) {
            final text = TextPainter(
              text: TextSpan(
                text: widget.capitalLabels[id],
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              textDirection: Directionality.of(context),
              maxLines: 1,
              ellipsis: '…',
            )..layout(maxWidth: 108);
            occupied.add(
              Rect.fromLTWH(
                at.dx + 5,
                at.dy - text.height - 5,
                text.width + 6,
                text.height + 4,
              ),
            );
            text.dispose();
          } else if (!widget.showFlags) {
            occupied.add(marker.inflate(3));
          }
        }
        double footprint(QuizipediaFeature feature) {
          var area = 0.0;
          for (final polygon in feature.polygons) {
            if (polygon.isEmpty || polygon.first.isEmpty) continue;
            final ring = polygon.first;
            final width =
                ring.map((p) => p.x).reduce(math.max) -
                ring.map((p) => p.x).reduce(math.min);
            final height =
                ring.map((p) => p.y).reduce(math.max) -
                ring.map((p) => p.y).reduce(math.min);
            area = math.max(area, width * height);
          }
          return area;
        }

        final areas = {
          for (final feature in widget.features) feature.id: footprint(feature),
        };
        int priority(QuizipediaFeature feature) => feature.id == widget.selected
            ? 2
            : widget.labelPriorityIds.contains(feature.id)
            ? 1
            : 0;
        final ordered = [...widget.features]
          ..sort((a, b) {
            final rank = priority(b).compareTo(priority(a));
            return rank != 0 ? rank : areas[b.id]!.compareTo(areas[a.id]!);
          });
        for (final feature in ordered) {
          final text = widget.overlayLabels[feature.id];
          if (text == null && !widget.alwaysShowCountryNames) continue;
          final rings = feature.polygons
              .where((p) => p.isNotEmpty)
              .map((p) => p.first)
              .where((r) => r.isNotEmpty)
              .toList();
          if (rings.isEmpty) continue;
          Rect bounds(List<QuizipediaPoint> r) => Rect.fromLTRB(
            r.map((p) => p.x).reduce(math.min),
            r.map((p) => p.y).reduce(math.min),
            r.map((p) => p.x).reduce(math.max),
            r.map((p) => p.y).reduce(math.max),
          );
          rings.sort(
            (a, b) => (bounds(b).width * bounds(b).height).compareTo(
              bounds(a).width * bounds(a).height,
            ),
          );
          final landBounds = bounds(rings.first);
          var center = landBounds.center;
          if (!feature.contains(QuizipediaPoint(center.dx, center.dy))) {
            // Do not shift a name away from an internal hole into a neighbour.
            if (feature.polygons.any((polygon) => polygon.length > 1)) {
              continue;
            }
            final candidates =
                [
                  for (final x in [.25, .5, .75])
                    for (final y in [.25, .5, .75])
                      Offset(
                        landBounds.left + landBounds.width * x,
                        landBounds.top + landBounds.height * y,
                      ),
                ]..sort(
                  (a, b) => (a - landBounds.center).distanceSquared.compareTo(
                    (b - landBounds.center).distanceSquared,
                  ),
                );
            final inland = candidates
                .where((p) => feature.contains(QuizipediaPoint(p.dx, p.dy)))
                .firstOrNull;
            if (inland == null) continue;
            center = inland;
          }
          final at = MatrixUtils.transformPoint(
            transform,
            Offset(
              center.dx * scene.width + (_view.width - scene.width) / 2,
              center.dy * scene.height + (_view.height - scene.height) / 2,
            ),
          );
          if (widget.alwaysShowCountryNames &&
              at.dx >= 0 &&
              at.dx <= _view.width &&
              at.dy >= 0 &&
              at.dy <= _view.height) {
            const nameWidth = 112.0;
            countryNames.add(
              Positioned(
                left: (at.dx - nameWidth / 2).clamp(
                  4.0,
                  _view.width - nameWidth - 4,
                ),
                top: (at.dy - 12).clamp(4.0, _view.height - 4),
                width: nameWidth,
                child: Semantics(
                  label: _t(
                    context,
                    'Country: ${feature.nameEn}',
                    'Страна: ${feature.nameRu}',
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface
                          .withValues(alpha: .88),
                    ),
                    child: Text(
                      Localizations.localeOf(context).languageCode == 'ru'
                          ? feature.nameRu
                          : feature.nameEn,
                      key: Key('map-country-name-${feature.id.toLowerCase()}'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
          if (text == null || text.isEmpty) continue;
          final scale = transform.getMaxScaleOnAxis();
          final countryWidth = math.max(
            0.0,
            bounds(rings.first).width * scene.width * scale,
          );
          final countryHeight = math.max(
            0.0,
            bounds(rings.first).height * scene.height * scale,
          );
          final isSelected = feature.id == widget.selected;
          if (!isSelected && (countryWidth < 28 || countryHeight < 14)) {
            continue;
          }
          final textScale = MediaQuery.textScalerOf(context).scale(11) / 11;
          final labelStyle = DefaultTextStyle.of(context).style.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: widget.labelPriorityIds.contains(feature.id)
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurface,
            backgroundColor: Theme.of(context).colorScheme.surface
                .withValues(alpha: .94),
          );
          final metrics = TextPainter(
            text: TextSpan(text: text, style: labelStyle),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 2,
            ellipsis: '…',
          )..layout(maxWidth: 160 * textScale);
          final hasFlag = widget.showFlags;
          final labelWidth = hasFlag ? 72.0 : metrics.width + 8;
          final labelHeight = hasFlag ? 48.0 : metrics.height + 6;
          metrics.dispose();
          // Anchor labels and flag markers on land. Their compact overlay may
          // extend over a coastline, but never repaints a country polygon.
          if (labelWidth > _view.width - 16 ||
              labelHeight > _view.height - 16 ||
              at.dx < 0 ||
              at.dx > _view.width ||
              at.dy < 0 ||
              at.dy > _view.height) {
            continue;
          }
          final rect = Rect.fromCenter(
            center: Offset(
              at.dx.clamp(labelWidth / 2 + 8, _view.width - labelWidth / 2 - 8),
              at.dy.clamp(
                labelHeight / 2 + 8,
                _view.height - labelHeight / 2 - 8,
              ),
            ),
            width: labelWidth,
            height: labelHeight,
          );
          if (rect.left < 0 ||
              rect.right > _view.width ||
              rect.top < 8 ||
              rect.bottom > _view.height - 8 ||
              occupied.any((r) => r.overlaps(rect.inflate(3)))) {
            continue;
          }
          occupied.add(rect);
          if (hasFlag && isSelected) selectedFlagRect = rect;
          labels.add(
            Positioned.fromRect(
              rect: rect,
              child: Center(
                child: hasFlag
                    ? Semantics(
                        image: true,
                        label: _t(
                          context,
                          'Flag of ${feature.nameEn}',
                          'Флаг: ${feature.nameRu}',
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 40,
                              height: 26,
                              child: Image.asset(
                                'assets/quizipedia/flag-${feature.id.toLowerCase()}.png',
                                key: Key(
                                  'map-country-flag-${feature.id.toLowerCase()}',
                                ),
                                fit: BoxFit.contain,
                                cacheWidth: 96,
                                errorBuilder: (_, _, _) =>
                                    const Icon(Icons.flag_outlined),
                              ),
                            ),
                            Text(
                              text,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: labelStyle.copyWith(fontSize: 9),
                            ),
                          ],
                        ),
                      )
                    : Text(
                        text,
                        key: Key('map-overlay-label-${feature.id}'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: labelStyle,
                      ),
              ),
            ),
          );
          if (hasFlag && labels.length == flagMarkerBudget) break;
          if (labels.length == 40) break;
        }
        final selectedId = widget.selected;
        final selectedCapital = selectedId == null
            ? null
            : widget.capitalPoints[selectedId];
        final selectedCapitalLabel = selectedId == null
            ? null
            : widget.capitalLabels[selectedId];
        if (widget.showFlags &&
            selectedCapital != null &&
            selectedCapitalLabel != null) {
          final at = MatrixUtils.transformPoint(
            transform,
            Offset(
              selectedCapital.dx * scene.width +
                  (_view.width - scene.width) / 2,
              selectedCapital.dy * scene.height +
                  (_view.height - scene.height) / 2,
            ),
          );
          final textPainter = TextPainter(
            text: TextSpan(
              text: selectedCapitalLabel,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: 1,
          )..layout(maxWidth: 108);
          final width = textPainter.width + 8;
          final height = textPainter.height + 4;
          textPainter.dispose();
          // Country flags use a geographic centroid, which can be far from a
          // capital in a large country. The capital caption must always use
          // the source capital coordinate as its anchor.
          final reference = Rect.fromCenter(center: at, width: 10, height: 10);
          final centeredLeft = (at.dx - width / 2)
              .clamp(4.0, _view.width - width - 4)
              .toDouble();
          final defaultTop = (at.dy - 11)
              .clamp(4.0, _view.height - height - 4)
              .toDouble();
          final aboveTop = reference.top - height - 4;
          final belowTop = reference.bottom + 4;
          final clearedAboveTop =
              (selectedFlagRect?.top ?? aboveTop) - height - 4;
          final clearedBelowTop = (selectedFlagRect?.bottom ?? belowTop) + 4;
          final candidates =
              <Rect>[
                Rect.fromLTWH(reference.right + 4, defaultTop, width, height),
                Rect.fromLTWH(
                  reference.left - width - 4,
                  defaultTop,
                  width,
                  height,
                ),
                Rect.fromLTWH(centeredLeft, aboveTop, width, height),
                Rect.fromLTWH(centeredLeft, belowTop, width, height),
                Rect.fromLTWH(centeredLeft, clearedAboveTop, width, height),
                Rect.fromLTWH(centeredLeft, clearedBelowTop, width, height),
              ].where(
                (rect) =>
                    rect.left >= 4 &&
                    rect.right <= _view.width - 4 &&
                    rect.top >= 4 &&
                    rect.bottom <= _view.height - 4,
              );
          final blockers = <Rect>[...occupied, ?selectedFlagRect];
          var caption = candidates.firstOrNull;
          for (final candidate in candidates) {
            if (!blockers.any(
              (other) => other.overlaps(candidate.inflate(3)),
            )) {
              caption = candidate;
              break;
            }
          }
          if (at.dx < 0 ||
              at.dx > _view.width ||
              at.dy < 0 ||
              at.dy > _view.height) {
            return Stack(children: [...labels, ...countryNames]);
          }
          labels.add(
            Positioned(
              left: at.dx - 5,
              top: at.dy - 5,
              child: const IgnorePointer(
                child: DecoratedBox(
                  key: Key('map-selected-capital-dot'),
                  decoration: BoxDecoration(
                    color: Color(0xfff6c762),
                    shape: BoxShape.circle,
                    border: Border.fromBorderSide(
                      BorderSide(color: Colors.white),
                    ),
                  ),
                  child: SizedBox(width: 10, height: 10),
                ),
              ),
            ),
          );
          labels.add(
            Positioned(
              left: caption?.left ?? reference.right + 4,
              top: caption?.top ?? defaultTop,
              width: width,
              child: Text(
                selectedCapitalLabel,
                key: const Key('map-selected-capital-label'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        }
        return Stack(children: [...labels, ...countryNames]);
      },
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final view = Size(constraints.maxWidth, constraints.maxHeight);
      if (view != _view) {
        _view = view;
        if (_cameraActive) _syncCameraViewport();
      }
      final scene = _scene;
      final selected = _selected;
      final name = selected == null
          ? (widget.selectionEnabled
                ? _t(context, 'Tap a country', 'Нажмите на страну')
                : _t(context, 'Choose an answer below', 'Выберите ответ ниже'))
          : (Localizations.localeOf(context).languageCode == 'ru'
                ? selected.nameRu
                : selected.nameEn);
      // The map can be compact even on a tall phone page.  Its own bounds,
      // not the outer MediaQuery, decide whether a four-button vertical rail
      // would be clipped.
      final compactControls = constraints.maxHeight < 240;
      Widget selectionLabel() => IgnorePointer(
        child: Semantics(
          liveRegion: true,
          child: Material(
            color: const Color(0xff173f57),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                name,
                key: const Key('map-selection-label'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      );
      Widget zoomControls() => Material(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        child: Flex(
          direction: compactControls ? Axis.horizontal : Axis.vertical,
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: _t(context, 'Zoom in', 'Увеличить'),
              icon: const Icon(Icons.add),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () => _zoom(1.5),
            ),
            IconButton(
              tooltip: _t(context, 'Zoom out', 'Уменьшить'),
              icon: const Icon(Icons.remove),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () => _zoom(1 / 1.5),
            ),
            IconButton(
              tooltip: _t(context, 'Reset view', 'Весь мир'),
              icon: const Icon(Icons.public),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: () => _moveCamera(Matrix4.identity()),
            ),
            IconButton(
              tooltip: _t(
                context,
                widget.selectedWater == null
                    ? 'Show selected country'
                    : 'Show selected water body',
                widget.selectedWater == null
                    ? 'Показать выбранную страну'
                    : 'Показать выбранный водоём',
              ),
              icon: const Icon(Icons.center_focus_strong),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              onPressed: widget.selectedWater != null
                  ? _focusWater
                  : selected == null
                  ? null
                  : () => _focus(),
            ),
          ],
        ),
      );
      return MapInteraction(
        child: ColoredBox(
          color: Theme.of(context).brightness == Brightness.dark
              ? const Color(0xff101f2d)
              : const Color(0xffd9edfc),
          child: Stack(
            children: [
              Positioned.fill(
                child: ClipRect(
                  child: InteractiveViewer(
                    key: const Key('quizipedia-viewport'),
                    transformationController: widget.controller,
                    constrained: false,
                    boundaryMargin: EdgeInsets.all(
                      math.max(_view.width, _view.height),
                    ),
                    minScale: 1,
                    maxScale: 16,
                    trackpadScrollCausesScale: true,
                    onInteractionStart: (_) => _camera.stop(),
                    child: SizedBox(
                      width: _view.width,
                      height: _view.height,
                      child: Center(
                        child: Semantics(
                          label: _t(
                            context,
                            'Interactive world map',
                            'Интерактивная карта мира',
                          ),
                          child: GestureDetector(
                            // Country lists and answer buttons retain named actions.
                            excludeFromSemantics: true,
                            behavior: HitTestBehavior.opaque,
                            onDoubleTapDown: (details) {
                              final origin = Offset(
                                (_view.width - scene.width) / 2,
                                (_view.height - scene.height) / 2,
                              );
                              final p = details.localPosition + origin;
                              final transformed = MatrixUtils.transformPoint(
                                widget.controller.value,
                                p,
                              );
                              _doubleTapAt = transformed;
                            },
                            onDoubleTap: () => _zoom(2, _doubleTapAt),
                            onTapUp: !widget.selectionEnabled
                                ? null
                                : (details) {
                                    final point = QuizipediaPoint(
                                      details.localPosition.dx / scene.width,
                                      details.localPosition.dy / scene.height,
                                    );
                                    final hit = widget.features.reversed
                                        .where((f) => f.contains(point))
                                        .firstOrNull;
                                    final water =
                                        widget.waters
                                            .where(
                                              (w) =>
                                                  w.kind != 'marine' &&
                                                  w.contains(
                                                    WaterPoint(
                                                      point.x,
                                                      point.y,
                                                    ),
                                                    tolerance:
                                                        6 /
                                                        (scene.width *
                                                            widget
                                                                .controller
                                                                .value
                                                                .getMaxScaleOnAxis()),
                                                  ),
                                            )
                                            .firstOrNull ??
                                        (hit == null
                                            ? widget.waters
                                                  .where(
                                                    (w) => w.contains(
                                                      WaterPoint(
                                                        point.x,
                                                        point.y,
                                                      ),
                                                    ),
                                                  )
                                                  .firstOrNull
                                            : null);
                                    if (water != null &&
                                        widget.onWaterSelect != null) {
                                      widget.onWaterSelect!(water.id);
                                    } else {
                                      widget.onSelect(hit?.id);
                                    }
                                  },
                            child: ValueListenableBuilder<Matrix4>(
                              valueListenable: widget.controller,
                              builder: (context, transform, child) =>
                                  CustomPaint(
                                    key: const Key('quizipedia-map'),
                                    size: scene,
                                    painter: _MapPainter(
                                      features: widget.features,
                                      waters: widget.waters,
                                      selectedWater: widget.selectedWater,
                                      showWaterLabels: widget.showWaterLabels,
                                      dark:
                                          Theme.of(context).brightness ==
                                          Brightness.dark,
                                      flags: const {},
                                      highlighted: widget.highlighted,
                                      selected: widget.selected,
                                      correct: widget.correct,
                                      numbers: widget.numbers,
                                      neighborIds: widget.neighborIds,
                                      capitalPoints: widget.capitalPoints,
                                      capitalLabels: widget.capitalLabels,
                                      showFlags: widget.showFlags,
                                      showLabels: widget.showLabels,
                                      sceneScale: transform.getMaxScaleOnAxis(),
                                      russian:
                                          Localizations.localeOf(context)
                                              .languageCode ==
                                          'ru',
                                    ),
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(child: _factLabels(scene)),
              if (widget.showSelectionLabel)
                Positioned(top: 8, left: 8, right: 8, child: selectionLabel()),
              Positioned(bottom: 12, right: 12, child: zoomControls()),
            ],
          ),
        ),
      );
    },
  );
}

class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.features,
    this.flags = const {},
    this.dark = false,
    required this.highlighted,
    required this.selected,
    required this.correct,
    required this.numbers,
    required this.neighborIds,
    this.capitalPoints = const {},
    this.capitalLabels = const {},
    this.showFlags = false,
    required this.showLabels,
    required this.russian,
    required this.sceneScale,
    this.waters = const [],
    this.selectedWater,
    this.showWaterLabels = true,
  });
  final List<WaterShape> waters;
  final String? selectedWater;
  final bool showWaterLabels;
  final List<QuizipediaFeature> features;
  final Map<String, ui.Image> flags;
  final String? highlighted, selected, correct;
  final List<String> numbers;
  final Set<String> neighborIds;
  final Map<String, Offset> capitalPoints;
  final Map<String, String> capitalLabels;
  final bool showFlags;
  final bool showLabels, russian, dark;
  final double sceneScale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = dark ? const Color(0xff101f2d) : const Color(0xffd9edfc),
    );
    _paintWaters(canvas, size, marine: true);
    for (final feature in features) {
      for (final polygon in feature.polygons) {
        final path = Path()..fillType = PathFillType.evenOdd;
        for (final ring in polygon) {
          path.moveTo(ring.first.x * size.width, ring.first.y * size.height);
          for (final point in ring.skip(1)) {
            path.lineTo(point.x * size.width, point.y * size.height);
          }
          path.close();
        }
        final fill = feature.id == correct
            ? const Color(0xff3caa70)
            : feature.id == selected
            ? const Color(0xff467eaf)
            : feature.id == highlighted
            ? const Color(0xff537b9a)
            : (dark
                  ? const [
                      Color(0xff253d50),
                      Color(0xff294756),
                      Color(0xff354356),
                      Color(0xff344c51),
                      Color(0xff354553),
                      Color(0xff30414c),
                    ]
                  : const [
                      Color(0xffd6e7b5),
                      Color(0xfff2d7a4),
                      Color(0xffc4dfd0),
                      Color(0xffead2bd),
                      Color(0xffd9d7ec),
                      Color(0xfff2e5b6),
                    ])[feature.id.codeUnits
                      .fold<int>(0, (a, b) => a * 31 + b)
                      .abs() %
                  6];
        canvas.drawPath(path, Paint()..color = fill);
      }
    }
    _paintWaters(canvas, size, marine: false);
    for (final feature in [
      ...features.where((f) => f.id != selected),
      ...features.where((f) => f.id == selected),
    ]) {
      for (final polygon in feature.polygons) {
        final path = Path()..fillType = PathFillType.evenOdd;
        for (final ring in polygon) {
          path.moveTo(ring.first.x * size.width, ring.first.y * size.height);
          for (final point in ring.skip(1)) {
            path.lineTo(point.x * size.width, point.y * size.height);
          }
          path.close();
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = (feature.id == selected ? 1.4 : .5) / sceneScale
            ..color = feature.id == selected
                ? (dark ? const Color(0xff9bceff) : const Color(0xff194b7c))
                : neighborIds.contains(feature.id)
                ? (dark ? const Color(0xfff2c879) : const Color(0xff9a6500))
                : (dark ? const Color(0xff617b90) : const Color(0xff8296a4)),
        );
      }
    }
    _paintWaterLabels(canvas, size);
    _paintCapitalMarkers(canvas, size);
    if (showLabels) {
      for (final feature in features) {
        if (feature.id != highlighted) continue;
        final at = _centroid(feature, size);
        _paintLabel(
          canvas,
          at,
          russian ? feature.nameRu : feature.nameEn,
          Colors.black,
          Colors.white,
          sceneScale: sceneScale,
        );
      }
    }
    for (var i = 0; i < numbers.length; i++) {
      final feature = features
          .where((feature) => feature.id == numbers[i])
          .firstOrNull;
      if (feature == null) continue;
      _paintLabel(
        canvas,
        _centroid(feature, size),
        '${i + 1}',
        Colors.white,
        const Color(0xff263d58),
        sceneScale: sceneScale,
      );
    }
  }

  void _paintCapitalMarkers(Canvas canvas, Size size) {
    // At world scale, capitals are a dense geographic layer. Keep a sparse,
    // stable set of dots until the user zooms; the selected capital is never
    // culled. Labels wait for a closer view so they cannot obscure countries.
    final markers = <Rect>[];
    final occupied = <Rect>[];
    final ids = capitalPoints.keys.where(capitalLabels.containsKey).toList()
      ..sort((a, b) {
        final selectedFirst = (a == selected ? 1 : 0).compareTo(
          b == selected ? 1 : 0,
        );
        return selectedFirst != 0 ? -selectedFirst : a.compareTo(b);
      });
    for (final id in ids) {
      final point = capitalPoints[id]!;
      if (point.dx < 0 || point.dx > 1 || point.dy < 0 || point.dy > 1) {
        continue;
      }
      final at = Offset(point.dx * size.width, point.dy * size.height);
      final radius = (id == selected ? 5.0 : 3.5) / sceneScale;
      final marker = Rect.fromCircle(
        center: at,
        radius: math.max(radius, 12 / sceneScale),
      );
      final showMarker =
          id == selected ||
          sceneScale >= 2.25 ||
          !markers.any(
            (other) => other.overlaps(marker.inflate(12 / sceneScale)),
          );
      if (!showMarker) continue;
      markers.add(marker);
      canvas.drawCircle(
        at,
        radius,
        Paint()
          ..color = id == selected
              ? const Color(0xfff6c762)
              : const Color(0xff153f62),
      );
      canvas.drawCircle(
        at,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1 / sceneScale
          ..color = Colors.white,
      );
      if ((id != selected && sceneScale < 2.25) ||
          (showFlags && id == selected)) {
        continue;
      }
      final text = capitalLabels[id]!;
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: dark ? Colors.white : const Color(0xff102a43),
            fontSize: 10 / sceneScale,
            fontWeight: id == selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: 108 / sceneScale);
      final rect = Rect.fromLTWH(
        at.dx + 5 / sceneScale,
        at.dy - painter.height - 5 / sceneScale,
        painter.width + 6 / sceneScale,
        painter.height + 4 / sceneScale,
      );
      final canLabel =
          id == selected ||
          (rect.left >= 0 &&
              rect.top >= 0 &&
              rect.right <= size.width &&
              !occupied.any(
                (other) => other.overlaps(rect.inflate(3 / sceneScale)),
              ));
      if (!canLabel) {
        painter.dispose();
        continue;
      }
      occupied.add(rect);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(3 / sceneScale)),
        Paint()
          ..color = (dark ? const Color(0xff102333) : Colors.white).withValues(
            alpha: .9,
          ),
      );
      painter.paint(
        canvas,
        rect.topLeft + Offset(3 / sceneScale, 2 / sceneScale),
      );
      painter.dispose();
    }
  }

  void _paintWaters(Canvas canvas, Size size, {required bool marine}) {
    final matching = waters.where((w) => (w.kind == 'marine') == marine);
    for (final water in [
      ...matching.where((w) => w.id != selectedWater),
      ...matching.where((w) => w.id == selectedWater),
    ]) {
      final selected = water.id == selectedWater;
      final color = selected
          ? const Color(0xfff6c762)
          : dark
          ? const Color(0xff4a90b8)
          : const Color(0xff378cc0);
      for (final polygon in water.polygons) {
        final path = Path()..fillType = PathFillType.evenOdd;
        for (final ring in polygon) {
          path.moveTo(ring.first.x * size.width, ring.first.y * size.height);
          for (final p in ring.skip(1)) {
            path.lineTo(p.x * size.width, p.y * size.height);
          }
          path.close();
        }
        canvas.drawPath(
          path,
          Paint()
            ..color = selected
                ? color.withValues(alpha: .55)
                : marine
                ? (dark ? const Color(0xff153044) : const Color(0xffc8e5f6))
                : color,
        );
        if (selected) {
          canvas.drawPath(
            path,
            Paint()
              ..color = color
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2 / sceneScale,
          );
        }
      }
      for (final line in water.lines) {
        final path = Path()
          ..moveTo(line.first.x * size.width, line.first.y * size.height);
        for (final p in line.skip(1)) {
          path.lineTo(p.x * size.width, p.y * size.height);
        }
        canvas.drawPath(
          path,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = (selected ? 3 : 1.4) / sceneScale,
        );
      }
    }
  }

  void _paintWaterLabels(Canvas canvas, Size size) {
    if (!showWaterLabels) return;
    final occupied = <Rect>[];
    final ordered = [
      ...waters.where((w) => w.id == selectedWater),
      ...waters.where((w) => w.id != selectedWater),
    ];
    for (final water in ordered) {
      final selected = water.id == selectedWater;
      if (!selected &&
          sceneScale < 2.5 &&
          !const {'Q97', 'Q98', 'Q1239', 'Q788', 'Q7354'}.contains(water.id)) {
        continue;
      }
      final text = russian ? water.nameRu : water.nameEn;
      final at = Offset(
        water.anchor.x * size.width,
        water.anchor.y * size.height,
      );
      final label = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: 12 / sceneScale,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final rect = Rect.fromCenter(
        center: at,
        width: label.width + 12 / sceneScale,
        height: 24 / sceneScale,
      );
      if (!selected &&
          (!(Offset.zero & size).contains(rect.topLeft) ||
              !(Offset.zero & size).contains(rect.bottomRight) ||
              occupied.any((r) => r.overlaps(rect)))) {
        continue;
      }
      occupied.add(rect);
      _paintLabel(
        canvas,
        at,
        text,
        selected ? const Color(0xff251f12) : Colors.white,
        selected ? const Color(0xfff6c762) : const Color(0xff164760),
        sceneScale: sceneScale,
      );
    }
  }

  Offset _centroid(QuizipediaFeature feature, Size size) {
    final ring = feature.polygons.first.first;
    final points = ring.length > 1 && ring.first == ring.last
        ? ring.take(ring.length - 1)
        : ring;
    var x = 0.0, y = 0.0, count = 0;
    for (final point in points) {
      x += point.x;
      y += point.y;
      count++;
    }
    return Offset(x / count * size.width, y / count * size.height);
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) =>
      features != old.features ||
      waters != old.waters ||
      selectedWater != old.selectedWater ||
      showWaterLabels != old.showWaterLabels ||
      dark != old.dark ||
      flags != old.flags ||
      highlighted != old.highlighted ||
      selected != old.selected ||
      correct != old.correct ||
      showLabels != old.showLabels ||
      showFlags != old.showFlags ||
      russian != old.russian ||
      sceneScale != old.sceneScale ||
      neighborIds != old.neighborIds ||
      capitalPoints != old.capitalPoints ||
      capitalLabels != old.capitalLabels ||
      numbers != old.numbers;
}

class _AnatomyPainter extends CustomPainter {
  const _AnatomyPainter({
    required this.image,
    required this.spots,
    required this.numbers,
    required this.highlighted,
    required this.selected,
    required this.correct,
  });
  final ui.Image image;
  final List<_Hotspot> spots;
  final Map<String, int> numbers;
  final String? highlighted, selected, correct;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint(),
    );
    for (final spot in spots) {
      final at = Offset(spot.x * size.width, spot.y * size.height);
      final color = spot.id == correct
          ? const Color(0xff218455)
          : spot.id == selected
          ? const Color(0xffef8b1c)
          : spot.id == highlighted
          ? const Color(0xff7250be)
          : const Color(0xff263d58);
      canvas.drawCircle(at, 18, Paint()..color = color);
      canvas.drawCircle(
        at,
        18,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white,
      );
      final number = numbers[spot.id];
      if (number != null) {
        _paintLabel(canvas, at, '$number', Colors.white, Colors.transparent);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AnatomyPainter old) =>
      image != old.image ||
      highlighted != old.highlighted ||
      selected != old.selected ||
      correct != old.correct ||
      numbers != old.numbers;
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.stars, this.lines, this.points);
  final List<Map<String, dynamic>> stars;
  final List<List> lines;
  final Map<String, Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xff09192e),
    );
    for (final line in lines) {
      canvas.drawLine(
        points[line[0]]!,
        points[line[1]]!,
        Paint()
          ..color = const Color(0xff76a5cc)
          ..strokeWidth = 1.5,
      );
    }
    for (final star in stars) {
      final magnitude = (star['magnitude'] as num).toDouble();
      final radius = (5 - magnitude / 2).clamp(2.5, 7.0).toDouble();
      canvas.drawCircle(
        points[star['id']]!,
        radius,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPainter old) =>
      stars != old.stars || lines != old.lines || points != old.points;
}

void _paintLabel(
  Canvas canvas,
  Offset center,
  String text,
  Color foreground,
  Color background, {
  double sceneScale = 1,
}) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  canvas.scale(1 / sceneScale);
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: foreground,
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final rect = Rect.fromCenter(
    center: Offset.zero,
    width: painter.width + 8,
    height: painter.height + 4,
  );
  if (background != Colors.transparent) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(5)),
      Paint()..color = background,
    );
  }
  painter.paint(canvas, rect.topLeft + const Offset(4, 2));
  canvas.restore();
}
