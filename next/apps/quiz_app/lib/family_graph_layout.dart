import 'dart:math' as math;

import 'family_data.dart';

/// One set of parents and the children they share. Two parents meet at a
/// joint point, so a couple is drawn once however many children it has.
class FamilyLink {
  FamilyLink(this.parents);
  final List<String> parents;

  /// Children drawn one by one, and childless siblings stacked in columns.
  final List<String> children = [];
  final List<List<String>> columns = [];
  Iterable<String> get everyChild => [...children, ...columns.expand((c) => c)];
  double jointX = 0, jointY = 0;
  bool get union => parents.length > 1;
}

/// Positions for the whole family as one layered graph: every member once,
/// generations as rows, parents always in a row above their children.
class FamilyGraphLayout {
  FamilyGraphLayout._(this.nodeWidth, this.nodeHeight);
  final double nodeWidth, nodeHeight;
  final layer = <String, int>{};

  /// Horizontal centre and top edge of each node.
  final x = <String, double>{}, y = <String, double>{};
  final links = <FamilyLink>[];
  double width = 0, height = 0;

  /// Parents, children and co-parents of [id].
  Set<String> related(String? id) => {
    for (final link in links)
      if (link.parents.contains(id)) ...[
        ...link.parents,
        ...link.everyChild,
      ] else if (link.everyChild.contains(id))
        ...link.parents,
  }..remove(id);
}

