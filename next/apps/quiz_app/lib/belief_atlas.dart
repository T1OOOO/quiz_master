library;

import 'fact_practice.dart';
import 'atlas_media.dart';

import 'russian_learning_text.dart';

import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'belief_atlas_models.dart';
import 'map_interaction.dart';
import 'ui_text.dart';

/// Shared scene geometry keeps the buttons, edges, captions, and fit control
/// on the same responsive layout.
class BeliefGraphGeometry {
  BeliefGraphGeometry({required double viewportWidth, required this.count})
    : narrow = false,
      sceneWidth = max(320.0, viewportWidth),
      columns = 3,
      nodeWidth = min(140.0, max(92.0, (max(320.0, viewportWidth) - 64) / 3));

  final bool narrow;
  final int count, columns;
  final double sceneWidth, nodeWidth;
  static const nodeHeight = 56.0;
  int get rows => max(1, (count / columns).ceil());
  double get rowStep => 82;
  double get topInset => 16;
  double get sceneHeight =>
      max(280.0, topInset + (rows - 1) * rowStep + nodeHeight + topInset);

  Rect nodeRect(int index) {
    final column = index % columns;
    final left =
        (sceneWidth - 3 * nodeWidth - 32) / 2 + column * (nodeWidth + 16);
    return Rect.fromLTWH(
      left,
      topInset + (index ~/ columns) * rowStep,
      nodeWidth,
      nodeHeight,
    );
  }

  Rect edgeCaptionRect(int fromIndex, int toIndex, Size labelSize) {
    final center = Offset.lerp(
      nodeRect(fromIndex).center,
      nodeRect(toIndex).center,
      .5,
    )!;
    return Rect.fromCenter(
      center: center,
      width: labelSize.width,
      height: labelSize.height,
    );
  }

  bool captionFits(Rect caption, Iterable<Rect> painted) =>
      !List.generate(
        count,
        nodeRect,
      ).any((node) => node.inflate(4).overlaps(caption)) &&
      !painted.any((label) => label.inflate(4).overlaps(caption));
}

class BeliefAtlasPage extends StatefulWidget {
  const BeliefAtlasPage({
    super.key,
    this.bundle,
    this.initialSection = 'greek',
  });
  final AssetBundle? bundle;
  final String initialSection;
  @override
  State<BeliefAtlasPage> createState() => _BeliefAtlasPageState();
}

