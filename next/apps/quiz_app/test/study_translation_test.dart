import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/main.dart';
import 'package:quiz_app/study_titles.dart';
import 'package:quiz_app/ui_text.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final cyrillic = RegExp('[А-Яа-яЁё]');

  test('translated topics match the Russian questions one to one', () {
    final english =
        jsonDecode(File('assets/study/english.json').readAsStringSync()) as Map;
    final modules = {
      for (final m
          in (jsonDecode(File('assets/study/catalog.json').readAsStringSync())
                  as Map)['modules']
              as List)
        m['id']: m as Map,
    };
    expect(english, isNotEmpty);
    for (final MapEntry(key: id, value: text) in english.entries) {
      final source = modules[id]!;
      expect(text['description'], isNotEmpty, reason: id);
      expect(text['article'], isNotEmpty, reason: id);
      if ((source['questions'] as List).length < 20) {
        expect(text['title'], isNotEmpty, reason: id);
        final review = source['review_questions'] as List? ?? const [];
        expect((text['review'] as Map).keys, {for (final q in review) q['id']});
        continue;
      }
      final rows = text['questions'] as Map;
      expect(rows.length, (source['questions'] as List).length, reason: id);
      for (final question in source['questions'] as List) {
        final row = rows[question['id']] as List;
        final reason = question['id'] as String;
        final options = row[1] as List;
        expect(options, hasLength((question['options'] as List).length));
        expect(options.toSet(), hasLength(options.length), reason: reason);
        expect(row[2], isNotEmpty, reason: reason);
        expect(row[3] == null, question['additional_fact'] == null);
      }
    }
  });

  test('every study topic has an English and a Turkish name', () async {
    for (final language in ['en', 'tr']) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(localeProvider.notifier).select(Locale(language));
      final modules = await container.read(studyModulesProvider.future);
      for (final m in modules.where((m) => m.questions.length >= 20)) {
        expect(studyTitlesEn, contains(m.id));
        for (final text in [m.title, ...m.chapterTitles]) {
          expect(text, isNot(contains(cyrillic)), reason: m.id);
          expect(text, isNot(startsWith('Part ')), reason: m.id);
        }
        if (language == 'tr') {
          expect(m.title, isNotEmpty);
        }
      }
    }
  });
}
