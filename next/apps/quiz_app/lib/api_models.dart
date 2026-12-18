part of 'main.dart';

enum AnswerKind { singleChoice, multipleChoice, normalizedText }

enum DifficultyBand { easy, medium, hard, nightmare }

extension DifficultyBandWire on DifficultyBand {
  String get wireName => switch (this) {
    DifficultyBand.easy => 'easy',
    DifficultyBand.medium => 'medium',
    DifficultyBand.hard => 'hard',
    DifficultyBand.nightmare => 'nightmare',
  };

  int get minLevel => switch (this) {
    DifficultyBand.easy => 1,
    DifficultyBand.medium => 4,
    DifficultyBand.hard => 7,
    DifficultyBand.nightmare => 9,
  };

  int get maxLevel => switch (this) {
    DifficultyBand.easy => 3,
    DifficultyBand.medium => 6,
    DifficultyBand.hard => 8,
    DifficultyBand.nightmare => 10,
  };
}

DifficultyBand? difficultyBandFromWire(String? value) {
  for (final band in DifficultyBand.values) {
    if (band.wireName == value) return band;
  }
  return null;
}

sealed class StagedAnswer {
  const StagedAnswer();

  factory StagedAnswer.fromInput(AnswerKind kind, Object value) => switch ((
    kind,
    value,
  )) {
    (AnswerKind.singleChoice, String id) => SingleChoiceAnswer(id),
    (AnswerKind.multipleChoice, Set<String> ids) => MultipleChoiceAnswer(ids),
    (AnswerKind.normalizedText, String text) => NormalizedTextAnswer(text),
    _ => throw const FormatException('staged answer'),
  };

  Map<String, Object> toJson();
}

class SingleChoiceAnswer extends StagedAnswer {
  const SingleChoiceAnswer(this.optionId);
  final String optionId;

  @override
  Map<String, Object> toJson() => {'option_id': optionId};
}

class MultipleChoiceAnswer extends StagedAnswer {
  MultipleChoiceAnswer(Set<String> optionIds)
    : optionIds = (optionIds.toList()..sort());
  final List<String> optionIds;

  @override
  Map<String, Object> toJson() => {'option_ids': optionIds};
}

class NormalizedTextAnswer extends StagedAnswer {
  const NormalizedTextAnswer(this.text);
  final String text;

  @override
  Map<String, Object> toJson() => {'text': text};
}

class Revision {
  const Revision(this.number, this.sha256);
  final int number;
  final String sha256;
  factory Revision.fromJson(Map<String, dynamic> json) {
    _closed(json, {'number', 'sha256'});
    if (json['number'] is! int ||
        (json['number'] as int) < 1 ||
        json['sha256'] is! String ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(json['sha256'] as String)) {
      throw const FormatException('revision');
    }
    return Revision(json['number'] as int, json['sha256'] as String);
  }
}

class PublicOption {
  const PublicOption({required this.id, required this.text});
  final String id;
  final String text;
  factory PublicOption.fromJson(Map<String, dynamic> json) {
    _closed(json, {'option_id', 'text', 'media'});
    if (json['option_id'] is! String ||
        !_validId(json['option_id'] as String) ||
        json['text'] is! String ||
        (json['text'] as String).isEmpty) {
      throw const FormatException('option');
    }
    if (json['media'] != null) Media.fromJson(_map(json['media']));
    return PublicOption(
      id: json['option_id'] as String,
      text: json['text'] as String,
    );
  }
}

class Source {
  const Source();
  factory Source.fromJson(Map<String, dynamic> json) {
    _closed(json, {'uri', 'title'});
    if (json['uri'] is! String ||
        (json['uri'] as String).isEmpty ||
        (json['title'] != null && json['title'] is! String)) {
      throw const FormatException('source');
    }
    return const Source();
  }
}

