/// A small, source-linked atlas for unranked history and culture practice.
library;

import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'atlas_facts.dart';
import 'fact_practice_models.dart' show bornInEnglish, namedAfter;
import 'atlas_media.dart';
import 'chronology_timeline.dart';
import 'fact_practice.dart';
import 'quiz_theme.dart';
import 'russian_learning_text.dart';
import 'ui_text.dart';

const _knowledgeAsset = 'assets/quizipedia/knowledge_atlas.json';

String _required(Map<String, dynamic> row, String key) {
  final value = row[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('$key required');
  }
  return value;
}

List<Map<String, dynamic>> _rows(Object? value, String name) {
  if (value is! List) throw FormatException('$name list required');
  return value
      .map((item) {
        if (item is! Map) throw FormatException('$name row');
        return Map<String, dynamic>.from(item);
      })
      .toList(growable: false);
}

enum KnowledgeQuestionKind { date, order, creator, credit, notion }

class AtlasEvent {
  const AtlasEvent({
    required this.id,
    required this.year,
    required this.endYear,
    required this.approximate,
    required this.era,
    required this.titleRu,
    required this.titleEn,
    required this.whatRu,
    required this.whatEn,
    required this.whyRu,
    required this.whyEn,
    required this.consequencesRu,
    required this.consequencesEn,
    required this.sourceUrl,
    this.countryIds = const [],
  });
  final String id, era, titleRu, titleEn, whatRu, whatEn, whyRu, whyEn;
  final String consequencesRu, consequencesEn, sourceUrl;
  final int year;
  final int? endYear;
  final bool approximate;

  /// Reviewed ISO country codes for the modern-country event map. Empty means
  /// the atlas deliberately makes no geographic claim for this event.
  final List<String> countryIds;

  factory AtlasEvent.fromJson(Map<String, dynamic> row) {
    final year = row['year'];
    if (year is! int) throw const FormatException('event year');
    final end = row['end_year'];
    if (end != null && (end is! int || end < year)) {
      throw const FormatException('event end_year');
    }
    final source = _required(row, 'source_url');
    if (!source.startsWith('https://')) {
      throw const FormatException('event source');
    }
    final rawCountryIds = row['country_ids'];
    if (rawCountryIds != null &&
        (rawCountryIds is! List ||
            rawCountryIds.any((id) => id is! String || id.trim().isEmpty) ||
            rawCountryIds.toSet().length != rawCountryIds.length)) {
      throw const FormatException('event country_ids');
    }
    return AtlasEvent(
      id: _required(row, 'id'),
      year: year,
      endYear: end as int?,
      approximate: row['approximate'] == true,
      era: _required(row, 'era'),
      titleRu: _required(row, 'title_ru'),
      titleEn: _required(row, 'title_en'),
      whatRu: _required(row, 'what_ru'),
      whatEn: _required(row, 'what_en'),
      whyRu: _required(row, 'why_ru'),
      whyEn: _required(row, 'why_en'),
      consequencesRu: _required(row, 'consequences_ru'),
      consequencesEn: _required(row, 'consequences_en'),
      sourceUrl: source,
      countryIds: List.unmodifiable(
        rawCountryIds == null ? const <String>[] : rawCountryIds.cast<String>(),
      ),
    );
  }
}

class AtlasWork {
  const AtlasWork({
    this.approximate = false,
    this.endYear,
    required this.id,
    required this.type,
    required this.year,
    required this.titleRu,
    required this.titleEn,
    required this.creatorIds,
    required this.cast,
    required this.summaryRu,
    required this.summaryEn,
    required this.factRu,
    required this.factEn,
    required this.sourceUrl,
  });
  final String id,
      type,
      titleRu,
      titleEn,
      summaryRu,
      summaryEn,
      factRu,
      factEn,
      sourceUrl;
  final int year;
  final bool approximate;
  final int? endYear;
  final List<String> creatorIds;
  final List<AtlasCredit> cast;
  factory AtlasWork.fromJson(Map<String, dynamic> row) {
    final year = row['year'];
    final endYear = row['end_year'];
    if (endYear != null &&
        (endYear is! int || year is! int || endYear < year)) {
      throw const FormatException('work end_year');
    }
    final creatorIds = row['creator_ids'];
    if (year is! int ||
        creatorIds is! List ||
        creatorIds.any((v) => v is! String)) {
      throw const FormatException('work fields');
    }
    final source = _required(row, 'source_url');
    if (!source.startsWith('https://')) {
      throw const FormatException('work source');
    }
    final cast = <AtlasCredit>[];
    for (final item in (row['cast'] as List? ?? const [])) {
      if (item is! List ||
          item.length != 3 ||
          item.any((value) => value is! String)) {
        throw const FormatException('work cast');
      }
      cast.add(
        AtlasCredit(
          personId: item[0] as String,
          roleRu: item[1] as String,
          roleEn: item[2] as String,
        ),
      );
    }
    return AtlasWork(
      approximate: row['approximate'] == true,
      endYear: endYear as int?,
      id: _required(row, 'id'),
      type: _required(row, 'type'),
      year: year,
      titleRu: _required(row, 'title_ru'),
      titleEn: _required(row, 'title_en'),
      creatorIds: List.unmodifiable(creatorIds.cast<String>()),
      cast: List.unmodifiable(cast),
      summaryRu: _required(row, 'summary_ru'),
      summaryEn: _required(row, 'summary_en'),
      factRu: _required(row, 'fact_ru'),
      factEn: _required(row, 'fact_en'),
      sourceUrl: source,
    );
  }
}

class AtlasCredit {
  const AtlasCredit({
    required this.personId,
    required this.roleRu,
    required this.roleEn,
  });
  final String personId, roleRu, roleEn;
}

class AtlasPerson {
  const AtlasPerson({
    required this.id,
    required this.nameRu,
    required this.nameEn,
    required this.roles,
    required this.born,
    required this.bioRu,
    required this.bioEn,
    required this.sourceUrl,
    required this.creditWorkIds,
    this.factsRu = const [],
    this.factsEn = const [],
  });
  final List<String> factsRu, factsEn;
  final String id, nameRu, nameEn, born, bioRu, bioEn, sourceUrl;
  final List<String> roles, creditWorkIds;
  factory AtlasPerson.fromJson(Map<String, dynamic> row) {
    final roles = row['roles'];
    final credits = row['credit_work_ids'];
    if (roles is! List ||
        roles.isEmpty ||
        roles.any((value) => value is! String) ||
        credits is! List ||
        credits.isEmpty ||
        credits.any((value) => value is! String)) {
      throw const FormatException('person fields');
    }
    final source = _required(row, 'source_url');
    if (!source.startsWith('https://')) {
      throw const FormatException('person source');
    }
    return AtlasPerson(
      id: _required(row, 'id'),
      nameRu: _required(row, 'name_ru'),
      nameEn: _required(row, 'name_en'),
      roles: List.unmodifiable(roles.cast<String>()),
      born: _required(row, 'born'),
      bioRu: _required(row, 'bio_ru'),
      bioEn: _required(row, 'bio_en'),
      sourceUrl: source,
      creditWorkIds: List.unmodifiable(credits.cast<String>()),
      factsRu: atlasFacts(row, russian: true),
      factsEn: atlasFacts(row, russian: false),
    );
  }
}

