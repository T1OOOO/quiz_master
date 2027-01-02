import 'organ_atlas_models.dart';
import 'ui_text.dart';

/// A presentation-only tree for the anatomy catalogue.
///
/// Atlas records intentionally retain their precise id and laterality: they are
/// used by facts and practice questions.  The tree gives the learner a natural
/// way to browse those records without treating the two sides as unrelated
/// objects.
class AnatomyCatalogueGroup {
  const AnatomyCatalogueGroup({
    required this.id,
    required this.nameEn,
    required this.nameRu,
    required this.items,
  });

  final String id, nameEn, nameRu;
  final List<OrganStructure> items;
}

/// Creates common entries for left/right structures and for vertebral regions.
/// Unpaired structures are returned as one-item groups, so callers can render
/// the complete catalogue through a single interface.
List<AnatomyCatalogueGroup> anatomyCatalogueGroups(
  Iterable<OrganStructure> structures,
) {
  final remaining = <String, OrganStructure>{
    for (final structure in structures) structure.id: structure,
  };
  final groups = <AnatomyCatalogueGroup>[];

  // Keep the vertebral column navigable as sections rather than as a long,
  // context-free run of C1–C7, T1–T12 and L1–L5.
  for (final section in const [
    ('cervical', 'Cervical vertebrae', 'Шейные позвонки'),
    ('thoracic', 'Thoracic vertebrae', 'Грудные позвонки'),
    ('lumbar', 'Lumbar vertebrae', 'Поясничные позвонки'),
  ]) {
    final members =
        remaining.values
            .where((item) => item.id.startsWith('bone-${section.$1}-'))
            .toList()
          ..sort((a, b) => a.id.compareTo(b.id));
    if (members.isEmpty) continue;
    for (final member in members) {
      remaining.remove(member.id);
    }
    groups.add(
      AnatomyCatalogueGroup(
        id: 'vertebrae-${section.$1}',
        nameEn: section.$2,
        nameRu: section.$3,
        items: List.unmodifiable(members),
      ),
    );
  }

  final byStem = <String, List<OrganStructure>>{};
  for (final item in remaining.values) {
    final side = _sideAndStem(item);
    if (side == null) continue;
    byStem.putIfAbsent(side.$2, () => []).add(item);
  }
  for (final entry in byStem.entries) {
    final members = entry.value;
    final sides = members.map((item) => _sideAndStem(item)!.$1).toSet();
    if (!sides.contains('left') || !sides.contains('right')) continue;
    members.sort((a, b) => _sideAndStem(a)!.$1.compareTo(_sideAndStem(b)!.$1));
    for (final member in members) {
      remaining.remove(member.id);
    }
    final example = members.first;
    groups.add(
      AnatomyCatalogueGroup(
        id: 'pair-${entry.key}',
        nameEn: _sentenceCase(_withoutSide(example.nameEn)),
        nameRu: _sentenceCase(_withoutSide(example.nameRu)),
        items: List.unmodifiable(members),
      ),
    );
  }

  for (final item in remaining.values) {
    groups.add(
      AnatomyCatalogueGroup(
        id: item.id,
        nameEn: item.nameEn,
        nameRu: item.nameRu,
        items: [item],
      ),
    );
  }
  groups.sort((a, b) => a.nameEn.compareTo(b.nameEn));
  return List.unmodifiable(groups);
}

/// A short, unambiguous label inside a pair group.
String anatomySideLabel(OrganStructure structure, {required bool russian}) {
  final side = _sideAndStem(structure)?.$1;
  if (side == 'left') return russian ? 'Слева' : 'Left'.tr;
  if (side == 'right') return russian ? 'Справа' : 'Right'.tr;
  return russian ? structure.nameRu : structure.nameEn;
}

/// Reads laterality from any atlas identifier, not just bone ids.  3D assets
/// use prefixes such as `cartilage-left-*`, while some catalogue records use
/// `left-*`; both must lead to the same parent entry and keep their original
/// ids for the actual selection.
(String, String)? _sideAndStem(OrganStructure structure) {
  final idMatch = RegExp(r'^(.*?)(left|right)[-_](.+)$')
      .firstMatch(structure.id);
  if (idMatch != null) {
    return (idMatch.group(2)!, '${idMatch.group(1)}${idMatch.group(3)}');
  }
  final nameMatch = RegExp(r'^(Left|Right) (.+)$').firstMatch(structure.nameEn);
  if (nameMatch != null) {
    return (nameMatch.group(1)!.toLowerCase(), 'name:${nameMatch.group(2)!}');
  }
  return null;
}

String _withoutSide(String name) => name
    .replaceFirst(RegExp(r'^(Left|Right) '), '')
    .replaceFirst(
      RegExp(r'^(Левая|Правaя|Правая|Левый|Правый|Левое|Правое|Левые|Правые) '),
      '',
    );

String _sentenceCase(String value) =>
    value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}';
