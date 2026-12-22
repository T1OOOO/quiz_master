import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/topic_collections.dart';

class _PhotoBundle extends CachingAssetBundle {
  _PhotoBundle([this.entries]);

  final List<Map<String, dynamic>>? entries;

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key != 'assets/quizipedia/childhood_photos.json') {
      return rootBundle.loadString(key, cache: cache);
    }
    return jsonEncode(
      entries ??
          [
            {
              'name_ru': 'Альберт Эйнштейн',
              'name_en': 'Albert Einstein',
              'caption_ru': 'Наука',
              'caption_en': 'Science',
              'thumbnail_asset':
                  'assets/quizipedia/sport-athlete-jordan-thumb.webp',
              'child': {
                'asset': 'assets/quizipedia/sport-athlete-jordan-thumb.webp',
                'date_ru': '1894',
                'date_en': '1894',
                'source': 'https://commons.wikimedia.org/wiki/File:Albert_Einstein_as_a_child.jpg',
                'credit': 'Child credit',
                'license': 'Public domain',
                'license_url':
                    'https://creativecommons.org/publicdomain/mark/1.0/',
              },
              'adult': {
                'asset': 'assets/quizipedia/sport-athlete-jordan.webp',
                'date_ru': '1947',
                'date_en': '1947',
                'source': 'https://commons.wikimedia.org/wiki/File:Albert_Einstein_Head_cleaned.jpg',
                'credit': 'Adult credit',
                'license': 'Public domain',
                'license_url':
                    'https://creativecommons.org/publicdomain/mark/1.0/',
              },
            },
          ],
    );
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

  for (final size in [const Size(390, 844), const Size(844, 390)]) {
    testWidgets('childhood quiz reveals the matching adult photo at $size', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final entries = (jsonDecode(
        File('assets/quizipedia/childhood_photos.json').readAsStringSync(),
      ) as List).cast<Map<String, dynamic>>().take(8).toList();
      final bundle = _PhotoBundle(entries);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) =>
              DefaultAssetBundle(bundle: bundle, child: child!),
          home: const TopicCollections(collection: 'childhood-photos'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Guess from a childhood photo'));
      await tester.pump();
      // The people index is a large real file; let its decoding finish.
      final loading = find.byType(CircularProgressIndicator);
      for (var i = 0; i < 50; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 100)),
        );
        await tester.pump(const Duration(milliseconds: 400));
        if (loading.evaluate().isEmpty) break;
      }
      await tester.pumpAndSettle();

      Finder asset(String name) => find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == name,
      );
      Map<String, dynamic> currentPerson() {
        final image = tester.widget<Image>(find.byType(Image).first);
        final name = (image.image as AssetImage).assetName;
        return entries.singleWhere((entry) => entry['child']['asset'] == name);
      }

      expect(find.text('Who is in this childhood photo?'), findsOneWidget);
      final first = currentPerson();
      final adult = asset(first['adult']['asset'] as String);
      expect(adult, findsNothing);
      expect(find.byType(OutlinedButton), findsNWidgets(6));
      final correct = find.widgetWithText(
        OutlinedButton,
        first['name_en'] as String,
      );
      final wrong = find
          .byElementPredicate(
            (element) =>
                element.widget is OutlinedButton &&
                find
                    .descendant(
                      of: find.byElementPredicate((e) => e == element),
                      matching: find.text(first['name_en'] as String),
                    )
                    .evaluate()
                    .isEmpty,
          )
          .first;
      await tester.ensureVisible(wrong);
      await tester.pumpAndSettle();
      await tester.tap(wrong);
      await tester.pumpAndSettle();
      expect(find.text('Answer: ${first['name_en']}'), findsOneWidget);
      expect(adult, findsOneWidget);
      expect(tester.widget<OutlinedButton>(correct).onPressed, isNull);

      final next = find.widgetWithText(FilledButton, 'Next');
      await tester.ensureVisible(next);
      await tester.pumpAndSettle();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(adult, findsNothing);
      final second = currentPerson();
      expect(second['id'], isNot(first['id']));
      final secondAdult = asset(second['adult']['asset'] as String);
      expect(secondAdult, findsNothing);
      final secondCorrect = find.widgetWithText(
        OutlinedButton,
        second['name_en'] as String,
      );
      await tester.ensureVisible(secondCorrect);
      await tester.pumpAndSettle();
      await tester.tap(secondCorrect);
      // A correct answer moves on by itself after a short confirmation.
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.descendant(
          of: secondCorrect,
          matching: find.byIcon(Icons.check_circle_rounded),
        ),
        findsOneWidget,
      );
      expect(secondAdult, findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(secondAdult, findsNothing);
    });
  }
}