/// A movement, genre, form or technique that ties several works together.
class AtlasNotion {
  const AtlasNotion({
    required this.id,
    required this.group,
    required this.titleRu,
    required this.titleEn,
    required this.whenRu,
    required this.whenEn,
    required this.summaryRu,
    required this.summaryEn,
    required this.signsRu,
    required this.signsEn,
    required this.factRu,
    required this.factEn,
    required this.sourceUrl,
    required this.workIds,
  });
  final String id, group, titleRu, titleEn, whenRu, whenEn;
  final String summaryRu, summaryEn, signsRu, signsEn, factRu, factEn;
  final String sourceUrl;
  final List<String> workIds;

  static const groups = [
    'movement',
    'technique',
    'architecture',
    'music_form',
    'music_genre',
    'literary',
    'cinema',
  ];

  factory AtlasNotion.fromJson(Map<String, dynamic> row) {
    final source = _required(row, 'source_url');
    final workIds = row['work_ids'];
    if (!source.startsWith('https://') ||
        !groups.contains(row['group']) ||
        workIds is! List ||
        workIds.any((value) => value is! String)) {
      throw const FormatException('notion fields');
    }
    return AtlasNotion(
      id: _required(row, 'id'),
      group: _required(row, 'group'),
      titleRu: _required(row, 'title_ru'),
      titleEn: _required(row, 'title_en'),
      whenRu: _required(row, 'when_ru'),
      whenEn: _required(row, 'when_en'),
      summaryRu: _required(row, 'summary_ru'),
      summaryEn: _required(row, 'summary_en'),
      signsRu: _required(row, 'signs_ru'),
      signsEn: _required(row, 'signs_en'),
      factRu: _required(row, 'fact_ru'),
      factEn: _required(row, 'fact_en'),
      sourceUrl: source,
      workIds: List.unmodifiable(workIds.cast<String>()),
    );
  }
}

class KnowledgeQuestion {
  const KnowledgeQuestion({
    required this.kind,
    required this.promptRu,
    required this.promptEn,
    required this.answer,
    required this.options,
    required this.explanationRu,
    required this.explanationEn,
    required this.sourceUrl,
    this.eventIds = const [],
    this.workId,
    this.personId,
    this.notionId,
  });
  final KnowledgeQuestionKind kind;
  final String promptRu,
      promptEn,
      answer,
      explanationRu,
      explanationEn,
      sourceUrl;
  final List<String> options;
  final List<String> eventIds;
  final String? workId, personId, notionId;
}

class KnowledgeAtlas {
  KnowledgeAtlas({
    required this.events,
    required this.works,
    required this.people,
    this.notions = const [],
  });
  final List<AtlasEvent> events;
  final List<AtlasWork> works;
  final List<AtlasPerson> people;
  final List<AtlasNotion> notions;

  late final Map<String, AtlasWork> worksById = {
    for (final work in works) work.id: work,
  };
  late final Map<String, AtlasPerson> peopleById = {
    for (final person in people) person.id: person,
  };

  /// The person's own works first, then the roles they played.
  Iterable<AtlasWork> worksOf(String personId) sync* {
    final all = peopleById[personId]!.creditWorkIds.map((id) => worksById[id]!);
    yield* all.where((work) => work.creatorIds.contains(personId));
    yield* all.where((work) => !work.creatorIds.contains(personId));
  }

  factory KnowledgeAtlas.fromJson(Map<String, dynamic> json) {
    if (json['schema_version'] != 'qm-knowledge-atlas/v1') {
      throw const FormatException('knowledge schema');
    }
    final events =
        _rows(json['events'], 'events').map(AtlasEvent.fromJson).toList()
          ..sort((a, b) => a.year.compareTo(b.year));
    final works = _rows(json['works'], 'works').map(AtlasWork.fromJson).toList()
      ..sort((a, b) => a.year.compareTo(b.year));
    final people =
        _rows(json['people'], 'people').map(AtlasPerson.fromJson).toList()
          ..sort((a, b) => a.nameEn.compareTo(b.nameEn));
    // Kept in the order of the file: each group runs from old to new.
    final notions = _rows(
      json['notions'] ?? const [],
      'notions',
    ).map(AtlasNotion.fromJson).toList();
    void unique(Iterable<String> ids, String label) {
      if (ids.toSet().length != ids.length) {
        throw FormatException('duplicate $label');
      }
    }

    unique(events.map((value) => value.id), 'event');
    unique(works.map((value) => value.id), 'work');
    unique(people.map((value) => value.id), 'person');
    unique(notions.map((value) => value.id), 'notion');
    final personIds = {for (final person in people) person.id: person};
    final workIds = {for (final work in works) work.id: work};
    if (!notions.every((n) => n.workIds.every(workIds.containsKey))) {
      throw const FormatException('notion work relation');
    }
    for (final work in works) {
      if (!work.creatorIds.every(personIds.containsKey) ||
          !work.cast.every(
            (credit) => personIds.containsKey(credit.personId),
          )) {
        throw const FormatException('work person relation');
      }
      final creditedPeople = [
        ...work.creatorIds,
        ...work.cast.map((credit) => credit.personId),
      ];
      if (!creditedPeople.every(
        (id) => personIds[id]!.creditWorkIds.contains(work.id),
      )) {
        throw const FormatException('missing reciprocal credit');
      }
    }
    for (final person in people) {
      if (!person.creditWorkIds.every(workIds.containsKey)) {
        throw const FormatException('person work relation');
      }
      if (!person.creditWorkIds.every((workId) {
        final work = workIds[workId]!;
        return work.creatorIds.contains(person.id) ||
            work.cast.any((credit) => credit.personId == person.id);
      })) {
        throw const FormatException('orphan person credit');
      }
    }
    return KnowledgeAtlas(
      events: List.unmodifiable(events),
      works: List.unmodifiable(works),
      people: List.unmodifiable(people),
      notions: List.unmodifiable(notions),
    );
  }

