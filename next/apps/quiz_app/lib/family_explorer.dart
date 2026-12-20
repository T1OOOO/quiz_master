import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'family_data.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show ByteData, rootBundle;
import 'package:url_launcher/url_launcher.dart';

const _greekPortraits = <String, String>{
  'zeus': 'assets/quizipedia/media-greek-zeus.jpg',
  'hera': 'assets/quizipedia/media-greek-hera.jpg',
  'poseidon': 'assets/quizipedia/media-greek-poseidon.jpg',
  'athena': 'assets/quizipedia/media-greek-athena.jpg',
  'apollo': 'assets/quizipedia/media-greek-apollo.jpg',
  'artemis': 'assets/quizipedia/media-greek-artemis.jpg',
};
const _treeNodeWidth = 112.0;
const _treeNodeHeight = 112.0;
const _treeGapY = 54.0;

const _packedGreekPortraits = <String, _PackedGreekPortrait>{
  'hades': _PackedGreekPortrait(
    asset: 'assets/quizipedia/greek-portraits.bin#0,45837',
    artist: 'Unknown author',
    license: 'Public domain',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Hades_drawing.png',
  ),
  'demeter': _PackedGreekPortrait(
    asset: 'assets/quizipedia/greek-portraits.bin#45837,96189',
    artist: 'Evelyn De Morgan (1855–1919)',
    license: 'Public domain',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Evelyn_de_Morgan_-_Demeter_Mourning_for_Persephone,_1906.jpg',
  ),
  'aphrodite': _PackedGreekPortrait(
    asset: 'assets/quizipedia/greek-portraits.bin#142026,64406',
    artist: 'Tangopaso',
    license: 'Public domain dedication',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Aphrodite_(Louvre,_CA_1970).jpg',
  ),
  'ares': _PackedGreekPortrait(
    asset: 'assets/quizipedia/greek-portraits.bin#206432,42410',
    artist: 'Unknown author',
    license: 'Public domain',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Ares_(Mars)_-_the_Greek_god_of_war.jpg',
  ),
  'cronus': _PackedGreekPortrait(
    asset: 'assets/quizipedia/greek-portraits.bin#248842,39294',
    artist: 'Unknown ancient Greek vase painter',
    license: 'Public domain',
    sourceUrl:
        'https://commons.wikimedia.org/wiki/File:Cronus_black_figure.jpg',
  ),
  'atlas': _PackedGreekPortrait(
    asset: 'assets/quizipedia/greek-portraits.bin#288136,64765',
    artist: 'Bernard Picart (1673–1733)',
    license: 'Public domain',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Atlas,_from_Tableaux_du_temple_des_Muses.jpg',
  ),
  'hestia': _PackedGreekPortrait(
    asset: 'assets/quizipedia/greek-portraits.bin#352901,37857',
    artist: 'Unknown author',
    license: 'Public domain',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Hestia_drawing.png',
  ),
};

final _portraitMetadata = rootBundle
    .loadString('assets/quizipedia/greek-portraits.json')
    .then((text) {
      final raw = jsonDecode(text) as Map<String, dynamic>;
      return raw.map((id, value) {
        final row = value as Map<String, dynamic>;
        return MapEntry(
          id,
          _PackedGreekPortrait(
            asset: row['asset'] as String,
            artist: row['artist'] as String? ?? 'Unknown author',
            license: row['license'] as String? ?? 'See source',
            sourceUrl: row['source_url'] as String,
          ),
        );
      });
    })
    .catchError((_) => <String, _PackedGreekPortrait>{});

class _PackedGreekPortrait {
  const _PackedGreekPortrait({
    required this.asset,
    required this.artist,
    required this.license,
    required this.sourceUrl,
  });
  final String asset, artist, license, sourceUrl;
}