class _BeliefAtlasPageState extends State<BeliefAtlasPage> {
  final _search = TextEditingController(),
      _transform = TransformationController();
  BeliefAtlas? _atlas;
  Object? _error;
  String _section = 'greek', _selected = '';
  // An overview is useful before a learner chooses a node.  Camera changes
  // after that point are always deliberate: drag, pinch, zoom, fit or reset.
  bool _full = false, _loading = true, _fitQueued = false;
  @override
  void initState() {
    super.initState();
    _section = widget.initialSection == 'religions' ? 'religions' : 'greek';
    // Twelve traditions with few links: a neighbourhood view would open on
    // two nodes, so this section starts with the whole graph.
    _full = _section == 'religions';
    _search.addListener(() => setState(() {}));
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final text = await (widget.bundle ?? rootBundle).loadString(
        beliefAtlasAsset,
      );
      final a = BeliefAtlas.fromJson(jsonDecode(text) as Map<String, dynamic>);
      if (mounted) {
        setState(() {
          _atlas = a;
          final sectionNodes = a.nodes.where((n) => n.section == _section);
          _selected =
              _section == 'greek' &&
                  sectionNodes.any((node) => node.id == 'zeus')
              ? 'zeus'
              : (sectionNodes.isEmpty ? '' : sectionNodes.first.id);
          _error = null;
          _loading = false;
        });
        _scheduleInitialFit();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e;
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _search.dispose();
    _transform.dispose();
    super.dispose();
  }

  bool get _ru => Localizations.localeOf(context).languageCode == 'ru';
  String _t(String en, String ru) => _ru ? ru : en.tr;
  String _name(BeliefNode n) => _ru ? n.ru : n.en;
  String _v(String en, String ru) => _ru ? russianLearningText(ru) : en;
  List<BeliefNode> get _nodes =>
      _atlas!.nodes.where((n) => n.section == _section).toList();
  BeliefNode get _node => _atlas!.nodes.firstWhere((n) => n.id == _selected);
  List<BeliefEdge> get _edges => _atlas!.edges
      .where(
        (e) =>
            _nodes.any((n) => n.id == e.from) &&
            _nodes.any((n) => n.id == e.to),
      )
      .toList();
  int get _shownCount => _full
      ? _nodes.length
      : _nodes
            .where(
              (n) =>
                  n.id == _selected ||
                  _edges.any((e) => e.from == _selected && e.to == n.id) ||
                  _edges.any((e) => e.to == _selected && e.from == n.id),
            )
            .length;
  void _choose(String id) {
    setState(() => _selected = id);
  }

  void _scheduleInitialFit() {
    if (_fitQueued) return;
    _fitQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _fitQueued = false;
      _fit();
    });
  }

  void _zoom(double f) {
    final scene = _transform.toScene(const Offset(160, 140));
    final m = Matrix4.copy(_transform.value)
      ..translateByDouble(scene.dx, scene.dy, 0, 1)
      ..scaleByDouble(f, f, 1, 1)
      ..translateByDouble(-scene.dx, -scene.dy, 0, 1);
    if (m.entry(0, 0) >= .05 && m.entry(0, 0) <= 5) {
      setState(() => _transform.value = m);
    }
  }

  void _fit() {
    final viewportWidth = MediaQuery.sizeOf(context).width - 32;
    final geometry = BeliefGraphGeometry(
      viewportWidth: viewportWidth,
      count: _shownCount,
    );
    final scale = min(
      viewportWidth / geometry.sceneWidth,
      280 / geometry.sceneHeight,
    ).clamp(.05, 1.0);
    final matrix = Matrix4.identity()..scaleByDouble(scale, scale, 1, 1);
    setState(() => _transform.value = matrix);
  }

  @override
  Widget build(BuildContext c) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_t('Belief atlas', 'Атлас верований')),
          actions: [FactPracticeAction(scope: _section, bundle: widget.bundle)],
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_t('Belief atlas', 'Атлас верований')),
          actions: [FactPracticeAction(scope: _section, bundle: widget.bundle)],
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _t('Could not load the atlas.', 'Не удалось загрузить атлас.'),
              ),
              FilledButton(
                onPressed: _load,
                child: Text(_t('Retry', 'Повторить')),
              ),
            ],
          ),
        ),
      );
    }
    final a = _atlas!;
    if (_nodes.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_t('Belief atlas', 'Атлас верований')),
          actions: [FactPracticeAction(scope: _section, bundle: widget.bundle)],
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _t(
                  'No entries in this section.',
                  'В этом разделе пока нет записей.',
                ),
              ),
              for (final section in ['greek', 'religions'])
                if (section != _section &&
                    a.nodes.any((n) => n.section == section))
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _section = section;
                        _selected = a.nodes
                            .firstWhere((n) => n.section == section)
                            .id;
                        _full = section == 'religions';
                      });
                      _scheduleInitialFit();
                    },
                    child: Text(
                      section == 'greek'
                          ? _t('Greek gods', 'Греческие боги')
                          : _t('Religions', 'Религии'),
                    ),
                  ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('Belief atlas', 'Атлас верований')),
        actions: [FactPracticeAction(scope: _section, bundle: widget.bundle)],
      ),
      body: SafeArea(
        child: MapScrollView(
          key: const Key('belief-scroll'),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _t('Explore · local unranked', 'Изучение · без рейтинга'),
                style: Theme.of(c).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'greek',
                    label: Text(_t('Greek gods', 'Греческие боги')),
                  ),
                  ButtonSegment(
                    value: 'religions',
                    label: Text(_t('Religions', 'Религии')),
                  ),
                ],
                selected: {_section},
                onSelectionChanged: (v) {
                  setState(() {
                    _section = v.first;
                    final first = a.nodes.where((n) => n.section == _section);
                    _selected =
                        _section == 'greek' &&
                            first.any((node) => node.id == 'zeus')
                        ? 'zeus'
                        : (first.isEmpty ? '' : first.first.id);
                    _full = _section == 'religions';
                  });
                  _scheduleInitialFit();
                },
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('belief-search'),
                controller: _search,
                decoration: InputDecoration(
                  labelText: _t(
                    'Find a person or tradition',
                    'Найти персонажа или традицию',
                  ),
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              _Graph(
                controller: _transform,
                nodes: _nodes,
                edges: _edges,
                selected: _selected,
                full: _full,
                name: _name,
                russian: _ru,
                onTap: _choose,
              ),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [
                  IconButton(
                    tooltip: _t('Zoom in', 'Увеличить'),
                    onPressed: () => _zoom(1.3),
                    icon: const Icon(Icons.add),
                  ),
                  IconButton(
                    tooltip: _t('Zoom out', 'Уменьшить'),
                    onPressed: () => _zoom(1 / 1.3),
                    icon: const Icon(Icons.remove),
                  ),
                  TextButton.icon(
                    key: const Key('belief-fit'),
                    onPressed: _fit,
                    icon: const Icon(Icons.fit_screen),
                    label: Text(_t('Fit', 'Вписать')),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _transform.value = Matrix4.identity()),
                    icon: const Icon(Icons.replay),
                    label: Text(_t('Reset', 'Сбросить')),
                  ),
                  FilterChip(
                    label: Text(_t('Full graph', 'Весь граф')),
                    selected: _full,
                    onSelected: (v) => setState(() => _full = v),
                  ),
                ],
              ),
              Text(
                _t(
                  'Pinch to zoom and drag the graph. Choosing a node never changes your view.',
                  'Масштабируйте щипком и перетаскивайте граф. Выбор узла не меняет вид.',
                ),
                style: Theme.of(c).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              _Detail(node: _node, atlas: a, ru: _ru, onTap: _choose),
              Text(
                _t('Accessible list', 'Доступный список'),
                style: Theme.of(c).textTheme.titleMedium,
              ),
              _NodeList(
                nodes: _nodes
                    .where(
                      (n) => '${n.en} ${n.ru}'.toLowerCase().contains(
                        _search.text.toLowerCase(),
                      ),
                    )
                    .toList(),
                selected: _selected,
                name: _name,
                onTap: _choose,
              ),
              const SizedBox(height: 12),

              const SizedBox(height: 12),
              if (a.round(_section).isEmpty)
                Text(
                  _t(
                    'No quiz questions in this section yet.',
                    'В этом разделе пока нет вопросов.',
                  ),
                )
              else
                FilledButton.icon(
                  key: const Key('belief-quiz'),
                  onPressed: () => Navigator.of(c).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          _BeliefQuiz(atlas: a, section: _section, ru: _ru),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow),
                  label: Text(
                    _t('Start local quiz', 'Начать локальную викторину'),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                _v(a.coverageEn, a.coverageRu),
                style: Theme.of(c).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NodeList extends StatelessWidget {
  const _NodeList({
    required this.nodes,
    required this.selected,
    required this.name,
    required this.onTap,
  });
  final List<BeliefNode> nodes;
  final String selected;
  final String Function(BeliefNode) name;
  final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext c) => nodes.isEmpty
      ? Text(
          Localizations.localeOf(c).languageCode == 'ru'
              ? 'Нет совпадений'
              : 'No matches'.tr,
        )
      : Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final n in nodes)
              OutlinedButton(
                key: Key('belief-list-${n.id}'),
                onPressed: () => onTap(n.id),
                style: OutlinedButton.styleFrom(
                  backgroundColor: n.id == selected
                      ? Theme.of(c).colorScheme.secondaryContainer
                      : null,
                ),
                child: Text(name(n)),
              ),
          ],
        );
}

