import 'package:flutter/material.dart';

/// A chapter selects prompts, never the distractor pool or the scoring rules.
class QuizChapter {
  const QuizChapter(
    this.name,
    this.count,
    this.level,
    this.play, {
    this.location,
    this.art,
  });
  final String name;
  final int count, level;
  final WidgetBuilder? play;
  final String? location, art;
}

int chapterCount(int n) => n <= 30
    ? 1
    : (n / 25).round().clamp((n / 30).ceil(), (n ~/ 20).clamp(2, n));

/// Prefer a boundary between subjects over an exact 25/25 split. For 31–39
/// items two equal chapters are preferable to a one-question remainder.
List<List<T>> chapterGroups<T>(List<T> items, String Function(T) subject) {
  if (items.isEmpty) return [];
  final parts = chapterCount(items.length);
  final groups = <List<T>>[];
  var start = 0;
  for (var left = parts; left > 1; left--) {
    final n = items.length - start;
    final ideal = (n / left).round();
    var size = ideal;
    for (var gap = 0; gap <= 10; gap++) {
      final cut = [ideal - gap, ideal + gap]
          .where(
            (k) =>
                k >= 20 &&
                k <= 30 &&
                n - k >= 20 * (left - 1) &&
                n - k <= 30 * (left - 1) &&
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

String levelText(int level, bool ru) => (ru
    ? const ['Без оценки', 'Легко', 'Средне', 'Сложно', 'Эксперт']
    : const ['Unrated', 'Easy', 'Medium', 'Hard', 'Expert'])[level];
