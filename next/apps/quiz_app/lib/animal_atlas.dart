/// A source-linked Russian animal catalogue backed by the reviewed JSON asset.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'atlas_media.dart';
import 'fact_practice.dart';
import 'fact_practice_models.dart';
import 'learning_topic.dart';
import 'ui_text.dart';

const _animalsAsset = 'assets/quizipedia/animals.json';

class AnimalRecord {
  const AnimalRecord({
    required this.id,
    required this.nameRu,
    required this.wikiTitle,
    required this.groupRu,
    required this.kindRu,
    required this.factRu,
    required this.sourceUrl,
    this.commonEn,
    this.factEn = '',
    this.highlightsRu = const [],
    this.highlightsEn = const [],
  });

  final String id, nameRu, wikiTitle, groupRu, kindRu, factRu, sourceUrl;
  final String factEn;

  /// Everyday English name when the Wikipedia title is Latin or bracketed.
  final String? commonEn;
  String get nameEn => commonEn ?? wikiTitle;
  final List<String> highlightsRu, highlightsEn;

  bool get isRare => kindRu == 'Редкий вид';

  factory AnimalRecord.fromJson(Map<String, dynamic> json) {
    final sourceUrl = _requiredAnimalString(json, 'source_url');
    final source = Uri.tryParse(sourceUrl);
    if (source?.scheme != 'https' || source!.host.isEmpty) {
      throw const FormatException('Animal source URL must use HTTPS');
    }
    List<String> highlights(String field) => [
      for (final item in json[field] as List? ?? const [])
        if (item is String && item.trim().isNotEmpty) item.trim(),
    ];
    return AnimalRecord(
      id: _requiredAnimalString(json, 'id'),
      nameRu: _requiredAnimalString(json, 'name_ru'),
      wikiTitle: _requiredAnimalString(json, 'wiki_title'),
      groupRu: _requiredAnimalString(json, 'group_ru'),
      kindRu: _requiredAnimalString(json, 'kind_ru'),
      factRu: _requiredAnimalString(json, 'fact_ru'),
      sourceUrl: sourceUrl,
      commonEn: json['name_en'] as String?,
      factEn: json['fact_en'] as String? ?? '',
      highlightsRu: highlights('highlights_ru'),
      highlightsEn: highlights('highlights_en'),
    );
  }
}

String _requiredAnimalString(Map<String, dynamic> json, String field) {
  final value = json[field];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Animal $field is required');
  }
  return value;
}

Future<List<AnimalRecord>> loadAnimals(AssetBundle bundle) async {
  final decoded = jsonDecode(await bundle.loadString(_animalsAsset));
  if (decoded is! Map || decoded['schema_version'] != 'qm-animals/v1') {
    throw const FormatException('Unsupported animal catalogue');
  }
  final animals = decoded['animals'];
  if (animals is! List) throw const FormatException('Missing animals');
  final ids = <String>{};
  final records = <AnimalRecord>[];
  for (final value in animals) {
    if (value is! Map) throw const FormatException('Invalid animal record');
    final record = AnimalRecord.fromJson(Map<String, dynamic>.from(value));
    if (!ids.add(record.id)) throw const FormatException('Duplicate animal id');
    records.add(record);
  }
  return List.unmodifiable(records);
}

List<StudyFact> animalStudyFacts(Iterable<AnimalRecord> animals) => [
  // Group and kind are visible catalogue labels. Their five and two distinct
  // values cannot support a truthful six-choice practice question.
  for (final animal in animals)
    for (final (path, labelRu, labelEn, ru, en) in animalFactRows(
      groupRu: animal.groupRu,
      breed: animal.kindRu == 'Порода',
      factRu: animal.factRu,
      factEn: animal.factEn,
      highlightsRu: animal.highlightsRu,
      highlightsEn: animal.highlightsEn,
    ))
      StudyFact(
        id: path.startsWith('facts.')
            ? 'animals.${animal.id}.$path'
            : 'animals.${animal.id}.fact',
        scope: 'animals',
        entityId: animal.id,
        nameRu: animal.nameRu,
        nameEn: animal.nameEn,
        fieldPath: path,
        fieldRu: labelRu,
        fieldEn: labelEn,
        valueRu: ru,
        valueEn: en,
        sources: [
          FactSource(
            titleRu: 'Источник',
            titleEn: 'Source',
            url: animal.sourceUrl,
          ),
        ],
      ),
];