  List<KnowledgeQuestion> get questions {
    final result = <KnowledgeQuestion>[];
    final yearCounts = <int, int>{};
    for (final event in events) {
      yearCounts[event.year] = (yearCounts[event.year] ?? 0) + 1;
    }
    final distinctYearEvents = events
        .where((event) => yearCounts[event.year] == 1)
        .toList();
    for (final event in distinctYearEvents) {
      final answerDate = dateLabel(
        event.year,
        endYear: event.endYear,
        approximate: event.approximate,
      );
      // Nearby dates make the question about this event, not about millennia.
      final candidates =
          (events.toList()..sort(
                (a, b) => (a.year - event.year).abs().compareTo(
                  (b.year - event.year).abs(),
                ),
              ))
              .map(
                (other) => dateLabel(
                  other.year,
                  endYear: other.endYear,
                  approximate: other.approximate,
                ),
              )
              .where((label) => label != answerDate)
              .toSet()
              .toList();
      if (candidates.length >= 5) {
        result.add(
          KnowledgeQuestion(
            kind: KnowledgeQuestionKind.date,
            promptRu: event.approximate
                ? 'Примерно когда произошло событие «${event.titleRu}»?'
                : 'В каком году произошло событие «${event.titleRu}»?',
            promptEn: event.approximate
                ? 'About when did “${event.titleEn}” happen?'
                : 'When did “${event.titleEn}” happen?',
            answer: answerDate,
            options: [answerDate, ...candidates.take(5)],
            explanationRu: '${event.titleRu}: $answerDate. ${event.whatRu}',
            explanationEn: '${event.titleEn}: $answerDate. ${event.whatEn}',
            sourceUrl: event.sourceUrl,
            eventIds: [event.id],
          ),
        );
      }
    }
    for (var index = 5; index < events.length; index += 6) {
      final answer = events[index];
      final options = [
        answer,
        events[index - 1],
        events[index - 2],
        events[index - 3],
        events[index - 4],
        events[index - 5],
      ];
      if (options.map((event) => event.year).toSet().length != options.length) {
        continue;
      }
      result.add(
        KnowledgeQuestion(
          kind: KnowledgeQuestionKind.order,
          promptRu: 'Какое из этих событий произошло последним?',
          promptEn: 'Which of these events happened last?',
          answer: answer.titleEn,
          options: options.map((event) => event.titleEn).toList(),
          explanationRu: '${answer.titleRu} — ${dateLabel(answer.year)}.',
          explanationEn: '${answer.titleEn} — ${dateLabel(answer.year)}.',
          sourceUrl: answer.sourceUrl,
          eventIds: options.map((event) => event.id).toList(),
        ),
      );
    }
    final peopleById = {for (final person in people) person.id: person};
    final yearOf = {for (final work in works) work.id: work.year};
    final firstWork = {
      for (final person in people)
        if (person.creditWorkIds.isNotEmpty)
          person.id: person.creditWorkIds.map((id) => yearOf[id]!).reduce(min),
    };
    for (final work in works) {
      if (work.creatorIds.isEmpty) continue;
      final creator = peopleById[work.creatorIds.first]!;
      // Wrong answers share the craft and lived as close to the work as
      // possible; the title must not name its author.
      final peers =
          people
              .where((person) => !work.creatorIds.contains(person.id))
              .where((person) => person.roles.any(creator.roles.contains))
              .where((person) => person.creditWorkIds.isNotEmpty)
              .toList()
            ..sort(
              (a, b) => (firstWork[a.id]! - work.year).abs().compareTo(
                (firstWork[b.id]! - work.year).abs(),
              ),
            );
      final distractors =
          (peers.take(12).toList()..shuffle(Random(work.titleEn.hashCode)))
              .take(5)
              .map((person) => person.nameEn)
              .toList();
      if (distractors.length == 5 &&
          !namedAfter(creator.nameRu, work.titleRu) &&
          !namedAfter(creator.nameEn, work.titleEn)) {
        result.add(
          KnowledgeQuestion(
            kind: KnowledgeQuestionKind.creator,
            promptRu: const {'discovery', 'journey'}.contains(work.type)
                ? 'С чьим именем связано: ${_quotedRuWorkTitle(work.titleRu)}?'
                : 'Кто создал произведение ${_quotedRuWorkTitle(work.titleRu)}?',
            promptEn: work.type == 'journey'
                ? 'Whose journey is this: “${work.titleEn}”?'
                : 'Who created “${work.titleEn}”?',
            answer: creator.nameEn,
            options: [creator.nameEn, ...distractors],
            explanationRu:
                '${creator.nameRu} связан с произведением ${_quotedRuWorkTitle(work.titleRu)}.',
            explanationEn:
                '${creator.nameEn} is credited for “${work.titleEn}”.',
            sourceUrl: work.sourceUrl,
            workId: work.id,
            personId: creator.id,
          ),
        );
      }
      for (final credit in work.cast) {
        final actor = peopleById[credit.personId]!;
        final excluded = work.cast.map((item) => item.personId).toSet();
        final distractors = people
            .where((person) => !excluded.contains(person.id))
            .where((person) => person.roles.contains('actor'))
            .take(5)
            .map((person) => person.nameEn)
            .toList();
        if (distractors.length == 5) {
          result.add(
            KnowledgeQuestion(
              kind: KnowledgeQuestionKind.credit,
              promptRu:
                  'Кто сыграл роль «${credit.roleRu}» в ${_quotedRuWorkTitle(work.titleRu)}?',
              promptEn: 'Who played ${credit.roleEn} in “${work.titleEn}”?',
              answer: actor.nameEn,
              options: [actor.nameEn, ...distractors],
              explanationRu: '${actor.nameRu} сыграл(а) ${credit.roleRu}.',
              explanationEn: '${actor.nameEn} played ${credit.roleEn}.',
              sourceUrl: work.sourceUrl,
              workId: work.id,
              personId: actor.id,
            ),
          );
        }
      }
    }
    final workById = {for (final work in works) work.id: work};
    for (final notion in notions) {
      for (final id in notion.workIds) {
        final work = workById[id]!;
        final distractors =
            notions
                .where((other) => other.group == notion.group)
                .where((other) => !other.workIds.contains(id))
                .map((other) => other.titleEn)
                .toList()
              ..shuffle(Random('$id ${notion.id}'.hashCode));
        if (distractors.length < 5) continue;
        final (askRu, askEn) = switch (notion.group) {
          'movement' => ('К какому направлению относится', 'Which movement'),
          'technique' => ('Какой приём виден здесь:', 'Which technique'),
          'architecture' => ('Что видно в постройке', 'Which style or element'),
          'cinema' => ('К какому направлению относится', 'Which film movement'),
          _ => ('К какому жанру или форме относится', 'Which genre or form'),
        };
        result.add(
          KnowledgeQuestion(
            kind: KnowledgeQuestionKind.notion,
            promptRu: '$askRu ${_quotedRuWorkTitle(work.titleRu)}?',
            promptEn: '$askEn does “${work.titleEn}” show?',
            answer: notion.titleEn,
            options: [notion.titleEn, ...distractors.take(5)],
            explanationRu: '${notion.titleRu}. ${notion.signsRu}',
            explanationEn: '${notion.titleEn}. ${notion.signsEn}',
            sourceUrl: notion.sourceUrl,
            workId: id,
            notionId: notion.id,
          ),
        );
      }
    }
    return result
        .map(
          (question) => KnowledgeQuestion(
            kind: question.kind,
            promptRu: question.promptRu,
            promptEn: question.promptEn,
            answer: question.answer,
            options: (List<String>.from(question.options)
              ..shuffle(Random(question.promptEn.hashCode))),
            explanationRu: question.explanationRu,
            explanationEn: question.explanationEn,
            sourceUrl: question.sourceUrl,
            eventIds: question.eventIds,
            workId: question.workId,
            personId: question.personId,
            notionId: question.notionId,
          ),
        )
        .toList(growable: false);
  }
}

String dateLabel(int year, {int? endYear, bool approximate = false}) {
  final mark = approximate ? '≈ ' : '';
  String one(int value) => value < 0 ? '${-value} BCE' : '$value';
  // Both ends BCE: name the era once, "9600–8200 BCE".
  final start = year < 0 && (endYear ?? 0) < 0 ? '${-year}' : one(year);
  return '$mark$start${endYear == null ? '' : '–${one(endYear)}'}';
}

String dateLabelRu(int year, {int? endYear, bool approximate = false}) {
  final mark = approximate ? 'около ' : ''.tr;
  String one(int value) =>
      value < 0 ? '${-value} до н. э.' : uiText('{0}', [value]);
  final start = year < 0 && (endYear ?? 0) < 0 ? '${-year}' : one(year);
  return '$mark$start${endYear == null ? '' : '–${one(endYear)}'}';
}

String _quotedRuWorkTitle(String title) =>
    title.startsWith('«') && title.endsWith('»') ? title : '«$title»';

typedef HistoryEventMapBuilder = Widget Function(
  BuildContext context, {
  required Set<String> countryIds,
  required String? selectedCountryId,
  required ValueChanged<String?> onCountrySelected,
});

class KnowledgeAtlasPage extends StatefulWidget {
  const KnowledgeAtlasPage({
    super.key,
    required this.section,
    this.bundle,
    this.historyEventMapBuilder,
  });
  final String section;
  final AssetBundle? bundle;

