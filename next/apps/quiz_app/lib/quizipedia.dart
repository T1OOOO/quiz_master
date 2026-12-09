/// Local, unranked visual practice. Answers stay outside ranked API models.
library;

import 'fact_practice.dart';

import 'russian_learning_text.dart';

import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/rendering.dart' show ScrollCacheExtent;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'question_articles.dart';
import 'photo_thumbnails.dart';
import 'science_page.dart';
import 'topic_collections.dart';
import 'country_learning.dart';
import 'country_labels_ru.dart';
import 'map_interaction.dart';
import 'world_map.dart';
import 'constellation_atlas.dart';
import 'knowledge_atlas.dart';
import 'atlas_search.dart';
import 'brand_atlas.dart';
import 'food_atlas.dart';
import 'belief_atlas.dart';
import 'human_atlas.dart';
import 'music_learning.dart';
import 'animal_atlas.dart';
import 'periodic_table.dart';
import 'picture_quiz.dart';
import 'organ_atlas.dart';
import 'vascular_atlas.dart';
import 'culture_catalog.dart';
import 'screen_catalog.dart';
import 'literature_catalog.dart';
import 'knowledge_map/android_install.dart';
import 'ui_theme.dart';

export 'world_map.dart';

const _catalogAsset = 'assets/quizipedia/catalog.json';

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
  const QuizipediaPage({
    super.key,
    this.bundle,
    this.onExit,
    this.onOpenMap,
    this.simpleHome = false,
    this.atlasesOnly = false,
    this.homeContent,
    this.onOpenSettings,
    this.onToggleTheme,
    this.isDark,
  });
  final bool simpleHome;
  final bool atlasesOnly;
  final Widget? homeContent;
  final VoidCallback? onExit;
  final VoidCallback? onOpenMap;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onToggleTheme;
  final bool? isDark;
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

  Widget _interactiveAtlasesHome(BuildContext context, VoidCallback openMap) {
    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

    void openModule(_Module module) => open(
      _CatalogModulePage(
        load: _load,
        builder: (catalog) => module == _Module.map
            ? CountryAtlasPage(
                catalog: catalog,
                challenge: _challenge,
                locationTrainingBuilder: (_, facts) =>
                    quizipediaLocationTraining(catalog, countryFacts: facts),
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
    );

    void openHistoryMap() {
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        router.push('/atlas/history-map');
      } else {
        open(
          KnowledgeAtlasPage(
            section: 'history',
            bundle: widget.bundle,
            historyEventMapBuilder: (
              context, {
              required countryIds,
              required selectedCountryId,
              required onCountrySelected,
            }) => _LazyHistoryEventMap(
              load: _load,
              countryIds: countryIds,
              selectedCountryId: selectedCountryId,
              onCountrySelected: onCountrySelected,
            ),
          ),
        );
      }
    }

    return LayoutBuilder(
      builder: (context, box) {
        final palette = QmPalette.of(context);
        final scale = MediaQuery.textScalerOf(context).scale(18) / 18;
        final wide = box.maxWidth >= 720 * scale;
        final innerWidth = math.max(200.0, box.maxWidth - (wide ? 38 : 30));
        final paired = innerWidth >= 280 * scale;
        const gap = 10.0;
        final cols = wide ? 4 : (paired ? 2 : 1);
        final tileWidth = (innerWidth - gap * (cols - 1) - 1) / cols;
        final tall = MediaQuery.sizeOf(context).height >= 700;
        final tileHeight = math.max(wide && tall ? 132.0 : 90.0, 74 * scale);

        Widget atlasTile({
          Key? key,
          required String title,
          required String subtitle,
          required String image,
          required VoidCallback onTap,
        }) {
          final assetPath =
              image.startsWith('assets/') ? image : 'assets/quizipedia/$image';
          return SizedBox(
            key: key,
            width: tileWidth,
            child: Semantics(
              button: true,
              label: '$title, $subtitle',
              onTap: onTap,
              excludeSemantics: true,
              child: Material(
                color: const Color(0xff122033),
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: palette.tileBorder),
                ),
                child: InkWell(
                  onTap: onTap,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Ink.image(
                          image: AssetImage(assetPath),
                          fit: BoxFit.cover,
                        ),
                      ),
                      const Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Color(0xE0091322)],
                                stops: [.15, 1],
                              ),
                            ),
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(minHeight: tileHeight + 20),
                        child: Padding(
                          padding: EdgeInsets.all(wide ? 14 : 11),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: wide ? 17 : 15,
                                  height: 1.15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.82),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            QmSectionFrame(
              title: _t(
                context,
                'Geography & History',
                'География и история',
              ),
              icon: Icons.public_rounded,
              imageAsset: 'assets/quizipedia/home-earth.webp',
              headerColor: palette.headerMint,
              compact: !wide,
              trailing: const QmBadge(text: '4'),
              child: Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  atlasTile(
                    key: const Key('world-atlas-preview'),
                    title: _t(context, 'World map', 'Карта мира'),
                    subtitle: _t(
                      context,
                      'Countries, capitals & flags',
                      'Страны, столицы и флаги',
                    ),
                    image: 'home-earth.webp',
                    onTap: openMap,
                  ),
                  atlasTile(
                    key: const Key('atlas-history-map'),
                    title: _t(context, 'Historical map', 'Историческая карта'),
                    subtitle: _t(
                      context,
                      'Empires & borders',
                      'События на карте мира',
                    ),
                    image: 'preview-history.webp',
                    onTap: openHistoryMap,
                  ),
                  atlasTile(
                    key: const Key('atlas-history-timeline'),
                    title: _t(context, 'World timeline', 'Лента истории'),
                    subtitle: _t(
                      context,
                      'Eras & milestones',
                      'Эпохи и ключевые даты',
                    ),
                    image: 'assets/categories/cat-atlas/history.webp',
                    onTap: () => open(
                      KnowledgeAtlasPage(
                        section: 'history',
                        bundle: widget.bundle,
                        historyEventMapBuilder: (
                          context, {
                          required countryIds,
                          required selectedCountryId,
                          required onCountrySelected,
                        }) => _LazyHistoryEventMap(
                          load: _load,
                          countryIds: countryIds,
                          selectedCountryId: selectedCountryId,
                          onCountrySelected: onCountrySelected,
                        ),
                      ),
                    ),
                  ),
                  atlasTile(
                    key: const Key('atlas-landmarks'),
                    title: _t(context, 'Landmarks', 'Достопримечательности'),
                    subtitle: _t(
                      context,
                      'Monuments & wonders',
                      'Памятники и архитектура',
                    ),
                    image: 'preview-eiffel.webp',
                    onTap: () => openModule(_Module.landmarks),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            QmSectionFrame(
              title: _t(
                context,
                'Human, Anatomy & Science',
                'Человек, анатомия и наука',
              ),
              icon: Icons.science_rounded,
              imageAsset: 'assets/quizipedia/home-anatomy.webp',
              headerColor: palette.headerAmber,
              compact: !wide,
              trailing: const QmBadge(text: '8'),
              child: Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  atlasTile(
                    key: const Key('home-body-atlas'),
                    title: _t(context, 'Human atlas', 'Атлас человека'),
                    subtitle: _t(
                      context,
                      'Interactive layers',
                      'Интерактивные слои',
                    ),
                    image: 'home-anatomy.webp',
                    onTap: _openAnatomy,
                  ),
                  atlasTile(
                    key: const Key('atlas-organs-3d'),
                    title: _t(context, '3D Organs', '3D-модель органов'),
                    subtitle: _t(
                      context,
                      '3D interactive anatomy',
                      'Объёмная анатомия',
                    ),
                    image: 'preview-anatomy-orientation.webp',
                    onTap: () => open(
                      OrganAtlasPage(
                        bundle: widget.bundle,
                        startIn3D: true,
                      ),
                    ),
                  ),
                  atlasTile(
                    key: const Key('atlas-skeleton'),
                    title: _t(context, 'Skeleton & bones', 'Скелет и кости'),
                    subtitle: _t(
                      context,
                      'Bones & joints',
                      'Кости и суставы',
                    ),
                    image: 'preview-skeleton-display.png',
                    onTap: () => open(
                      OrganAtlasPage(
                        bundle: widget.bundle,
                        initialScope: OrganAtlasScope.bones,
                      ),
                    ),
                  ),
                  atlasTile(
                    key: const Key('atlas-brain'),
                    title: _t(context, 'Brain & nerves', 'Мозг и нервная система'),
                    subtitle: _t(
                      context,
                      'Cortex & regions',
                      'Отделы мозга',
                    ),
                    image: 'preview-brain-display.png',
                    onTap: () => open(
                      OrganAtlasPage(
                        bundle: widget.bundle,
                        initialScope: OrganAtlasScope.brain,
                      ),
                    ),
                  ),
                  atlasTile(
                    key: const Key('atlas-vascular'),
                    title: _t(context, 'Vessels & heart', 'Сосуды и сердце'),
                    subtitle: _t(
                      context,
                      'Arteries, veins & circulation',
                      'Артерии и кровообращение',
                    ),
                    image: 'preview-endocrine.webp',
                    onTap: () => open(VascularAtlasPage(bundle: widget.bundle)),
                  ),
                  atlasTile(
                    key: const Key('home-periodic-table'),
                    title: _t(context, 'Periodic table', 'Таблица Менделеева'),
                    subtitle: _t(
                      context,
                      'All 118 elements',
                      'Все 118 элементов',
                    ),
                    image: 'home-chemistry.webp',
                    onTap: () => open(const PeriodicTablePage()),
                  ),
                  atlasTile(
                    key: const Key('atlas-sky'),
                    title: _t(context, 'Starry sky', 'Звёздное небо'),
                    subtitle: _t(
                      context,
                      'Constellations & stars',
                      'Созвездия и звёзды',
                    ),
                    image: 'assets/categories/cat-atlas/science.webp',
                    onTap: () => openModule(_Module.sky),
                  ),
                  atlasTile(
                    key: const Key('home-science'),
                    title: _t(context, 'Science disciplines', 'Области науки'),
                    subtitle: _t(
                      context,
                      'Physics, biology, ecology',
                      'Физика, биология, химия',
                    ),
                    image: 'assets/categories/cat-atlas/biology.webp',
                    onTap: _openScience,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            QmSectionFrame(
              title: _t(
                context,
                'Culture, Cinema & Art',
                'Культура, кино и искусство',
              ),
              icon: Icons.palette_rounded,
              imageAsset: 'assets/categories/cat-atlas/art.webp',
              headerColor: palette.headerPeach,
              compact: !wide,
              trailing: const QmBadge(text: '8'),
              child: Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  atlasTile(
                    key: const Key('atlas-music'),
                    title: _t(context, 'Music atlas', 'Музыка и ноты'),
                    subtitle: _t(
                      context,
                      'Notes, signs & instruments',
                      'Ноты, знаки и инструменты',
                    ),
                    image: 'preview-music.webp',
                    onTap: () => open(
                      MusicLearningPage(
                        bundle: widget.bundle,
                        training: _challenge,
                      ),
                    ),
                  ),
                  atlasTile(
                    key: const Key('atlas-art-catalog'),
                    title: _t(context, 'Art & paintings', 'Живопись и искусство'),
                    subtitle: _t(
                      context,
                      'Paintings & artists',
                      'Картины и художники',
                    ),
                    image: 'assets/categories/cat-atlas/art.webp',
                    onTap: () => open(const CultureCatalogPage(art: true)),
                  ),
                  atlasTile(
                    key: const Key('atlas-classical-catalog'),
                    title: _t(context, 'Classical music', 'Классическая музыка'),
                    subtitle: _t(
                      context,
                      'Composers & works',
                      'Композиторы и произведения',
                    ),
                    image: 'assets/categories/cat-atlas/music.webp',
                    onTap: () => open(const CultureCatalogPage(classical: true)),
                  ),
                  atlasTile(
                    key: const Key('atlas-cinema-films'),
                    title: _t(context, 'Films & directors', 'Кино и режиссёры'),
                    subtitle: _t(
                      context,
                      'Posters, years & facts',
                      'Афиши, годы и факты',
                    ),
                    image: 'preview-cinema.webp',
                    onTap: () => open(const ScreenCatalogPage(actors: false)),
                  ),
                  atlasTile(
                    key: const Key('atlas-cinema-actors'),
                    title: _t(context, 'Actors & roles', 'Актёры и роли'),
                    subtitle: _t(
                      context,
                      'Portraits & filmography',
                      'Портреты и фильмография',
                    ),
                    image: 'assets/categories/cat-atlas/cinema.webp',
                    onTap: () => open(const ScreenCatalogPage(actors: true)),
                  ),
                  atlasTile(
                    key: const Key('atlas-literature'),
                    title: _t(context, 'Literature & authors', 'Литература и авторы'),
                    subtitle: _t(
                      context,
                      'Classics & modern works',
                      'Книги, эпохи и авторы',
                    ),
                    image: 'assets/categories/cat-atlas/literature.webp',
                    onTap: () => open(const LiteratureCatalogPage()),
                  ),
                  atlasTile(
                    key: const Key('atlas-people'),
                    title: _t(context, 'People & discoveries', 'Люди и открытия'),
                    subtitle: _t(
                      context,
                      'Biographies & works',
                      'Учёные, авторы и деятели',
                    ),
                    image: 'assets/categories/cat-atlas/people.webp',
                    onTap: () => open(
                      KnowledgeAtlasPage(
                        section: 'people',
                        bundle: widget.bundle,
                      ),
                    ),
                  ),
                  atlasTile(
                    key: const Key('atlas-culture'),
                    title: _t(context, 'World culture', 'Мировая культура'),
                    subtitle: _t(
                      context,
                      'Cinema, books & opera',
                      'Кино, книги и опера',
                    ),
                    image: 'assets/categories/cat-atlas/philology.webp',
                    onTap: () => open(
                      KnowledgeAtlasPage(
                        section: 'culture',
                        bundle: widget.bundle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            QmSectionFrame(
              title: _t(
                context,
                'World, Traditions & Brands',
                'Мир, традиции и бренды',
              ),
              icon: Icons.auto_stories_rounded,
              imageAsset: 'assets/quizipedia/preview-food.webp',
              headerColor: palette.sectionHeaderWarm,
              compact: !wide,
              trailing: const QmBadge(text: '4'),
              child: Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  atlasTile(
                    key: const Key('atlas-food'),
                    title: _t(context, 'World cuisine', 'Блюда и кухни'),
                    subtitle: _t(
                      context,
                      'Dishes & traditions',
                      'Национальные блюда',
                    ),
                    image: 'preview-food.webp',
                    onTap: () => open(FoodAtlasPage(bundle: widget.bundle)),
                  ),
                  atlasTile(
                    key: const Key('atlas-brands'),
                    title: _t(context, 'Brands & companies', 'Бренды и компании'),
                    subtitle: _t(
                      context,
                      'Logos & origins',
                      'История марок и логотипы',
                    ),
                    image: 'assets/categories/cat-atlas/technology.webp',
                    onTap: () => open(BrandAtlasPage(bundle: widget.bundle)),
                  ),
                  atlasTile(
                    key: const Key('atlas-beliefs'),
                    title: _t(
                      context,
                      'Greek mythology',
                      'Греческая мифология',
                    ),
                    subtitle: _t(
                      context,
                      'Gods, heroes & myths',
                      'Боги, герои и мифы',
                    ),
                    image: 'preview-mythology-greece-cover.webp',
                    onTap: () => open(
                      BeliefAtlasPage(
                        bundle: widget.bundle,
                        initialSection: 'greek',
                      ),
                    ),
                  ),
                  atlasTile(
                    key: const Key('atlas-religions'),
                    title: _t(
                      context,
                      'World religions',
                      'Религии мира',
                    ),
                    subtitle: _t(
                      context,
                      'Traditions & geography',
                      'Традиции и география',
                    ),
                    image: 'assets/categories/cat-atlas/mythology.webp',
                    onTap: () => open(
                      BeliefAtlasPage(
                        bundle: widget.bundle,
                        initialSection: 'religions',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _editorialHome(BuildContext context, VoidCallback openMap) {
    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));

    void destination(String path, Widget fallback) {
      final router = GoRouter.maybeOf(context);
      if (router != null) {
        router.push(path);
      } else {
        open(fallback);
      }
    }

    return LayoutBuilder(
      builder: (context, box) {
        final palette = QmPalette.of(context);
        final scale = MediaQuery.textScalerOf(context).scale(18) / 18;
        final wide = box.maxWidth >= 720 * scale;
        final innerWidth = math.max(200.0, box.maxWidth - (wide ? 38 : 30));
        final paired = innerWidth >= 280 * scale;
        const gap = 10.0;
        final atlasColumns = wide
            ? 4
            : paired
            ? 2
            : 1;
        final atlasWidth =
            (innerWidth - gap * (atlasColumns - 1) - 1) / atlasColumns;
        final mapWidth = wide
            ? (innerWidth - gap) * .58
            : paired
            ? (innerWidth - gap) / 2
            : innerWidth;
        final quizWidth = paired
            ? math.max(100.0, innerWidth - gap - mapWidth - 1)
            : innerWidth;
        final tall = MediaQuery.sizeOf(context).height >= 700;
        final featureHeight = math.max(
          wide && tall ? 175.0 : 92.0,
          88 * scale,
        );
        final atlasHeight = math.max(wide && tall ? 125.0 : 84.0, 70 * scale);

        Widget cover(
          String id,
          String title,
          String image,
          double width,
          double height,
          VoidCallback onTap, {
          String? label,
        }) {
          final feature =
              id == 'world-atlas-preview' || id == 'home-quiz-library';
          return SizedBox(
            key: Key(id),
            width: width,
            child: Semantics(
              button: true,
              label: label ?? title,
              onTap: onTap,
              excludeSemantics: true,
              child: Material(
                color: const Color(0xff172923),
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(feature ? 20 : 16),
                  side: BorderSide(color: palette.tileBorder),
                ),
                child: InkWell(
                  onTap: onTap,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Ink.image(
                          image: AssetImage('assets/quizipedia/$image'),
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Color(0xd9081611)],
                                stops: [.15, 1],
                              ),
                            ),
                          ),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: height + (feature ? 32 : 16),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(wide ? 20 : 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (feature)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Icon(
                                    id == 'world-atlas-preview'
                                        ? Icons.public
                                        : Icons.play_circle_outline,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                              Text(
                                title,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: feature
                                      ? (wide ? 32 : 22)
                                      : (wide ? 20 : 17),
                                  height: 1.12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            QmSectionFrame(
              title: _t(context, 'Explore the world', 'Главные разделы'),
              icon: Icons.public_rounded,
              headerColor: palette.headerMint,
              compact: !wide,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      cover(
                        'world-atlas-preview',
                        _t(context, 'World map', 'Карта мира'),
                        'home-earth.webp',
                        widget.onExit == null ? innerWidth : mapWidth,
                        featureHeight,
                        openMap,
                        label: _t(
                          context,
                          'Open the world atlas',
                          'Открыть атлас мира',
                        ),
                      ),
                      if (widget.onExit case final openQuizzes?)
                        cover(
                          'home-quiz-library',
                          _t(context, 'Quizzes', 'Квизы'),
                          'home-quizzes.webp',
                          quizWidth,
                          featureHeight,
                          openQuizzes,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      QmButton.tonal(
                        key: const Key('home-picture-quiz'),
                        compact: true,
                        onPressed: () => destination(
                          '/picture-quizzes',
                          const PictureQuizPage(),
                        ),
                        imageAsset: 'assets/quizipedia/preview-music.webp',
                        icon: Icons.photo_library_outlined,
                        label: _t(
                          context,
                          'Pictures and music',
                          'Картинки и музыка',
                        ),
                      ),
                      QmButton.tonal(
                        key: const Key('home-topic-collections'),
                        compact: true,
                        onPressed: () =>
                            destination('/topics', const TopicCollections()),
                        imageAsset: 'assets/categories/cat-atlas/art.webp',
                        icon: Icons.collections_bookmark_outlined,
                        label: _t(context, 'Collections', 'Подборки'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            QmSectionFrame(
              title: _t(context, 'Atlases', 'Атласы'),
              icon: Icons.auto_stories_rounded,
              headerColor: palette.headerAmber,
              compact: !wide,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: [
                      cover(
                        'home-body-atlas',
                        _t(context, 'Human atlas', 'Атлас человека'),
                        'home-anatomy.webp',
                        atlasWidth,
                        atlasHeight,
                        _openAnatomy,
                      ),
                      cover(
                        'home-periodic-table',
                        _t(context, 'Periodic table', 'Таблица Менделеева'),
                        'home-chemistry.webp',
                        atlasWidth,
                        atlasHeight,
                        () => open(const PeriodicTablePage()),
                      ),
                      cover(
                        'home-cats-atlas',
                        _t(context, 'Cats', 'Кошки'),
                        'media-animals-maine_coon.jpg',
                        atlasWidth,
                        atlasHeight,
                        () => open(
                          AnimalsPage(
                            bundle: widget.bundle,
                            breeds: BreedAtlas.cats,
                          ),
                        ),
                      ),
                      cover(
                        'home-dogs-atlas',
                        _t(context, 'Dogs', 'Собаки'),
                        'media-animals-border_collie.jpg',
                        atlasWidth,
                        atlasHeight,
                        () => open(
                          AnimalsPage(
                            bundle: widget.bundle,
                            breeds: BreedAtlas.dogs,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      QmButton.secondary(
                        key: const Key('home-all-atlases'),
                        compact: true,
                        onPressed: _openAtlasDirectory,
                        imageAsset: 'assets/quizipedia/home-earth.webp',
                        icon: Icons.apps_rounded,
                        label: _t(
                          context,
                          'All atlases and topics',
                          'Все атласы и темы',
                        ),
                      ),
                      QmButton.secondary(
                        key: const Key('home-science'),
                        compact: true,
                        onPressed: _openScience,
                        imageAsset: 'assets/categories/cat-atlas/science.webp',
                        icon: Icons.science_outlined,
                        label: _t(context, 'Science', 'Наука'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _openScience() =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const SciencePage()));

  void _openAnatomy() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          HumanAtlasPage(bundle: widget.bundle, startInPractice: _challenge),
    ),
  );

  void _openAtlasDirectory() {
    final topics = _homeTopics(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(
              _t(context, 'All atlases and topics', 'Все атласы и темы'),
            ),
          ),
          body: LayoutBuilder(
            builder: (context, box) => ListView(
              padding: EdgeInsets.symmetric(
                horizontal: math.max(16.0, (box.maxWidth - 1120) / 2),
                vertical: 16,
              ),
              children: [
                for (final (title, cards) in topics.values)
                  _topicSection(context, title, cards),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openHomeTopic(BuildContext context, (String, List<Widget>) topic) {
    final (title, cards) = topic;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: LayoutBuilder(
            builder: (context, box) => ListView(
              padding: EdgeInsets.symmetric(
                horizontal: math.max(16.0, (box.maxWidth - 1120) / 2),
                vertical: 16,
              ),
              children: [
                _topicSection(context, title, cards, showTitle: false),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _homeCategories(
    BuildContext context,
    Map<String, (String, List<Widget>)> topics,
  ) => LayoutBuilder(
    builder: (context, box) {
      final scale = MediaQuery.textScalerOf(context).scale(18) / 18;
      final columns = box.maxWidth >= 670 * scale
          ? 3
          : box.maxWidth >= 280 * scale
          ? 2
          : 1;
      const gap = 10.0;
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      final narrowTile = width < 176;

      Widget tile({
        required Key key,
        required String title,
        required String detail,
        required String image,
        required Color surface,
        required VoidCallback onTap,
        String? label,
      }) {
        return SizedBox(
          key: key,
          width: width,
          child: Material(
            color: surface,
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: Semantics(
              button: true,
              label: label ?? title,
              hint: detail,
              onTap: onTap,
              excludeSemantics: true,
              child: InkWell(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      image,
                      height: narrowTile ? 64 : 70,
                      fit: BoxFit.cover,
                      excludeFromSemantics: true,
                    ),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: narrowTile ? 46 : 36,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  height: 1.12,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 17,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          tile(
            key: const Key('world-atlas-preview'),
            title: topics['geography']!.$1,
            label: _t(context, 'Open the world atlas', 'Открыть атлас мира'),
            detail: _t(
              context,
              'Countries, flags and places',
              'Страны, флаги и места',
            ),
            image: 'assets/quizipedia/atlas-home-preview.webp',
            surface: const Color(0xff18392e),
            onTap:
                widget.onOpenMap ??
                () => _openHomeTopic(context, topics['geography']!),
          ),
          ...[
            tile(
              key: const Key('home-category-culture'),
              title: topics['culture']!.$1,
              detail: _t(
                context,
                'Events, people, art',
                'События, люди, искусство',
              ),
              image: 'assets/quizipedia/preview-history.webp',
              surface: const Color(0xff422e23),
              onTap: () => _openHomeTopic(context, topics['culture']!),
            ),
            tile(
              key: const Key('home-category-science'),
              title: topics['science']!.$1,
              detail: _t(context, 'Anatomy and chemistry', 'Анатомия и химия'),
              image: 'assets/quizipedia/preview-brain-display.png',
              surface: const Color(0xff263c4b),
              onTap: () => _openHomeTopic(context, topics['science']!),
            ),
            tile(
              key: const Key('home-category-nature'),
              title: topics['nature']!.$1,
              detail: _t(context, 'Animals and stars', 'Животные и созвездия'),
              image: 'assets/quizipedia/media-thumb-animals-macaw.jpg',
              surface: const Color(0xff263b2b),
              onTap: () => _openHomeTopic(context, topics['nature']!),
            ),
          ],
          if (widget.onExit case final openQuizzes?)
            tile(
              key: const Key('home-quiz-library'),
              title: _t(context, 'Quizzes', 'Викторины'),
              label: _t(context, 'All quizzes', 'Все викторины'),
              detail: _t(
                context,
                'History, cinema, nature',
                'История, кино, природа',
              ),
              image: 'assets/quizipedia/preview-cinema.webp',
              surface: const Color(0xff442437),
              onTap: openQuizzes,
            ),
          tile(
            key: const Key('quizipedia-all-facts'),
            title: _t(context, 'Practice', 'Тренировка'),
            detail: _t(
              context,
              'Questions on every fact',
              'Вопросы по всем фактам',
            ),
            image: 'assets/quizipedia/preview-music.webp',
            surface: const Color(0xff403629),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    FactPracticePage(scope: 'all', bundle: widget.bundle),
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _topicSection(
    BuildContext context,
    String title,
    List<Widget> cards, {
    bool showTitle = true,
  }) {
    final palette = QmPalette.of(context);
    final grid = LayoutBuilder(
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
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: showTitle
          ? QmSectionFrame(
              title: title,
              icon: Icons.auto_stories_rounded,
              headerColor: palette.sectionHeaderWarm,
              trailing: QmBadge(text: '${cards.length}'),
              child: grid,
            )
          : grid,
    );
  }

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
    final palette = QmPalette.of(context);
    return Material(
      color: palette.tile,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.tileBorder),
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
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: SizedBox.square(
                          dimension: 52,
                          child: image == null
                              ? ColoredBox(
                                  color: palette.softAccent,
                                  child: Icon(
                                    icon,
                                    size: 24,
                                    color: palette.accent,
                                  ),
                                )
                              : Image.asset(
                                  image,
                                  fit: imageFit ?? BoxFit.cover,
                                  excludeFromSemantics: true,
                                ),
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: palette.text,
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
                                  color: palette.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (practiceScope == null)
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: palette.muted,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (practiceScope != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Material(
                color: palette.softAccent,
                borderRadius: BorderRadius.circular(10),
                child: IconButton(
                  key: Key('practice-$practiceScope'),
                  tooltip: _t(
                    context,
                    'Practise · $title',
                    'Тренировка · $title',
                  ),
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.quiz_outlined,
                    size: 19,
                    color: palette.accent,
                  ),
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
              ),
            ),
        ],
      ),
    );
  }

  Widget _homeModuleCard(BuildContext context, _Module module) => _themeCard(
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
      _Module.anatomy => 'assets/quizipedia/preview-endocrine.webp',
      _Module.landmarks => 'assets/quizipedia/preview-eiffel.webp',
      _Module.sky => 'assets/categories/cat-atlas/science.webp',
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
                      quizipediaLocationTraining(catalog, countryFacts: facts),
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
  );

  Map<String, (String, List<Widget>)> _homeTopics(BuildContext context) => {
    'geography': (
      _t(context, 'Geography', 'География'),
      [
        _homeModuleCard(context, _Module.map),
        _homeModuleCard(context, _Module.landmarks),
      ],
    ),
    'culture': (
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
              'culture' => 'assets/categories/cat-atlas/art.webp',
              'people' => 'assets/categories/cat-atlas/people.webp',
              'brands' => 'assets/categories/cat-atlas/technology.webp',
              'food' => 'assets/quizipedia/preview-food.webp',
              'greek' || 'religions' =>
                'assets/quizipedia/preview-mythology-greece-cover.webp',
              _ => 'assets/quizipedia/preview-cinema.webp',
            },
            title: switch (section) {
              'history' => _t(context, 'World history', 'История человечества'),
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
              'greek' => _t(context, 'Greek gods', 'Древнегреческие боги'),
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
    'science': (
      _t(context, 'Science and the body', 'Наука и человек'),
      [
        _themeCard(
          icon: Icons.biotech_outlined,
          image: 'assets/categories/cat-atlas/science.webp',
          title: _t(context, 'Science disciplines', 'Области науки'),
          subtitle: _t(
            context,
            'Biology, chemistry, physics, astronomy, geology and ecology',
            'Биология, химия, физика, астрономия, геология и экология',
          ),
          onTap: _openScience,
        ),
        _themeCard(
          icon: Icons.science_outlined,
          image: 'assets/quizipedia/home-chemistry.webp',
          title: _t(context, 'Periodic table', 'Таблица Менделеева'),
          subtitle: _t(
            context,
            'Explore the elements',
            'Изучайте химические элементы',
          ),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PeriodicTablePage()),
          ),
        ),
        _themeCard(
          icon: Icons.accessibility_new,
          image: 'assets/quizipedia/home-anatomy.webp',
          title: _t(context, 'Human atlas', 'Атлас человека'),
          subtitle: _t(
            context,
            'Organs, skeleton, brain and body systems',
            'Органы, скелет, мозг и системы организма',
          ),
          onTap: _openAnatomy,
        ),
      ],
    ),
    'nature': (
      _t(context, 'Nature and space', 'Природа и космос'),
      [
        _homeModuleCard(context, _Module.sky),
        _themeCard(
          icon: Icons.pets,
          image: 'assets/quizipedia/media-animals-maine_coon.jpg',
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
                  ? FactPracticePage(scope: 'animals', bundle: widget.bundle)
                  : AnimalsPage(bundle: widget.bundle),
            ),
          ),
        ),
      ],
    ),
  };

  Future<void> _downloadLight() async {
    final release = await AndroidInstallRelease.check(anyBrowser: true);
    if (!mounted) return;
    if (release != null) {
      release.download();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _t(
              context,
              'Light download is temporarily unavailable',
              'Скачивание Light временно недоступно',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final topics = widget.simpleHome && widget.onOpenMap != null
        ? <String, (String, List<Widget>)>{}
        : _homeTopics(context);
    final palette = QmPalette.of(context);
    final background = palette.backdrop;
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false,
        backgroundColor: palette.core,
        foregroundColor: palette.text,
        scrolledUnderElevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_stories_outlined, size: 23, color: palette.accent),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                _t(context, 'Quizipedia', 'Квизипедия'),
                style: TextStyle(
                  color: palette.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        actions: [
          if (widget.homeContent == null)
            IconButton(
              tooltip: _t(context, 'Search atlases', 'Поиск по атласам'),
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => AtlasSearchPage(bundle: widget.bundle),
                ),
              ),
            ),
          if (widget.simpleHome && AndroidInstallRelease.canDownloadFromBrowser)
            if (MediaQuery.sizeOf(context).width < 500)
              IconButton(
                key: const Key('home-light-download'),
                icon: const Icon(Icons.download_rounded),
                tooltip: _t(context, 'Get Light', 'Скачать Light'),
                onPressed: _downloadLight,
              )
            else
              TextButton.icon(
                key: const Key('home-light-download'),
                icon: const Icon(Icons.download_rounded, size: 20),
                label: Text(_t(context, 'Get Light', 'Скачать Light')),
                onPressed: _downloadLight,
              ),
          if (widget.onToggleTheme != null)
            IconButton(
              key: const Key('home-theme-toggle'),
              tooltip: (widget.isDark ?? palette.isDark)
                  ? _t(context, 'Light theme', 'Светлая тема')
                  : _t(context, 'Dark theme', 'Тёмная тема'),
              icon: Icon(
                (widget.isDark ?? palette.isDark)
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
              onPressed: widget.onToggleTheme,
            ),
          if (widget.onOpenSettings != null)
            IconButton(
              key: const Key('home-settings-button'),
              tooltip: _t(context, 'Session and settings', 'Сеанс и настройки'),
              icon: const Icon(Icons.tune_rounded),
              onPressed: widget.onOpenSettings,
            ),
          if (!widget.simpleHome)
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
      body:
          widget.homeContent ??
          LayoutBuilder(
            builder: (context, box) => ListView(
              scrollCacheExtent: const ScrollCacheExtent.pixels(0),
              padding: EdgeInsets.symmetric(
                horizontal: math.max(16.0, (box.maxWidth - 1120) / 2),
                vertical: 12,
              ),
              children: [
                if (widget.simpleHome && widget.atlasesOnly)
                  _interactiveAtlasesHome(
                    context,
                    widget.onOpenMap ??
                        () => _openHomeTopic(context, topics['geography']!),
                  )
                else if (widget.simpleHome)
                  _editorialHome(
                    context,
                    widget.onOpenMap ??
                        () => _openHomeTopic(context, topics['geography']!),
                  )
                else
                  _homeCategories(context, topics),
                if (!widget.simpleHome) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton.icon(
                      onPressed: () => setState(() => _challenge = !_challenge),
                      icon: Icon(
                        _challenge
                            ? Icons.menu_book_outlined
                            : Icons.quiz_outlined,
                      ),
                      label: Text(
                        _challenge
                            ? _t(context, 'Explore', 'Изучение')
                            : _t(context, 'Training', 'Тренировка'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final entry in topics.entries)
                    KeyedSubtree(
                      key: Key('home-topic-${entry.key}'),
                      child: _topicSection(
                        context,
                        entry.value.$1,
                        entry.value.$2,
                      ),
                    ),
                ],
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
        paintMapLabel(canvas, at, '$number', Colors.white, Colors.transparent);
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
