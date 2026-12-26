/// A finite, source-linked guide to major vessels, not a complete vessel list.
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'atlas_media.dart';
import 'fact_practice.dart';
import 'fact_practice_models.dart';
import 'anatomy_scene.dart';
import 'ui_text.dart';

const vascularAtlasAsset = 'assets/quizipedia/vascular_atlas.json';

class VascularSource {
  const VascularSource(this.id, this.title, this.url);
  final String id, title, url;
  factory VascularSource.fromJson(Map<String, dynamic> row) {
    final url = _string(row, 'url');
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException('Vessel source must use HTTPS');
    }
    return VascularSource(_string(row, 'id'), _string(row, 'title'), url);
  }
}

class VascularRecord {
  const VascularRecord({
    required this.id,
    required this.nameRu,
    required this.nameEn,
    required this.vascularClass,
    required this.circuits,
    required this.region,
    required this.nameLa,
    required this.positionRu,
    required this.positionEn,
    required this.functionRu,
    required this.functionEn,
    required this.factRu,
    required this.factEn,
    required this.sourceIds,
  });
  final String id,
      nameRu,
      nameEn,
      vascularClass,
      region,
      nameLa,
      positionRu,
      positionEn,
      functionRu,
      functionEn,
      factRu,
      factEn;
  final List<String> circuits, sourceIds;
  factory VascularRecord.fromJson(Map<String, dynamic> row) {
    final facts = row['facts'];
    if (facts is! List || facts.isEmpty || facts.first is! Map) {
      throw const FormatException('Vessel fact is required');
    }
    final fact = Map<String, dynamic>.from(facts.first as Map);
    final classes = _strings(row['circuits']);
    final vascularClass = _string(row, 'vascular_class');
    if (!{'artery', 'vein'}.contains(vascularClass) ||
        classes.any((item) => !_circuits.contains(item))) {
      throw const FormatException('Vessel taxonomy is required');
    }
    final region = _string(row, 'region');
    if (!_regions.contains(region)) {
      throw const FormatException('Vessel body region is required');
    }
    return VascularRecord(
      id: _string(row, 'id'),
      nameRu: _string(row, 'name_ru'),
      nameEn: _string(row, 'name_en'),
      nameLa: _string(row, 'name_la'),
      vascularClass: vascularClass,
      circuits: classes,
      region: region,
      positionRu: _string(row, 'position_ru'),
      positionEn: _string(row, 'position_en'),
      functionRu: _string(row, 'function_ru'),
      functionEn: _string(row, 'function_en'),
      factRu: _string(fact, 'text_ru'),
      factEn: _string(fact, 'text_en'),
      sourceIds: _strings(row['source_ids']),
    );
  }
}

class VascularAtlas {
  const VascularAtlas({required this.records, required this.sources});
  final List<VascularRecord> records;
  final Map<String, VascularSource> sources;
  factory VascularAtlas.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Vascular atlas object required');
    }
    final row = Map<String, dynamic>.from(value);
    if (row['schema_version'] != 'qm-organ-atlas/v1') {
      throw const FormatException('Unsupported vascular atlas');
    }
    final organs = row['organs'];
    if (organs is! List || organs.isEmpty) {
      throw const FormatException('Vessel records required');
    }
    final records = organs
        .map(
          (item) =>
              VascularRecord.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList(growable: false);
    if (records.map((item) => item.id).toSet().length != records.length) {
      throw const FormatException('Duplicate vessel ID');
    }
    final sourceRows = row['sources'];
    if (sourceRows is! List || sourceRows.isEmpty) {
      throw const FormatException('Vessel sources required');
    }
    final sources = <String, VascularSource>{};
    for (final item in sourceRows) {
      final source = VascularSource.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
      if (sources.containsKey(source.id)) {
        throw const FormatException('Duplicate vessel source ID');
      }
      sources[source.id] = source;
    }
    for (final record in records) {
      if (record.sourceIds.any((id) => !sources.containsKey(id))) {
        throw const FormatException('Vessel source reference is unresolved');
      }
    }
    return VascularAtlas(records: records, sources: sources);
  }
}

Future<VascularAtlas> loadVascularAtlas([AssetBundle? bundle]) async =>
    VascularAtlas.fromJson(
      jsonDecode(await (bundle ?? rootBundle).loadString(vascularAtlasAsset)),
    );