  /// Provided by Quizipedia so this atlas never loads map geometry on the
  /// timeline route or imports the geography module back into this library.
  final HistoryEventMapBuilder? historyEventMapBuilder;
  @override
  State<KnowledgeAtlasPage> createState() => _KnowledgeAtlasPageState();
}

class _KnowledgeAtlasPageState extends State<KnowledgeAtlasPage> {
  late Future<KnowledgeAtlas> _future = _load();
  String? _era,
      _type,
      _role,
      _query,
      _selectedEvent,
      _selectedWork,
      _selectedPerson;
  String? _historyMapCountryId;
  bool _historyMap = false;
  List<KnowledgeQuestion>? _questions;
  int _questionIndex = 0;
  String? _answer;
  bool _checked = false;

  Future<KnowledgeAtlas> _load() async {
    final source = await (widget.bundle ?? rootBundle).loadString(
      _knowledgeAsset,
    );
    return KnowledgeAtlas.fromJson(
      Map<String, dynamic>.from(jsonDecode(source) as Map),
    );
  }

  bool get _ru => Localizations.localeOf(context).languageCode == 'ru';
  String _text(String en, String ru) => _ru ? russianLearningText(ru) : en.tr;
  String _eventName(AtlasEvent event) =>
      _ru ? russianLearningText(event.titleRu) : event.titleEn;
  String _workName(AtlasWork work) =>
      _ru ? russianLearningText(work.titleRu) : work.titleEn;
  String _notionName(AtlasNotion notion) =>
      _ru ? russianLearningText(notion.titleRu) : notion.titleEn;
  String _personName(AtlasPerson person) =>
      _ru ? russianLearningText(person.nameRu) : person.nameEn;