class Media {
  const Media({required this.uri, this.kind, this.alt});
  final String uri;
  final String? kind;
  final String? alt;
  factory Media.fromJson(Map<String, dynamic> json) {
    _closed(json, {'uri', 'kind', 'alt'});
    if (json['uri'] is! String ||
        (json['uri'] as String).isEmpty ||
        (json['kind'] != null && json['kind'] is! String) ||
        (json['alt'] != null && json['alt'] is! String)) {
      throw const FormatException('media');
    }
    return Media(
      uri: json['uri'] as String,
      kind: json['kind'] as String?,
      alt: json['alt'] as String?,
    );
  }
}

// Older published rounds can still carry the original label. Preserve grading IDs.
String _currentQuizText(String quiz, String text) {
  // Older published revisions still credit the lyricist incorrectly.
  if (quiz == 'prep-history-events') {
    if (text ==
        'В каком году произошло событие «Санто-Доминго переносится на западный берег» в «Колониальный город Санто-Доминго»?')
      return 'В каком году Николас де Овандо перенёс Санто-Доминго на западный берег реки Осама?';
    if (text ==
        'В каком году произошло событие «Сан-Сальвадор в Сьюдад-Вьехе» в «Сьюдад-Вьеха»?')
      return 'В каком году испанцы повторно основали Сан-Сальвадор в долине Ла-Бермуда, на месте нынешней Сьюдад-Вьехи?';
    if (text ==
        'В каком году произошло событие «У бухты Синт-Анна возникает Виллемстад» в «Виллемстад, бухта Синт-Анна»?')
      return 'В каком году голландцы заняли Кюрасао и выбрали бухту Синт-Анна для будущего Виллемстада?';
    if (text ==
        'Во время испанского завоевания здесь был основан Сан-Сальвадор. Поселение оставили через 17 лет; остатки площади и зданий сохранились как археологический памятник. Источник для проверки: https://whc.unesco.org/en/tentativelists/209/')
      return 'В 1528 году началась история второго поселения Сан-Сальвадор в долине Ла-Бермуда. Источник для проверки: https://whc.unesco.org/en/tentativelists/209/';
    if (text ==
        'На восточном берегу бухты голландцы начали строить форт Амстердам. Вокруг гавани постепенно вырос город с торговыми кварталами по обе стороны воды. Источник для проверки: https://whc.unesco.org/en/list/819/')
      return 'Отсчёт истории Виллемстада ведут от захвата острова голландцами в 1634 году. Источник для проверки: https://whc.unesco.org/en/list/819/';
  }
  if (quiz == 'phobias-animals') {
    return text.replaceAll('человек with ', 'человек с ');
  }
  if (quiz == 'prep-compositions') {
    if (text ==
        'Кто написал единственный Фортепианный концерт ля минор, Op. 16, впервые исполненный композитором-солистом в 1869 году?')
      return 'Кто написал Фортепианный концерт ля минор, Op. 16, на премьере которого в Копенгагене солировал Эдмунд Нойперт?';
    if (text ==
        'Кто написал Сонату для фортепиано № 14 до-диез минор, Op. 27 № 2, которую издатель позднее назвал «Лунной»?')
      return 'Кто написал Сонату для фортепиано № 14 до-диез минор, Op. 27 № 2, которую позднее прозвали «Лунной»?';
  }
  if (quiz == 'prep-musicals') {
    if (text ==
        'Кто написал музыку к «Параду» (Parade), либретто и тексты которого создал Альфред Ури?')
      return 'Кто написал музыку и слова песен к мюзиклу «Парад» (Parade) на либретто Альфреда Ури?';
    if (text ==
        'Музыку Parade написал Джейсон Роберт Браун, а Альфред Ури — книгу и тексты. Ури важен для авторства спектакля, однако в вопросе спрашивается именно музыка.')
      return 'Джейсон Роберт Браун написал и музыку, и тексты песен. Альфред Ури подготовил либретто по материалам дела Лео Франка, управляющего карандашной фабрикой в Атланте.';
    if (text ==
        'Кто написал музыку к «Свету на площади» (The Light in the Piazza), для которого Крейг Лукас создал книгу и тексты?')
      return 'Кто написал музыку и тексты песен мюзикла «Свет на площади» (The Light in the Piazza)?';
    if (text ==
        'Адам Геттель — композитор The Light in the Piazza, а Крейг Лукас написал книгу и тексты. Роджерс — автор классического бродвейского поколения, но это не его произведение.')
      return 'Адам Геттель сочинил музыку и написал слова песен. Крейг Лукас создал либретто по повести Элизабет Спенсер. Именно она придумала историю Клары и Фабрицио, влюбившихся друг в друга во время итальянского путешествия.';
  }
  if (quiz.startsWith('prep-capitals-')) {
    return text.replaceAll('Малабо', 'Сьюдад-де-ла-Пас');
  }
  if (quiz == 'cats-behavior-and-psychology') {
    return text
        .replaceAll('Исключительно людям', 'Преимущественно людям')
        .replaceAll(
          'исключительно для общения с людьми',
          'прежде всего для общения с людьми',
        );
  }
  return text;
}

