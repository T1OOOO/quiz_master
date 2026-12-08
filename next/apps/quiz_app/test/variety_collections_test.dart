import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/topic_collections.dart';

class _CollectionBundle extends CachingAssetBundle {
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      jsonEncode([
        for (final kind in [
          'pasta',
          'dumplings',
          'salads',
          'bread',
          'tv',
          'science',
        ])
          for (var i = 1; i <= 4; i++)
            {
              'kind': kind,
              'name_ru': '$kind $i',
              'name_en': '$kind $i',
              'caption_ru': 'Description $i',
              'caption_en': 'Description $i',
              'fact_ru': 'Fact $i',
              'fact_en': 'Fact $i',
              'prompt_en': 'Clue $i',
              'asset': 'assets/quizipedia/preview-cinema.webp',
              'thumbnail_asset': 'assets/quizipedia/preview-cinema.webp',
              'photo_source': 'https://commons.wikimedia.org/',
              'source': 'https://example.com/',
              'credit': 'Credit',
              'license': 'CC0',
              'license_url':
                  'https://creativecommons.org/publicdomain/zero/1.0/',
            },
      ]);

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
}

void main() {
  testWidgets(
    'pasta opens a filtered catalogue, photo detail and a four-choice round',
    (tester) async {
      await tester.pumpWidget(
        DefaultAssetBundle(
          bundle: _CollectionBundle(),
          child: const MaterialApp(home: TopicCollections(collection: 'pasta')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pasta shapes'), findsOneWidget);
      expect(find.text('Found: 4'), findsOneWidget);
      expect(find.text('bread 1'), findsNothing);
      await tester.tap(find.text('pasta 1'));
      await tester.pumpAndSettle();
      expect(find.text('Fact 1'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Start practice'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 4'), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNWidgets(4));
    },
  );
}