  @override
  Widget build(BuildContext context) => FutureBuilder<KnowledgeAtlas>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_title),
            actions: [
              FactPracticeAction(scope: _practiceScope, bundle: widget.bundle),
            ],
          ),
          body: Center(
            child: FilledButton.icon(
              onPressed: () => setState(() => _future = _load()),
              icon: const Icon(Icons.refresh),
              label: Text(_text('Retry', 'Повторить')),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_title),
            actions: [
              FactPracticeAction(scope: _practiceScope, bundle: widget.bundle),
            ],
          ),
          body: const Center(child: CircularProgressIndicator()),
        );
      }
      return Scaffold(
        appBar: AppBar(
          title: Text(_title),
          actions: [
            FactPracticeAction(scope: _practiceScope, bundle: widget.bundle),
          ],
        ),
        body: _build(snapshot.data!),
      );
    },
  );

  late bool _showNotions = widget.section == 'notions';
  String? _group;

  String get _practiceScope => switch (widget.section) {
    'history' || 'people' => widget.section,
    _ => _showNotions ? 'notions' : 'works',
  };

  String get _title => switch (widget.section) {
    'history' => _text('Human history', 'История человечества'),
    'people' => _text('Famous people', 'Знаменитые люди'),
    _ => _text('Culture atlas', 'Атлас культуры'),
  };

  Widget _build(KnowledgeAtlas atlas) => SafeArea(
    child: Column(
      children: [
        Expanded(
          child: switch (widget.section) {
            'history' => _history(atlas),
            'people' => _people(atlas),
            _ => _showNotions ? _notions(atlas) : _culture(atlas),
          },
        ),
      ],
    ),
  );

  Widget _history(KnowledgeAtlas atlas) {
    final eras = [
      'prehistory',
      'ancient',
      'medieval',
      'early_modern',
      'modern',
      'contemporary',
    ];
    final events = atlas.events
        .where((event) => _era == null || event.era == _era)
        .where(
          (event) => _match(
            '${event.titleRu} ${event.titleEn} ${event.era} ${_eraLabel(event.era)}',
            _query,
          ),
        )
        .toList();
    final selected = events
        .where((event) => event.id == _selectedEvent)
        .firstOrNull;
    final mappedEvents = events
        .where((event) => event.countryIds.isNotEmpty)
        .toList(growable: false);
    final mapCountryIds = mappedEvents
        .expand((event) => event.countryIds)
        .toSet();
    final selectedMapEvents = _historyMapCountryId == null
        ? mappedEvents
        : mappedEvents
              .where((event) => event.countryIds.contains(_historyMapCountryId))
              .toList(growable: false);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      children: [
        _quizButton(atlas, eventIds: events.map((event) => event.id).toSet()),
        _search(),
        // One scrolling row: four wrapped rows of chips filled a phone screen.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 6,
            children: [
              ChoiceChip(
                label: Text(_text('All eras', 'Все периоды')),
                selected: _era == null,
                onSelected: (_) => setState(() => _era = null),
              ),
              ...eras.map(
                (era) => ChoiceChip(
                  label: Text(_eraLabel(era)),
                  selected: _era == era,
                  onSelected: (_) => setState(() => _era = era),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SegmentedButton<bool>(
          key: const Key('history-view-toggle'),
          segments: [
            ButtonSegment(
              value: false,
              label: Text(_text('Timeline', 'Линия времени')),
              icon: const Icon(Icons.timeline),
            ),
            ButtonSegment(
              value: true,
              label: Text(_text('Event map', 'Карта событий')),
              icon: const Icon(Icons.map_outlined),
            ),
          ],
          selected: {_historyMap},
          onSelectionChanged: (selection) =>
              setState(() => _historyMap = selection.single),
        ),
        const SizedBox(height: 8),
        if (_historyMap)
          _historyMapView(
            atlas,
            events,
            mappedEvents,
            selectedMapEvents,
            mapCountryIds,
          )
        else ...[
          ChronologyTimeline(
            showEraFilters: false,
            showPractice: true,
            entries: events
                .map(
                  (event) => ChronologyEntry(
                    id: event.id,
                    year: event.year,
                    era: _eraLabel(event.era),
                    date: _date(
                      event.year,
                      endYear: event.endYear,
                      approximate: event.approximate,
                    ),
                    title: _eventName(event),
                  ),
                )
                .toList(),
            selectedId: selected?.id,
            onSelected: (id) => _showEvent(
              atlas,
              events.firstWhere((event) => event.id == id),
              events,
            ),
          ),
          const SizedBox(height: 8),
          ..._historyEventRows(atlas, events),
        ],
      ],
    );
  }

  /// Events in order, with each era named once above its own group.
  List<Widget> _historyEventRows(
    KnowledgeAtlas atlas,
    List<AtlasEvent> events,
  ) => [
    for (final (index, event) in events.indexed) ...[
      if (index == 0 || events[index - 1].era != event.era)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
          child: Text(
            _eraLabel(event.era),
            key: Key('knowledge-era-${event.era}'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
      Card(
        child: ListTile(
          key: Key('knowledge-event-${event.id}'),
          leading: AtlasMedia(
            scope: 'history',
            entityId: event.id,
            compact: true,
            placeholder: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(child: Icon(Icons.history_edu)),
            ),
          ),
          title: Text(_eventName(event)),
          subtitle: Text(
            _date(
              event.year,
              endYear: event.endYear,
              approximate: event.approximate,
            ),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _showEvent(atlas, event, events),
        ),
      ),
    ],
  ];

  Widget _historyMapView(
    KnowledgeAtlas atlas,
    List<AtlasEvent> events,
    List<AtlasEvent> mappedEvents,
    List<AtlasEvent> selectedMapEvents,
    Set<String> countryIds,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        _text(
          'Place of an event on a modern map',
          'Место события на современной карте',
        ),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      Text(
        _text(
          '${mappedEvents.length} of ${events.length} events have a reviewed location; the rest are available on the timeline.',
          '${mappedEvents.length} из ${events.length} событий имеют проверенную привязку; остальные доступны на линии времени.',
        ),
      ),
      Text(
        _text(
          'Modern country areas are only reference points, not historical borders.',
          'Современные границы стран показаны только как ориентир, а не как исторические границы.',
        ),
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 8),
      if (widget.historyEventMapBuilder != null)
        widget.historyEventMapBuilder!(
          context,
          countryIds: countryIds,
          selectedCountryId: _historyMapCountryId,
          onCountrySelected: (id) => setState(
            () => _historyMapCountryId = countryIds.contains(id) ? id : null,
          ),
        )
      else
        Text(_text('Map is unavailable.', 'Карта недоступна.')),
      const SizedBox(height: 8),
      if (_historyMapCountryId != null)
        TextButton.icon(
          key: const Key('history-map-clear-country'),
          onPressed: () => setState(() => _historyMapCountryId = null),
          icon: const Icon(Icons.clear),
          label: Text(_text('All mapped events', 'Все события на карте')),
        ),
      if (selectedMapEvents.isEmpty)
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            _text(
              'No reviewed events for this country.',
              'Для этой страны нет проверенных событий.',
            ),
          ),
        )
      else
        ..._historyEventRows(atlas, selectedMapEvents),
    ],
  );

  Widget _culture(KnowledgeAtlas atlas) {
    final types = [
      'art',
      'sculpture',
      'building',
      'book',
      'poem',
      'play',
      'music',
      'song',
      'opera',
      'ballet',
      'oratorio',
      'film',
      'discovery',
      'journey',
    ];
    final people = {for (final person in atlas.people) person.id: person};
    final works = atlas.works
        .where((work) => _type == null || work.type == _type)
        .where(
          (work) => _match(
            '${work.titleRu} ${work.titleEn} ${_typeLabel(work.type)} ${[...work.creatorIds, ...work.cast.map((c) => c.personId)].map((id) => people[id]!).map((p) => '${p.nameRu} ${p.nameEn}').join(' ')}',
            _query,
          ),
        )
        .toList();
    final selected =
        works.where((work) => work.id == _selectedWork).firstOrNull ??
        (works.isEmpty ? null : works.first);
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      children: [
        _notionSwitch(atlas),
        _quizButton(atlas, workIds: works.map((work) => work.id).toSet()),
        _search(),
        _chipRow([
          ChoiceChip(
            label: Text(_text('Everything', 'Всё')),
            selected: _type == null,
            onSelected: (_) => setState(() => _type = null),
          ),
          ...types.map(
            (type) => ChoiceChip(
              label: Text(_typeLabel(type)),
              selected: _type == type,
              onSelected: (_) => setState(() => _type = type),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        ChronologyTimeline(
          entries: works
              .map(
                (work) => ChronologyEntry(
                  id: work.id,
                  year: work.year,
                  date: _date(
                    work.year,
                    endYear: work.endYear,
                    approximate: work.approximate,
                  ),
                  title: _workName(work),
                ),
              )
              .toList(),
          selectedId: selected?.id,
          onSelected: (id) =>
              _showWork(atlas, works.firstWhere((work) => work.id == id)),
        ),
        ...works.map((work) => _workRow(atlas, work, people)),
      ],
    );
  }

  Widget _workRow(
    KnowledgeAtlas atlas,
    AtlasWork work,
    Map<String, AtlasPerson> people,
  ) => Card(
    child: ListTile(
      key: Key('knowledge-work-${work.id}'),
      leading: _workPicture(
        atlas,
        work,
        compact: true,
        last: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Icon(switch (work.type) {
              'film' => Icons.movie_outlined,
              'book' => Icons.menu_book_outlined,
              'play' => Icons.theater_comedy_outlined,
              'poem' => Icons.history_edu_outlined,
              'sculpture' => Icons.accessibility_new,
              'building' => Icons.account_balance_outlined,
              'art' => Icons.palette_outlined,
              'discovery' => Icons.lightbulb_outline,
              'journey' => Icons.sailing_outlined,
              _ => Icons.music_note_outlined,
            }),
          ),
        ),
      ),
      title: Text(_workName(work)),
      subtitle: Text(
        '${_date(work.year, endYear: work.endYear, approximate: work.approximate)} · ${work.creatorIds.isEmpty ? _typeLabel(work.type) : work.creatorIds.map((id) => _personName(people[id]!)).join(', ')}',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _showWork(atlas, work),
    ),
  );

  Widget _notionSwitch(KnowledgeAtlas atlas) => atlas.notions.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SegmentedButton<bool>(
            key: const Key('knowledge-notion-toggle'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                label: Text(_text('Works', 'Произведения')),
              ),
              ButtonSegment(
                value: true,
                label: Text(_text('Styles and genres', 'Стили и жанры')),
              ),
            ],
            selected: {_showNotions},
            onSelectionChanged: (value) =>
                setState(() => _showNotions = value.single),
          ),
        );

  Widget _notions(KnowledgeAtlas atlas) {
    final works = {for (final work in atlas.works) work.id: work};
    final notions = atlas.notions
        .where((notion) => _group == null || notion.group == _group)
        .where(
          (notion) => _match(
            '${notion.titleRu} ${notion.titleEn} ${notion.whenRu} '
            '${notion.whenEn} ${_groupLabel(notion.group)} '
            '${notion.workIds.map((id) => '${works[id]!.titleRu} ${works[id]!.titleEn}').join(' ')}',
            _query,
          ),
        )
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      children: [
        _notionSwitch(atlas),
        _quizButton(atlas, notionIds: notions.map((n) => n.id).toSet()),
        _search(),
        _chipRow([
          for (final group in <String?>[null, ...AtlasNotion.groups])
            ChoiceChip(
              key: Key('knowledge-group-${group ?? 'all'}'),
              label: Text(
                group == null ? _text('Everything', 'Всё') : _groupLabel(group),
              ),
              selected: _group == group,
              onSelected: (_) => setState(() => _group = group),
            ),
        ]),
        const SizedBox(height: 8),
        for (final (index, notion) in notions.indexed) ...[
          if (_group == null &&
              (index == 0 || notions[index - 1].group != notion.group))
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
              child: Text(
                _groupLabel(notion.group),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          Card(
            child: ListTile(
              key: Key('knowledge-notion-${notion.id}'),
              leading: _notionPicture(atlas, notion, compact: true),
              title: Text(_notionName(notion)),
              subtitle: Text(_ru ? notion.whenRu : notion.whenEn),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showNotion(atlas, notion),
            ),
          ),
        ],
      ],
    );
  }

  /// Its own picture, or the first work that shows it.
  /// Shows the first picture that exists: the subject's own one, then its
  /// stand-ins in order, each with a caption that says what it is.
  Widget _picture(
    List<({String scope, String id, String? caption})> choices, {
    required bool compact,
    Widget? last,
  }) => choices.reversed.fold<Widget?>(
    last,
    (next, choice) => AtlasMedia(
      scope: choice.scope,
      entityId: choice.id,
      compact: compact,
      caption: choice.caption,
      placeholder: next,
    ),
  )!;

  Widget _personPicture(
    KnowledgeAtlas atlas,
    AtlasPerson person, {
    required bool compact,
    Widget? last,
  }) => _picture(
    [
      (scope: 'people', id: person.id, caption: null),
      for (final work in atlas.worksOf(person.id).take(8))
        (scope: 'works', id: work.id, caption: _workName(work)),
    ],
    compact: compact,
    last: last,
  );

  Widget _workPicture(
    KnowledgeAtlas atlas,
    AtlasWork work, {
    required bool compact,
    Widget? last,
  }) => _picture(
    [
      (scope: 'works', id: work.id, caption: null),
      // Many covers are not free to use: show who made the work instead.
      for (final id in work.creatorIds)
        (scope: 'people', id: id, caption: _personName(atlas.peopleById[id]!)),
      for (final id in work.creatorIds)
        for (final other in atlas.worksOf(id).take(8))
          if (other.id != work.id)
            (scope: 'works', id: other.id, caption: _workName(other)),
    ],
    compact: compact,
    last: last,
  );

  Widget _notionPicture(
    KnowledgeAtlas atlas,
    AtlasNotion notion, {
    required bool compact,
  }) {
    final works = [for (final id in notion.workIds) atlas.worksById[id]!];
    return _picture([
      (scope: 'notions', id: notion.id, caption: null),
      for (final work in works)
        (scope: 'works', id: work.id, caption: _workName(work)),
      for (final work in works)
        for (final id in work.creatorIds)
          (
            scope: 'people',
            id: id,
            caption: _personName(atlas.peopleById[id]!),
          ),
    ], compact: compact);
  }

  Widget _notionCard(KnowledgeAtlas atlas, AtlasNotion notion) {
    final works = {for (final work in atlas.works) work.id: work};
    final people = {for (final person in atlas.people) person.id: person};
    final creators = {
      for (final id in notion.workIds) ...works[id]!.creatorIds,
    };
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_ru ? notion.whenRu : notion.whenEn} · ${_groupLabel(notion.group)}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            Text(
              _notionName(notion),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            DefaultAssetBundle(
              bundle: widget.bundle ?? rootBundle,
              child: _notionPicture(atlas, notion, compact: false),
            ),
            _labelled(
              _text('What it is', 'Что это'),
              _ru ? russianLearningText(notion.summaryRu) : notion.summaryEn,
            ),
            _labelled(
              _text('How to recognise it', 'Как узнать'),
              _ru ? russianLearningText(notion.signsRu) : notion.signsEn,
            ),
            _labelled(
              _text('Fact', 'Факт'),
              _ru ? russianLearningText(notion.factRu) : notion.factEn,
            ),
            if (notion.workIds.isNotEmpty) ...[
              Text(
                _text('Works', 'Произведения'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Wrap(
                spacing: 6,
                children: [
                  for (final id in notion.workIds)
                    ActionChip(
                      label: Text(_workName(works[id]!)),
                      onPressed: () => _showWork(atlas, works[id]!),
                    ),
                ],
              ),
            ],
            if (creators.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _text('People', 'Люди'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Wrap(
                spacing: 6,
                children: [
                  for (final id in creators) _personButton(atlas, people[id]!),
                ],
              ),
            ],
            _sourceButton(notion.sourceUrl),
          ],
        ),
      ),
    );
  }

  Widget _notionLinks(KnowledgeAtlas atlas, bool Function(String) has) {
    final notions = atlas.notions.where((n) => n.workIds.any(has)).toList();
    if (notions.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text(
          _text('Styles and genres', 'Стили и жанры'),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Wrap(
          spacing: 6,
          children: [
            for (final notion in notions)
              ActionChip(
                key: Key('knowledge-notion-link-${notion.id}'),
                label: Text(_notionName(notion)),
                onPressed: () => _showNotion(atlas, notion),
              ),
          ],
        ),
      ],
    );
  }

  void _showNotion(KnowledgeAtlas atlas, AtlasNotion notion) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _notionCard(atlas, notion),
          ),
        ),
      );

  // One scrolling row keeps the list itself on the first screen.
  Widget _chipRow(List<Widget> chips) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(spacing: 6, children: chips),
  );

  Widget _people(KnowledgeAtlas atlas) {
    final people = atlas.people
        .where((person) => _role == null || person.roles.contains(_role))
        .where(
          (person) => _match(
            '${person.nameRu} ${person.nameEn} ${person.roles.join(' ')} '
            '${person.roles.map(_roleLabel).join(' ')}',
            _query,
          ),
        )
        .toList();
    if (_ru) {
      String key(AtlasPerson p) => p.nameRu.replaceAll('ё', 'е');
      people.sort((a, b) => key(a).compareTo(key(b)));
    }
    final selected = people
        .where((person) => person.id == _selectedPerson)
        .firstOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      children: [
        _quizButton(
          atlas,
          personIds: people.map((person) => person.id).toSet(),
        ),
        _search(),
        _chipRow([
          for (final role in <String?>[
            null,
            'author',
            'artist',
            'scientist',
            'explorer',
            'composer',
            'musician',
            'sculptor',
            'architect',
            'director',
            'actor',
          ])
            ChoiceChip(
              key: Key('knowledge-role-${role ?? 'all'}'),
              label: Text(
                role == null ? _text('Everything', 'Всё') : _craftLabel(role),
              ),
              selected: _role == role,
              onSelected: (_) => setState(() => _role = role),
            ),
        ]),
        const SizedBox(height: 8),
        if (selected != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _personCard(atlas, selected),
            ),
          ),
        ...people.map(
          (person) => Card(
            child: ListTile(
              key: Key('knowledge-person-${person.id}'),
              leading: _personPicture(
                atlas,
                person,
                compact: true,
                last: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      _personName(person).characters.first.toUpperCase(),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
              ),
              title: Text(_personName(person)),
              subtitle: Text(
                '${_born(person)} · ${person.roles.map(_roleLabel).join(', ')}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showPerson(atlas, person),
            ),
          ),
        ),
      ],
    );
  }

  Widget _search() => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextField(
      key: const Key('knowledge-search'),
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search),
        hintText: _text(
          'Search names, works, periods',
          'Поиск имён, произведений, периодов',
        ),
        border: const OutlineInputBorder(),
      ),
      onChanged: (value) => setState(() => _query = value),
    ),
  );

  List<KnowledgeQuestion> _scopedQuestions(
    KnowledgeAtlas atlas, {
    Set<String>? eventIds,
    Set<String>? workIds,
    Set<String>? personIds,
    Set<String>? notionIds,
  }) => (_questions ??= atlas.questions)
      .where((question) {
        if (eventIds != null) {
          return question.eventIds.isNotEmpty &&
              question.eventIds.every(eventIds.contains);
        }
        if (workIds != null) return workIds.contains(question.workId);
        if (personIds != null) return personIds.contains(question.personId);
        if (notionIds != null) return notionIds.contains(question.notionId);
        return false;
      })
      .toList(growable: false);

  Widget _quizButton(
    KnowledgeAtlas atlas, {
    Set<String>? eventIds,
    Set<String>? workIds,
    Set<String>? personIds,
    Set<String>? notionIds,
  }) {
    final questions = _scopedQuestions(
      atlas,
      eventIds: eventIds,
      workIds: workIds,
      personIds: personIds,
      notionIds: notionIds,
    );
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: FilledButton.icon(
          key: const Key('knowledge-train'),
          onPressed: questions.isEmpty
              ? null
              : () => _showQuiz(atlas, questions),
          icon: const Icon(Icons.school_outlined),
          label: Text(
            questions.isEmpty
                ? _text(
                    'No practice for this selection',
                    'Для этого выбора нет тренировки',
                  )
                : _text('Train connections', 'Тренировать связи'),
          ),
        ),
      ),
    );
  }

  Widget _eventCard(
    KnowledgeAtlas atlas,
    AtlasEvent event,
    List<AtlasEvent> visible,
    ValueChanged<AtlasEvent> onSelectEvent,
  ) {
    final index = visible.indexOf(event);
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${_date(event.year, endYear: event.endYear, approximate: event.approximate)} · ${_eraLabel(event.era)}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                IconButton(
                  tooltip: _text('Previous event', 'Предыдущее событие'),
                  onPressed: index > 0
                      ? () => onSelectEvent(visible[index - 1])
                      : null,
                  icon: const BackGlyph(),
                ),
                IconButton(
                  tooltip: _text('Next event', 'Следующее событие'),
                  onPressed: index + 1 < visible.length
                      ? () => onSelectEvent(visible[index + 1])
                      : null,
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
            Text(
              _eventName(event),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            DefaultAssetBundle(
              bundle: widget.bundle ?? rootBundle,
              child: AtlasMedia(
                scope: 'history',
                entityId: event.id,
                hideWhenMissing: true,
              ),
            ),
            const SizedBox(height: 10),
            _labelled(
              _text('What happened', 'Что произошло'),
              _ru ? russianLearningText(event.whatRu) : event.whatEn,
            ),
            _labelled(
              _text('Why it matters', 'Почему это важно'),
              _ru ? russianLearningText(event.whyRu) : event.whyEn,
            ),
            _labelled(
              _text('What changed next', 'Что изменилось дальше'),
              _ru
                  ? russianLearningText(event.consequencesRu)
                  : event.consequencesEn,
            ),
            _sourceButton(event.sourceUrl),
          ],
        ),
      ),
    );
  }

  Widget _workCard(KnowledgeAtlas atlas, AtlasWork work) {
    final people = {for (final person in atlas.people) person.id: person};
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_date(work.year, endYear: work.endYear, approximate: work.approximate)} · ${_typeLabel(work.type)}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            Text(
              _workName(work),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            DefaultAssetBundle(
              bundle: widget.bundle ?? rootBundle,
              child: _workPicture(atlas, work, compact: false),
            ),
            _labelled(
              _text('Briefly', 'Кратко'),
              _ru ? russianLearningText(work.summaryRu) : work.summaryEn,
            ),
            _labelled(
              _text('Fact', 'Факт'),
              _ru ? russianLearningText(work.factRu) : work.factEn,
            ),
            if (work.creatorIds.isNotEmpty)
              Text(
                _text('Creator', 'Создатель'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            Wrap(
              spacing: 6,
              children: work.creatorIds
                  .map((id) => _personButton(atlas, people[id]!))
                  .toList(),
            ),
            if (work.cast.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _text('Cast and roles', 'Участники и роли'),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              ...work.cast.map(
                (credit) => TextButton(
                  onPressed: () => _showPerson(atlas, people[credit.personId]!),
                  child: Text(
                    '${_personName(people[credit.personId]!)} — ${_ru ? russianLearningText(credit.roleRu) : credit.roleEn}',
                  ),
                ),
              ),
            ],
            _notionLinks(atlas, (id) => id == work.id),
            _sourceButton(work.sourceUrl),
          ],
        ),
      ),
    );
  }

  Widget _personCard(KnowledgeAtlas atlas, AtlasPerson person) {
    final works = {for (final work in atlas.works) work.id: work};
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _personPicture(atlas, person, compact: false),
            Text(
              _personName(person),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              '${_born(person)} · ${person.roles.map(_roleLabel).join(', ')}',
            ),
            const SizedBox(height: 8),
            Text(_ru ? russianLearningText(person.bioRu) : person.bioEn),
            if (person.factsRu.isNotEmpty) ...[
              const SizedBox(height: 8),
              AtlasFactList(_ru ? person.factsRu : person.factsEn),
            ],
            const SizedBox(height: 8),
            Text(
              _text('Works and participation', 'Произведения и участие'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Wrap(
              spacing: 6,
              children: person.creditWorkIds
                  .map(
                    (id) => ActionChip(
                      label: Text(_workName(works[id]!)),
                      onPressed: () => _showWork(atlas, works[id]!),
                    ),
                  )
                  .toList(),
            ),
            _notionLinks(atlas, person.creditWorkIds.contains),
            _sourceButton(person.sourceUrl),
          ],
        ),
      ),
    );
  }

  Widget _personButton(KnowledgeAtlas atlas, AtlasPerson person) => ActionChip(
    label: Text(_personName(person)),
    onPressed: () => _showPerson(atlas, person),
  );

  void _showEvent(
    KnowledgeAtlas atlas,
    AtlasEvent event,
    List<AtlasEvent> visible,
  ) {
    // A modal builder is re-run when MediaQuery changes. Keep this outside
    // it so resizing the viewport preserves the event being read.
    var current = event;
    // The strip marks and centres the event being read, not a stale one.
    if (_selectedEvent != event.id) setState(() => _selectedEvent = event.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _eventCard(atlas, current, visible, (next) {
                setSheetState(() => current = next);
                setState(() => _selectedEvent = next.id);
              }),
            ),
          ),
        );
      },
    );
  }

  void _showWork(KnowledgeAtlas atlas, AtlasWork work) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _workCard(atlas, work),
          ),
        ),
      );

  void _showPerson(KnowledgeAtlas atlas, AtlasPerson person) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _personCard(atlas, person),
          ),
        ),
      );
  Widget _labelled(String heading, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: Theme.of(context).textTheme.titleSmall),
        Text(body),
      ],
    ),
  );
  Widget _sourceButton(String source) => TextButton.icon(
    onPressed: () =>
        launchUrl(Uri.parse(source), mode: LaunchMode.externalApplication),
    icon: const Icon(Icons.open_in_new, size: 16),
    label: Text(_text('Source', 'Источник')),
  );
  bool _match(String value, String? query) =>
      query == null ||
      query.trim().isEmpty ||
      value.toLowerCase().contains(query.toLowerCase());

  String _date(int year, {int? endYear, bool approximate = false}) => _ru
      ? dateLabelRu(year, endYear: endYear, approximate: approximate)
      : dateLabel(
          year,
          endYear: endYear,
          approximate: approximate,
        ).replaceAll('BCE', 'BCE'.tr);

  void _showQuiz(KnowledgeAtlas atlas, List<KnowledgeQuestion> questions) {
    if (questions.isEmpty) return;
    setState(() {
      _questionIndex = 0;
      _answer = null;
      _checked = false;
    });
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          final question = questions[_questionIndex % questions.length];
          final correct = _answer == question.answer;
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.sizeOf(context).height * .9,
              child: Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 64, 20, 20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _text('Unranked practice', 'Тренировка без рейтинга'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _ru
                              ? russianLearningText(question.promptRu)
                              : question.promptEn,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 12),
                        ...question.options.indexed.map(
                          (option) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _quizOption(
                              atlas,
                              question,
                              option.$2,
                              option.$1,
                              () => setModalState(() => _answer = option.$2),
                            ),
                          ),
                        ),
                        FilledButton(
                          key: const Key('knowledge-check'),
                          onPressed: _answer == null || _checked
                              ? null
                              : () => setModalState(() => _checked = true),
                          child: Text(_text('Check', 'Проверить')),
                        ),
                        if (_checked) ...[
                          const SizedBox(height: 10),
                          Text(
                            correct
                                ? _text('Correct!', 'Верно!')
                                : '${_text('Correct answer:', 'Правильный ответ:')} ${_quizValue(atlas, question.answer)}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            _ru
                                ? _quizValue(
                                    atlas,
                                    russianLearningText(question.explanationRu),
                                  )
                                : question.explanationEn,
                          ),
                          _sourceButton(question.sourceUrl),
                          FilledButton.tonal(
                            key: const Key('knowledge-next'),
                            onPressed: () => setModalState(() {
                              _questionIndex++;
                              _answer = null;
                              _checked = false;
                            }),
                            child: Text(
                              _text('Next question', 'Следующий вопрос'),
                            ),
                          ),
                          _choiceExplanations(atlas, question),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Tooltip(
                      message: _text('Close training', 'Закрыть тренировку'),
                      child: IconButton(
                        key: const Key('knowledge-close-training'),
                        tooltip: _text('Close training', 'Закрыть тренировку'),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _quizOption(
    KnowledgeAtlas atlas,
    KnowledgeQuestion question,
    String option,
    int index,
    VoidCallback onSelect,
  ) {
    final colors = Theme.of(context).colorScheme;
    final correct = option == question.answer;
    final selected = option == _answer;
    final wrongChoice = _checked && selected && !correct;
    final label = !_checked
        ? null
        : correct
        ? _text('Correct answer.', 'Правильный ответ.')
        : wrongChoice
        ? _text('Your choice was incorrect.', 'Ваш выбор неверный.')
        : null;
    return OutlinedButton(
      key: Key('knowledge-option-$index'),
      onPressed: _checked ? null : onSelect,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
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
          Expanded(child: Text(_quizValue(atlas, option))),
          if (label != null) ...[
            const SizedBox(width: 8),
            Flexible(child: Text(label, textAlign: TextAlign.end)),
          ],
        ],
      ),
    );
  }

  Widget _choiceExplanations(
    KnowledgeAtlas atlas,
    KnowledgeQuestion question,
  ) => ExpansionTile(
    key: const Key('knowledge-choice-explanations'),
    title: Text(_text('About every option', 'О каждом варианте')),
    children: [
      for (final option in question.options.indexed)
        _choiceExplanation(atlas, question, option.$2, option.$1),
    ],
  );

  Widget _choiceExplanation(
    KnowledgeAtlas atlas,
    KnowledgeQuestion question,
    String option,
    int index,
  ) {
    if (question.kind == KnowledgeQuestionKind.notion) {
      final notion = atlas.notions.firstWhere((n) => n.titleEn == option);
      return ListTile(
        key: Key('knowledge-choice-explanation-$index'),
        title: Text(_notionName(notion)),
        subtitle: Text(
          _ru ? russianLearningText(notion.summaryRu) : notion.summaryEn,
        ),
      );
    }
    final eventQuestion =
        question.kind == KnowledgeQuestionKind.date ||
        question.kind == KnowledgeQuestionKind.order;
    final events = eventQuestion
        ? atlas.events
              .where(
                (event) => question.kind == KnowledgeQuestionKind.date
                    ? dateLabel(
                            event.year,
                            endYear: event.endYear,
                            approximate: event.approximate,
                          ) ==
                          option
                    : event.titleEn == option,
              )
              .toList()
        : const <AtlasEvent>[];
    final people = eventQuestion
        ? const <AtlasPerson>[]
        : atlas.people.where((person) => person.nameEn == option).toList();
    final detail = eventQuestion
        ? events
              .map(
                (event) =>
                    '${_eventName(event)}: ${_ru ? event.whatRu : event.whatEn}',
              )
              .join('\n')
        : people
              .map(
                (person) =>
                    '${_personName(person)} · ${person.roles.map(_roleLabel).join(', ')}\n${_ru ? person.bioRu : person.bioEn}',
              )
              .join('\n');
    final sources =
        (eventQuestion
                ? events.map((event) => event.sourceUrl)
                : people.map((person) => person.sourceUrl))
            .toSet()
            .join(' · ');
    return ListTile(
      key: Key('knowledge-choice-explanation-$index'),
      title: Text(_quizValue(atlas, option)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_ru ? russianLearningText(detail) : detail),
          const SizedBox(height: 4),
          Text('${_text('Source', 'Источник')}: $sources'),
        ],
      ),
    );
  }

  String _eraLabel(String era) => switch (era) {
    'prehistory' => _text('Prehistory', 'Доисторический период'),
    'ancient' => _text('Ancient world', 'Древний мир'),
    'medieval' => _text('Middle Ages', 'Средние века'),
    'early_modern' => _text('Early modern', 'Раннее Новое время'),
    'modern' => _text('Modern world', 'Новое время'),
    _ => _text('Contemporary', 'Новейшее время'),
  };
  String _typeLabel(String type) => switch (type) {
    'film' => _text('Films', 'Фильмы'),
    'book' => _text('Books', 'Книги'),
    'opera' => _text('Opera', 'Опера'),
    'oratorio' => _text('Oratorio', 'Оратория'),
    'ballet' => _text('Ballet', 'Балет'),
    'play' => _text('Plays', 'Пьесы'),
    'art' => _text('Paintings', 'Живопись'),
    'sculpture' => _text('Sculpture', 'Скульптура'),
    'building' => _text('Architecture', 'Архитектура'),
    'poem' => _text('Poetry', 'Поэзия'),
    'song' => _text('Songs', 'Песни'),
    'discovery' => _text('Discoveries', 'Открытия'),
    'journey' => _text('Journeys', 'Путешествия'),
    _ => _text('Music', 'Музыка'),
  };
  String _groupLabel(String group) => switch (group) {
    'movement' => _text('Art movements', 'Направления в искусстве'),
    'technique' => _text('Techniques', 'Техники и приёмы'),
    'architecture' => _text('Architecture', 'Архитектура'),
    'music_form' => _text('Musical forms', 'Музыкальные формы'),
    'music_genre' => _text('Popular music', 'Популярная музыка'),
    'literary' => _text('Literature and theatre', 'Литература и театр'),
    _ => _text('Cinema', 'Кино'),
  };
  String _born(AtlasPerson person) =>
      _ru ? person.born : bornInEnglish(person.born);
  String _craftLabel(String role) => switch (role) {
    'actor' => _text('Actors', 'Актёры'),
    'director' => _text('Directors', 'Режиссёры'),
    'composer' => _text('Composers', 'Композиторы'),
    'artist' => _text('Artists', 'Художники'),
    'musician' => _text('Musicians', 'Музыканты'),
    'sculptor' => _text('Sculptors', 'Скульпторы'),
    'architect' => _text('Architects', 'Архитекторы'),
    'scientist' => _text('Scientists', 'Учёные'),
    'explorer' => _text('Explorers', 'Путешественники'),
    _ => _text('Writers', 'Писатели'),
  };
  String _roleLabel(String role) => switch (role) {
    'actor' => _text('actor', 'актёр'),
    'director' => _text('director', 'режиссёр'),
    'composer' => _text('composer', 'композитор'),
    'artist' => _text('artist', 'художник'),
    'musician' => _text('musician', 'музыкант'),
    'sculptor' => _text('sculptor', 'скульптор'),
    'architect' => _text('architect', 'архитектор'),
    'scientist' => _text('scientist', 'учёный'),
    'explorer' => _text('explorer', 'путешественник'),
    _ => _text('author', 'автор'),
  };

  String _quizValue(KnowledgeAtlas atlas, String value) {
    if (!_ru) return value;
    for (final person in atlas.people) {
      if (person.nameEn == value) return person.nameRu;
    }
    for (final event in atlas.events) {
      if (event.titleEn == value) return event.titleRu;
    }
    for (final notion in atlas.notions) {
      if (notion.titleEn == value) return notion.titleRu;
    }
    return value
        .replaceAll('BCE', 'до н. э.')
        .replaceAll('до н. э..', 'до н. э.')
        .replaceFirst('≈ ', 'около ');
  }
}

extension _FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