class PublicQuestion {
  const PublicQuestion({
    required this.quizId,
    required this.id,
    required this.revision,
    required this.stem,
    required this.options,
    required this.kind,
    this.difficulty,
    this.difficultyLevel,
    this.contextTagIds = const [],
    this.media = const [],
  });
  final String quizId;
  final String id;
  final Revision revision;
  final String stem;
  final List<PublicOption> options;
  final AnswerKind kind;
  final DifficultyBand? difficulty;
  final int? difficultyLevel;
  final List<String> contextTagIds;
  final List<Media> media;
  factory PublicQuestion.fromJson(Map<String, dynamic> json) {
    _closed(json, {
      'quiz_id',
      'question_id',
      'revision',
      'stem',
      'options',
      'difficulty',
      'difficulty_level',
      'context_tag_ids',
      'source',
      'media',
      'answer_kind',
    });
    final options = json['options'];
    final kind = switch (json['answer_kind']) {
      'single_choice' => AnswerKind.singleChoice,
      'multiple_choice' => AnswerKind.multipleChoice,
      'normalized_text' => AnswerKind.normalizedText,
      _ => throw const FormatException('answer_kind'),
    };
    final difficultyWire = json['difficulty'];
    final difficulty = difficultyWire == 'unknown'
        ? null
        : difficultyWire is String
        ? difficultyBandFromWire(difficultyWire)
        : null;
    final difficultyLevel = json['difficulty_level'];
    final contextTagIds = json['context_tag_ids'];
    if (json['quiz_id'] is! String ||
        !_validId(json['quiz_id'] as String) ||
        json['question_id'] is! String ||
        !_validId(json['question_id'] as String) ||
        json['stem'] is! String ||
        (json['stem'] as String).isEmpty ||
        (difficultyWire != 'unknown' && difficulty == null) ||
        (json.containsKey('difficulty_level') &&
            (difficultyLevel is! int ||
                difficultyLevel < 1 ||
                difficultyLevel > 10 ||
                difficulty == null ||
                difficultyLevel < difficulty.minLevel ||
                difficultyLevel > difficulty.maxLevel)) ||
        (json.containsKey('context_tag_ids') &&
            (contextTagIds is! List ||
                contextTagIds.any(
                  (id) => id is! String || !_validContextTagId(id),
                ) ||
                contextTagIds.toSet().length != contextTagIds.length)) ||
        options is! List ||
        options.length < 4 ||
        options.length > 6) {
      throw const FormatException('public question');
    }
    final media = json['media'];
    if (media != null && media is! List) throw const FormatException('media');
    Source.fromJson(_map(json['source']));
    final List<Media> parsedMedia = media == null
        ? const <Media>[]
        : List<Media>.unmodifiable(
            (media as List).map<Media>((item) => Media.fromJson(_map(item))),
          );
    final parsedOptions = options
        .map((e) {
          final o = PublicOption.fromJson(_map(e));
          return PublicOption(
            id: o.id,
            text: _currentQuizText(json['quiz_id'] as String, o.text),
          );
        })
        .toList(growable: false);
    if (parsedOptions.map((option) => option.id).toSet().length !=
        parsedOptions.length) {
      throw const FormatException('duplicate option');
    }
    return PublicQuestion(
      quizId: json['quiz_id'] as String,
      id: json['question_id'] as String,
      revision: Revision.fromJson(_map(json['revision'])),
      stem: _currentQuizText(json['quiz_id'] as String, json['stem'] as String),
      // Older imports interpreted the mirepoix ratios as durations. Keep option IDs intact.
      options:
          json['quiz_id'] == 'gastronomy-cooking-techniques' &&
              (json['stem'] as String).startsWith(
                'Какая пропорция лука, моркови и сельдерея',
              )
          ? parsedOptions
                .map((o) {
                  final seconds = int.tryParse(o.text);
                  if (seconds == null ||
                      !const {
                        3661,
                        10861,
                        7261,
                        7321,
                        3721,
                        10921,
                      }.contains(seconds))
                    return o;
                  return PublicOption(
                    id: o.id,
                    text:
                        '${seconds ~/ 3600} : ${seconds % 3600 ~/ 60} : ${seconds % 60}',
                  );
                })
                .toList(growable: false)
          : parsedOptions,
      kind: kind,
      difficulty: difficulty,
      difficultyLevel: difficultyLevel as int?,
      contextTagIds: contextTagIds == null
          ? const []
          : List<String>.unmodifiable(contextTagIds.cast<String>()),
      media: parsedMedia,
    );
  }
}