/// A bounded, embeddable relationship explorer. It has no route assumptions:
/// callers may put it in a 540px panel or directly in a full-screen route.
class FamilyExplorer extends StatefulWidget {
  const FamilyExplorer({super.key, required this.royal, this.showTitle = true});
  final bool royal, showTitle;
  @override
  State<FamilyExplorer> createState() => _FamilyExplorerState();
}

class _FamilyExplorerState extends State<FamilyExplorer> {
  final _search = TextEditingController();
  String? _selected;
  @override
  void initState() {
    super.initState();
    if (!widget.royal) _selected = 'zeus';
  }

  bool _training = false;
  bool _globalTree = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final all = widget.royal ? royalFamily : greekFamily;
    final q = _search.text.trim().toLowerCase();
    final shown = q.isEmpty
        ? all
        : all
              .where(
                (m) => '${m.ru} ${m.en} ${m.group}'.toLowerCase().contains(q),
              )
              .toList();
    FamilyMember? current;
    for (final member in all) {
      if (member.id == _selected) {
        current = member;
        break;
      }
    }
    return SizedBox(
      height: 580,
      child: Column(
        children: [
          if (widget.showTitle)
            Row(
              children: [
                Icon(
                  widget.royal
                      ? Icons.account_balance_outlined
                      : Icons.account_tree_outlined,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ru
                        ? (widget.royal
                              ? 'Династии английских монархов'
                              : 'Родословная древнегреческих богов')
                        : (widget.royal
                              ? 'English royal dynasties'
                              : 'Ancient Greek gods genealogy'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          if (!widget.royal)
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(ru ? 'Родословная' : 'Family tree'),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(ru ? 'Тренировка' : 'Practice'),
                ),
              ],
              selected: {_training},
              onSelectionChanged: (choice) =>
                  setState(() => _training = choice.first),
              showSelectedIcon: false,
            ),
          if (!widget.royal) const SizedBox(height: 8),
          if (_training && !widget.royal)
            Expanded(child: _DivinePractice(ru: ru))
          else ...[
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(ru ? 'Ближайшие' : 'Nearby'),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(ru ? 'Всё дерево' : 'Whole tree'),
                ),
              ],
              selected: {_globalTree},
              onSelectionChanged: (value) =>
                  setState(() => _globalTree = value.first),
              showSelectedIcon: false,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _search,
              onChanged: (value) => setState(() {
                final query = value.trim().toLowerCase();
                if (query.isEmpty) return;
                final match = all
                    .where(
                      (member) =>
                          member.ru.toLowerCase() == query ||
                          member.en.toLowerCase() == query,
                    )
                    .firstOrNull;
                if (match != null) _selected = match.id;
              }),
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search),
                hintText: ru
                    ? 'Найти имя или династию'
                    : 'Find a name or dynasty',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  void choose(String id) => setState(() => _selected = id);
                  final diagram = _Diagram(
                    members: shown,
                    all: all,
                    tree: !widget.royal,
                    global: _globalTree,
                    ru: ru,
                    selected: _selected,
                    onPick: choose,
                  );
                  if (constraints.maxWidth < 680) {
                    return Column(
                      children: [
                        Expanded(child: diagram),
                        if (current case final FamilyMember person)
                          FilledButton.tonalIcon(
                            icon: const Icon(Icons.menu_book_outlined),
                            label: Text(
                              ru
                                  ? 'О персонаже · ${person.ru}'
                                  : 'Read about ${person.en}',
                            ),
                            onPressed: () => showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              showDragHandle: true,
                              builder: (sheet) => FractionallySizedBox(
                                heightFactor: .86,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  child: _Details(
                                    member: person,
                                    all: all,
                                    ru: ru,
                                    royal: widget.royal,
                                    onPick: (id) {
                                      Navigator.pop(sheet);
                                      choose(id);
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 3, child: diagram),
                      const VerticalDivider(width: 20),
                      Expanded(
                        flex: 2,
                        child: _Details(
                          member: current,
                          all: all,
                          ru: ru,
                          royal: widget.royal,
                          onPick: choose,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Diagram extends StatelessWidget {
  const _Diagram({
    required this.members,
    required this.all,
    required this.tree,
    required this.global,
    required this.ru,
    required this.selected,
    required this.onPick,
  });
  final List<FamilyMember> members;
  final List<FamilyMember> all;
  final bool tree;
  final bool global;
  final bool ru;
  final String? selected;
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context) {
    if (tree) {
      return _FamilyTree(
        members: all,
        matches: members.map((member) => member.id).toSet(),
        ru: ru,
        selected: selected,
        global: global,
        onPick: onPick,
      );
    }
    final groups = <String, List<FamilyMember>>{};
    for (final m in members) {
      (groups[m.group] ??= []).add(m);
    }
    return Semantics(
      label: ru ? 'Интерактивная схема родства' : 'Interactive family diagram',
      child: ListView(
        children: [
          if (selected != null &&
              !members.any((member) => member.id == selected))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                ru
                    ? 'Выбранное божество скрыто фильтром. Очистите поиск, чтобы увидеть его связи.'
                    : 'The selected deity is hidden by the filter. Clear search to see its connections.',
              ),
            ),
          if (all.where((member) => member.id == selected).firstOrNull
              case final current?) ...[
            _RelationshipGraph(
              member: current,
              members: all,
              ru: ru,
              onPick: onPick,
            ),
            const SizedBox(height: 12),
            Text(
              ru ? 'Все фигуры в родословной' : 'All figures in the genealogy',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
          for (final entry in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 5),
              child: Text(
                entry.key,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in entry.value)
                  _PersonNode(
                    member: m,
                    ru: ru,
                    selected: selected == m.id,
                    onTap: () => onPick(m.id),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LocalFamilyGraph extends StatefulWidget {
  const _LocalFamilyGraph({
    required this.member,
    required this.members,
    required this.ru,
    required this.onPick,
  });
  final FamilyMember member;
  final List<FamilyMember> members;
  final bool ru;
  final ValueChanged<String> onPick;

  @override
  State<_LocalFamilyGraph> createState() => _LocalFamilyGraphState();
}

class _LocalFamilyGraphState extends State<_LocalFamilyGraph> {
  int page = 0;
  @override
  void didUpdateWidget(_LocalFamilyGraph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.member.id != widget.member.id) page = 0;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final parents = widget.members
          .where((item) => widget.member.parents.contains(item.id))
          .toList();
      final children = widget.members
          .where((item) => item.parents.contains(widget.member.id))
          .toList();
      final perPage = ((box.maxWidth - 16) / 120).floor().clamp(2, 6);
      final pages = math.max(1, (children.length / perPage).ceil());
      page = page.clamp(0, pages - 1);
      final shownChildren = children
          .skip(page * perPage)
          .take(perPage)
          .toList();
      Widget people(List<FamilyMember> people, {bool children = false}) =>
          SizedBox(
            height: 128,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _SiblingBracket(people.length, above: children),
                  ),
                ),
                Align(
                  alignment: children
                      ? Alignment.bottomCenter
                      : Alignment.topCenter,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final person in people)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: _PersonNode(
                              member: person,
                              ru: widget.ru,
                              selected: false,
                              onTap: () => widget.onPick(person.id),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
      return Semantics(
        label: widget.ru
            ? 'Ближайшие родственные связи'
            : 'Nearby family links',
        child: ListView(
          padding: const EdgeInsets.all(8),
          children: [
            Text(
              widget.ru ? 'Родители' : 'Parents',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 6),
            if (parents.isEmpty)
              Text(
                widget.ru
                    ? 'В этой версии мифа не указаны'
                    : 'Not specified in this version',
                textAlign: TextAlign.center,
              )
            else
              people(parents),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Icon(Icons.south, size: 26),
            ),
            Center(
              child: _PersonNode(
                member: widget.member,
                ru: widget.ru,
                selected: true,
                onTap: () => widget.onPick(widget.member.id),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Icon(Icons.south, size: 26),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.ru ? 'Дети' : 'Children',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                if (pages > 1) ...[
                  IconButton(
                    tooltip: widget.ru ? 'Предыдущие' : 'Previous',
                    onPressed: page == 0 ? null : () => setState(() => page--),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text('${page + 1}/$pages · ${children.length}'),
                  IconButton(
                    tooltip: widget.ru ? 'Следующие' : 'Next',
                    onPressed: page == pages - 1
                        ? null
                        : () => setState(() => page++),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 6),
            if (shownChildren.isEmpty)
              Text(
                widget.ru ? 'Нет в этой выборке' : 'None in this selection',
                textAlign: TextAlign.center,
              )
            else
              people(shownChildren, children: true),
          ],
        ),
      );
    },
  );
}

class _SiblingBracket extends CustomPainter {
  const _SiblingBracket(this.count, {required this.above});
  final int count;
  final bool above;
  @override
  void paint(Canvas canvas, Size size) {
    if (count == 0) return;
    final paint = Paint()
      ..color = const Color(0xff76a7cf)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final y = above ? 14.0 : 118.0;
    final left = (size.width - 120 * (count - 1)) / 2;
    final right = size.width - left;
    canvas.drawLine(Offset(left, y), Offset(right, y), paint);
    for (var index = 0; index < count; index++) {
      final x = left + 120 * index;
      canvas.drawLine(Offset(x, above ? 26 : 102), Offset(x, y), paint);
    }
    canvas.drawLine(
      Offset(size.width / 2, y),
      Offset(size.width / 2, above ? 0 : size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SiblingBracket oldDelegate) =>
      oldDelegate.count != count || oldDelegate.above != above;
}

class _FamilyTree extends StatefulWidget {
  const _FamilyTree({
    required this.members,
    required this.matches,
    required this.ru,
    required this.selected,
    required this.global,
    required this.onPick,
  });
  final List<FamilyMember> members;
  final Set<String> matches;
  final bool ru, global;
  final String? selected;
  final ValueChanged<String> onPick;

  @override
  State<_FamilyTree> createState() => _FamilyTreeState();
}

class _FamilyTreeState extends State<_FamilyTree> {
  final _transform = TransformationController();
  static const _gapX = 22.0;
  bool _fitted = false;
  String? _pendingFocus = 'zeus';

  @override
  void didUpdateWidget(_FamilyTree oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selected != widget.selected && widget.selected != null) {
      _pendingFocus = widget.selected;
    }
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  Map<String, int> _generations() {
    final byId = {for (final member in widget.members) member.id: member};
    final result = <String, int>{};
    int level(FamilyMember member, Set<String> visiting) {
      final cached = result[member.id];
      if (cached != null) return cached;
      if (!visiting.add(member.id)) return 0;
      final parents = [
        for (final id in member.parents)
          if (byId[id] case final parent?) parent,
      ];
      final value = parents.isEmpty
          ? 0
          : parents.map((parent) => level(parent, visiting)).reduce(math.max) +
                1;
      visiting.remove(member.id);
      result[member.id] = value;
      return value;
    }

    for (final member in widget.members) {
      level(member, <String>{});
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.global) {
      final selected =
          widget.members
              .where((member) => member.id == widget.selected)
              .firstOrNull ??
          widget.members.firstWhere((member) => member.id == 'zeus');
      return _LocalFamilyGraph(
        member: selected,
        members: widget.members,
        ru: widget.ru,
        onPick: widget.onPick,
      );
    }
    final generations = _generations();
    final rows = <int, List<FamilyMember>>{};
    for (final member in widget.members) {
      (rows[generations[member.id]!] ??= []).add(member);
    }
    for (final row in rows.values) {
      row.sort((a, b) => a.parents.join('|').compareTo(b.parents.join('|')));
    }
    final widest = rows.values.map((row) => row.length).fold(1, math.max);
    final width = 48 + widest * (_treeNodeWidth + _gapX);
    final height = 52 + rows.length * (_treeNodeHeight + _treeGapY);
    final positions = <String, Offset>{};
    for (final entry in rows.entries) {
      final rowWidth = entry.value.length * (_treeNodeWidth + _gapX) - _gapX;
      final start = (width - rowWidth) / 2;
      for (final (index, member) in entry.value.indexed) {
        positions[member.id] = Offset(
          start + index * (_treeNodeWidth + _gapX),
          30 + entry.key * (_treeNodeHeight + _treeGapY),
        );
      }
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math
            .min(constraints.maxWidth / width, constraints.maxHeight / height)
            .clamp(.28, .72);
        void fit() {
          _transform.value = Matrix4.identity()
            ..translate((constraints.maxWidth - width * scale) / 2, 8)
            ..scale(scale);
        }

        void focus(String id) {
          final at = positions[id];
          if (at == null) return fit();
          const readable = .86;
          _transform.value = Matrix4.identity()
            ..translate(
              constraints.maxWidth / 2 -
                  (at.dx + _treeNodeWidth / 2) * readable,
              constraints.maxHeight / 2 -
                  (at.dy + _treeNodeHeight / 2) * readable,
            )
            ..scale(readable);
        }

        final target = _pendingFocus;
        if (!_fitted || target != null) {
          _fitted = true;
          _pendingFocus = null;
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => target == null ? fit() : focus(target),
          );
        }
        return Semantics(
          label: widget.ru
              ? 'Масштабируемое дерево родства. Проведите пальцем для перемещения, разведите пальцы для масштаба.'
              : 'Zoomable family tree. Drag to pan and pinch to zoom.',
          child: Stack(
            children: [
              Positioned.fill(
                child: InteractiveViewer(
                  transformationController: _transform,
                  minScale: math.min(.28, scale),
                  maxScale: 2.6,
                  boundaryMargin: const EdgeInsets.all(280),
                  constrained: false,
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: Stack(
                      children: [
                        CustomPaint(
                          size: Size(width, height),
                          painter: _FamilyEdges(
                            members: widget.members,
                            positions: positions,
                            selected: widget.selected,
                          ),
                        ),
                        for (final member in widget.members)
                          Positioned(
                            left: positions[member.id]!.dx,
                            top: positions[member.id]!.dy,
                            child: Opacity(
                              opacity:
                                  widget.matches.isEmpty ||
                                      widget.matches.contains(member.id) ||
                                      member.id == widget.selected
                                  ? 1
                                  : .34,
                              child: _PersonNode(
                                member: member,
                                ru: widget.ru,
                                selected: member.id == widget.selected,
                                onTap: () {
                                  widget.onPick(member.id);
                                  focus(member.id);
                                },
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: FilledButton.tonalIcon(
                  onPressed: fit,
                  icon: const Icon(Icons.fit_screen, size: 18),
                  label: Text(widget.ru ? 'Вписать' : 'Fit'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FamilyEdges extends CustomPainter {
  const _FamilyEdges({
    required this.members,
    required this.positions,
    required this.selected,
  });
  final List<FamilyMember> members;
  final Map<String, Offset> positions;
  final String? selected;

  @override
  void paint(Canvas canvas, Size size) {
    final normal = Paint()
      ..color = const Color(0xff76a7cf).withValues(alpha: .54)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final active = Paint()
      ..color = const Color(0xffffd166)
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke;
    for (final child in members) {
      final childAt = positions[child.id];
      if (childAt == null) continue;
      for (final parentId in child.parents) {
        final parentAt = positions[parentId];
        if (parentAt == null) continue;
        final from =
            parentAt + const Offset(_treeNodeWidth / 2, _treeNodeHeight);
        final to = childAt + const Offset(_treeNodeWidth / 2, 0);
        final path = Path()
          ..moveTo(from.dx, from.dy)
          ..cubicTo(
            from.dx,
            from.dy + _treeGapY / 2,
            to.dx,
            to.dy - _treeGapY / 2,
            to.dx,
            to.dy,
          );
        final linked = child.id == selected || parentId == selected;
        canvas.drawPath(path, linked ? active : normal);
      }
    }
  }

  @override
  bool shouldRepaint(_FamilyEdges old) =>
      old.selected != selected || old.positions != positions;
}

/// A focused branch makes the parent-child links visible without drawing a
/// misleading single lineage for myths that have several traditions.
class _RelationshipGraph extends StatelessWidget {
  const _RelationshipGraph({
    required this.member,
    required this.members,
    required this.ru,
    required this.onPick,
  });
  final FamilyMember member;
  final List<FamilyMember> members;
  final bool ru;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final parents = members
        .where((item) => member.parents.contains(item.id))
        .toList();
    final children = members
        .where((item) => item.parents.contains(member.id))
        .toList();
    return Semantics(
      label: ru
          ? 'Граф родства выбранного божества'
          : 'Relationship graph for the selected deity',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                ru ? 'Связи выбранного божества' : 'Selected deity connections',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 94,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _GraphPeople(
                      label: ru ? 'Родители' : 'Parents',
                      people: parents,
                      ru: ru,
                      onPick: onPick,
                    ),
                    const _GraphArrow(),
                    _PersonNode(
                      member: member,
                      ru: ru,
                      selected: true,
                      compact: true,
                      onTap: () => onPick(member.id),
                    ),
                    const _GraphArrow(),
                    _GraphPeople(
                      label: ru ? 'Дети' : 'Children',
                      people: children,
                      ru: ru,
                      onPick: onPick,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GraphPeople extends StatelessWidget {
  const _GraphPeople({
    required this.label,
    required this.people,
    required this.ru,
    required this.onPick,
  });
  final String label;
  final List<FamilyMember> people;
  final bool ru;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Row(
      children: [
        for (final person in people)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: _PersonNode(
              member: person,
              ru: ru,
              selected: false,
              compact: true,
              onTap: () => onPick(person.id),
            ),
          ),
        if (people.isEmpty)
          SizedBox(
            width: 112,
            child: Text(
              ru ? 'Не указаны' : 'Not specified',
              textAlign: TextAlign.center,
            ),
          ),
      ],
    ),
  );
}

class _GraphArrow extends StatelessWidget {
  const _GraphArrow();

  @override
  Widget build(BuildContext context) =>
      const SizedBox(width: 30, child: Icon(Icons.arrow_forward, size: 18));
}

class _PersonNode extends StatelessWidget {
  const _PersonNode({
    required this.member,
    required this.ru,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });
  final FamilyMember member;
  final bool ru, selected;
  final VoidCallback onTap;
  final bool compact;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: ru ? member.ru : member.en,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 112,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _GreekPortraitImage(
              id: member.id,
              width: 42,
              height: 42,
              label: ru ? member.ru : member.en,
              fallback: Icon(
                member.parents.isEmpty
                    ? Icons.auto_awesome
                    : Icons.person_outline,
                size: 17,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ru ? member.ru : member.en,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            if (!compact && member.parents.isNotEmpty)
              Text(
                '↑ ${member.parents.length}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
          ],
        ),
      ),
    ),
  );
}

bool _hasGreekPortrait(String id) =>
    _greekPortraits.containsKey(id) || _packedGreekPortraits.containsKey(id);

class _GreekPortraitImage extends StatelessWidget {
  const _GreekPortraitImage({
    required this.id,
    required this.width,
    required this.height,
    required this.label,
    this.radius = 8,
    this.fallback,
  });
  final String id, label;
  final double width, height, radius;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final direct = _greekPortraits[id];
    if (direct != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(
          direct,
          width: width,
          height: height,
          fit: BoxFit.cover,
          semanticLabel: label,
        ),
      );
    }
    return FutureBuilder<Uint8List?>(
      future: _portraitMetadata.then((portraits) {
        final packed = portraits[id] ?? _packedGreekPortraits[id];
        return packed == null
            ? null
            : _PackedGreekPortraitReader.read(packed.asset);
      }),
      builder: (_, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return SizedBox(width: width, height: height, child: fallback);
        }
        if (!snapshot.hasData || snapshot.hasError) {
          return fallback ?? const SizedBox.shrink();
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.memory(
            snapshot.data!,
            width: width,
            height: height,
            fit: BoxFit.cover,
            semanticLabel: label,
          ),
        );
      },
    );
  }
}

class _PackedGreekPortraitReader {
  static final _files = <String, Future<ByteData>>{};

  static Future<Uint8List> read(String asset) async {
    final parts = asset.split('#');
    final range = parts.last.split(',').map(int.parse).toList(growable: false);
    final pending = _files.putIfAbsent(
      parts.first,
      () => rootBundle.load(parts.first),
    );
    final bytes = await pending;
    return Uint8List.sublistView(bytes, range[0], range[0] + range[1]);
  }
}

class _Details extends StatelessWidget {
  const _Details({
    required this.member,
    required this.all,
    required this.ru,
    required this.royal,
    required this.onPick,
  });
  final FamilyMember? member;
  final List<FamilyMember> all;
  final bool ru, royal;
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context) {
    if (member == null) {
      return Center(
        child: Text(
          ru
              ? 'Выберите человека или божество на схеме. У карточки показаны родители и дети.'
              : 'Choose a person or deity. The card shows parents and children.',
          textAlign: TextAlign.center,
        ),
      );
    }
    final children = all.where((m) => m.parents.contains(member!.id)).toList();
    final parents = all.where((m) => member!.parents.contains(m.id)).toList();
    final hasPortrait = !royal && _hasGreekPortrait(member!.id);
    final portraitCredit = royal ? null : _packedGreekPortraits[member!.id];
    return ListView(
      children: [
        if (hasPortrait)
          _GreekPortraitImage(
            id: member!.id,
            height: 156,
            width: double.infinity,
            label: ru ? member!.ru : member!.en,
            radius: 16,
          ),
        if (hasPortrait) const SizedBox(height: 10),
        Text(
          ru ? member!.ru : member!.en,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(ru ? member!.detailRu : member!.detailEn),
        const SizedBox(height: 12),
        if (!royal)
          _RelationshipGraph(
            member: member!,
            members: all,
            ru: ru,
            onPick: onPick,
          ),
        if (!royal) const SizedBox(height: 12),
        _Links(
          title: ru ? 'Родители в этой версии мифа' : 'Parents in this version',
          items: parents,
          ru: ru,
          onPick: onPick,
        ),
        _Links(
          title: ru ? 'Дети в этой версии мифа' : 'Children in this version',
          items: children,
          ru: ru,
          onPick: onPick,
        ),
        const SizedBox(height: 10),
        Text(
          ru ? 'Источник' : 'Source',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        TextButton.icon(
          onPressed: () => launchUrl(
            Uri.parse(
              royal
                  ? 'https://www.royal.uk/kings-and-queens-1066'
                  : 'https://www.theoi.com/Tree.html',
            ),
            mode: LaunchMode.externalApplication,
          ),
          icon: const Icon(Icons.open_in_new, size: 16),
          label: Text(
            member!.source,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (portraitCredit != null)
          TextButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(portraitCredit.sourceUrl),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.photo_camera_outlined, size: 16),
            label: Text(
              '${ru ? 'Изображение' : 'Image'}: ${portraitCredit.artist} · ${portraitCredit.license}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        if (!royal)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              ru
                  ? 'Связи в мифах могут различаться по авторам; эта схема следует выбранной учебной традиции.'
                  : 'Mythic relationships vary by author; this diagram follows the named teaching tradition.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _Links extends StatelessWidget {
  const _Links({
    required this.title,
    required this.items,
    required this.ru,
    required this.onPick,
  });
  final String title;
  final List<FamilyMember> items;
  final bool ru;
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelLarge),
        if (items.isEmpty)
          Text(ru ? 'Нет связи в этой выборке' : 'No link in this selection')
        else
          Wrap(
            spacing: 4,
            children: [
              for (final m in items)
                ActionChip(
                  label: Text(ru ? m.ru : m.en),
                  onPressed: () => onPick(m.id),
                ),
            ],
          ),
      ],
    ),
  );
}

class _DivinePractice extends StatefulWidget {
  const _DivinePractice({required this.ru});
  final bool ru;
  @override
  State<_DivinePractice> createState() => _DivinePracticeState();
}

class _DivinePracticeState extends State<_DivinePractice> {
  final deck =
      greekFamily
          .where(
            (m) => greekFamily.any((parent) => m.parents.contains(parent.id)),
          )
          .toList()
        ..shuffle();
  int step = 0, score = 0;
  String? picked;
  late List<FamilyMember> choices;
  @override
  void initState() {
    super.initState();
    deal();
  }

  void deal() {
    final child = deck[step];
    final parents =
        greekFamily.where((p) => child.parents.contains(p.id)).toList()
          ..shuffle();
    final others =
        greekFamily
            .where((p) => p.id != child.id && !child.parents.contains(p.id))
            .toList()
          ..shuffle();
    choices = [parents.first, ...others.take(3)]..shuffle();
    picked = null;
  }

  @override
  Widget build(BuildContext context) {
    final ru = widget.ru;
    final child = deck[step];
    String name(FamilyMember m) => ru ? m.ru : m.en;
    final done = picked != null;
    final last = step == deck.length - 1;
    return ListView(
      key: ValueKey(step),
      padding: const EdgeInsets.all(12),
      children: [
        Text(
          ru
              ? 'Вопрос ${step + 1} из ${deck.length}   ·   Верно $score'
              : '${step + 1} / ${deck.length}   ·   Correct $score',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          name(child),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(
          ru
              ? 'Кто из этих древнегреческих персонажей — один из родителей по этой родословной?'
              : 'Which of these figures is a parent in this family tree?',
          textAlign: TextAlign.center,
        ),
        for (final c in choices)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: OutlinedButton.icon(
              icon: Icon(
                !done
                    ? Icons.help_outline
                    : child.parents.contains(c.id)
                    ? Icons.check_circle
                    : picked == c.id
                    ? Icons.cancel
                    : Icons.remove,
                color: !done
                    ? null
                    : child.parents.contains(c.id)
                    ? Colors.green
                    : picked == c.id
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
              label: Text(name(c)),
              onPressed: done
                  ? null
                  : () => setState(() {
                      picked = c.id;
                      if (child.parents.contains(c.id)) score++;
                    }),
            ),
          ),
        if (done) ...[
          const SizedBox(height: 8),
          Text(
            (child.parents.contains(picked)
                    ? (ru ? 'Верно! ' : 'Correct! ')
                    : (ru ? 'Ответ: ' : 'Answer: ')) +
                greekFamily
                    .where((p) => child.parents.contains(p.id))
                    .map(name)
                    .join(' · '),
          ),
          Text(ru ? child.detailRu : child.detailEn),
          FilledButton(
            onPressed: () => setState(() {
              if (last) {
                deck.shuffle();
                step = 0;
                score = 0;
              } else {
                step++;
              }
              deal();
            }),
            child: Text(
              last ? (ru ? 'Ещё раз' : 'Again') : (ru ? 'Дальше' : 'Next'),
            ),
          ),
        ],
      ],
    );
  }
}