class _Graph extends StatelessWidget {
  const _Graph({
    required this.controller,
    required this.nodes,
    required this.edges,
    required this.selected,
    required this.full,
    required this.name,
    required this.russian,
    required this.onTap,
  });
  final TransformationController controller;
  final List<BeliefNode> nodes;
  final List<BeliefEdge> edges;
  final String selected;
  final bool full;
  final String Function(BeliefNode) name;
  final bool russian;
  final ValueChanged<String> onTap;
  @override
  Widget build(BuildContext c) {
    final shown = full
        ? nodes
        : nodes
              .where(
                (n) =>
                    n.id == selected ||
                    edges.any(
                      (e) =>
                          (e.from == selected && e.to == n.id) ||
                          (e.to == selected && e.from == n.id),
                    ),
              )
              .toList();
    if (!shown.any((n) => n.id == selected)) {
      shown.add(nodes.firstWhere((n) => n.id == selected));
    }
    // Put the focal node in the middle, with its neighbours around it.
    if (!full && shown.length >= 4) {
      final focus = shown.firstWhere((n) => n.id == selected);
      shown.remove(focus);
      shown.insert(min(4, shown.length), focus);
    }
    final edgeRows = edges
        .where(
          (e) =>
              (full || e.from == selected || e.to == selected) &&
              shown.any((n) => n.id == e.from) &&
              shown.any((n) => n.id == e.to),
        )
        .toList();
    final edgeSummary = edgeRows
        .map(
          (e) =>
              '${name(nodes.firstWhere((n) => n.id == e.from))} › ${name(nodes.firstWhere((n) => n.id == e.to))}: ${russian ? e.ru : e.en}; ${russian ? e.scopeRu : e.scopeEn}',
        )
        .join('. ');
    return LayoutBuilder(
      builder: (context, constraints) {
        final geometry = BeliefGraphGeometry(
          viewportWidth: constraints.maxWidth,
          count: shown.length,
        );
        // Keep raw touch coordinates on Web; named accessible controls are below.
        return Semantics(
          label: russian
              ? 'Интерактивный граф связей. $edgeSummary'
              : uiText('Interactive relationship graph. {0}', [edgeSummary]),
          child: ExcludeSemantics(
            child: MapInteraction(
              child: Semantics(
                label: russian
                    ? 'Интерактивный граф связей. $edgeSummary'
                    : uiText('Interactive relationship graph. {0}', [
                        edgeSummary,
                      ]),
                child: SizedBox(
                  height: 280,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(c).colorScheme.surfaceContainerLow,
                        border: Border.all(
                          color: Theme.of(c).colorScheme.outlineVariant,
                        ),
                      ),
                      child: InteractiveViewer(
                        key: const Key('belief-graph'),
                        transformationController: controller,
                        minScale: .05,
                        maxScale: 5,
                        constrained: false,
                        boundaryMargin: const EdgeInsets.all(140),
                        child: SizedBox(
                          key: const Key('belief-scene'),
                          width: geometry.sceneWidth,
                          height: geometry.sceneHeight,
                          child: Stack(
                            children: [
                              CustomPaint(
                                size: Size(
                                  geometry.sceneWidth,
                                  geometry.sceneHeight,
                                ),
                                painter: _EdgePainter(
                                  shown,
                                  edgeRows,
                                  geometry,
                                  russian,
                                  MediaQuery.textScalerOf(c),
                                  Theme.of(c).colorScheme.onSurface,
                                  Theme.of(c).colorScheme.surfaceContainerLow,
                                ),
                              ),
                              for (var i = 0; i < shown.length; i++)
                                Positioned.fromRect(
                                  rect: geometry.nodeRect(i),
                                  child: Semantics(
                                    button: true,
                                    label: name(shown[i]),
                                    child: FilledButton(
                                      key: Key('belief-node-${shown[i].id}'),
                                      onPressed: () => onTap(shown[i].id),
                                      style: FilledButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 6,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        foregroundColor: shown[i].id == selected
                                            ? Theme.of(c).colorScheme.onPrimary
                                            : Theme.of(c)
                                                  .colorScheme
                                                  .onSecondaryContainer,
                                        backgroundColor: shown[i].id == selected
                                            ? Theme.of(c).colorScheme.primary
                                            : Theme.of(c)
                                                  .colorScheme
                                                  .secondaryContainer,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          AtlasMedia(
                                            scope: shown[i].section,
                                            entityId: shown[i].id,
                                            compact: true,
                                            thumbnailSize: 26,
                                          ),
                                          Flexible(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                name(shown[i]),
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Ends the arrow outside the destination button, so it remains visible.
Offset beliefArrowTip(Rect target, Offset from) {
  final delta = from - target.center;
  if (delta.distance == 0) return target.topCenter - const Offset(0, 6);
  final unit = delta / delta.distance;
  final padded = target.inflate(6);
  final reach = min(
    unit.dx == 0 ? double.infinity : padded.width / 2 / unit.dx.abs(),
    unit.dy == 0 ? double.infinity : padded.height / 2 / unit.dy.abs(),
  );
  return target.center + unit * reach;
}

class _EdgePainter extends CustomPainter {
  _EdgePainter(
    this.nodes,
    this.edges,
    this.geometry,
    this.russian,
    this.textScaler,
    this.labelColor,
    this.labelBackground,
  );
  final Color labelColor, labelBackground;
  final List<BeliefNode> nodes;
  final List<BeliefEdge> edges;
  final BeliefGraphGeometry geometry;
  final bool russian;
  final TextScaler textScaler;
  Offset p(String id) =>
      geometry.nodeRect(nodes.indexWhere((n) => n.id == id)).center;

  @override
  void paint(Canvas c, Size s) {
    final paint = Paint()
      ..color = Colors.blueGrey
      ..strokeWidth = 2;
    final captions = <Rect>[];
    for (final e in edges) {
      final source = p(e.from), target = p(e.to);
      final a = beliefArrowTip(
        Rect.fromCenter(
          center: source,
          width: geometry.nodeWidth,
          height: BeliefGraphGeometry.nodeHeight,
        ),
        target,
      );
      final b = beliefArrowTip(
        Rect.fromCenter(
          center: target,
          width: geometry.nodeWidth,
          height: BeliefGraphGeometry.nodeHeight,
        ),
        source,
      );
      c.drawLine(a, b, paint);
      final direction = (b - a) / (b - a).distance;
      final wing = Offset(-direction.dy, direction.dx);
      final arrow = Path()
        ..moveTo(b.dx, b.dy)
        ..lineTo(
          b.dx - direction.dx * 12 + wing.dx * 5,
          b.dy - direction.dy * 12 + wing.dy * 5,
        )
        ..lineTo(
          b.dx - direction.dx * 12 - wing.dx * 5,
          b.dy - direction.dy * 12 - wing.dy * 5,
        )
        ..close();
      c.drawPath(arrow, paint);
      final t = TextPainter(
        text: TextSpan(
          text: russian ? e.ru : e.en,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: geometry.narrow ? 14 : 10,
            color: labelColor,
            backgroundColor: labelBackground,
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
        maxLines: geometry.narrow ? 3 : 1,
        ellipsis: '…',
      )..layout(maxWidth: geometry.narrow ? geometry.nodeWidth : 90);
      if (t.didExceedMaxLines) continue;
      final caption = geometry.edgeCaptionRect(
        nodes.indexWhere((n) => n.id == e.from),
        nodes.indexWhere((n) => n.id == e.to),
        t.size,
      );
      // Full relation text is also available in semantics and the detail list.
      if (!geometry.captionFits(caption, captions)) continue;
      captions.add(caption);
      t.paint(c, caption.topLeft);
    }
  }

  @override
  bool shouldRepaint(covariant _EdgePainter o) =>
      o.nodes != nodes ||
      o.edges != edges ||
      o.geometry != geometry ||
      o.russian != russian ||
      o.textScaler != textScaler ||
      o.labelColor != labelColor ||
      o.labelBackground != labelBackground;
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.node,
    required this.atlas,
    required this.ru,
    required this.onTap,
  });
  final BeliefNode node;
  final BeliefAtlas atlas;
  final bool ru;
  final ValueChanged<String> onTap;
  String v(String en, String r) => ru ? russianLearningText(r) : en;
  @override
  Widget build(BuildContext c) {
    final byId = {for (final n in atlas.nodes) n.id: n};
    String name(String id) => v(byId[id]!.en, byId[id]!.ru);
    Widget relation(BeliefEdge edge) {
      final other = edge.from == node.id ? edge.to : edge.from;
      final label = v(edge.en, edge.ru);
      const genitive = {
        'apollo': 'Аполлона',
        'cronus': 'Кроноса',
        'artemis': 'Артемиды',
        'hera': 'Геры',
        'persephone': 'Персефоны',
        'demeter': 'Деметры',
        'hestia': 'Гестии',
        'oceanus': 'Океана',
        'poseidon': 'Посейдона',
        'rhea': 'Реи',
        'zeus': 'Зевса',
        'uranus': 'Урана',
        'hades': 'Аида',
        'pan': 'Пана',
        'asclepius': 'Асклепия',
      };
      final target = genitive[edge.to];
      final description = ru && edge.from == 'zeus' && edge.to == 'hecate'
          ? 'Зевс почитает Гекату'
          : ru &&
                target != null &&
                const {
                  'Мать',
                  'Отец',
                  'Супруга',
                  'Супруг',
                  'Брат',
                  'Сестра',
                }.contains(label)
          ? '${name(edge.from)} — ${label.toLowerCase()} $target'
          : null;
      return ListTile(
        key: ValueKey('relation-${edge.from}-${edge.to}'),
        contentPadding: EdgeInsets.zero,
        leading: AtlasMedia(
          scope: byId[other]!.section,
          entityId: other,
          compact: true,
          thumbnailSize: 44,
        ),
        title: Text(
          description ?? '${name(edge.from)} › ${name(edge.to)}',
          style: Theme.of(c).textTheme.titleSmall,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (description == null)
              Text(
                label,
                style: TextStyle(
                  color: Theme.of(c).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            Text(
              v(edge.scopeEn, edge.scopeRu),
              style: Theme.of(c).textTheme.bodySmall,
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => onTap(other),
      );
    }

    final relations = atlas.edges
        .where((e) => e.from == node.id || e.to == node.id)
        .toList();
    return Card(
      key: const Key('belief-detail'),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtlasMedia(scope: node.section, entityId: node.id),
            Text(
              v(node.en, node.ru),
              style: Theme.of(c).textTheme.headlineSmall,
            ),
            Text(v(node.groupEn, node.groupRu)),
            const SizedBox(height: 6),
            Text(v(node.summaryEn, node.summaryRu)),
            if (v(node.domainsEn, node.domainsRu).isNotEmpty)
              Text(
                '${v('Roles / domains', 'Роли / области')}: ${v(node.domainsEn, node.domainsRu)}',
              ),
            if (v(node.symbolsEn, node.symbolsRu).isNotEmpty)
              Text(
                '${v('Symbols', 'Символы')}: ${v(node.symbolsEn, node.symbolsRu)}',
              ),
            for (final f in node.facts)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text('• ${v(f.en, f.ru)}'),
              ),
            if (v(node.noteEn, node.noteRu).isNotEmpty)
              Text(
                '${v('Version note', 'Примечание о версии')}: ${v(node.noteEn, node.noteRu)}',
              ),
            if (relations.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                v('Connections', 'Связи'),
                style: Theme.of(c).textTheme.titleSmall,
              ),
              for (final edge in relations) relation(edge),
            ],
            for (final id in node.sourceIds)
              TextButton.icon(
                onPressed: () => launchUrl(
                  Uri.parse(atlas.sources.firstWhere((s) => s.id == id).url),
                  mode: LaunchMode.externalApplication,
                ),
                icon: const Icon(Icons.open_in_new),
                label: Text(
                  '${v('Source', 'Источник')}: ${learningSourceTitle(atlas.sources.firstWhere((s) => s.id == id).title, russian: ru)}',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BeliefQuiz extends StatefulWidget {
  const _BeliefQuiz({
    required this.atlas,
    required this.section,
    required this.ru,
  });
  final BeliefAtlas atlas;
  final String section;
  final bool ru;
  @override
  State<_BeliefQuiz> createState() => _BeliefQuizState();
}

class _BeliefQuizState extends State<_BeliefQuiz> {
  late List<BeliefQuestion> _round;
  int _i = 0;
  String? _answer;
  bool _checked = false;
  final List<BeliefQuestion> _missed = [];
  int _score = 0;
  bool _review = false;
  @override
  void initState() {
    super.initState();
    _round = widget.atlas.round(widget.section);
  }

  @override
  Widget build(BuildContext c) {
    final ru = widget.ru;
    String t(String e, String r) => ru ? r : e.tr;
    if (_i >= _round.length) {
      return Scaffold(
        appBar: AppBar(title: Text(t('Quiz result', 'Результат'))),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${t('Original score:', 'Исходный результат:')} $_score ${t('correct.', 'верных.')}',
                style: Theme.of(c).textTheme.titleLarge,
              ),
              if (_review)
                Text(t('Mistakes review complete.', 'Разбор ошибок завершён.')),
              if (_missed.isNotEmpty && !_review)
                FilledButton(
                  onPressed: () {
                    setState(() {
                      _round = List.of(_missed);
                      _i = 0;
                      _answer = null;
                      _checked = false;
                      _review = true;
                    });
                  },
                  child: Text(t('Retry missed', 'Повторить ошибки')),
                ),
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: Text(t('Back', 'Назад')),
              ),
            ],
          ),
        ),
      );
    }
    final q = _round[_i];
    final opts = List.of(q.options)..shuffle(Random(_i));
    return Scaffold(
      appBar: AppBar(
        title: Text(t('Local unranked quiz', 'Локальная викторина')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _round.length < 10
                    ? t(
                        '${_i + 1}/${_round.length} · ${_round.length} questions available',
                        '${_i + 1}/${_round.length} · доступно вопросов: ${_round.length}',
                      )
                    : '${_i + 1}/${_round.length}',
              ),
              Text(
                ru ? russianLearningText(q.ru) : q.en,
                style: Theme.of(c).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              for (var j = 0; j < opts.length; j++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _option(c, q, opts[j], j, t),
                ),
              if (!_checked)
                FilledButton(
                  key: const Key('belief-check'),
                  onPressed: _answer == null
                      ? null
                      : () => setState(() {
                          _checked = true;
                          if (_answer == q.correct && !_review) _score++;
                          if (_answer != q.correct && !_review) _missed.add(q);
                        }),
                  child: Text(t('Check', 'Проверить')),
                ),
              if (_checked) ...[
                Text(
                  _answer == q.correct
                      ? t('Correct.', 'Верно.')
                      : t('Not quite.', 'Не совсем.'),
                ),
                Text(ru ? russianLearningText(q.explainRu) : q.explainEn),
                Text(
                  '${t('Source', 'Источник')}: ${learningSourceTitle(widget.atlas.sources.firstWhere((s) => s.id == q.sourceIds.first).title, russian: ru)}',
                ),
                FilledButton(
                  key: const Key('belief-next'),
                  onPressed: () => setState(() {
                    _i++;
                    _answer = null;
                    _checked = false;
                  }),
                  child: Text(t('Next', 'Далее')),
                ),
                _choiceExplanations(q, opts, t),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _option(
    BuildContext context,
    BeliefQuestion question,
    String option,
    int index,
    String Function(String, String) t,
  ) {
    final colors = Theme.of(context).colorScheme;
    final correct = option == question.correct;
    final selected = option == _answer;
    final wrongChoice = _checked && selected && !correct;
    final label = !_checked
        ? null
        : correct
        ? t('Correct answer.', 'Правильный ответ.')
        : wrongChoice
        ? t('Your choice was incorrect.', 'Ваш выбор неверный.')
        : null;
    return OutlinedButton(
      key: Key('belief-option-$index'),
      onPressed: _checked ? null : () => setState(() => _answer = option),
      style: OutlinedButton.styleFrom(
        disabledForegroundColor: colors.onSurface,
        backgroundColor: !_checked
            ? (selected ? colors.secondaryContainer : null)
            : correct
            ? colors.tertiaryContainer
            : wrongChoice
            ? colors.errorContainer
            : colors.surfaceContainerHighest,
      ),
      child: Row(
        children: [
          if (_checked)
            Icon(
              correct
                  ? Icons.check_circle
                  : wrongChoice
                  ? Icons.cancel
                  : Icons.circle_outlined,
              color: correct
                  ? colors.primary
                  : wrongChoice
                  ? colors.error
                  : colors.onSurfaceVariant,
            ),
          if (_checked) const SizedBox(width: 8),
          Expanded(child: Text(_nodeName(option))),
          if (label != null) ...[
            const SizedBox(width: 8),
            Flexible(child: Text(label, textAlign: TextAlign.end)),
          ],
        ],
      ),
    );
  }

  String _nodeName(String id) {
    final node = widget.atlas.nodes.firstWhere(
      (candidate) => candidate.id == id,
    );
    return widget.ru ? node.ru : node.en;
  }

  Widget _choiceExplanations(
    BeliefQuestion question,
    List<String> options,
    String Function(String, String) t,
  ) => ExpansionTile(
    key: const Key('belief-choice-explanations'),
    title: Text(t('About every option', 'О каждом варианте')),
    children: [
      for (final id in options)
        Builder(
          builder: (context) {
            final node = widget.atlas.nodes.firstWhere(
              (candidate) => candidate.id == id,
            );
            final sourceIds = <String>{
              ...node.sourceIds,
              ...node.facts.expand((fact) => fact.sourceIds),
            };
            final sources = sourceIds
                .map(
                  (sourceId) => learningSourceTitle(
                    widget.atlas.sources
                        .firstWhere((source) => source.id == sourceId)
                        .title,
                    russian: widget.ru,
                  ),
                )
                .join(' · ');
            final detail = [
              widget.ru ? node.summaryRu : node.summaryEn,
              '${t('Domains', 'Сферы')}: ${widget.ru ? node.domainsRu : node.domainsEn}',
              '${t('Symbols', 'Символы')}: ${widget.ru ? node.symbolsRu : node.symbolsEn}',
              if (node.facts.isNotEmpty)
                widget.ru ? node.facts.first.ru : node.facts.first.en,
            ].join('\n');
            return ListTile(
              key: Key('belief-choice-explanation-$id'),
              title: Text(_nodeName(id)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.ru ? russianLearningText(detail) : detail),
                  const SizedBox(height: 4),
                  Text(sources),
                ],
              ),
            );
          },
        ),
    ],
  );
}