/// Deterministic layered layout: rows by longest path from the roots, order
/// and position inside a row by barycentre sweeps over parents and children.
FamilyGraphLayout layoutFamilyGraph(
  List<FamilyMember> members, {
  double nodeWidth = 100,
  double nodeHeight = 104,
  double hGap = 16,
  double vGap = 104,
  double stackGap = 8,
  double margin = 24,
  int stackDepth = 4,
}) {
  final out = FamilyGraphLayout._(nodeWidth, nodeHeight);
  final ids = [
    ...{for (final member in members) member.id},
  ];
  final parents = <String, List<String>>{};
  for (final member in members) {
    parents[member.id] ??= [
      ...{
        for (final parent in member.parents)
          if (parent != member.id && ids.contains(parent)) parent,
      },
    ];
  }
  final children = {for (final id in ids) id: <String>[]};
  for (final id in ids) {
    for (final parent in parents[id]!) {
      children[parent]!.add(id);
    }
  }

  // Rows: longest path from a root. The path set only guards broken data.
  final layer = out.layer;
  int rank(String id, Set<String> path) {
    final known = layer[id];
    if (known != null) return known;
    if (!path.add(id)) return 0;
    var row = 0;
    for (final parent in parents[id]!) {
      row = math.max(row, rank(parent, path) + 1);
    }
    path.remove(id);
    return layer[id] = row;
  }

  for (final id in ids) {
    rank(id, {});
  }

  // Side lineages (a mortal consort and her ancestors) have no tie to the
  // top rows, so they drop down next to the family they marry into.
  Set<String> below(String root) {
    final seen = {root};
    final queue = [root];
    while (queue.isNotEmpty) {
      for (final child in children[queue.removeLast()]!) {
        if (seen.add(child)) queue.add(child);
      }
    }
    return seen;
  }

  var anchored = <String>{};
  for (final id in ids) {
    if (parents[id]!.isNotEmpty) continue;
    final line = below(id);
    if (line.length > anchored.length) anchored = line;
  }
  final deepestFirst = [...ids]
    ..sort((a, b) {
      final byRow = layer[b]!.compareTo(layer[a]!);
      return byRow != 0 ? byRow : ids.indexOf(a).compareTo(ids.indexOf(b));
    });
  for (final id in deepestFirst) {
    if (anchored.contains(id) || children[id]!.isEmpty) continue;
    layer[id] =
        children[id]!.map((child) => layer[child]!).reduce(math.min) - 1;
  }

  // Siblings without children of their own hang in columns under their
  // parents, so nine Muses take three columns of a row instead of nine.
  String linkKey(String id) => ([...parents[id]!]..sort()).join('|');
  final leaves = <String, List<String>>{};
  for (final id in ids) {
    if (parents[id]!.isNotEmpty && children[id]!.isEmpty) {
      (leaves['${layer[id]} ${linkKey(id)}'] ??= []).add(id);
    }
  }
  final pitch = nodeWidth + hGap;
  final rows = <List<_Unit>>[];
  final stacked = <String, _Unit>{};
  for (final id in ids) {
    while (rows.length <= layer[id]!) {
      rows.add([]);
    }
    final group = leaves['${layer[id]} ${linkKey(id)}'];
    if (group == null || !group.contains(id) || group.length < 3) {
      rows[layer[id]!].add(_Unit([id], 1, pitch));
    } else if (id == group.first) {
      final columns = (group.length / stackDepth).ceil();
      rows[layer[id]!].add(
        stacked[linkKey(id)] = _Unit(group, columns, columns * pitch),
      );
    }
  }

  final x = out.x;
  // Spread a unit's members over its columns around the unit's centre.
  void place(_Unit unit, double centre) {
    unit.x = centre;
    for (var i = 0; i < unit.ids.length; i++) {
      x[unit.ids[i]] =
          centre + (i ~/ unit.depth - (unit.columns - 1) / 2) * pitch;
    }
  }

  for (final row in rows) {
    var at = -row.fold(0.0, (sum, unit) => sum + unit.width) / 2;
    for (final unit in row) {
      place(unit, at + unit.width / 2);
      at += unit.width;
    }
  }

  // Move a row towards the mean of its neighbours without overlaps: the
  // average of the left-packed and right-packed placements.
  void settle(List<_Unit> row, Iterable<String> Function(String) neighbours) {
    final was = {for (var i = 0; i < row.length; i++) row[i]: i};
    final want = <_Unit, double>{};
    for (final unit in row) {
      final near = neighbours(unit.ids.first);
      want[unit] = near.isEmpty
          ? unit.x
          : near.map((n) => x[n]!).reduce((a, b) => a + b) / near.length;
    }
    row.sort((a, b) {
      final byWant = want[a]!.compareTo(want[b]!);
      return byWant != 0 ? byWant : was[a]!.compareTo(was[b]!);
    });
    final n = row.length;
    final lo = List<double>.filled(n, 0), hi = List<double>.filled(n, 0);
    for (var i = 0; i < n; i++) {
      lo[i] = i == 0
          ? want[row[i]]!
          : math.max(
              want[row[i]]!,
              lo[i - 1] + (row[i - 1].width + row[i].width) / 2,
            );
    }
    for (var i = n - 1; i >= 0; i--) {
      hi[i] = i == n - 1
          ? want[row[i]]!
          : math.min(
              want[row[i]]!,
              hi[i + 1] - (row[i].width + row[i + 1].width) / 2,
            );
    }
    for (var i = 0; i < n; i++) {
      place(row[i], (lo[i] + hi[i]) / 2);
    }
  }

  // ponytail: edges that skip rows get no dummy nodes, so a long edge may pass
  // behind a node in between; add dummies if that becomes hard to read.
  for (var sweep = 0; sweep < 12; sweep++) {
    for (final row in rows.reversed) {
      settle(row, (id) => children[id]!);
    }
    for (final row in rows) {
      settle(row, (id) => parents[id]!);
    }
  }
  for (final row in rows) {
    settle(row, (id) => [...parents[id]!, ...children[id]!]);
  }

  final left = ids.isEmpty ? 0.0 : ids.map((id) => x[id]!).reduce(math.min);
  var top = margin;
  final floor = <double>[];
  for (final row in rows) {
    var tallest = 1;
    for (final unit in row) {
      tallest = math.max(tallest, math.min(unit.depth, unit.ids.length));
      for (var i = 0; i < unit.ids.length; i++) {
        final id = unit.ids[i];
        x[id] = x[id]! - left + margin + nodeWidth / 2;
        out.y[id] = top + (i % unit.depth) * (nodeHeight + stackGap);
        out.width = math.max(out.width, x[id]! + nodeWidth / 2 + margin);
      }
    }
    floor.add(top + tallest * (nodeHeight + stackGap) - stackGap);
    top = floor.last + vGap;
  }
  out.height = top - vGap + margin;

  final byParents = <String, FamilyLink>{};
  for (final id in ids) {
    if (parents[id]!.isEmpty) continue;
    final link = byParents[linkKey(id)] ??= FamilyLink(parents[id]!);
    final unit = stacked[linkKey(id)];
    if (unit == null || !unit.ids.contains(id)) {
      link.children.add(id);
    } else if (id == unit.ids.first) {
      for (var i = 0; i < unit.ids.length; i += unit.depth) {
        link.columns.add(
          unit.ids.sublist(i, math.min(i + unit.depth, unit.ids.length)),
        );
      }
    }
  }
  // A couple meets below the lower partner. In one row the marker sits right
  // under the partner with fewer unions, so each of Zeus's many unions is
  // found under his consort, on one of three levels to keep his lines apart.
  // Otherwise it sits between them, below every node stacked in that row.
  List<FamilyLink> unions(String id) => [
    for (final link in byParents.values)
      if (link.union && link.parents.contains(id)) link,
  ];
  for (final link in byParents.values) {
    final low = link.parents.map((id) => layer[id]!).reduce(math.max);
    final lowest = [
      for (final id in link.parents)
        if (layer[id] == low) id,
    ]..sort((a, b) => unions(a).length.compareTo(unions(b).length));
    if (lowest.length > 1 &&
        unions(lowest.first).length < unions(lowest.last).length) {
      link.jointX = x[lowest.first]!;
      link.jointY =
          out.y[lowest.first]! +
          nodeHeight +
          vGap * (.2 + unions(lowest.last).indexOf(link) % 3 * .2);
    } else {
      link.jointX =
          link.parents.map((id) => x[id]!).reduce((a, b) => a + b) /
          link.parents.length;
      link.jointY = floor[low] + vGap * .3;
    }
    out.links.add(link);
  }
  return out;
}

class _Unit {
  _Unit(this.ids, this.columns, this.width);
  final List<String> ids;
  final int columns;
  final double width;
  double x = 0;
  int get depth => (ids.length / columns).ceil();
}
