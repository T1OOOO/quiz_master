import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> readObject(String file) =>
    jsonDecode(File(file).readAsStringSync()) as Map<String, dynamic>;

void main() {
  test(
    'literature contains distinct works linked to source-backed authors',
    () {
      final catalog = readObject('assets/quizipedia/literature_catalog.json');
      final works = (catalog['works'] as List).cast<Map<String, dynamic>>();
      final authors = (catalog['authors'] as List).cast<Map<String, dynamic>>();
      expect(works.length, greaterThanOrEqualTo(200));
      expect(authors.length, greaterThanOrEqualTo(150));
      final authorIds = authors.map((row) => row['id']).toSet();
      expect(authorIds.length, authors.length);
      expect(works.map((row) => row['id']).toSet().length, works.length);
      expect(works.map((row) => row['authorId']).toSet(), authorIds);
      for (final row in [...authors, ...works]) {
        expect(Uri.tryParse(row['source'] as String)?.scheme, 'https');
      }
    },
  );

  test('every athlete opens an article and has two bundled photos', () {
    final athletes = (jsonDecode(
      File('assets/quizipedia/sports_athletes.json').readAsStringSync(),
    ) as List).cast<Map<String, dynamic>>();
    final modules = (readObject('assets/study/catalog.json')['modules'] as List)
        .cast<Map<String, dynamic>>();
    final ids = athletes.map((row) => row['article_id']).toSet();
    final articles = {for (final row in modules) row['id']: row};
    expect(athletes.length, greaterThanOrEqualTo(300));
    expect(
      athletes.map((row) => row['comparison_group']).toSet().length,
      greaterThanOrEqualTo(45),
    );
    expect(ids.length, athletes.length);
    for (final row in athletes) {
      final article = articles[row['article_id']];
      expect(article, isNotNull, reason: row['name_en'] as String);
      expect(article!['category'], 'Известные спортсмены');
      expect(article['article_markdown'], contains(row['asset'] as String));
      for (final field in ['asset', 'thumbnail_asset']) {
        final path = row[field] as String;
        expect(File(path).existsSync(), isTrue, reason: path);
      }
    }
  });
}