class Reveal {
  const Reveal({
    required this.answer,
    required this.explanation,
    this.quizId,
    this.questionId,
    this.revision,
    this.correctOptionIds = const {},
  });
  final String answer;
  final String explanation;
  final String? quizId;
  final String? questionId;
  final Revision? revision;
  final Set<String> correctOptionIds;
  factory Reveal.fromJson(Map<String, dynamic> json) {
    _closed(json, {
      'quiz_id',
      'question_id',
      'question_revision',
      'correct_answer',
      'explanation',
    });
    if (json['quiz_id'] is! String ||
        !_validId(json['quiz_id'] as String) ||
        json['question_id'] is! String ||
        !_validId(json['question_id'] as String) ||
        json['explanation'] is! String ||
        (json['explanation'] as String).isEmpty) {
      throw const FormatException('reveal');
    }
    Revision.fromJson(_map(json['question_revision']));
    final answer = _map(json['correct_answer']);
    _closed(answer, {'option_id', 'option_ids', 'text'});
    final keys = answer.keys.toSet();
    final single =
        keys.length == 2 &&
        keys.containsAll({'option_id', 'text'}) &&
        answer['option_id'] is String &&
        _validId(answer['option_id'] as String);
    final optionIds = answer['option_ids'];
    final multiple =
        keys.length == 2 &&
        keys.containsAll({'option_ids', 'text'}) &&
        optionIds is List &&
        optionIds.isNotEmpty &&
        optionIds.every((id) => id is String && _validId(id)) &&
        optionIds.toSet().length == optionIds.length;
    final text = keys.length == 1 && keys.contains('text');
    if (answer['text'] is! String ||
        (answer['text'] as String).isEmpty ||
        (!single && !multiple && !text)) {
      throw const FormatException('reveal');
    }
    return Reveal(
      answer: _currentQuizText(
        json['quiz_id'] as String,
        answer['text'] as String,
      ),
      correctOptionIds: single
          ? {answer['option_id'] as String}
          : multiple
          ? Set<String>.from(optionIds)
          : {},
      explanation: _currentQuizText(
        json['quiz_id'] as String,
        json['explanation'] as String,
      ),
      quizId: json['quiz_id'] as String,
      questionId: json['question_id'] as String,
      revision: Revision.fromJson(_map(json['question_revision'])),
    );
  }
}

class PracticeFeedback {
  const PracticeFeedback(this.correct, this.reveal);
  final bool correct;
  final Reveal reveal;
  factory PracticeFeedback.fromJson(Map<String, dynamic> json) {
    _closed(json, {'correct', 'reveal'});
    if (json['correct'] is! bool) throw const FormatException('feedback');
    return PracticeFeedback(
      json['correct'] as bool,
      Reveal.fromJson(_map(json['reveal'])),
    );
  }
}

