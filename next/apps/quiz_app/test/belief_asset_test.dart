import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/belief_atlas_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'shipped relationship atlas loads reviewed nodes and finite section rounds',
    () async {
      final atlas = BeliefAtlas.fromJson(
        jsonDecode(await rootBundle.loadString(beliefAtlasAsset))
            as Map<String, dynamic>,
      );
      expect(atlas.nodes.length, 262);
      expect(atlas.edges.length, greaterThan(150));
      expect(atlas.nodes.where((n) => n.section == 'greek').length, 48);
      expect(atlas.nodes.where((n) => n.section == 'religions').length, 26);
      expect(atlas.nodes.where((n) => n.section == 'norse').length, 28);
      expect(atlas.nodes.where((n) => n.section == 'egypt').length, 28);
      for (final section in const [
        'mesopotamia',
        'slavic',
        'celtic',
        'japan',
        'india',
        'mesoamerica',
      ]) {
        final nodes = atlas.nodes.where((n) => n.section == section).toList();
        expect(nodes.length, 22, reason: section);
        for (final node in nodes) {
          expect(
            atlas.edges.any((e) => e.from == node.id || e.to == node.id),
            isTrue,
            reason: '${node.id} stands alone',
          );
        }
      }
      for (final node in atlas.nodes) {
        expect(node.facts.length, greaterThanOrEqualTo(3), reason: node.id);
      }
      final greek = atlas.round('greek', seed: 19),
          religions = atlas.round('religions', seed: 19);
      expect(greek.length, 10);
      expect(religions.length, 9);
      expect(greek.map((q) => q.id).toSet().length, 10);
      expect(
        greek.map((q) => q.id),
        atlas.round('greek', seed: 19).map((q) => q.id),
      );
      for (final q in [...greek, ...religions]) {
        expect(q.options.length, 6);
        expect(q.options.toSet().length, 6);
        expect(q.options.where((id) => id == q.correct).length, 1);
        expect(q.sourceIds, isNotEmpty);
      }
    },
  );
}
