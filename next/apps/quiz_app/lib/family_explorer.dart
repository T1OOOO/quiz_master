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
  // The overview is the canonical starting point: it exposes every recorded
  // branch. "Nearby" remains a quick inspection mode for one relationship.
  bool _globalTree = true;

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
                  void choose(String id) => setState(() {
                    if (!widget.royal) _search.clear();
                    _selected = id;
                  });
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

/// The overview intentionally repeats shared ancestors inside each branch.
/// It trades a mathematically single DAG for independent, readable family
/// clusters: no crossing lines and every person remains directly tappable.
class _FamilyForest extends StatefulWidget {
  const _FamilyForest({
    required this.members,
    required this.matches,
    required this.ru,
    required this.selected,
    required this.onPick,
  });
  final List<FamilyMember> members;
  final Set<String> matches;
  final bool ru;
  final String? selected;
  final ValueChanged<String> onPick;

  @override
  State<_FamilyForest> createState() => _FamilyForestState();
}

class _FamilyForestState extends State<_FamilyForest> {
  final _transform = TransformationController();
  final _canvas = GlobalKey();
  final _target = GlobalKey();
  String? _focused;
  Size? _viewport;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _center(Size view, {bool fit = false, bool overview = false}) {
    final scene = _canvas.currentContext?.findRenderObject() as RenderBox?;
    final node = _target.currentContext?.findRenderObject() as RenderBox?;
    if (scene == null || (!fit && node == null)) return;
    final size = fit ? scene.size : node!.size;
    final center = fit
        ? size.center(Offset.zero)
        : node!.localToGlobal(size.center(Offset.zero), ancestor: scene);
    final scale = math.min(
      overview ? (view.width / 1080).clamp(.44, .72) : 1.0,
      math.min(
        view.width / (size.width + 28),
        (view.height - 44).clamp(80.0, double.infinity) / (size.height + 16),
      ),
    );
    _transform.value = Matrix4.identity()
      ..setEntry(0, 0, scale)
      ..setEntry(1, 1, scale)
      ..setTranslationRaw(
        view.width / 2 - center.dx * scale,
        (view.height + 40) / 2 - center.dy * scale,
        0,
      );
  }

  @override
  Widget build(BuildContext context) {
    final members = widget.members;
    final matches = widget.matches;
    final selected = widget.selected;
    final ru = widget.ru;
    final onPick = widget.onPick;
    final focus = matches.isNotEmpty && matches.length < members.length
        ? matches.first
        : selected ?? 'zeus';
    final byId = {for (final member in members) member.id: member};
    final branches = <String, List<FamilyMember>>{};
    for (final member in members) {
      final key = member.parents.isEmpty
          ? 'root-${member.id}'
          : member.parents.join('|');
      (branches[key] ??= []).add(member);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = math.max(2440.0, constraints.maxWidth * 3);
        final size = constraints.biggest;
        if (_focused != focus || _viewport != size) {
          final overview = _focused == null && matches.length == members.length;
          _focused = focus;
          _viewport = size;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _center(size, overview: overview);
          });
        }
        return Stack(
          children: [
            InteractiveViewer(
              transformationController: _transform,
              minScale: .01,
              maxScale: 2.8,
              boundaryMargin: const EdgeInsets.all(double.infinity),
              constrained: false,
              child: SizedBox(
                key: _canvas,
                width: wide,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 50, 18, 24),
                  child: Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final entry in branches.entries)
                        _ForestBranch(
                          key: entry.value.any((m) => m.id == focus)
                              ? _target
                              : null,
                          parents: [
                            for (final id
                                in entry.key.startsWith('root-')
                                    ? const <String>[]
                                    : entry.key.split('|'))
                              if (byId[id] case final parent?) parent,
                          ],
                          children: entry.value,
                          matches: matches,
                          selected: selected,
                          ru: ru,
                          onPick: onPick,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 4,
              left: 4,
              child: FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                icon: const Icon(Icons.format_list_bulleted_rounded),
                label: Text(
                  ru ? 'Все · ${members.length}' : 'All · ${members.length}',
                ),
                onPressed: () async {
                  final sorted = [...members]
                    ..sort(
                      (a, b) => (ru ? a.ru : a.en).compareTo(ru ? b.ru : b.en),
                    );
                  final chosen = await showModalBottomSheet<String>(
                    context: context,
                    showDragHandle: true,
                    useSafeArea: true,
                    isScrollControlled: true,
                    builder: (sheet) => FractionallySizedBox(
                      heightFactor: .78,
                      child: Column(
                        children: [
                          Text(
                            ru
                                ? 'Персонажи и их родители'
                                : 'People and their parents',
                            style: Theme.of(sheet).textTheme.titleMedium,
                          ),
                          Expanded(
                            child: Scrollbar(
                              child: ListView.builder(
                                itemCount: sorted.length,
                                itemBuilder: (_, i) {
                                  final person = sorted[i];
                                  final parents = [
                                    for (final id in person.parents)
                                      if (byId[id] case final parent?)
                                        ru ? parent.ru : parent.en,
                                  ];
                                  return ListTile(
                                    selected: person.id == selected,
                                    title: Text(ru ? person.ru : person.en),
                                    subtitle: parents.isEmpty
                                        ? null
                                        : Text(parents.join(' · ')),
                                    trailing: const Icon(
                                      Icons.my_location_rounded,
                                    ),
                                    onTap: () =>
                                        Navigator.pop(sheet, person.id),
                                  );
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                  if (!mounted || chosen == null) return;
                  onPick(chosen);
                  if (chosen == focus) _center(size);
                },
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: FilledButton.tonalIcon(
                icon: const Icon(Icons.fit_screen),
                onPressed: () => _center(size, fit: true),
                label: Text(ru ? 'Вписать' : 'Fit'),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ForestBranch extends StatelessWidget {
  const _ForestBranch({
    super.key,
    required this.parents,
    required this.children,
    required this.matches,
    required this.selected,
    required this.ru,
    required this.onPick,
  });
  final List<FamilyMember> parents, children;
  final Set<String> matches;
  final String? selected;
  final bool ru;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 390,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (parents.isNotEmpty) ...[
              Text(ru ? 'Родители' : 'Parents'),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                children: [
                  for (final member in parents)
                    _PersonNode(
                      member: member,
                      ru: ru,
                      compact: true,
                      selected: member.id == selected,
                      onTap: () => onPick(member.id),
                    ),
                ],
              ),
              const Icon(Icons.south, size: 22),
            ],
            if (parents.isNotEmpty) Text(ru ? 'Дети' : 'Children'),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final member in children)
                  Opacity(
                    opacity:
                        matches.isEmpty ||
                            matches.contains(member.id) ||
                            member.id == selected
                        ? 1
                        : .35,
                    child: _PersonNode(
                      member: member,
                      ru: ru,
                      compact: true,
                      selected: member.id == selected,
                      onTap: () => onPick(member.id),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _FamilyTree extends StatelessWidget {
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
  Widget build(BuildContext context) {
    if (global) {
      return _FamilyForest(
        members: members,
        matches: matches,
        ru: ru,
        selected: selected,
        onPick: onPick,
      );
    }
    final focus =
        members.where((m) => m.id == selected).firstOrNull ??
        members.firstWhere((m) => m.id == 'zeus');
    return _LocalFamilyGraph(
      member: focus,
      members: members,
      ru: ru,
      onPick: onPick,
    );
  }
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