class ApiFailure {
  const ApiFailure({
    required this.code,
    required this.message,
    required this.retryable,
    required this.details,
  });
  final String code;
  final String message;
  final bool retryable;
  final Map<String, String> details;
  factory ApiFailure.fromJson(Map<String, dynamic> json) {
    _closed(json, {'code', 'message', 'retryable', 'details'});
    const codes = {
      'deadline_exceeded',
      'stale_revision',
      'stale_round',
      'forbidden',
      'validation_failed',
      'idempotency_conflict',
      'no_match',
    };
    if (!codes.contains(json['code']) ||
        json['message'] is! String ||
        json['retryable'] is! bool ||
        json['details'] is! Map ||
        (json['details'] as Map).entries.any(
          (entry) => entry.key is! String || entry.value is! String,
        )) {
      throw const FormatException('error envelope');
    }
    final details = Map<String, String>.from(json['details'] as Map);
    return ApiFailure(
      code: json['code'] as String,
      message: json['message'] as String,
      retryable: json['retryable'] as bool,
      details: details,
    );
  }
}

void _closed(Map<String, dynamic> value, Set<String> allowed) {
  if (value.keys.any((key) => !allowed.contains(key))) {
    throw const FormatException('unknown or private field');
  }
}

Map<String, dynamic> _map(Object? value) {
  if (value is! Map<String, dynamic>) {
    throw const FormatException('object required');
  }
  return value;
}

bool _validId(String value) =>
    RegExp(r'^[a-z][a-z0-9-]{2,63}$').hasMatch(value);

bool _validTagId(String value) =>
    RegExp(r'^[a-z][a-z0-9-]{1,31}:[a-z][a-z0-9-]{1,63}$').hasMatch(value);

bool _validContextTagId(String value) {
  if (!_validTagId(value)) return false;
  final namespace = value.substring(0, value.indexOf(':'));
  return const {
    'domain',
    'topic',
    'franchise',
    'medium',
    'era',
    'skill',
  }.contains(namespace);
}