List<StudyFact> vascularStudyFacts(
  Iterable<VascularRecord> records, [
  Map<String, VascularSource> sources = const {},
]) => [
  for (final record in records) ...[
    for (final (field, ru, en, valueRu, valueEn) in [
      (
        'name_la',
        'Латинское название',
        'Latin name',
        record.nameLa,
        record.nameLa,
      ),
      (
        'position',
        'Расположение',
        'Position',
        record.positionRu,
        record.positionEn,
      ),
      ('function', 'Роль', 'Role', record.functionRu, record.functionEn),
      ('fact', 'Факт', 'Fact', record.factRu, record.factEn),
    ])
      _fact(record, sources, field, (ru, en), (valueRu, valueEn)),
  ],
];

StudyFact _fact(
  VascularRecord record,
  Map<String, VascularSource> sources,
  String field,
  (String, String) label,
  (String, String) value,
) => StudyFact(
  id: 'vascular:${record.id}:$field',
  scope: 'vascular',
  entityId: record.id,
  nameRu: record.nameRu,
  nameEn: record.nameEn,
  fieldPath: field,
  fieldRu: label.$1,
  fieldEn: label.$2,
  valueRu: value.$1,
  valueEn: value.$2,
  sources: [
    for (final id in record.sourceIds)
      if (sources[id] case final source?)
        FactSource(
          titleRu: source.title,
          titleEn: source.title,
          url: source.url,
        ),
  ],
);

class VascularAtlasPage extends StatefulWidget {
  const VascularAtlasPage({super.key, this.bundle, this.training = false});
  final AssetBundle? bundle;
  final bool training;
  @override
  State<VascularAtlasPage> createState() => _VascularAtlasPageState();
}

