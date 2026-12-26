import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/animal_atlas.dart';
import 'package:quiz_app/atlas_media.dart';
import 'package:quiz_app/fact_practice.dart';
import 'package:quiz_app/fact_practice_models.dart';

class _Bundle extends CachingAssetBundle {
  _Bundle([this.animalJson = _animalsJson]);

  final String animalJson;

  @override
  Future<ByteData> load(String key) async {
    throw FlutterError('No binary test asset for $key');
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key == 'assets/quizipedia/atlas_media.json') return '[]';
    if (key != 'assets/quizipedia/animals.json') {
      throw FlutterError('unexpected asset $key');
    }
    return animalJson;
  }
}

const _animalsJson = '''{
      "schema_version":"qm-animals/v1",
      "animals":[
        {"id":"beagle","name_ru":"Бигль","wiki_title":"Beagle","group_ru":"Собаки","kind_ru":"Порода","fact_ru":"Факт бигля","source_url":"https://example.test/beagle"},
        {"id":"poodle","name_ru":"Пудель","wiki_title":"Poodle","group_ru":"Собаки","kind_ru":"Порода","fact_ru":"Факт пуделя","source_url":"https://example.test/poodle"},
        {"id":"maine_coon","name_ru":"Мейн-кун","wiki_title":"Maine Coon","group_ru":"Кошки","kind_ru":"Порода","fact_ru":"Факт мейн-куна","source_url":"https://example.test/maine"},
        {"id":"siamese","name_ru":"Сиамская кошка","wiki_title":"Siamese","group_ru":"Кошки","kind_ru":"Порода","fact_ru":"Факт сиамской кошки","source_url":"https://example.test/siamese"},
        {"id":"goldfish","name_ru":"Золотая рыбка","wiki_title":"Goldfish","group_ru":"Рыбы","kind_ru":"Вид","fact_ru":"Факт золотой рыбки","source_url":"https://example.test/goldfish"},
        {"id":"clownfish","name_ru":"Оцеллярис","wiki_title":"Clownfish","group_ru":"Рыбы","kind_ru":"Вид","fact_ru":"Факт оцелляриса","source_url":"https://example.test/clownfish"},
        {"id":"budgerigar","name_ru":"Волнистый попугай","wiki_title":"Budgerigar","group_ru":"Птицы","kind_ru":"Вид","fact_ru":"Факт волнистого попугая","source_url":"https://example.test/budgie"},
        {"id":"macaw","name_ru":"Сине-жёлтый ара","wiki_title":"Macaw","group_ru":"Птицы","kind_ru":"Вид","fact_ru":"Факт ара","source_url":"https://example.test/macaw"},
        {"id":"lion","name_ru":"Лев","wiki_title":"Lion","group_ru":"Дикие млекопитающие","kind_ru":"Вид","fact_ru":"Факт льва","source_url":"https://example.test/lion"},
        {"id":"tiger","name_ru":"Тигр","wiki_title":"Tiger","group_ru":"Дикие млекопитающие","kind_ru":"Вид","fact_ru":"Факт тигра","source_url":"https://example.test/tiger"}
      ]
    }''';

