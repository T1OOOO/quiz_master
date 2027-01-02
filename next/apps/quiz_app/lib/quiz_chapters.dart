import 'package:flutter/material.dart';

/// A chapter selects prompts, never the distractor pool or the scoring rules.
class QuizChapter {
  const QuizChapter(
    this.name,
    this.count,
    this.level,
    this.play, {
    this.read,
    this.location,
    this.readLocation,
    this.art,
  });
  final String name;
  final int count, level;
  final WidgetBuilder? play;
  final WidgetBuilder? read;

  final String? location, readLocation, art;
}

/// Auto-generated rounds never split a bank that cannot fill two rounds.
/// Named subjects are kept intact by pictureChapters.
int chapterCount(int n) => n < 100 ? 1 : n ~/ 50;

int topicChapterCount(String id, int n) => switch (id) {
  'actors' ||
  'films' ||
  'hits' ||
  'elements' ||
  'name-element' => n < 40 ? 1 : (n + 29) ~/ 30,
  'animals' => 2,
  'flags' => 7,
  'rarePlants' => 4,
  _ => chapterCount(n),
};

List<List<T>> chapterGroups<T>(List<T> items, String Function(T) subject) {
  if (items.isEmpty) return [];
  final groups = <List<T>>[];
  var start = 0;
  for (var left = chapterCount(items.length); left > 1; left--) {
    final n = items.length - start;
    final ideal = (n / left).round();
    var size = ideal;
    for (var gap = 0; gap <= 10; gap++) {
      final cut = [ideal - gap, ideal + gap]
          .where(
            (k) =>
                k >= 50 &&
                n - k >= 50 * (left - 1) &&
                subject(items[start + k - 1]) != subject(items[start + k]),
          )
          .firstOrNull;
      if (cut != null) {
        size = cut;
        break;
      }
    }
    groups.add(items.sublist(start, start + size));
    start += size;
  }
  groups.add(items.sublist(start));
  return groups;
}

String chapterRange(String a, String b) => a == b ? a : '$a – $b';

String chapterSubjects(Iterable<String> names, String fallback) {
  final unique = names.where((e) => e.isNotEmpty).toSet();
  if (unique.isEmpty) return fallback;
  if (unique.length <= 3) return unique.join(' · ');
  return chapterRange(unique.first, unique.last);
}

int topicLevel(String id) => switch (id) {
  'flags' ||
  'cats' ||
  'dogs' ||
  'cars' ||
  'hits' ||
  'songTitles' ||
  'worldDishes' ||
  'landmarks' ||
  'elements' => 1,
  'rareAnimals' ||
  'rarePlants' ||
  'paintings' ||
  'painters' ||
  'composers' ||
  'performers' ||
  'ariaWorks' ||
  'balletTest' ||
  'operaTest' ||
  'classicalTest' ||
  'fact-sky' ||
  'fact-organs' ||
  'fact-vascular' ||
  'fact-endocrine' ||
  'bones' ||
  'childhoodPhotos' => 3,
  _ => 2,
};

// Balance the last set as well, so 51 questions become 26 + 25.
List<List<T>> shortQuizGroups<T>(List<T> questions) {
  if (questions.isEmpty) return [];
  final count = questions.length < 40 ? 1 : (questions.length + 29) ~/ 30;
  int boundary(int index) => (questions.length * index / count).round();
  return [
    for (var i = 0; i < count; i++)
      questions.sublist(boundary(i), boundary(i + 1)),
  ];
}
