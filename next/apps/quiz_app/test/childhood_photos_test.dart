import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/topic_collections.dart';

class _PhotoBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key != 'assets/quizipedia/childhood_photos.json') {
      return rootBundle.loadString(key, cache: cache);
    }
    return jsonEncode([
      {
        'name_ru': 'Альберт Эйнштейн',
        'name_en': 'Albert Einstein',
        'caption_ru': 'Наука',
        'caption_en': 'Science',
        'thumbnail_asset': 'assets/quizipedia/sport-athlete-jordan-thumb.webp',
        'child': {
          'asset': 'assets/quizipedia/sport-athlete-jordan-thumb.webp',
          'date_ru': '1894',
          'date_en': '1894',
          'source': 'https://commons.wikimedia.org/wiki/File:Albert_Einstein_as_a_child.jpg',
          'credit': 'Child credit',
          'license': 'Public domain',
          'license_url': 'https://creativecommons.org/publicdomain/mark/1.0/',
        },
        'adult': {
          'asset': 'assets/quizipedia/sport-athlete-jordan.webp',
          'date_ru': '1947',
          'date_en': '1947',
          'source': 'https://commons.wikimedia.org/wiki/File:Albert_Einstein_Head_cleaned.jpg',
          'credit': 'Adult credit',
          'license': 'Public domain',
          'license_url': 'https://creativecommons.org/publicdomain/mark/1.0/',
        },
      },
    ]);
  }
}

void main() {
  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('childhood profile shows both dated photos at $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: DefaultAssetBundle(
            bundle: _PhotoBundle(),
            child: const TopicCollections(collection: 'childhood-photos'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Childhood and adult portraits'), findsOneWidget);
      await tester.tap(find.text('Albert Einstein'));
      await tester.pumpAndSettle();
      expect(find.text('Childhood · 1894'), findsOneWidget);
      expect(find.text('Adulthood · 1947'), findsOneWidget);
      expect(find.text('Child credit'), findsOneWidget);
      expect(find.text('Adult credit'), findsOneWidget);
      expect(
        find.widgetWithText(TextButton, 'Public domain'),
        findsNWidgets(2),
      );
    });
  }
}