class _VascularAtlasPageState extends State<VascularAtlasPage> {
  late final Future<VascularAtlas> _future = loadVascularAtlas(widget.bundle);
  final _search = TextEditingController();
  String? _classFilter, _circuitFilter, _regionFilter;
  VascularRecord? _selected;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(localText(context, 'Основные сосуды', 'Major blood vessels')),
    ),
    body: FutureBuilder<VascularAtlas>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              localText(
                context,
                'Не удалось загрузить атлас сосудов.',
                'The vessel atlas could not load.',
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final atlas = snapshot.data!;
        final query = _search.text.trim().toLowerCase();
        final records = atlas.records.where((record) {
          return (_classFilter == null ||
                  record.vascularClass == _classFilter) &&
              (_circuitFilter == null ||
                  record.circuits.contains(_circuitFilter)) &&
              (_regionFilter == null || _regionFilter == record.region) &&
              '${record.nameRu} ${record.nameEn}'.toLowerCase().contains(query);
        }).toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              localText(
                context,
                'Учебный маршрут из ${atlas.records.length} крупных сосудов, не полный перечень сосудов человека.',
                'A study route through ${atlas.records.length} large vessels, not a complete list of human vessels.',
              ),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 12),
            Text(
              localText(
                context,
                'Выберите область; схема упрощена и не задаёт точные точки сосудов.',
                'Choose a region; the diagram is simplified and does not mark exact vessel positions.',
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            AnatomyScene(
              asset: 'assets/quizipedia/vascular-display.png',
              aspectRatio: 500 / 1107,
              markers: [
                AnatomySceneMarker(
                  id: 'neck',
                  label: localText(context, 'Шея', 'Neck'),
                  x: .55,
                  y: .17,
                ),
                AnatomySceneMarker(
                  id: 'thorax',
                  label: localText(context, 'Грудная клетка', 'Chest'),
                  x: .55,
                  y: .28,
                ),
                AnatomySceneMarker(
                  id: 'abdomen',
                  label: localText(context, 'Живот', 'Abdomen'),
                  x: .56,
                  y: .39,
                ),
                AnatomySceneMarker(
                  id: 'pelvis',
                  label: localText(context, 'Таз', 'Pelvis'),
                  x: .56,
                  y: .48,
                ),
                AnatomySceneMarker(
                  id: 'lower_limb',
                  label: localText(context, 'Ноги', 'Legs'),
                  x: .47,
                  y: .68,
                ),
              ],
              credit: const AnatomySceneCredit(
                author: 'LadyofHats',
                license: 'Public domain',
                source: 'https://commons.wikimedia.org/wiki/File:Circulatory_System_no_tags.svg',
              ),
              onMarkerTap: (marker) =>
                  setState(() => _regionFilter = marker.id),
              zoomInLabel: localText(context, 'Увеличить', 'Zoom in'),
              zoomOutLabel: localText(context, 'Уменьшить', 'Zoom out'),
              resetLabel: localText(context, 'Вся схема', 'Whole diagram'),
              creditLabel: localText(
                context,
                'Источник изображения',
                'Image source',
              ),
              hideMarkersLabel: localText(context, 'Скрыть метки', 'Hide pins'),
              showMarkersLabel: localText(
                context,
                'Показать метки',
                'Show pins',
              ),
            ),
            if (_regionFilter != null)
              TextButton.icon(
                key: const Key('vascular-region-reset'),
                onPressed: () => setState(() => _regionFilter = null),
                icon: const Icon(Icons.clear),
                label: Text(
                  localText(
                    context,
                    'Показать все области',
                    'Show all regions',
                  ),
                ),
              ),
            const SizedBox(height: 12),
            _RouteDiagram(
              onNode: (vascularClass, circuit) => setState(() {
                _classFilter = vascularClass;
                _circuitFilter = circuit;
              }),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('vascular-search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: localText(context, 'Найти сосуд', 'Find a vessel'),
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),
            _FilterChips(
              label: localText(context, 'Тип', 'Type'),
              values: {
                'artery': localText(context, 'Артерии', 'Arteries'),
                'vein': localText(context, 'Вены', 'Veins'),
              },
              selected: _classFilter,
              onSelected: (value) => setState(() => _classFilter = value),
            ),
            const SizedBox(height: 8),
            _FilterChips(
              label: localText(context, 'Маршрут', 'Route'),
              values: {
                'systemic': localText(
                  context,
                  'Большой круг',
                  'Systemic circuit',
                ),
                'pulmonary': localText(
                  context,
                  'Малый круг',
                  'Pulmonary circuit',
                ),
                'portal': localText(
                  context,
                  'Воротная система',
                  'Portal system',
                ),
              },
              selected: _circuitFilter,
              onSelected: (value) => setState(() => _circuitFilter = value),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('vascular-practice'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => FactPracticePage(
                    scope: 'vascular',
                    facts: vascularStudyFacts(atlas.records, atlas.sources),
                    entityIds: records.map((record) => record.id).toSet(),
                  ),
                ),
              ),
              icon: const Icon(Icons.fact_check_outlined),
              label: Text(
                localText(
                  context,
                  'Тренировка · сосудов: ${records.length}',
                  'Practice · vessels: ${records.length}',
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              localText(
                context,
                'Найдено: ${records.length}',
                'Found: ${records.length}',
              ),
            ),
            for (final record in records)
              Card(
                child: ListTile(
                  key: Key('vascular-${record.id}'),
                  leading: Icon(
                    record.vascularClass == 'artery'
                        ? Icons.arrow_outward
                        : Icons.arrow_back,
                    color: record.vascularClass == 'artery'
                        ? Colors.red.shade700
                        : Colors.blue.shade700,
                  ),
                  title: Text(localText(context, record.nameRu, record.nameEn)),
                  subtitle: Text(
                    '${_classLabel(context, record.vascularClass)} · ${record.circuits.map((c) => _circuitLabel(context, c)).join(', ')}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => setState(() => _selected = record),
                ),
              ),
          ],
        );
      },
    ),
    bottomSheet: _selected == null
        ? null
        : _VesselDetails(
            record: _selected!,
            atlas: _future,
            onClose: () => setState(() => _selected = null),
          ),
  );
}

String _classLabel(BuildContext context, String value) => value == 'artery'
    ? localText(context, 'Артерия', 'Artery')
    : localText(context, 'Вена', 'Vein');
String _circuitLabel(BuildContext context, String value) => switch (value) {
  'systemic' => localText(context, 'Большой круг', 'Systemic circuit'),
  'pulmonary' => localText(context, 'Малый круг', 'Pulmonary circuit'),
  _ => localText(context, 'Воротная система', 'Portal system'),
};

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.label,
    required this.values,
    required this.selected,
    required this.onSelected,
  });
  final String label;
  final String? selected;
  final Map<String, String> values;
  final ValueChanged<String?> onSelected;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      ChoiceChip(
        label: Text(localText(context, '$label: все', '$label: all')),
        selected: selected == null,
        onSelected: (_) => onSelected(null),
      ),
      for (final entry in values.entries)
        ChoiceChip(
          key: Key('vascular-filter-${entry.key}'),
          label: Text(entry.value),
          selected: selected == entry.key,
          onSelected: (_) => onSelected(entry.key),
        ),
    ],
  );
}