Widget _app({
  BreedAtlas? breeds,
  _Bundle? assets,
  double textScale = 1,
  String? initialGroup,
}) {
  final bundle = assets ?? _Bundle();
  return DefaultAssetBundle(
    bundle: bundle,
    child: MaterialApp(
      locale: const Locale('ru'),
      supportedLocales: const [Locale('ru'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: AnimalsPage(
        bundle: bundle,
        breeds: breeds,
        initialGroup: initialGroup,
      ),
    ),
  );
}

void main() {
  // Read the real bundle before widget tests enter a fake async zone.
  test(
    'every production animal record has licensed media and a thumbnail',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final animals = await loadAnimals(rootBundle);
      expect(animals.length, greaterThanOrEqualTo(300));
      expect(animals.every((a) => a.highlightsRu.isNotEmpty), isTrue);
      for (final id in ['kakapo', 'addax', 'mountain_pygmy_possum']) {
        expect(animals.singleWhere((animal) => animal.id == id).isRare, isTrue);
      }

      final mediaRows = jsonDecode(
        await rootBundle.loadString('assets/quizipedia/atlas_media.json'),
      ) as List;
      final byScopeId = {
        for (final r in mediaRows.whereType<Map>())
          '${r['scope']}:${r['id']}': r,
      };
      final bundled = (await AssetManifest.loadFromAssetBundle(rootBundle))
          .listAssets()
          .toSet();
      for (final animal in animals) {
        final media = byScopeId['animals:${animal.id}'];
        expect(
          media,
          isNotNull,
          reason: 'Missing media for animal ${animal.id}',
        );
        for (final key in ['asset', 'thumbnail_asset']) {
          final path = media![key] as String;
          expect(bundled.contains(path), isTrue, reason: path);
          expect(File(path).lengthSync(), greaterThan(0), reason: path);
        }
      }
    },
  );

  test('animal facts retain every source-backed record', () async {
    final facts = animalStudyFacts(await loadAnimals(_Bundle()));
    expect(facts, hasLength(10));
    expect(facts.every((fact) => fact.scope == 'animals'), isTrue);
    expect(
      facts.every((fact) => fact.sources.single.url.startsWith('https://')),
      isTrue,
    );
  });

  test(
    'breed practice asks for the pictured breed and offers breed names',
    () async {
      final records = await loadAnimals(
        _Bundle(
          _animalsJson
              .replaceAll('Бигль', 'Бишон-фризе')
              .replaceAll('Beagle', 'Bichon Frise')
              .replaceAll('Факт бигля', 'Белая кудрявая шерсть бишон-фризе')
              .replaceAll('Пудель', 'Ликой')
              .replaceAll('Poodle', 'Lykoi')
              .replaceAll(
                'Факт пуделя',
                'Редкая шерсть роан и голая кожа вокруг глаз у ликоя',
              ),
        ),
      );
      final facts = animalStudyFacts(
        records.where(
          (record) => record.id == 'beagle' || record.id == 'poodle',
        ),
      );
      final lykoi = facts.singleWhere((fact) => fact.nameRu == 'Ликой');
      final question = buildFactQuestions(facts)
          .singleWhere((item) => item.fact.id == lykoi.id);

      expect(lykoi.isBreedPhoto, isTrue);
      expect(factQuestionPrompt(lykoi, russian: true), 'Какая порода на фото?');
      expect(
        question.options.map((choice) => choice.textRu),
        containsAll(['Бишон-фризе', 'Ликой']),
      );
    },
  );

  testWidgets('breed practice shows the animal image with the question', (
    tester,
  ) async {
    final facts = animalStudyFacts([
      const AnimalRecord(
        id: 'lykoi',
        nameRu: 'Ликой',
        wikiTitle: 'Lykoi',
        groupRu: 'Кошки',
        kindRu: 'Порода',
        factRu: 'Редкая шерсть роан у ликоя',
        sourceUrl: 'https://example.test/lykoi',
      ),
      const AnimalRecord(
        id: 'bichon_frise',
        nameRu: 'Бишон-фризе',
        wikiTitle: 'Bichon Frise',
        groupRu: 'Собаки',
        kindRu: 'Порода',
        factRu: 'Белая кудрявая шерсть бишон-фризе',
        sourceUrl: 'https://example.test/bichon',
      ),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ru'),
        supportedLocales: const [Locale('ru'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: FactPracticePage(scope: 'animals', facts: facts),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Поиск и фильтры'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Ликой');
    await tester.pumpAndSettle();
    final target = find.byKey(const Key('fact-open-animals.lykoi.fact'));
    await tester.ensureVisible(target);
    await tester.tap(target);
    await tester.pumpAndSettle();

    expect(find.text('Какая порода на фото?'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is AtlasMedia &&
            widget.scope == 'animals' &&
            widget.imageOnly,
      ),
      findsOneWidget,
    );
  });

  test(
    'catalogue rejects empty fields, duplicate IDs, and non-HTTPS sources',
    () async {
      final invalid = jsonDecode(_animalsJson) as Map<String, dynamic>;
      final animals = invalid['animals'] as List;

      (animals.first as Map<String, dynamic>)['name_ru'] = ' ';
      await expectLater(
        loadAnimals(_Bundle(jsonEncode(invalid))),
        throwsFormatException,
      );

      (animals.first as Map<String, dynamic>)['name_ru'] = 'Бигль';
      (animals[1] as Map<String, dynamic>)['id'] = 'beagle';
      await expectLater(
        loadAnimals(_Bundle(jsonEncode(invalid))),
        throwsFormatException,
      );

      (animals[1] as Map<String, dynamic>)['id'] = 'poodle';
      (animals.first as Map<String, dynamic>)['source_url'] =
          'http://example.test';
      await expectLater(
        loadAnimals(_Bundle(jsonEncode(invalid))),
        throwsFormatException,
      );
    },
  );

  testWidgets('phone exposes theory and practice above the breed list', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(361, 692));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(breeds: BreedAtlas.cats));
    await tester.pumpAndSettle();
    final practice = find.text('Практика');
    expect(practice.hitTestable(), findsOneWidget);
    expect(
      tester.getTopLeft(practice).dy,
      lessThan(
        tester.getTopLeft(find.byKey(const Key('animal-maine_coon'))).dy,
      ),
    );
  });

  testWidgets('breed routes open theory before the photo practice tab', (
    tester,
  ) async {
    await tester.pumpWidget(_app(breeds: BreedAtlas.dogs));
    await tester.pumpAndSettle();

    expect(find.text('Теория'), findsOneWidget);
    expect(find.text('Практика'), findsOneWidget);
    // Theory lists the same individually photographed breed records that the
    // practice deck will ask about; it must not start as a four-photo collage.
    expect(find.byKey(const Key('animal-beagle')), findsOneWidget);
    expect(find.byKey(const Key('animal-poodle')), findsOneWidget);

    await tester.tap(find.text('Практика'));
    await tester.pumpAndSettle();
    expect(find.byType(FactPracticePage), findsOneWidget);
  });

  testWidgets('desktop breed cards share a row and show larger photographs', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1536, 825));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_app(breeds: BreedAtlas.dogs));
    await tester.pumpAndSettle();
    final beagle = find.byKey(const Key('animal-beagle'));
    final poodle = find.byKey(const Key('animal-poodle'));
    expect(tester.getTopLeft(beagle).dy, tester.getTopLeft(poodle).dy);
    final image = find.descendant(
      of: beagle,
      matching: find.byType(AtlasMedia),
    );
    expect(tester.getSize(image).width, greaterThanOrEqualTo(96));
    expect(tester.widget<AtlasMedia>(image).preferFullAsset, isTrue);
    expect(find.text('Практика').hitTestable(), findsOneWidget);
  });

  testWidgets('wide animal cards fit two lines of each label at large text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(850, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final bundle = _Bundle(
      _animalsJson
          .replaceAll('Собаки', 'Очень длинное название группы животных')
          .replaceFirst('Бигль', 'Очень длинное название породы собак'),
    );
    await tester.pumpWidget(_app(assets: bundle, textScale: 2));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('animal-beagle')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('group filter distinguishes breeds from species records', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    expect(find.text('Все (10)'), findsOneWidget);
    expect(find.byKey(const Key('animal-heading-Собаки')), findsOneWidget);

    await tester.tap(find.byKey(const Key('animal-topic')));
    await tester.pumpAndSettle();
    final fishTopic = find.byKey(const Key('animal-group-Рыбы'));
    await tester.tap(
      find.ancestor(of: fishTopic, matching: find.byType(InkWell)).first,
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('animal-goldfish')), findsOneWidget);
    expect(find.byKey(const Key('animal-beagle')), findsNothing);
    expect(find.text('Вид · Рыбы'), findsNWidgets(2));

    await tester.tap(find.widgetWithText(FilledButton, 'Тренировка по теме'));
    await tester.pumpAndSettle();
    final practice = tester.widget<FactPracticePage>(
      find.byType(FactPracticePage),
    );
    expect(practice.entityIds, {'goldfish', 'clownfish'});
    expect(practice.facts, hasLength(10));
  });

  testWidgets('a fish deep link opens with fish selected', (tester) async {
    await tester.pumpWidget(_app(initialGroup: 'Рыбы'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('animal-goldfish')), findsOneWidget);
    expect(find.byKey(const Key('animal-clownfish')), findsOneWidget);
    expect(find.byKey(const Key('animal-lion')), findsNothing);
  });

  testWidgets('search opens a source-linked detail with image fallback', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('animal-search')), 'Бигль');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('animal-beagle')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('animal-details')), findsOneWidget);
    expect(find.text('Факт бигля'), findsOneWidget);
    expect(find.text('Подробнее о животном'), findsOneWidget);
  });
}