DateTime _utcInstant(Object? value) {
  if (value is! String ||
      !RegExp(r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?(?:Z|\+00:00)$')
          .hasMatch(value)) {
    throw const FormatException('UTC RFC3339 instant required');
  }
  final parsed = DateTime.tryParse(value);
  if (parsed == null || !parsed.isUtc) {
    throw const FormatException('UTC RFC3339 instant required');
  }
  return parsed;
}

class ApiClientException implements Exception {
  const ApiClientException(this.code, {required this.retryable});
  final String code;
  final bool retryable;
  @override
  String toString() => 'ApiClientException($code)';
}

class GuestSession {
  const GuestSession({
    required this.participantId,
    required this.displayName,
    required this.token,
    required this.expiresAt,
  });
  final String participantId;
  final String displayName;
  final String token;
  final DateTime expiresAt;

  factory GuestSession.fromJson(Map<String, dynamic> json) {
    _closed(json, {
      'participant_id',
      'kind',
      'display_name',
      'token',
      'expires_at',
    });
    DateTime? expiresAt;
    try {
      expiresAt = _utcInstant(json['expires_at']);
    } on FormatException {
      expiresAt = null;
    }
    if (json['participant_id'] is! String ||
        !RegExp(r'^p-[0-9a-f]{32}$')
            .hasMatch(json['participant_id'] as String) ||
        json['kind'] != 'guest' ||
        json['display_name'] is! String ||
        (json['display_name'] as String).trim().isEmpty ||
        json['token'] is! String ||
        (json['token'] as String).isEmpty ||
        expiresAt == null) {
      throw const FormatException('guest session');
    }
    return GuestSession(
      participantId: json['participant_id'] as String,
      displayName: json['display_name'] as String,
      token: json['token'] as String,
      expiresAt: expiresAt,
    );
  }
}

class PublicQuiz {
  const PublicQuiz({required this.id, required this.questions});
  final String id;
  final List<PublicQuestion> questions;

  factory PublicQuiz.fromJson(Map<String, dynamic> json) {
    _closed(json, {'quiz_id', 'revision', 'locale', 'questions'});
    if (json['quiz_id'] is! String ||
        !_validId(json['quiz_id'] as String) ||
        json['locale'] is! String ||
        (json['locale'] as String).isEmpty ||
        json['questions'] is! List) {
      throw const FormatException('public quiz');
    }
    Revision.fromJson(_map(json['revision']));
    final questions = (json['questions'] as List)
        .map((item) => PublicQuestion.fromJson(_map(item)))
        .toList(growable: false);
    if (questions.any((question) => question.quizId != json['quiz_id']) ||
        questions.map((question) => question.id).toSet().length !=
            questions.length) {
      throw const FormatException('public quiz');
    }
    return PublicQuiz(id: json['quiz_id'] as String, questions: questions);
  }
}

class Catalog {
  const Catalog({
    required this.bundleVersion,
    required this.bundleSha256,
    required this.quiz,
    this.difficultyCounts = const {},
  });
  final String bundleVersion;
  final String bundleSha256;
  final PublicQuiz quiz;
  final Map<String, int> difficultyCounts;

  factory Catalog.fromJson(Map<String, dynamic> json) {
    _closed(json, {
      'bundle_version',
      'bundle_sha256',
      'quiz',
      'difficulty_counts',
    });
    if (json['bundle_version'] is! String ||
        (json['bundle_version'] as String).isEmpty ||
        json['bundle_sha256'] is! String ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(json['bundle_sha256'] as String)) {
      throw const FormatException('catalog');
    }
    final quiz = PublicQuiz.fromJson(_map(json['quiz']));
    var counts = <String, int>{};
    if (json.containsKey('difficulty_counts')) {
      final raw = _map(json['difficulty_counts']);
      const requiredBands = {'easy', 'medium', 'hard', 'nightmare'};
      if (!raw.keys.toSet().containsAll(requiredBands) ||
          raw.keys.toSet().difference({
            ...requiredBands,
            'unknown',
          }).isNotEmpty ||
          raw.values.any((value) => value is! int || value < 0)) {
        throw const FormatException('catalog difficulty counts');
      }
      counts = Map<String, int>.from(raw);
      final selectedCounts = <String, int>{};
      for (final question in quiz.questions) {
        final name = question.difficulty?.wireName ?? 'unknown';
        selectedCounts.update(name, (count) => count + 1, ifAbsent: () => 1);
      }
      if (selectedCounts.entries.any(
        (entry) => (counts[entry.key] ?? 0) < entry.value,
      )) {
        throw const FormatException('catalog difficulty counts mismatch');
      }
    }
    return Catalog(
      bundleVersion: json['bundle_version'] as String,
      bundleSha256: json['bundle_sha256'] as String,
      quiz: quiz,
      difficultyCounts: Map.unmodifiable(counts),
    );
  }
}

bool _sameRevision(Revision a, Revision b) =>
    a.number == b.number && a.sha256 == b.sha256;

class AttemptSnapshot {
  const AttemptSnapshot({
    required this.questionId,
    required this.revision,
    required this.optionOrder,
  });
  final String questionId;
  final Revision revision;
  final List<String> optionOrder;
  factory AttemptSnapshot.fromJson(Map<String, dynamic> json) {
    _closed(json, {
      'question_id',
      'question_revision',
      'option_order',
      'position_to_option_id',
    });
    if (json['question_id'] is! String ||
        !_validId(json['question_id'] as String) ||
        json['option_order'] is! List) {
      throw const FormatException('snapshot');
    }
    final order = (json['option_order'] as List)
        .map(
          (item) => item is String && _validId(item)
              ? item
              : throw const FormatException('snapshot'),
        )
        .toList(growable: false);
    final positions = _map(json['position_to_option_id']);
    if (order.length < 4 ||
        order.length > 6 ||
        order.toSet().length != order.length ||
        positions.length != order.length ||
        !Iterable.generate(order.length)
            .every((index) => positions['$index'] == order[index]) ||
        positions.entries.any(
          (entry) => entry.value is! String || !_validId(entry.value as String),
        )) {
      throw const FormatException('snapshot');
    }
    return AttemptSnapshot(
      questionId: json['question_id'] as String,
      revision: Revision.fromJson(_map(json['question_revision'])),
      optionOrder: order,
    );
  }
}

class Attempt {
  const Attempt({
    required this.id,
    required this.participantId,
    required this.bundleVersion,
    required this.bundleSha256,
    required this.snapshots,
  });
  final String id;
  final String participantId;
  final String bundleVersion;
  final String bundleSha256;
  final List<AttemptSnapshot> snapshots;
  factory Attempt.fromJson(Map<String, dynamic> json) {
    _closed(json, {
      'attempt_id',
      'participant_id',
      'bundle_version',
      'bundle_sha256',
      'scoring_policy_version',
      'question_snapshots',
      'status',
    });
    if (json['attempt_id'] is! String ||
        !_validId(json['attempt_id'] as String) ||
        json['participant_id'] is! String ||
        !RegExp(r'^p-[0-9a-f]{32}$')
            .hasMatch(json['participant_id'] as String) ||
        json['bundle_version'] is! String ||
        (json['bundle_version'] as String).isEmpty ||
        json['bundle_sha256'] is! String ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(json['bundle_sha256'] as String) ||
        json['scoring_policy_version'] != 'scoring/v1' ||
        json['status'] != 'started' ||
        json['question_snapshots'] is! List) {
      throw const FormatException('attempt');
    }
    final snapshots = (json['question_snapshots'] as List)
        .map((item) => AttemptSnapshot.fromJson(_map(item)))
        .toList(growable: false);
    if (snapshots.isEmpty ||
        snapshots.map((snapshot) => snapshot.questionId).toSet().length !=
            snapshots.length) {
      throw const FormatException('attempt');
    }
    return Attempt(
      id: json['attempt_id'] as String,
      participantId: json['participant_id'] as String,
      bundleVersion: json['bundle_version'] as String,
      bundleSha256: json['bundle_sha256'] as String,
      snapshots: snapshots,
    );
  }
}

void validateAttemptCatalog(Attempt attempt, Catalog catalog) {
  if (attempt.bundleVersion != catalog.bundleVersion ||
      attempt.bundleSha256 != catalog.bundleSha256 ||
      attempt.snapshots.isEmpty ||
      attempt.snapshots.length > catalog.quiz.questions.length) {
    throw const FormatException('attempt catalog mismatch');
  }
  final questions = {
    for (final question in catalog.quiz.questions) question.id: question,
  };
  for (final snapshot in attempt.snapshots) {
    final question = questions[snapshot.questionId];
    if (question == null ||
        !_sameRevision(snapshot.revision, question.revision) ||
        snapshot.optionOrder.length != question.options.length ||
        snapshot.optionOrder.toSet().length != question.options.length ||
        !snapshot.optionOrder.toSet().containsAll(
          question.options.map((option) => option.id),
        )) {
      throw const FormatException('attempt catalog mismatch');
    }
  }
}

class Receipt {
  const Receipt({
    required this.id,
    required this.attemptId,
    required this.participantId,
    required this.questionId,
    required this.revision,
  });
  final String id;
  final String attemptId;
  final String participantId;
  final String questionId;
  final Revision revision;
  factory Receipt.fromJson(Map<String, dynamic> json) {
    _closed(json, {
      'receipt_id',
      'attempt_id',
      'participant_id',
      'question_id',
      'question_revision',
      'accepted_at',
    });
    if (json['receipt_id'] is! String ||
        !_validId(json['receipt_id'] as String) ||
        json['attempt_id'] is! String ||
        !_validId(json['attempt_id'] as String) ||
        json['participant_id'] is! String ||
        !RegExp(r'^p-[0-9a-f]{32}$')
            .hasMatch(json['participant_id'] as String) ||
        json['question_id'] is! String ||
        !_validId(json['question_id'] as String) ||
        json['accepted_at'] is! String) {
      throw const FormatException('receipt');
    }
    _utcInstant(json['accepted_at']);
    return Receipt(
      id: json['receipt_id'] as String,
      attemptId: json['attempt_id'] as String,
      participantId: json['participant_id'] as String,
      questionId: json['question_id'] as String,
      revision: Revision.fromJson(_map(json['question_revision'])),
    );
  }
}

class HistoryEntry {
  const HistoryEntry({
    required this.questionId,
    required this.revision,
    required this.receiptId,
  });
  final String questionId;
  final Revision revision;
  final String receiptId;
  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    _closed(json, {'question_id', 'question_revision', 'receipt_id'});
    if (json['question_id'] is! String ||
        !_validId(json['question_id'] as String) ||
        json['receipt_id'] is! String ||
        !_validId(json['receipt_id'] as String)) {
      throw const FormatException('history entry');
    }
    return HistoryEntry(
      questionId: json['question_id'] as String,
      revision: Revision.fromJson(_map(json['question_revision'])),
      receiptId: json['receipt_id'] as String,
    );
  }
}

