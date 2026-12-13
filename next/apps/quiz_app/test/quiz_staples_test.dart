import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/belief_atlas.dart';
import 'package:quiz_app/belief_atlas_models.dart';
import 'package:quiz_app/fact_practice_models.dart';
import 'package:quiz_app/knowledge_atlas.dart';

Future<Map<String, dynamic>> _asset(String name) async =>
    jsonDecode(await rootBundle.loadString('assets/quizipedia/$name'))
        as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('belief atlas ships four mythologies with playable rounds', () async {
    final atlas = BeliefAtlas.fromJson(await _asset('belief_atlas.json'));
    for (final section in ['roman', 'norse', 'egyptian']) {
      final nodes = atlas.nodes.where((n) => n.section == section).toList();
      expect(nodes.length, greaterThanOrEqualTo(14), reason: section);
      expect(atlas.round(section, seed: 3), hasLength(10), reason: section);
      for (final node in nodes) {
        expect(node.facts, isNotEmpty, reason: node.id);
        expect(node.sourceIds, isNotEmpty, reason: node.id);
      }
    }
    final greek = atlas.nodes
        .where((n) => n.section == 'greek')
        .map((n) => n.id);
    expect(greek, containsAll(['prometheus', 'heracles', 'medusa', 'muses']));
    // Every relationship stays inside one mythology.
    for (final edge in atlas.edges) {
      final from = atlas.nodes.firstWhere((n) => n.id == edge.from);
      final to = atlas.nodes.firstWhere((n) => n.id == edge.to);
      expect(from.section, to.section, reason: edge.id);
    }
  });

  test('knowledge atlas ships art, music, science and story details', () async {
    final atlas = KnowledgeAtlas.fromJson(await _asset('knowledge_atlas.json'));
    int count(String type) => atlas.works.where((w) => w.type == type).length;
    expect(count('art'), greaterThanOrEqualTo(40));
    expect(count('discovery'), greaterThanOrEqualTo(30));
    expect(count('opera') + count('ballet') + count('music'), greaterThan(30));
    expect(count('book'), greaterThan(80));

    final mona = atlas.works.singleWhere((w) => w.id == 'mona_lisa');
    expect(mona.creatorIds, ['leonardo']);
    final roles = atlas.people.expand((p) => p.roles).toSet();
    expect(roles, containsAll(['artist', 'scientist', 'composer']));

    // Stories carry a retelling and their main characters in both languages.
    for (final work in atlas.works.where(
      (w) => w.type == 'film' || w.type == 'book' || w.type == 'play',
    )) {
      expect(work.plotRu, isNotEmpty, reason: work.id);
      expect(work.plotEn, isNotEmpty, reason: work.id);
      // A story collection has no single cast.
      if (work.id != 'ficciones') {
        expect(work.charactersRu, isNotEmpty, reason: work.id);
      }
      expect(
        work.charactersRu.length,
        work.charactersEn.length,
        reason: work.id,
      );
    }
    expect(atlas.works.where((w) => w.awardsRu.isNotEmpty), isNotEmpty);
    expect(atlas.people.where((p) => p.awardsRu.isNotEmpty), isNotEmpty);
  });

  test('new content yields fair six-option practice questions', () async {
    final all = await loadStudyFacts('all');
    final scopes = {'works', 'people', 'roman', 'norse', 'egyptian', 'greek'};
    final facts = all.where((f) => scopes.contains(f.scope)).toList();
    expect(facts.map((f) => f.scope).toSet(), scopes);
    final paths = facts
        .where((f) => f.scope == 'works')
        .map((f) => f.fieldPath);
    expect(paths, containsAll(['plot', 'characters', 'awards']));
    for (final question in buildFactQuestions(facts)) {
      expect(question.options, hasLength(6), reason: question.fact.id);
      expect(
        question.options.map((o) => o.textRu).toSet(),
        hasLength(6),
        reason: question.fact.id,
      );
      for (final source in question.fact.sources) {
        expect(source.url, startsWith('https://'), reason: question.fact.id);
      }
    }
    // Surprising body facts landed on their organs.
    final heart = all.where(
      (f) =>
          f.scope == 'organs' &&
          f.entityId == 'heart' &&
          f.fieldPath.startsWith('facts.'),
    );
    expect(heart.length, greaterThanOrEqualTo(3));
    expect(heart.map((f) => f.valueRu).join(' '), contains('108 000'));
  });

  testWidgets('mythology sections switch on a narrow phone with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 680);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ru'),
          supportedLocales: const [Locale('ru'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(1.5)),
            child: child!,
          ),
          home: const BeliefAtlasPage(initialSection: 'norse'),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    await tester.pumpAndSettle();
    expect(find.text('Один'), findsWidgets);
    final egypt = find.byKey(const Key('belief-section-egyptian'));
    await tester.ensureVisible(egypt);
    await tester.pumpAndSettle();
    await tester.tap(egypt);
    await tester.pumpAndSettle();
    expect(find.text('Ра'), findsWidgets);
    expect(find.text('Один'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a work card shows the plot, characters and awards', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.runAsync(() async {
      await tester.pumpWidget(
        const MaterialApp(home: KnowledgeAtlasPage(section: 'culture')),
      );
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('knowledge-search')), 'Hamlet');
    await tester.pumpAndSettle();
    final entry = find.byKey(const Key('knowledge-work-hamlet'));
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();
    expect(find.textContaining('Plot'), findsWidgets);
    expect(find.textContaining('Main characters'), findsWidgets);
    expect(find.textContaining('Ophelia'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
