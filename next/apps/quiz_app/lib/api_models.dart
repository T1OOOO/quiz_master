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
        !_validSha256(json['sha256'])) {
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
    if (!_isId(json['option_id']) ||
        !_nonEmpty(json['text'])) {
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
    if (!_nonEmpty(json['uri']) ||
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
    if (!_nonEmpty(json['uri']) ||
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
    if (!_isId(json['quiz_id']) ||
        !_isId(json['question_id']) ||
        !_nonEmpty(json['stem']) ||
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
        .map((e) => PublicOption.fromJson(_map(e)))
        .toList(growable: false);
    if (parsedOptions.map((option) => option.id).toSet().length !=
        parsedOptions.length) {
      throw const FormatException('duplicate option');
    }
    return PublicQuestion(
      quizId: json['quiz_id'] as String,
      id: json['question_id'] as String,
      revision: Revision.fromJson(_map(json['revision'])),
      stem: json['stem'] as String,
      options: parsedOptions,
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
    if (!_isId(json['quiz_id']) ||
        !_isId(json['question_id']) ||
        !_nonEmpty(json['explanation'])) {
      throw const FormatException('reveal');
    }
    final revision = Revision.fromJson(_map(json['question_revision']));
    final answer = _map(json['correct_answer']);
    _closed(answer, {'option_id', 'option_ids', 'text'});
    final keys = answer.keys.toSet();
    final single =
        keys.length == 2 &&
        keys.containsAll({'option_id', 'text'}) &&
        _isId(answer['option_id']);
    final optionIds = answer['option_ids'];
    final multiple =
        keys.length == 2 &&
        keys.containsAll({'option_ids', 'text'}) &&
        optionIds is List &&
        optionIds.isNotEmpty &&
        optionIds.every(_isId) &&
        optionIds.toSet().length == optionIds.length;
    final text = keys.length == 1 && keys.contains('text');
    if (!_nonEmpty(answer['text']) ||
        (!single && !multiple && !text)) {
      throw const FormatException('reveal');
    }
    return Reveal(
      answer: answer['text'] as String,
      correctOptionIds: single
          ? {answer['option_id'] as String}
          : multiple
          ? Set<String>.from(optionIds)
          : {},
      explanation: json['explanation'] as String,
      quizId: json['quiz_id'] as String,
      questionId: json['question_id'] as String,
      revision: revision,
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

bool _isId(Object? value) => value is String && _validId(value);

bool _nonEmpty(Object? value) => value is String && value.isNotEmpty;

bool _validSha256(Object? value) =>
    value is String && RegExp(r'^[0-9a-f]{64}$').hasMatch(value);

bool _validParticipantId(Object? value) =>
    value is String && RegExp(r'^p-[0-9a-f]{32}$').hasMatch(value);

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
    if (!_validParticipantId(json['participant_id']) ||
        json['kind'] != 'guest' ||
        json['display_name'] is! String ||
        (json['display_name'] as String).trim().isEmpty ||
        !_nonEmpty(json['token']) ||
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
    if (!_isId(json['quiz_id']) ||
        !_nonEmpty(json['locale']) ||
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
    if (!_nonEmpty(json['bundle_version']) ||
        !_validSha256(json['bundle_sha256'])) {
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
    if (!_isId(json['question_id']) ||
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
          (entry) => !_isId(entry.value),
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
    if (!_isId(json['attempt_id']) ||
        !_validParticipantId(json['participant_id']) ||
        !_nonEmpty(json['bundle_version']) ||
        !_validSha256(json['bundle_sha256']) ||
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
    if (!_isId(json['receipt_id']) ||
        !_isId(json['attempt_id']) ||
        !_validParticipantId(json['participant_id']) ||
        !_isId(json['question_id']) ||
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
    if (!_isId(json['question_id']) ||
        !_isId(json['receipt_id'])) {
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
    if (!_isId(json['attempt_id']) ||
        !_validParticipantId(json['participant_id']) ||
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
