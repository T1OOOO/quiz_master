import 'fact_practice_models.dart';
import 'ui_text.dart';

/// Join both directions of an atlas relation by country, type and object ID.
class CountryReadingIndex {
  final _places = <String, List<StudyFact>>{};
  final _byName = <String, String>{};
  final _objects = <String, Map<String, StudyFact>>{};
  final _shared = <String, List<StudyFact>>{};
  final Map<String, dynamic> capitalNotes;
  CountryReadingIndex(
    Iterable<StudyFact> facts, {
    this.capitalNotes = const {},
  }) {
    for (final f in facts.where((f) => f.scope == 'countries')) {
      final code = f.entityId.split(':').first;
      _byName[f.nameEn] = code;
      (_places[code] ??= []).add(f);
      (_objects[code] ??= {})[f.fieldPath] = f;
      final kind = f.fieldPath.split('.').first;
      if (const {
            'languages',
            'currencies',
            'official_languages',
            'subregion',
            'region',
          }.contains(kind) ||
          f.fieldPath.endsWith('.name')) {
        (_shared['$kind/${f.valueEn}'] ??= []).add(f);
      }
    }
  }

  String explain(StudyFact f, bool ru) {
    final code = f.entityId.split(':').first;
    final kind = f.fieldPath.split('.').first;
    String value(StudyFact v) => ru ? v.valueRu : v.valueEn;
    String name(StudyFact v) => ru ? v.nameRu : v.nameEn;
    final result = <String>{};
    if (ru && kind == 'capital') {
      final note = capitalNotes[code];
      if (note is List && note.first == f.valueEn)
        result.add(note.last as String);
    }
    String values(String place, String field, {String? except}) =>
        (_places[place] ?? const <StudyFact>[])
            .where(
              (v) =>
                  v.fieldPath.split('.').first == field && v.valueEn != except,
            )
            .map(value)
            .toSet()
            .join(', ');
    void line(String label, String text) {
      if (text.isNotEmpty) result.add('$label — $text');
    }

    final path = f.fieldPath;
    final pair = path.endsWith('.relation') || path.endsWith('.name');
    final prefix = path.substring(0, path.lastIndexOf('.') + 1);
    final item = pair
        ? (_objects[code] ?? const <String, StudyFact>{})['${prefix}name']
        : f;
    if (pair) {
      final relation = _objects[code]?['${prefix}relation'];
      if (item != null) {
        line(
          value(item),
          relation == null
              ? (ru ? item.fieldRu : item.fieldEn)
              : value(relation),
        );
      }
    }
    final region = [
      values(code, 'region'),
      values(code, 'subregion'),
    ].where((s) => s.isNotEmpty).toSet().join(' · ');
    if (pair && item != null) {
      final siblings = (_places[code] ?? const <StudyFact>[]).where(
        (other) =>
            other.fieldPath.endsWith('.name') &&
            other.fieldPath.split('.').first == kind &&
            other.fieldRu == item.fieldRu &&
            other.id != item.id,
      );
      final examples = <String>[];
      for (final other in siblings) {
        final pairPath =
            other.fieldPath.substring(0, other.fieldPath.length - 4) +
            'relation';
        final detail = _objects[code]?[pairPath];
        if (detail != null && detail.valueEn != item.valueEn)
          examples.add('${value(other)} — ${value(detail)}');
        if (examples.length == 3) break;
      }
      if (examples.isNotEmpty)
        result.add(
          (ru ? 'Для сравнения' : 'Compare'.tr) + '\n' + examples.join('\n'),
        );
    }
    if (region.isNotEmpty) line(name(f), region);
    if (kind == 'neighbors') {
      final other = _byName[f.valueEn];
      if (other != null) {
        line(
          value(f),
          [
            values(other, 'region'),
            values(other, 'subregion'),
          ].where((x) => x.isNotEmpty).join(' · '),
        );
        final a = values(code, 'capital'), b = values(other, 'capital');
        if (a.isNotEmpty && b.isNotEmpty)
          line(
            ru
                ? 'Столицы по обе стороны границы'
                : 'Capitals on either side'.tr,
            '$a · $b',
          );
        final adjacent = (_places[other] ?? const <StudyFact>[])
            .where((x) => x.fieldPath.startsWith('neighbors.'))
            .map((x) => x.valueEn)
            .toSet();
        line(
          ru ? 'Общие соседи' : 'Shared neighbours'.tr,
          (_places[code] ?? const <StudyFact>[])
              .where(
                (x) =>
                    x.fieldPath.startsWith('neighbors.') &&
                    adjacent.contains(x.valueEn),
              )
              .map(value)
              .join(', '),
        );
      }
    }
    if (kind == 'population' || kind == 'area_km2') {
      final area = values(code, 'area_km2'),
          people = values(code, 'population');
      line(ru ? 'Площадь' : 'Area'.tr, area);
      line(ru ? 'Население' : 'Population'.tr, people);
      double? number(String text) => double.tryParse(
        text.split('(').first.replaceAll(RegExp(r'\s|,|км²|km²'), ''),
      );
      final a = number(area), p = number(people);
      if (a != null && p != null && a > 0) {
        final density = (p / a).toStringAsFixed(1);
        result.add(
          ru
              ? 'Если разделить число жителей на площадь страны, получится в среднем ${density.replaceAll(".", ",")} человека на км². Это среднее по всей территории, включая незаселённые районы.'
              : uiText(
                  'Dividing the population by the area gives an average of {0} people per km², including uninhabited areas.',
                  [density],
                ),
        );
      }
    }
    if (kind == 'languages' ||
        kind == 'official_languages' ||
        kind == 'capital') {
      line(
        ru ? 'Официальные языки' : 'Official languages'.tr,
        values(code, 'official_languages'),
      );
      line(
        ru ? 'Языки страны' : 'Languages spoken'.tr,
        values(code, 'languages'),
      );
    }
    if (kind == 'religion_shares') {
      for (final x in _places[code]!.where(
        (v) => v.fieldPath.startsWith('religion_shares.') && v.id != f.id,
      )) {
        line(ru ? x.fieldRu : x.fieldEn, value(x));
      }
    }
    if (kind != 'capital' && kind != 'neighbors')
      line(ru ? 'Столица' : 'Capital'.tr, values(code, 'capital'));
    if (item != null) {
      final peers = _shared['$kind/${item.valueEn}'] ?? const <StudyFact>[];
      final others = peers
          .where((v) => v.entityId.split(':').first != code)
          .map(name)
          .toSet();
      if (others.isNotEmpty)
        line(
          ru
              ? 'Где ещё встречается «${value(item)}»'
              : uiText('Also associated with {0}', [value(item)]),
          others.take(5).join(', '),
        );
    }
    if (!pair && kind != 'population' && kind != 'area_km2') {
      line(
        kind == 'neighbors'
            ? (ru ? 'Другие соседи' : 'Other neighbours'.tr)
            : (ru ? 'Сухопутные границы' : 'Land borders'.tr),
        values(
          code,
          'neighbors',
          except: kind == 'neighbors' ? f.valueEn : null,
        ),
      );
    }
    return result.join('\n');
  }
}