class _RouteDiagram extends StatelessWidget {
  const _RouteDiagram({required this.onNode});
  final void Function(String vascularClass, String circuit) onNode;
  @override
  Widget build(BuildContext context) => Semantics(
    label: localText(
      context,
      'Маршруты большого и малого кругов кровообращения. Выберите группу сосудов.',
      'Routes of the systemic and pulmonary circuits. Choose a group of vessels.',
    ),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              localText(context, 'Схема маршрутов', 'Route diagram'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            _RouteLine(
              key: const Key('vascular-route-systemic-veins'),
              color: Colors.blue,
              label: localText(
                context,
                'Системные вены › правое сердце',
                'Systemic veins › right heart',
              ),
              onTap: () => onNode('vein', 'systemic'),
            ),
            _RouteLine(
              key: const Key('vascular-route-pulmonary-arteries'),
              color: Colors.blue,
              label: localText(
                context,
                'Лёгочный ствол › лёгочные артерии',
                'Pulmonary trunk › pulmonary arteries',
              ),
              onTap: () => onNode('artery', 'pulmonary'),
            ),
            _RouteLine(
              key: const Key('vascular-route-pulmonary-veins'),
              color: Colors.red,
              label: localText(
                context,
                'Лёгочные вены › левое сердце',
                'Pulmonary veins › left heart',
              ),
              onTap: () => onNode('vein', 'pulmonary'),
            ),
            _RouteLine(
              key: const Key('vascular-route-systemic-arteries'),
              color: Colors.red,
              label: localText(
                context,
                'Аорта › крупные артерии',
                'Aorta › large arteries',
              ),
              onTap: () => onNode('artery', 'systemic'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _RouteLine extends StatelessWidget {
  const _RouteLine({
    Key? key,
    required this.color,
    required this.label,
    required this.onTap,
  }) : routeKey = key;
  final Key? routeKey;
  final Color color;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: OutlinedButton.icon(
      key: routeKey,
      onPressed: onTap,
      icon: Icon(Icons.arrow_forward, color: color),
      label: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(label),
      ),
    ),
  );
}

class _VesselDetails extends StatelessWidget {
  const _VesselDetails({
    required this.record,
    required this.atlas,
    required this.onClose,
  });
  final VascularRecord record;
  final Future<VascularAtlas> atlas;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) => Material(
    elevation: 12,
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const Key('vascular-details'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    localText(context, record.nameRu, record.nameEn),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                IconButton(
                  tooltip: localText(context, 'Закрыть', 'Close'),
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              '${_classLabel(context, record.vascularClass)} · ${record.circuits.map((c) => _circuitLabel(context, c)).join(', ')}',
            ),
            const SizedBox(height: 12),
            AtlasMedia(
              scope: 'vascular',
              entityId: record.id,
              hideWhenMissing: true,
            ),
            const SizedBox(height: 12),
            _DetailRow(
              localText(context, 'Расположение', 'Position'),
              localText(context, record.positionRu, record.positionEn),
            ),
            _DetailRow(
              localText(context, 'Роль', 'Role'),
              localText(context, record.functionRu, record.functionEn),
            ),
            _DetailRow(
              localText(context, 'Факт', 'Fact'),
              localText(context, record.factRu, record.factEn),
            ),
            FutureBuilder<VascularAtlas>(
              future: atlas,
              builder: (context, snapshot) {
                final sources = snapshot.data?.sources;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final id in record.sourceIds)
                      if (sources?[id] case final source?)
                        TextButton.icon(
                          onPressed: () => _open(source.url),
                          icon: const Icon(Icons.open_in_new),
                          label: Text(source.title),
                        ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );
  void _open(String value) {
    final uri = Uri.tryParse(value);
    if (uri?.scheme == 'https' && uri!.host.isNotEmpty) {
      launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        Text(value),
      ],
    ),
  );
}

String _string(Map<String, dynamic> row, String field) {
  final value = row[field];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing $field');
  }
  return value;
}

List<String> _strings(Object? value) {
  if (value is! List ||
      value.isEmpty ||
      value.any((item) => item is! String || item.trim().isEmpty)) {
    throw const FormatException('Expected nonempty strings');
  }
  return value.cast<String>();
}

const _circuits = {'systemic', 'pulmonary', 'portal'};
const _regions = {'neck', 'thorax', 'abdomen', 'pelvis', 'lower_limb'};
