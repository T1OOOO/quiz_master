import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/literature_catalog.dart';

class _LibraryBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => rootBundle.load(key);

  @override
  Future<String> loadString(String key, {bool cache = true}) async => '''
{
  "authors": [
    {"id":"austen","nameRu":"Джейн Остин","nameEn":"Jane Austen",
     "period":"1775–1817","bioRu":"Английская писательница.",
     "bioEn":"English novelist.","source":"https://janeaustens.house/"},
    {"id":"gogol","nameRu":"Николай Гоголь","nameEn":"Nikolai Gogol",
     "period":"1809–1852","bioRu":"Писатель и драматург.",
     "bioEn":"Writer and playwright.","source":"https://feb-web.ru/"}
  ],
  "works": [
    {"id":"pride","authorId":"austen","titleRu":"Гордость и предубеждение",
     "titleEn":"Pride and Prejudice","date":"1813","genreRu":"Роман",
     "genreEn":"Novel","source":"https://www.gutenberg.org/ebooks/1342","noteRu":""},
    {"id":"souls","authorId":"gogol","titleRu":"Мёртвые души","titleEn":"Dead Souls",
     "date":"1842","genreRu":"Поэма","genreEn":"Prose poem",
     "source":"https://www.gutenberg.org/ebooks/1081","noteRu":""}
  ]
}
''';
}

void main() {
  testWidgets('searches titles across languages and opens the linked author', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _LibraryBundle(),
          child: const LiteratureCatalogPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Literature'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'мертвые души');
    await tester.pumpAndSettle();
    expect(find.text('Dead Souls'), findsOneWidget);
    expect(find.text('Pride and Prejudice'), findsNothing);
    await tester.tap(find.text('Dead Souls'));
    await tester.pumpAndSettle();
    expect(find.text('1842 · Prose poem'), findsOneWidget);
    await tester.tap(find.text('Nikolai Gogol'));
    await tester.pumpAndSettle();
    expect(find.text('Writer and playwright.'), findsOneWidget);
    expect(find.text('Dead Souls'), findsOneWidget);
    expect(find.text('Open source'), findsOneWidget);
  });

  testWidgets('author tab searches the titles by that author', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DefaultAssetBundle(
          bundle: _LibraryBundle(),
          child: const LiteratureCatalogPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Authors'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Pride');
    await tester.pumpAndSettle();
    expect(find.text('Jane Austen'), findsOneWidget);
    expect(find.text('Nikolai Gogol'), findsNothing);
  });
}