/// English for the catalogue's own Russian group and kind labels.
const _animalLabelsEn = {
  'Дикие млекопитающие': 'Wild mammals',
  'Птицы': 'Birds',
  'Рыбы': 'Fish',
  'Собаки': 'Dogs',
  'Кошки': 'Cats',
  'Насекомые': 'Insects',
  'Редкие и экзотические животные': 'Rare and exotic animals',
  'Рептилии': 'Reptiles',
  'Амфибии': 'Amphibians',
  'Беспозвоночные': 'Invertebrates',
  'Редкий вид': 'Rare species',
  'Вид': 'Species',
  'Порода': 'Breed',
  'Животные': 'Animals',
  'Породы кошек': 'Cat breeds',
  'Породы собак': 'Dog breeds',
};

String _label(BuildContext context, String ru) =>
    localText(context, ru, _animalLabelsEn[ru] ?? ru);

String _animalName(BuildContext context, AnimalRecord animal) =>
    localText(context, animal.nameRu, animal.nameEn);

bool _russian(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ru';

String _animalFact(BuildContext context, AnimalRecord animal) =>
    _russian(context) || animal.factEn.isEmpty ? animal.factRu : animal.factEn;

List<String> _animalHighlights(BuildContext context, AnimalRecord animal) =>
    _russian(context) || animal.highlightsEn.isEmpty
    ? animal.highlightsRu
    : animal.highlightsEn;

enum BreedAtlas {
  cats('Кошки', 'Породы кошек'),
  dogs('Собаки', 'Породы собак');

  const BreedAtlas(this.group, this.title);
  final String group, title;
}

class AnimalsPage extends StatefulWidget {
  const AnimalsPage({
    super.key,
    this.bundle,
    this.training = false,
    this.breeds,
    this.initialAnimal,
    this.rareOnly = false,
    this.initialGroup,
    this.photoPractice,
    this.embedded = false,
  });

  final AssetBundle? bundle;
  final bool training, rareOnly;
  final BreedAtlas? breeds;
  final AnimalRecord? initialAnimal;
  final String? initialGroup;
  final Widget Function(BuildContext context, String? group)? photoPractice;
  final bool embedded;

  @override
  State<AnimalsPage> createState() => _AnimalsPageState();
}

class _AnimalsPageState extends State<AnimalsPage> {
  final _search = TextEditingController();
  late String? _group = widget.initialGroup;
  late AnimalRecord? _selected = widget.initialAnimal;
  late final Future<List<AnimalRecord>> _animals = _load();

  Future<List<AnimalRecord>> _load() async {
    final breeds = widget.breeds;
    final animals = await loadAnimals(
      widget.bundle ?? DefaultAssetBundle.of(context),
    );
    if (widget.rareOnly) {
      return animals.where((animal) => animal.isRare).toList();
    }
    return breeds == null
        ? animals
        : animals.where((animal) => animal.groupRu == breeds.group).toList();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Cats and dogs are learned as individual, source-linked records before
    // their image questions.  Keeping this at the catalogue entry point also
    // covers search/deep links that construct AnimalsPage directly.
    if (widget.breeds case final breeds? when !widget.embedded) {
      return LearningTopicPage(
        title: _label(context, breeds.title),
        theory: (_) => AnimalsPage(
          bundle: widget.bundle,
          breeds: breeds,
          initialAnimal: widget.initialAnimal,
          embedded: true,
        ),
        practice: (_) => _BreedPractice(bundle: widget.bundle, breeds: breeds),
      );
    }
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: Text(
                widget.rareOnly
                    ? localText(context, 'Редкие животные', 'Rare animals')
                    : _label(context, widget.breeds?.title ?? 'Животные'),
              ),
              actions: [
                if (widget.photoPractice case final practice?
                    when !widget.embedded)
                  IconButton(
                    tooltip: localText(
                      context,
                      'Угадай по фото',
                      'Identify by photo',
                    ),
                    icon: const Icon(Icons.quiz_outlined),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => practice(context, _group),
                      ),
                    ),
                  ),
              ],
            ),
      body: FutureBuilder<List<AnimalRecord>>(
        future: _animals,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                localText(
                  context,
                  'Не удалось загрузить каталог животных.',
                  'The animal catalogue could not load.',
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final animals = snapshot.data!;
          final groups = <String, List<AnimalRecord>>{};
          for (final animal in animals) {
            (groups[animal.groupRu] ??= []).add(animal);
          }
          final groupNames = groups.keys.toList()..sort();
          final group = groups[_group];
          final query = _search.text.trim().toLowerCase();
          final showGroups =
              widget.breeds == null &&
              group == null &&
              query.isEmpty &&
              animals.length > 30 &&
              groupNames.length > 1;
          final visible = <String, List<AnimalRecord>>{};
          for (final animal in group ?? animals) {
            if (query.isEmpty ||
                '${animal.nameRu} ${animal.nameEn} ${animal.wikiTitle}'
                    .toLowerCase()
                    .contains(query)) {
              (visible[animal.groupRu] ??= []).add(animal);
            }
          }
          final visibleCount = visible.values.fold<int>(
            0,
            (count, entries) => count + entries.length,
          );
          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final columns = width >= 1080
                          ? 3
                          : width >= 780
                          ? 2
                          : 1;
                      final cardHeight = math.max(
                        122.0,
                        MediaQuery.textScalerOf(context).scale(92) + 28,
                      );
                      return CustomScrollView(
                        slivers: [
                          SliverPadding(
                            padding: const EdgeInsets.only(top: 8),
                            sliver: SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (widget.breeds == null) ...[
                                    KeyedSubtree(
                                      key: ValueKey(_group),
                                      child: DropdownButtonFormField<String>(
                                        key: const Key('animal-topic'),
                                        initialValue: _group ?? '',
                                        isExpanded: true,
                                        decoration: InputDecoration(
                                          labelText: localText(
                                            context,
                                            'Тема',
                                            'Topic',
                                          ),
                                          prefixIcon: Icon(
                                            Icons.category_outlined,
                                          ),
                                        ),
                                        items: [
                                          DropdownMenuItem(
                                            key: const Key('animal-group-all'),
                                            value: '',
                                            child: Text(
                                              localText(
                                                context,
                                                'Все (${animals.length})',
                                                'All (${animals.length})',
                                              ),
                                            ),
                                          ),
                                          for (final name in groupNames)
                                            DropdownMenuItem(
                                              key: Key('animal-group-$name'),
                                              value: name,
                                              child: Text(
                                                '${_label(context, name)} (${groups[name]!.length})',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                        ],
                                        onChanged: (name) => setState(
                                          () =>
                                              _group = name == '' ? null : name,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  if (!widget.embedded)
                                    Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: Tooltip(
                                        message: localText(
                                          context,
                                          'Тренировка по фактам',
                                          'Fact practice',
                                        ),
                                        child: FilledButton.icon(
                                          onPressed: () => Navigator.of(context)
                                              .push(
                                                MaterialPageRoute<void>(
                                                  builder: (_) =>
                                                      FactPracticePage(
                                                        scope: 'animals',
                                                        facts: animalStudyFacts(
                                                          animals,
                                                        ),
                                                        entityIds: group
                                                            ?.map(
                                                              (animal) =>
                                                                  animal.id,
                                                            )
                                                            .toSet(),
                                                      ),
                                                ),
                                              ),
                                          icon: const Icon(Icons.quiz_outlined),
                                          label: Text(
                                            group == null
                                                ? localText(
                                                    context,
                                                    'Тренировка',
                                                    'Practice',
                                                  )
                                                : localText(
                                                    context,
                                                    'Тренировка по теме',
                                                    'Topic practice',
                                                  ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 16),
                                  TextField(
                                    key: const Key('animal-search'),
                                    controller: _search,
                                    onChanged: (_) => setState(() {}),
                                    decoration: InputDecoration(
                                      labelText: widget.breeds == null
                                          ? localText(
                                              context,
                                              'Найти животное',
                                              'Find an animal',
                                            )
                                          : localText(
                                              context,
                                              'Найти породу',
                                              'Find a breed',
                                            ),
                                      prefixIcon: const Icon(Icons.search),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  if (showGroups)
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: [
                                        for (final name in groupNames)
                                          SizedBox(
                                            width:
                                                (width - 10 * (columns - 1)) /
                                                columns,
                                            child: Card(
                                              margin: EdgeInsets.zero,
                                              clipBehavior: Clip.antiAlias,
                                              child: ListTile(
                                                key: ValueKey(
                                                  'animal-family-$name',
                                                ),
                                                leading: AtlasMedia(
                                                  scope: 'animals',
                                                  entityId:
                                                      groups[name]!.first.id,
                                                  compact: true,
                                                  thumbnailSize: 52,
                                                ),
                                                title: Text(
                                                  _label(context, name),
                                                ),
                                                subtitle: Text(
                                                  localText(
                                                    context,
                                                    'В подборке: ${groups[name]!.length}',
                                                    'In this collection: ${groups[name]!.length}',
                                                  ),
                                                ),
                                                trailing: const Icon(
                                                  Icons.chevron_right_rounded,
                                                ),
                                                onTap: () => setState(
                                                  () => _group = name,
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  if (!showGroups)
                                    Text(
                                      localText(
                                        context,
                                        'Найдено: $visibleCount',
                                        'Found: $visibleCount',
                                      ),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  const SizedBox(height: 8),
                                  if (visible.isEmpty)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 20,
                                      ),
                                      child: Text(
                                        localText(
                                          context,
                                          'По вашему запросу ничего не найдено.',
                                          'Nothing found.',
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          if (!showGroups)
                            for (final section in visible.entries) ...[
                              if (widget.breeds == null && group == null)
                                SliverToBoxAdapter(
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      4,
                                      12,
                                      4,
                                      4,
                                    ),
                                    child: Semantics(
                                      key: Key('animal-heading-${section.key}'),
                                      header: true,
                                      child: Text(
                                        _label(context, section.key),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                  ),
                                ),
                              if (columns > 1)
                                SliverGrid.builder(
                                  itemCount: section.value.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: columns,
                                        crossAxisSpacing: 12,
                                        mainAxisSpacing: 12,
                                        mainAxisExtent: cardHeight,
                                      ),
                                  itemBuilder: (_, index) => _animalCard(
                                    section.value[index],
                                    wide: true,
                                  ),
                                )
                              else
                                SliverList.builder(
                                  itemCount: section.value.length,
                                  itemBuilder: (_, index) =>
                                      _animalCard(section.value[index]),
                                ),
                            ],
                          const SliverToBoxAdapter(child: SizedBox(height: 24)),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      ),
      bottomSheet: _selected == null
          ? null
          : _AnimalDetails(
              animal: _selected!,
              onClose: () => setState(() => _selected = null),
            ),
    );
  }

  Widget _animalCard(AnimalRecord animal, {bool wide = false}) {
    final key = Key('animal-${animal.id}');
    final name = _animalName(context, animal);
    // The one-line fact says more than "breed · cats", which is the same on
    // every row of a breed list.
    final fact = _animalFact(context, animal);
    final detail = widget.breeds != null && fact.isNotEmpty
        ? fact
        : '${_label(context, animal.kindRu)} · ${_label(context, animal.groupRu)}';
    final image = AtlasMedia(
      scope: 'animals',
      entityId: animal.id,
      compact: true,
      thumbnailSize: wide ? 96 : 52,
      preferFullAsset: wide,
    );
    void open() => setState(() => _selected = animal);
    if (!wide) {
      return Card(
        child: ListTile(
          key: key,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          leading: image,
          title: Text(name),
          subtitle: Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: const Icon(Icons.chevron_right),
          onTap: open,
        ),
      );
    }

    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: key,
        onTap: open,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              image,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreedPractice extends StatelessWidget {
  const _BreedPractice({required this.bundle, required this.breeds});

  final AssetBundle? bundle;
  final BreedAtlas breeds;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<AnimalRecord>>(
    future: loadAnimals(bundle ?? DefaultAssetBundle.of(context)),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Text(
            localText(
              context,
              'Не удалось загрузить породы.',
              'The breeds could not load.',
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      final animals = snapshot.data!
          .where((animal) => animal.groupRu == breeds.group)
          .toList();
      return FactPracticePage(
        scope: 'animals',
        facts: animalStudyFacts(animals),
        embedded: true,
      );
    },
  );
}

class _AnimalDetails extends StatelessWidget {
  const _AnimalDetails({required this.animal, required this.onClose});

  final AnimalRecord animal;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Material(
    elevation: 12,
    child: SafeArea(
      top: false,
      child: SingleChildScrollView(
        key: const Key('animal-details'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _animalName(context, animal),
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
              '${_label(context, animal.kindRu)} · ${_label(context, animal.groupRu)}',
            ),
            const SizedBox(height: 12),
            AtlasMedia(scope: 'animals', entityId: animal.id),
            const SizedBox(height: 12),
            Text(_animalFact(context, animal)),
            if (_animalHighlights(context, animal).isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                localText(
                  context,
                  'Интересные и известные факты',
                  'Interesting facts',
                ),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              for (final highlight in _animalHighlights(context, animal))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('• $highlight'),
                ),
            ],
            TextButton.icon(
              onPressed: () => _open(animal.sourceUrl),
              icon: const Icon(Icons.open_in_new),
              label: Text(
                localText(
                  context,
                  'Подробнее о животном',
                  'More about the animal',
                ),
              ),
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