class Finish {
  const Finish({
    required this.attemptId,
    required this.participantId,
    required this.score,
    required this.history,
  });
  final String attemptId;
  final String participantId;
  final int score;
  final List<HistoryEntry> history;
  factory Finish.fromJson(Map<String, dynamic> json) {
    _closed(json, {
      'attempt_id',
      'participant_id',
      'status',
      'finished_at',
      'server_score',
      'history',
    });
    if (json['attempt_id'] is! String ||
        !_validId(json['attempt_id'] as String) ||
        json['participant_id'] is! String ||
        !RegExp(r'^p-[0-9a-f]{32}$')
            .hasMatch(json['participant_id'] as String) ||
        json['status'] != 'finished' ||
        json['finished_at'] is! String ||
        json['server_score'] is! int ||
        (json['server_score'] as int) < 0 ||
        json['history'] is! List) {
      throw const FormatException('finish');
    }
    _utcInstant(json['finished_at']);
    final history = (json['history'] as List)
        .map((item) => HistoryEntry.fromJson(_map(item)))
        .toList(growable: false);
    if (history.isEmpty ||
        history.map((entry) => entry.questionId).toSet().length !=
            history.length ||
        history.map((entry) => entry.receiptId).toSet().length !=
            history.length) {
      throw const FormatException('finish');
    }
    return Finish(
      attemptId: json['attempt_id'] as String,
      participantId: json['participant_id'] as String,
      score: json['server_score'] as int,
      history: history,
    );
  }
}

void validateFinishReceipts(Finish finish, List<Receipt> receipts) {
  if (finish.history.length != receipts.length) {
    throw const FormatException('finish receipt mismatch');
  }
  final byQuestion = {
    for (final receipt in receipts) receipt.questionId: receipt,
  };
  if (byQuestion.length != receipts.length ||
      finish.history.any((entry) {
        final receipt = byQuestion[entry.questionId];
        return receipt == null ||
            receipt.id != entry.receiptId ||
            !_sameRevision(receipt.revision, entry.revision);
      })) {
    throw const FormatException('finish receipt mismatch');
  }
}

/// Public server plan. It contains no solutions or scoring data.
class QuizRoundInfo {
  const QuizRoundInfo(this.index, this.questionCount, this.level);
  final int index, questionCount, level;

  static List<QuizRoundInfo> parse(Object? value, String quizId) {
    final payload = _map(value);
    _closed(payload, {'quiz_id', 'rounds'});
    if (payload['quiz_id'] != quizId || payload['rounds'] is! List) {
      throw const FormatException('round plan');
    }
    final result = <QuizRoundInfo>[];
    for (final raw in payload['rounds'] as List) {
      final row = _map(raw);
      _closed(row, {'index', 'question_count', 'level'});
      final n = row['question_count'], level = row['level'];
      if (row['index'] is! int ||
          row['index'] != result.length ||
          n is! int ||
          n < 1 ||
          level is! int ||
          level < 1 ||
          level > 4) {
        throw const FormatException('round metadata');
      }
      result.add(QuizRoundInfo(result.length, n, level));
    }
    return List.unmodifiable(result);
  }
}
