import 'quiz_emblem.dart';

import 'package:quiz_app/quiz_outcome.dart';

import 'team_profile.dart';
import 'quiz_chapters.dart';

import 'package:go_router/go_router.dart';

import 'catalog_tags.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'animal_atlas.dart';
import 'childhood_photo_pair.dart';
import 'learning_topic.dart';
import 'playable_counts.dart';
import 'glass.dart';
import 'ui_text.dart';

part 'landmark_reader.dart';

enum _PictureTopic {
  cats('Породы кошек', 'Cat breeds'),
  dogs('Породы собак', 'Dog breeds'),
  birds('Птицы', 'Birds'),
  animals('Животные', 'Animals'),
  flags('Страны по флагам', 'Countries by flag'),
  landmarks('Достопримечательности', 'Landmarks'),
  cars('Марки автомобилей', 'Car makes'),
  plants('Растения', 'Plants'),
  athletes('Известные спортсмены', 'Famous athletes'),
  sportsTeams('Команды и клубы', 'Teams and clubs'),
  worldDishes('Блюда мира', 'World dishes'),
  pasta('Виды пасты', 'Pasta shapes'),
  dumplings('Пельмени и вареники мира', 'Dumplings of the world'),
  salads('Виды салатов', 'Salads'),
  bread('Хлеб и лепёшки', 'Breads and flatbreads'),
  cocktails('Коктейли по составу', 'Cocktails by ingredients'),
  presenters('Телеведущие', 'TV presenters'),
  notablePeople('Известные люди', 'Notable people'),
  childhoodPhotos('Угадай по детскому фото', 'Guess from a childhood photo'),
  rarePlants('Редкие растения', 'Rare plants'),
  rareAnimals('Редкие животные', 'Rare animals'),
  paintings('Известные картины', 'Famous paintings'),
  painters('Художники', 'Painters'),
  works('Классика: произведение', 'Classical music: the work'),
  composers('Классика: композитор', 'Classical music: the composer'),
  performers('Классика: исполнитель', 'Classical music: the performer'),
  ariaWorks('Угадай арию', 'Name the aria'),
  songTitles('Угадай песню', 'Name the song'),
  songPerformers('Угадай исполнителя', 'Name the performer'),
  deviceTest('Угадай назначение', 'Guess the device’s purpose', isTest: true),
  artTest('Живопись', 'Painting', isTest: true),
  classicalTest('Классическая музыка', 'Classical music', isTest: true),
  operaTest('Опера', 'Opera', isTest: true),
  balletTest('Балет', 'Ballet', isTest: true);

  const _PictureTopic(this.ru, this.en, {this.isTest = false});
  final String ru, en;
  final bool isTest;
  bool get isSongs => this == songTitles || this == songPerformers;
  bool get isAudio =>
      isSongs ||
      this == ariaWorks ||
      this == works ||
      this == composers ||
      this == performers;
  String? get questionRu => switch (this) {
    childhoodPhotos => 'Кто на детской фотографии?',
    athletes || presenters || notablePeople => 'Кто на фотографии?',
    cars => 'Какая это марка автомобиля?',
    pasta => 'Как называется эта форма пасты?',
    dumplings => 'Как называется это блюдо?',
    salads => 'Как называется этот салат?',
    bread => 'Как называется этот хлеб?',
    cocktails => 'Какой коктейль готовят из этих ингредиентов?',
    sportsTeams => 'Какая сборная или чей стадион на фото?',
    ariaWorks => 'Какая ария звучит?',
    songTitles => 'Какая песня звучит?',
    songPerformers => 'Кто исполняет этот фрагмент?',
    _ => null,
  };
  String? get questionEn => switch (this) {
    childhoodPhotos => 'Who is in this childhood photo?',
    athletes || presenters || notablePeople => 'Who is in the photo?',
    cars => 'Which car make is this?',
    pasta => 'What is this pasta shape called?',
    dumplings => 'What is this dish called?',
    salads => 'Which salad is described?',
    bread => 'Which bread is shown?',
    cocktails => 'Which cocktail uses these ingredients?',
    sportsTeams => 'Which team or home venue is shown?',
    ariaWorks => 'Which aria is playing?',
    songTitles => 'Which song is playing?',
    songPerformers => 'Who performs this excerpt?',
    _ => null,
  };
}

class PictureEntry {
  const PictureEntry({
    required this.name,
    this.asset,
    this.imageUrl,
    this.flag,
    this.audio,
    this.prompt,
    this.questionId,
    this.parentKey,
    this.tagId,
    this.choices,
    this.illustration,
    this.reveal,
    this.lyrics,
    this.lyricsSource = '',
    this.portraitSource = '',
    this.portraitCredit = '',
    this.artist = '',
    this.artistSource = '',
    this.collection = '',
    this.durationSeconds,
    this.fact = '',
    this.source = '',
    this.factSource = '',
    this.credit = '',
    this.licenseUrl = '',
    this.locationLabel = '',
    this.region = '',
    this.comparisonGroup = '',
    this.genderKey,
    this.year,
  });

  final String locationLabel;
  final String name, fact, source, credit, licenseUrl, region, comparisonGroup;
  final String lyricsSource, portraitSource, portraitCredit, factSource;
  final String artist, artistSource, collection;
  final int? year, durationSeconds;

  /// A visual accompaniment for an audio entry. It is deliberately separate
  /// from [audio], so a recording can keep its own asset path.
  final String? asset, flag, audio, prompt, imageUrl, illustration, lyrics;
  final String? parentKey, questionId, tagId, genderKey;
  String get questionKey => questionId ?? prompt ?? name;
  final List<String>? choices;
  final WidgetBuilder? reveal;
}

bool _performanceTopic(_PictureTopic topic) =>
    topic == _PictureTopic.works ||
    topic == _PictureTopic.composers ||
    topic == _PictureTopic.performers ||
    topic == _PictureTopic.ariaWorks ||
    topic == _PictureTopic.classicalTest ||
    topic == _PictureTopic.operaTest ||
    topic == _PictureTopic.balletTest;

Uri _youtubePerformanceSearch(PictureEntry entry) => Uri.https(
  'www.youtube.com',
  '/results',
  {'search_query': '${entry.name} ${entry.fact}'.trim()},
);

typedef PictureQuestion = ({PictureEntry answer, List<String> options});

Map<String, PictureEntry> _pictureOptions(List<PictureEntry> entries) {
  final used = <String>{};
  return {
    for (final entry in entries)
      if (entry.audio == null && entry.prompt == null && entry.choices == null)
        if ((entry.flag ?? entry.imageUrl ?? entry.illustration ?? entry.asset)
            case final String visual when visual.isNotEmpty && used.add(visual))
          entry.name: entry,
  };
}

String? _sportFamily(String sport) => switch (sport) {
  'Плавание' ||
  'Параплавание' ||
  'Прыжки в воду' ||
  'Синхронное плавание' ||
  'Водное поло' => 'pool',
  'Хоккей' ||
  'Фигурное катание' ||
  'Шорт-трек' ||
  'Конькобежный спорт' ||
  'Кёрлинг' => 'ice',
  'Бобслей' || 'Санный спорт' || 'Скелетон' => 'sled',
  'Лыжные гонки' ||
  'Биатлон' ||
  'Горнолыжный спорт' ||
  'Фристайл' ||
  'Сноуборд' ||
  'Лыжное двоеборье' ||
  'Прыжки с трамплина' => 'snow',
  'Теннис' ||
  'Сквош' ||
  'Бадминтон' ||
  'Настольный теннис' ||
  'Теннис на колясках' => 'racket',
  'Бокс' || 'Борьба' || 'Дзюдо' || 'Тхэквондо' || 'Карате' => 'combat',
  'Баскетбол' ||
  'Волейбол' ||
  'Футбол' ||
  'Регби' ||
  'Гандбол' ||
  'Крикет' => 'team',
  'Гребля' || 'Гребной слалом' || 'Гребля на байдарках и каноэ' => 'rowing',
  _ => null,
};

List<PictureQuestion> buildPictureRound(
  List<PictureEntry> entries,
  Random random, {
  List<String> extraOptions = const [],
  List<PictureEntry> optionEntries = const [],
  int maxQuestions = 8,
  bool pictureOptionsOnly = false,
  String? questionGroup,
  Set<String>? promptKeys,
}) {
  final pictures = pictureOptionsOnly ? _pictureOptions(entries) : null;
  if (pictures != null && pictures.length < 4) return [];
  final shuffled = (pictures?.values ?? entries).toList()..shuffle(random);
  final distinct = {for (final entry in shuffled) entry.questionKey: entry}
      .values
      .toList();
  final details = {
    for (final entry in [...optionEntries, ...distinct])
      if (entry.parentKey == null) entry.name: entry,
  };
  final optionPool =
      pictures?.keys.toSet() ?? {...details.keys, ...extraOptions};
  if (optionPool.length < 4 && distinct.every((entry) => entry.choices == null))
    return [];
  // Filter prompts only. A small discipline may need alternatives from
  // neighbouring sports, even when every question belongs to that discipline.
  if (promptKeys != null)
    distinct.removeWhere((e) => !promptKeys.contains(e.questionKey));
  if (questionGroup != null)
    distinct.removeWhere((e) => e.comparisonGroup != questionGroup);
  final genderCounts = <String, int>{};
  for (final name in optionPool) {
    final key = details[name]?.genderKey;
    if (key != null) genderCounts.update(key, (n) => n + 1, ifAbsent: () => 1);
  }
  distinct.removeWhere(
    (e) =>
        e.choices == null &&
        e.genderKey != null &&
        (e.genderKey!.isEmpty || (genderCounts[e.genderKey] ?? 0) < 4),
  );
  final songs = distinct.any((entry) => entry.region.isNotEmpty);
  final chosen = songs
      ? {
          ...distinct.where((e) => e.region == 'ru').take(maxQuestions ~/ 2),
          ...distinct.where((e) => e.region == 'world').take(maxQuestions ~/ 2),
          ...distinct,
        }.take(maxQuestions).toList()
      : distinct.take(maxQuestions).toList();
  if (songs) chosen.shuffle(random);

  int relevance(PictureEntry answer, String name) {
    final other = details[name];
    if (other == null) return 0;
    final sameGroup =
        answer.comparisonGroup.isNotEmpty &&
        answer.comparisonGroup == other.comparisonGroup;
    final sameRegion =
        answer.region.isNotEmpty && answer.region == other.region;
    final related =
        answer.genderKey != null &&
        _sportFamily(answer.comparisonGroup) != null &&
        _sportFamily(answer.comparisonGroup) ==
            _sportFamily(other.comparisonGroup);
    final year = answer.year;
    final otherYear = other.year;
    final distance = year == null || otherYear == null
        ? 100
        : (year - otherYear).abs();
    return (sameGroup
            ? 300
            : related || sameRegion
            ? 150
            : 0) +
        (100 - distance.clamp(0, 100));
  }

  List<String> distractors(PictureEntry answer) {
    final available =
        optionPool
            .where(
              (name) =>
                  name != answer.name &&
                  (answer.genderKey == null ||
                      details[name]?.genderKey == answer.genderKey),
            )
            .toList()
          ..shuffle(random);
    if (answer.comparisonGroup.isNotEmpty ||
        answer.region.isNotEmpty ||
        answer.year != null) {
      available.sort(
        (a, b) => relevance(answer, b).compareTo(relevance(answer, a)),
      );
    }
    // Keep a focused set when the only extra answers are unrelated.
    if (answer.genderKey == null &&
        available.length >= 4 &&
        relevance(answer, available[2]) > 0) {
      return available
          .take(5)
          .takeWhile((name) => relevance(answer, name) > 0)
          .toList();
    }
    return available.take(5).toList();
  }

  return [
    for (final answer in chosen)
      if (optionPool.length >= 4 || answer.choices != null)
        (
          answer: answer,
          options: [
            ...(answer.choices ?? [answer.name, ...distractors(answer)]),
          ]..shuffle(random),
        ),
  ];
}

// Companion questions refer to a stable prompt key, never to a row number.
// The additional readings are currently available in Russian.
Future<List<PictureEntry>> _entries(
  AssetBundle bundle,
  _PictureTopic topic,
  bool ru,
) async {
  final originals = await _originalEntries(bundle, topic, ru);
  if (!ru ||
      !const {
        'worldDishes',
        'sportsTeams',
        'cats',
        'bread',
        'flags',
        'dumplings',
        'cocktails',
        'dogs',
        'plants',
        'animals',
        'pasta',
        'rareAnimals',
        'landmarks',
        'athletes',
        'birds',
        'rarePlants',
        'salads',
        'cars',
      }.contains(topic.name))
    return originals;
  final data = jsonDecode(
    await bundle.loadString('assets/quizipedia/topic_challenges.json'),
  ) as Map;
  final byKey = {for (final e in originals) e.questionKey: e};
  return [
    ...originals,
    for (final item in data[topic.name] as List)
      if (byKey[item[0]] case final base?)
        PictureEntry(
          parentKey: base.questionKey,
          // Keep the original photo and attribution on follow-up questions.
          asset: base.asset,
          imageUrl: base.imageUrl,
          illustration: base.illustration,
          source: base.source,
          licenseUrl: base.licenseUrl,
          credit: base.credit,
          questionId: 'detail:${item[1]}',
          prompt: item[1] as String,
          name: item[2][0] as String,
          choices: (item[2] as List).cast<String>(),
          fact: item[3] as String,
          factSource: item[4] as String,
          comparisonGroup: base.comparisonGroup,
        ),
  ];
}

/// Editorial additions keyed by the exact image used in a collection.
/// Unlike a collection-wide introduction, each paragraph belongs to the
/// specimen or object the learner is about to practise.
Future<Map<String, List<String>>> _loadCollectionReading(
  AssetBundle bundle,
) async {
  try {
    final raw = await bundle.loadString(
      'assets/quizipedia/collection-reading.json',
    );
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return {
      for (final entry in data.entries)
        if (entry.value is List)
          entry.key: (entry.value as List).whereType<String>().toList(
            growable: false,
          ),
    };
  } catch (_) {
    // A card keeps its own sourced fact when the optional editorial pack is
    // unavailable, rather than substituting generic prose.
    return const {};
  }
}

Future<List<PictureEntry>> _originalEntries(
  AssetBundle bundle,
  _PictureTopic topic,
  bool ru,
) async {
  Future<dynamic> read(String name) async =>
      jsonDecode(await bundle.loadString('assets/quizipedia/$name.json'));
  String value(dynamic row, String field) => row[field]?.toString() ?? '';
  String local(dynamic row, String field) =>
      value(row, '${field}_${ru ? 'ru' : 'en'}');

  Future<List<PictureEntry>> extraPhotos() async => [
    for (final row in await read('picture_places_and_cars') as List)
      if (row['kind'] == topic.name)
        PictureEntry(
          name: local(row, 'name'),
          asset: value(row, 'asset'),
          fact: local(row, 'fact'),
          factSource: value(row, 'source'),
          source: value(row, 'photo_source'),
          licenseUrl: value(row, 'license_url'),
          credit: '${value(row, 'credit')} · ${value(row, 'license')}',
        ),
  ];

  final peopleCollection = switch (topic) {
    _PictureTopic.athletes => 'athletes',
    _PictureTopic.childhoodPhotos => 'childhoodPhotos',
    _PictureTopic.presenters || _PictureTopic.notablePeople => 'notablePeople',
    _ => null,
  };
  final people = peopleCollection == null
      ? null
      : (await CatalogTagIndex.load(bundle)).collections[peopleCollection];
  if (topic == _PictureTopic.childhoodPhotos) {
    return [
      for (final row in await read('childhood_photos') as List)
        PictureEntry(
          name: local(row, 'name'),
          tagId:
              (row['article_id'] ?? row['id'] ?? row['asset'] ?? row['name_en'])
                  as String?,
          genderKey: people?[row['id']]?.genderKey ?? '',
          asset: value(row['child'], 'asset'),
          source: value(row['child'], 'source'),
          credit: value(row['child'], 'credit'),
          licenseUrl: value(row['child'], 'license_url'),
          comparisonGroup: local(row, 'caption').split(' · ').first,
          year: int.tryParse(local(row, 'caption').split(' · ').last),
          reveal: (_) => Center(
            child: SizedBox(
              width: 220,
              child: ChildhoodPortrait(
                name: local(row, 'name'),
                title: ru ? 'Во взрослом возрасте' : 'Adulthood'.tr,
                photo: (row['adult'] as Map).cast<String, String>(),
                ru: ru,
              ),
            ),
          ),
        ),
    ];
  }

  if (topic.isTest) {
    final tests = await read('culture_tests') as Map;
    return [
      for (final row in tests[topic.name] as List)
        PictureEntry(
          prompt: row[0] as String,
          choices: (row[1] as List).cast<String>(),
          name: row[1][0] as String,
          fact: row[2] as String,
          source: row[3] as String,
        ),
    ];
  }

  if (topic.isSongs) {
    final tracks = await read('picture_songs') as List;
    return [
      for (final row in tracks)
        if (topic == _PictureTopic.songTitles ||
            local(row, 'performer').isNotEmpty)
          PictureEntry(
            name: local(
              row,
              topic == _PictureTopic.songTitles ? 'name' : 'performer',
            ),
            audio: value(row, 'asset'),
            lyrics: local(row, 'lyrics').isNotEmpty
                ? local(row, 'lyrics')
                : value(row, 'lyrics_${ru ? 'en' : 'ru'}'),
            lyricsSource: value(row, 'lyrics_source'),
            durationSeconds: int.tryParse(value(row, 'seconds')),
            fact: local(row, 'fact'),
            source: value(row, 'source'),
            licenseUrl: value(row, 'license_url'),
            region: value(row, 'region'),
            choices:
                (row["${topic == _PictureTopic.songTitles ? 'song' : 'performer'}_choices_${ru ? 'ru' : 'en'}"]
                        as List)
                    .cast<String>(),
            credit: ru
                ? "${value(row, 'credit')} · ${value(row, 'license')} · Сокращено до ${row['seconds']} с"
                : "${value(row, 'credit')} · ${value(row, 'license')} · ${uiText('Trimmed to {0} s', [row['seconds']])}",
          ),
    ];
  }

  if (topic.isAudio) {
    final tracks = await read('picture_classical') as List;
    return [
      for (final row in tracks)
        if ((topic != _PictureTopic.performers ||
                value(row, 'performer').isNotEmpty) &&
            (topic != _PictureTopic.ariaWorks || value(row, 'kind') == 'aria'))
          PictureEntry(
            name: switch (topic) {
              _PictureTopic.composers => local(row, 'composer'),
              _PictureTopic.performers => value(row, 'performer'),
              _ => local(row, 'name'),
            },
            audio: value(row, 'asset'),
            durationSeconds: int.tryParse(value(row, 'duration_s')),
            illustration: value(row, 'image_asset').isEmpty
                ? value(row, 'portrait_asset')
                : value(row, 'image_asset'),
            imageUrl: value(row, 'image_url'),
            portraitSource: value(row, 'portrait_source'),
            portraitCredit: [
              value(row, 'portrait_credit'),
              value(row, 'portrait_license'),
            ].where((part) => part.isNotEmpty).join(' · '),
            comparisonGroup: topic == _PictureTopic.works
                ? local(row, 'composer')
                : value(row, 'kind'),
            fact: [
              local(row, 'composer'),
              local(row, 'name'),
              local(row, 'fact'),
            ].where((part) => part.isNotEmpty).join(' · '),
            source: value(row, 'source'),
            licenseUrl: value(row, 'license_url'),
            credit: [
              value(row, 'performer'),
              value(row, 'credit'),
              value(row, 'license'),
              ru
                  ? 'Фрагмент записи, ${row['duration_s']} с'
                  : "${row['duration_s']}-second excerpt",
            ].where((part) => part.isNotEmpty).join(' · '),
          ),
    ];
  }

  if (topic == _PictureTopic.plants || topic == _PictureTopic.rarePlants) {
    final rare = topic == _PictureTopic.rarePlants;
    final rows = [
      ...(await read(rare ? 'picture_rare_plants' : 'picture_plants') as List),
      if (!rare) ...await read('picture_rare_plants') as List,
    ];
    return [
      for (final row in rows)
        PictureEntry(
          name: local(row, 'name'),
          tagId:
              (row['article_id'] ?? row['id'] ?? row['asset'] ?? row['name_en'])
                  as String?,
          asset: value(row, 'asset'),
          fact: rare
              ? "${value(row, 'latin')} · ${local(row, 'fact')}"
              : value(row, 'fact'),
          comparisonGroup: value(row, 'comparison_group'),
          source: value(row, 'source'),
          licenseUrl: value(row, 'license_url'),
          credit: value(row, 'credit'),
        ),
    ];
  }

  if (topic == _PictureTopic.athletes || topic == _PictureTopic.sportsTeams) {
    final rows =
        (await read(
              topic == _PictureTopic.athletes
                  ? 'sports_athletes'
                  : 'sports_teams',
            ) as List)
            .cast<Map<String, dynamic>>()
            .where((row) => row['photo_quiz'] != false)
            .toList();
    final groupCounts = <String, int>{};
    for (final row in rows) {
      groupCounts.update(
        value(row, 'comparison_group'),
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    return [
      for (final row in rows)
        if ((groupCounts[value(row, 'comparison_group')] ?? 0) >= 4)
          PictureEntry(
            name: local(row, 'name'),
            tagId:
                (row['article_id'] ??
                        row['id'] ??
                        row['asset'] ??
                        row['name_en'])
                    as String?,
            genderKey: peopleCollection == null
                ? null
                : people?[row['article_id']]?.genderKey ?? '',
            year: people?[row['article_id']]?.birthYear,
            asset: value(row, 'asset'),
            fact: ru ? local(row, 'fact') : local(row, 'caption'),
            comparisonGroup: value(row, 'comparison_group'),
            source: value(row, 'source'),
            credit: value(row, 'credit'),
            licenseUrl: value(row, 'license_url'),
          ),
    ];
  }

  final collection = switch (topic) {
    _PictureTopic.pasta ||
    _PictureTopic.dumplings ||
    _PictureTopic.salads ||
    _PictureTopic.bread => ('food_varieties', topic.name),
    _PictureTopic.presenters => ('notable_people', 'tv'),
    _PictureTopic.notablePeople => ('notable_people', 'notable'),
    _PictureTopic.cocktails => ('study_drinks', 'cocktail'),
    _ => null,
  };
  if (collection != null) {
    final (asset, kind) = collection;
    return [
      for (final row in await read(asset) as List)
        if (value(row, 'kind') == kind &&
            (topic != _PictureTopic.cocktails ||
                local(row, 'prompt').isNotEmpty))
          for (final clue in [
            local(row, 'prompt'),
            if (local(row, 'extra_prompt').isNotEmpty)
              local(row, 'extra_prompt'),
          ])
            PictureEntry(
              name: local(row, 'name'),
              tagId:
                  (row['article_id'] ??
                          row['id'] ??
                          row['asset'] ??
                          row['name_en'])
                      as String?,
              genderKey: peopleCollection == null
                  ? null
                  : people?[row['asset']]?.genderKey ?? '',
              year: people?[row['asset']]?.birthYear,
              asset: value(row, 'asset'),
              prompt: clue.isEmpty ? null : clue,
              fact: local(row, 'fact'),
              comparisonGroup: value(row, 'comparison_group'),
              source: topic == _PictureTopic.cocktails
                  ? value(row, 'source')
                  : value(row, 'photo_source'),
              factSource: topic == _PictureTopic.cocktails
                  ? value(row, 'practice_source')
                  : value(row, 'source'),
              credit: value(row, 'credit'),
              licenseUrl: value(row, 'license_url'),
            ),
    ];
  }

  if (topic == _PictureTopic.worldDishes) {
    return [
      for (final row in await read('world_dishes') as List)
        PictureEntry(
          name: local(row, 'name'),
          tagId:
              (row['article_id'] ?? row['id'] ?? row['asset'] ?? row['name_en'])
                  as String?,
          asset: value(row, 'asset'),
          fact: local(row, 'caption'),
          comparisonGroup: value(row, 'comparison_group'),
          source: value(row, 'source'),
          licenseUrl: value(row, 'license_url'),
          credit: value(row, 'credit'),
        ),
    ];
  }

  if (topic == _PictureTopic.paintings || topic == _PictureTopic.painters) {
    return [
      for (final row in await read('picture_paintings') as List)
        PictureEntry(
          questionId: topic == _PictureTopic.painters ? value(row, 'id') : null,
          name: topic == _PictureTopic.painters
              ? value(row, ru ? 'artist' : 'artist_en')
              : value(row, ru ? 'name' : 'name_en'),
          asset: value(row, 'asset'),
          comparisonGroup: topic == _PictureTopic.paintings
              ? value(row, 'artist')
              : '',
          year: int.tryParse(
            RegExp(r'\d{4}').firstMatch(value(row, 'date'))?.group(0) ?? '',
          ),
          fact: [
            value(row, ru ? 'artist' : 'artist_en'),
            value(row, ru ? 'name' : 'name_en'),
            value(row, 'date'),
            local(row, 'fact'),
          ].where((part) => part.isNotEmpty).join(' · '),
          artist: value(row, ru ? 'artist' : 'artist_en'),
          artistSource: value(row, 'source'),
          collection: value(row, 'institution').isEmpty
              ? 'The Metropolitan Museum of Art'
              : value(row, 'institution'),
          source: value(row, 'source'),
          licenseUrl: 'https://creativecommons.org/publicdomain/zero/1.0/',
          credit: [
            row['institution'] ?? 'The Metropolitan Museum of Art',
            value(row, 'license'),
          ].join(' · '),
        ),
    ];
  }

  if (topic == _PictureTopic.flags || topic == _PictureTopic.landmarks) {
    final catalog = await read('catalog') as Map;
    if (topic == _PictureTopic.flags) {
      final stories = await read('flag_stories') as Map;
      final suffix = ru ? '' : '_en';
      final flags = (await read('country_flag_images') as Map)['flags'] as Map;
      final countries =
          (await read('country_facts') as Map)['countries'] as List;
      final factsById = {
        for (final row in countries.cast<Map>()) row['id']: row,
      };
      return [
        for (final row in catalog['countries'] as List)
          if (flags[row['id']] case final String flag)
            PictureEntry(
              name: ru ? local(row, 'name') : local(row, 'name').trName,
              flag: flag,
              fact: stories[row['id']] == null
                  ? ''
                  : "${stories[row['id']]['date$suffix']}\n${stories[row['id']]['meaning$suffix']}",
              factSource:
                  stories[row['id']]?['sources']?.first as String? ?? '',
              region: factsById[row['id']]?['region'] as String? ?? '',
              comparisonGroup:
                  factsById[row['id']]?['subregion'] as String? ?? '',
              source: 'https://flagcdn.com/',
              credit: 'Flagpedia / FlagCDN',
            ),
      ];
    }
    final credits = {
      for (final row in catalog['credits'] as List) row['id']: row,
    };
    final extra = await extraPhotos();
    // A few places have a second photograph of their own; show each place once.
    final repeated = {for (final entry in extra) entry.name};
    final landmarkRows = (catalog['landmarks'] as List).cast<Map>();
    return [
      for (final row in landmarkRows)
        if (credits[row['credit_id']] is Map &&
            !repeated.contains(local(row, 'name')))
          PictureEntry(
            name: local(row, 'name'),
            tagId:
                (row['article_id'] ??
                        row['id'] ??
                        row['asset'] ??
                        row['name_en'])
                    as String?,
            asset: value(row, 'image_asset'),
            fact: ru && row['id'] == 'angkor-wat'
                ? 'Издалека Ангкор-Ват похож на гору. Так и задумано. Башни храма изображают вершины священной горы Меру, а широкий ров вокруг стен напоминает об окружающем её океане. Чтобы попасть к центру, посетитель пересекает воду и поднимается с одной террасы на следующую.\n\nВ галереях меняется сам способ смотреть на храм. Вблизи вместо силуэта видны длинные каменные рельефы. На одном из них боги и асуры тянут в разные стороны гигантского змея, обвитого вокруг горы. Так мастера изобразили миф о пахтании Молочного океана и поиске напитка бессмертия.'
                : local(row, 'explanation'),
            factSource: row['id'] == 'angkor-wat'
                ? 'https://smarthistory.org/angkor-wat/'
                : value(row, 'source_url'),
            locationLabel: [
              for (final country in catalog['countries'] as List)
                if (country['id'] == row['country_iso2'])
                  local(country, 'name'),
              local(row, 'city'),
            ].where((e) => e.isNotEmpty).toSet().join(' · '),
            source: value(credits[row['credit_id']], 'source_url'),
            credit:
                '${value(credits[row['credit_id']], 'attribution')} · ${value(credits[row['credit_id']], 'license')}',
          ),
      ...extra,
    ];
  }

  final cars = topic == _PictureTopic.cars;
  final media = {
    for (final row in await read('atlas_media') as List)
      if (row['scope'] == (cars ? 'brands' : 'animals') && row['cell'] == null)
        row['id']: row,
  };
  PictureEntry fromMedia(
    dynamic photo,
    String name,
    String fact, {
    String group = '',
  }) => PictureEntry(
    name: name,
    asset: value(photo, 'asset'),
    fact: fact,
    comparisonGroup: group,
    source: value(photo, 'source_url'),
    licenseUrl: value(photo, 'license_url'),
    credit: [
      value(photo, 'attribution'),
      value(photo, 'license'),
    ].where((part) => part.isNotEmpty).join(' · '),
  );
  if (cars) {
    // Standalone emblems without the full brand name in the picture.
    const ids = {
      'audi',
      'bmw',
      'ferrari',
      'toyota',
      'honda',
      'mercedes_benz',
      'lexus',
      'mini',
      'porsche',
      'tesla',
      'volkswagen',
    };
    return [
      for (final row in (await read('brands') as Map)['brands'] as List)
        if (ids.contains(row['id']))
          if (media[row['id']] case final Map photo)
            fromMedia(photo, value(row, 'name'), local(row, 'country')),
      ...await extraPhotos(),
    ];
  }
  final group = switch (topic) {
    _PictureTopic.cats => 'Кошки',
    _PictureTopic.dogs => 'Собаки',
    _PictureTopic.birds => 'Птицы',
    _ => null,
  };
  return [
    for (final animal in await loadAnimals(bundle))
      if (topic == _PictureTopic.rareAnimals
          ? animal.isRare &&
                !const {"Рыбы", "Насекомые"}.contains(animal.groupRu)
          : (group == null
                ? animal.kindRu == 'Вид' &&
                      !const {
                        'Птицы',
                        'Рыбы',
                        'Насекомые',
                      }.contains(animal.groupRu)
                : animal.groupRu == group))
        if (media[animal.id] case final Map photo)
          fromMedia(
            photo,
            ru ? animal.nameRu : animal.nameEn,
            ru ? animal.factRu : '',
            group: topic == _PictureTopic.rareAnimals ? animal.groupRu : '',
          ),
  ];
}

class PictureQuizPage extends StatelessWidget {
  const PictureQuizPage({super.key, this.textTests = false});

  static Future<List<PictureEntry>> collectionEntries(
    AssetBundle bundle,
    String kind,
    bool ru,
  ) async {
    final rows = await _entries(bundle, _PictureTopic.values.byName(kind), ru);
    // A second quiz prompt about the same photo is not a second specimen.
    final seen = <(String, String?)>{};
    return [
      for (final row in rows)
        if (row.parentKey != null || seen.add((row.name, row.asset))) row,
    ];
  }

  static Widget? collectionImage(PictureEntry entry, bool ru) =>
      _entryVisual(entry, ru);
  final bool textTests;

  static Iterable<({String id, String title, String topic})> games(
    bool ru,
  ) sync* {
    for (final game in _PictureTopic.values) {
      final topic = switch (game) {
        _PictureTopic.flags || _PictureTopic.landmarks => 'География',
        _PictureTopic.cats ||
        _PictureTopic.dogs ||
        _PictureTopic.birds ||
        _PictureTopic.animals ||
        _PictureTopic.plants ||
        _PictureTopic.rarePlants ||
        _PictureTopic.rareAnimals => 'Природа',
        _PictureTopic.worldDishes ||
        _PictureTopic.pasta ||
        _PictureTopic.dumplings ||
        _PictureTopic.salads ||
        _PictureTopic.bread ||
        _PictureTopic.cocktails => 'Гастрономия',
        _PictureTopic.athletes || _PictureTopic.sportsTeams => 'Спорт',
        _PictureTopic.presenters ||
        _PictureTopic.notablePeople ||
        _PictureTopic.childhoodPhotos => 'Люди',
        _PictureTopic.paintings ||
        _PictureTopic.painters ||
        _PictureTopic.artTest ||
        _PictureTopic.balletTest => 'Искусство',
        _PictureTopic.cars || _PictureTopic.deviceTest => 'Техника',
        _PictureTopic.works ||
        _PictureTopic.composers ||
        _PictureTopic.performers ||
        _PictureTopic.ariaWorks ||
        _PictureTopic.songTitles ||
        _PictureTopic.songPerformers ||
        _PictureTopic.classicalTest ||
        _PictureTopic.operaTest => 'Музыка',
      };
      yield (id: game.name, title: ru ? game.ru : game.en.tr, topic: topic);
    }
  }

  static Widget? play(BuildContext context, String id, {String? group}) {
    final game = _PictureTopic.values
        .where((value) => value.name == id)
        .firstOrNull;
    return game == null
        ? null
        : _PictureRound(
            topic: game,
            group: group,
            ru: Localizations.localeOf(context).languageCode == 'ru',
          );
  }

  static Widget tagRound(
    BuildContext context,
    List<CatalogQuestion> questions,
  ) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return _PictureRound(
      topic: _PictureTopic.artTest,
      title: ru ? 'Квиз по тегам' : 'Quiz by tags'.tr,
      ru: ru,
      fullRound: true,
      entries: [
        for (final q in questions)
          PictureEntry(
            name: q.answer,
            asset: q.photo?.asset,
            credit: q.photo?.credit ?? '',
            licenseUrl: q.photo?.license ?? '',
            factSource: q.photo == null ? '' : q.source?.toString() ?? '',
            fact: q.fact ?? '',
            questionId: q.id,
            prompt: q.prompt,
            choices: q.choices,
            source: q.photo?.source ?? q.source?.toString() ?? '',
          ),
      ],
    );
  }

  static Widget childhoodRound(BuildContext context) => _PictureRound(
    topic: _PictureTopic.childhoodPhotos,
    ru: Localizations.localeOf(context).languageCode == 'ru',
  );

  static Widget collectionRound(
    BuildContext context,
    String collection, {
    String? group,
    bool startInPractice = false,
  }) => _PictureTopicPage(
    topic: switch (collection) {
      'arias' => _PictureTopic.ariaWorks,
      'classical' => _PictureTopic.works,
      'paintings' => _PictureTopic.paintings,
      'devices' => _PictureTopic.deviceTest,
      'animals' => _PictureTopic.rareAnimals,
      'athletes' => _PictureTopic.athletes,
      'sports-teams' => _PictureTopic.sportsTeams,
      'world-dishes' => _PictureTopic.worldDishes,
      'pasta' => _PictureTopic.pasta,
      'dumplings' => _PictureTopic.dumplings,
      'salad-varieties' => _PictureTopic.salads,
      'bread' => _PictureTopic.bread,
      'cocktails' => _PictureTopic.cocktails,
      'presenters' => _PictureTopic.presenters,
      'notable-people' => _PictureTopic.notablePeople,
      'rare-plants' => _PictureTopic.rarePlants,
      _ => throw ArgumentError.value(collection),
    },
    ru: Localizations.localeOf(context).languageCode == 'ru',
    group: group,
    startInPractice: startInPractice,
  );

  static Widget indexedArtRound(
    BuildContext context,
    List<Map<String, dynamic>> works, {
    required bool artist,
    List<Map<String, dynamic>> alternateWorks = const [],
  }) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    PictureEntry toEntry(Map<String, dynamic> work) {
      final description = work['info'] as String;
      final date = RegExp(r'\d{4}').firstMatch(description)?.group(0);
      return PictureEntry(
        name: artist
            ? (ru ? work['by'] : work['artist_en']) as String
            : ((ru ? work['title_ru'] : null) ?? work['title']) as String,
        questionId: artist ? work['image'] as String : null,
        comparisonGroup: artist ? '' : work['by'] as String,
        year: date == null ? null : int.tryParse(date),
        imageUrl: (work['image'] as String).replaceFirst(
          '!144,144',
          '!720,720',
        ),
        fact: "${work['by']} · ${work['title']} · $description",
        artist: (ru ? work['by'] : work['artist_en']) as String,
        artistSource: work['url'] as String,
        collection: 'National Gallery of Art, Washington',
        source: work['url'] as String,
        licenseUrl: 'https://creativecommons.org/publicdomain/zero/1.0/',
        credit: 'National Gallery of Art, Washington · CC0 1.0',
      );
    }

    return _PictureTopicPage(
      topic: artist ? _PictureTopic.painters : _PictureTopic.paintings,
      ru: ru,
      optionEntries: [
        if (alternateWorks.length > works.length)
          for (final work in alternateWorks)
            if ((work['image'] as String?)?.startsWith('https://') == true)
              toEntry(work),
      ],
      entries: [
        for (final work in works)
          if ((work['image'] as String?)?.startsWith('https://') == true)
            toEntry(work),
      ],
    );
  }

  static Widget songRound(
    BuildContext context, {
    required bool performer,
    String? region,
  }) => _PictureTopicPage(
    topic: performer ? _PictureTopic.songPerformers : _PictureTopic.songTitles,
    ru: Localizations.localeOf(context).languageCode == 'ru',
    region: region,
  );

  static Widget classicalRound(
    BuildContext context, {
    required bool composer,
  }) => _PictureTopicPage(
    topic: composer ? _PictureTopic.composers : _PictureTopic.works,
    ru: Localizations.localeOf(context).languageCode == 'ru',
  );

  static Widget balletRound(BuildContext context) => _PictureTopicPage(
    topic: _PictureTopic.balletTest,
    ru: Localizations.localeOf(context).languageCode == 'ru',
  );

  static Widget operaRound(BuildContext context) => _PictureTopicPage(
    topic: _PictureTopic.operaTest,
    ru: Localizations.localeOf(context).languageCode == 'ru',
    fullRound: true,
  );

  /// A stable route for catalogue rows that store a PictureTopic name.
  static Widget namedRound(
    BuildContext context,
    String topicName, {
    String? group,
  }) => _PictureTopicPage(
    topic: _topicForName(topicName),
    group: group,
    ru: Localizations.localeOf(context).languageCode == 'ru',
    region: topicName == 'songTraditional' ? 'ru' : null,
    fullRound: true,
  );

  static _PictureTopic _topicForName(String name) => switch (name) {
    'songTraditional' => _PictureTopic.songTitles,
    _ => _PictureTopic.values.byName(name),
  };

  /// Returns the number of distinct questions available after the same
  /// filtering used by the named topic route.
  static Future<int> questionCount(
    BuildContext context,
    String name, {
    bool fullPool = false,
  }) async {
    final topic = _topicForName(name);
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final entries = await _entries(DefaultAssetBundle.of(context), topic, ru);
    final selected = name == 'songTraditional'
        ? entries.where((entry) => entry.region == 'ru').toList()
        : entries;
    if (fullPool) {
      final prompts = _eligiblePrompts(selected);
      return prompts.length >= 4 ? prompts.length : 0;
    }
    return buildPictureRound(selected, Random(0), maxQuestions: 20).length;
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          textTests
              ? (ru
                    ? 'Тесты по искусству и музыке'
                    : 'Art and music quizzes'.tr)
              : (ru ? 'Картинки и музыка' : 'Pictures and music'.tr),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!textTests)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
              child: Text(
                ru ? 'По картинкам' : 'Picture rounds'.tr,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
          for (final topic in _PictureTopic.values.where(
            (topic) =>
                topic.isTest == textTests && topic != _PictureTopic.deviceTest,
          )) ...[
            if (topic == _PictureTopic.works)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
                child: Text(
                  ru ? 'По фрагментам' : 'Listening rounds'.tr,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            Card(
              child: ListTile(
                title: Text(ru ? topic.ru : topic.en.tr),
                subtitle: textTests
                    ? Text(
                        ru
                            ? 'Вопросов: ${playableQuestionCount(topic.name)}'
                            : uiText('{0} questions', [
                                playableQuestionCount(topic.name),
                              ]),
                      )
                    : null,
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => _PictureTopicPage(topic: topic, ru: ru),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

int _roundQuestionLimit(_PictureTopic topic) => topic.isAudio ? 20 : 8;

class _PictureTopicPage extends StatelessWidget {
  const _PictureTopicPage({
    required this.topic,
    required this.ru,
    this.region,
    this.group,
    this.entries,
    this.optionEntries = const [],
    this.fullRound = false,
    this.startInPractice = false,
  });

  final _PictureTopic topic;
  final bool ru;
  final String? region, group;
  final List<PictureEntry>? entries;
  final List<PictureEntry> optionEntries;
  final bool fullRound, startInPractice;

  @override
  Widget build(BuildContext context) => LearningTopicPage(
    title: ru ? topic.ru : topic.en.tr,
    startInPractice: startInPractice,
    theory: (_) => _PictureTheory(
      topic: topic,
      ru: ru,
      region: region,
      group: group,
      entries: entries,
      fullRound: fullRound,
    ),
    practice: (_) => _PictureRound(
      topic: topic,
      ru: ru,
      region: region,
      group: group,
      entries: entries,
      optionEntries: optionEntries,
      embedded: true,
      fullRound: fullRound,
    ),
  );
}

class _PictureTheory extends StatefulWidget {
  const _PictureTheory({
    required this.topic,
    required this.ru,
    this.region,
    this.group,
    this.entries,
    this.fullRound = false,
  });

  final _PictureTopic topic;
  final bool ru;
  final String? region, group;
  final List<PictureEntry>? entries;
  final bool fullRound;

  @override
  State<_PictureTheory> createState() => _PictureTheoryState();
}

Iterable<String> _articleParagraphs(Set<String> paragraphs) sync* {
  final seen = <String>{};
  for (final paragraph in paragraphs) {
    final lines = <String>[];
    for (final line in paragraph.split(RegExp(r'\n+'))) {
      final text = line.trim();
      if (text.isEmpty) continue;
      final parts = text.split(' · ');
      final fact = parts.last.trim();
      if (fact.isNotEmpty && !seen.add(fact)) {
        final label = parts.take(parts.length - 1).join(' · ').trim();
        if (label.isNotEmpty && seen.add(label)) lines.add(label);
        continue;
      }
      lines.add(text);
    }
    if (lines.isNotEmpty) yield lines.join('\n\n');
  }
}

class _PictureTheoryState extends State<_PictureTheory> {
  String _flagQuery = '';
  late Future<(List<PictureEntry>, Map<String, List<String>>)> _deck;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final entries = widget.entries;
    final deck = entries != null
        ? Future.value(entries)
        : _entries(
            DefaultAssetBundle.of(context),
            widget.topic,
            widget.ru,
          ).then(
            (items) => items
                .where(
                  (item) =>
                      (widget.region == null || item.region == widget.region) &&
                      (widget.group == null ||
                          item.comparisonGroup == widget.group),
                )
                .toList(),
          );
    final bundle = DefaultAssetBundle.of(context);
    _deck = deck.then((items) async {
      if (!items.any((e) => e.asset?.startsWith('assets/') ?? false)) {
        return (items, const <String, List<String>>{});
      }
      return (items, await _loadCollectionReading(bundle));
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<(List<PictureEntry>, Map<String, List<String>>)>(
    future: _deck,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Text(
            widget.ru
                ? 'Не удалось открыть подборку'
                : 'Could not open this topic'.tr,
          ),
        );
      }
      if (!snapshot.hasData)
        return const Center(child: CircularProgressIndicator());
      final (deck, editorial) = snapshot.data!;
      final entries = deck.where((e) => e.parentKey == null).toList();
      final details = <String, List<PictureEntry>>{};
      for (final e in deck) {
        if (e.parentKey case final key?)
          details.putIfAbsent(key, () => []).add(e);
      }
      if (widget.topic == _PictureTopic.landmarks && entries.isNotEmpty) {
        return _LandmarkReader(entries: entries);
      }
      if (widget.topic == _PictureTopic.flags) {
        final flags = entries
            .where(
              (e) =>
                  e.flag != null &&
                  e.name
                      .toLowerCase()
                      .replaceAll('ё', 'е')
                      .contains(_flagQuery),
            )
            .toList();
        Widget flagCard(PictureEntry e) => Card(
          key: Key('picture-theory-${e.questionKey}'),
          margin: const EdgeInsets.all(5),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: 96, child: _flagVisual(e.flag!)),
                const SizedBox(height: 12),
                Text(
                  e.name,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (e.fact.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    e.fact.split('\n').first,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    e.fact.split('\n').skip(1).join(' '),
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(height: 1.45),
                  ),
                ],
                Wrap(
                  children: [
                    if (e.factSource.isNotEmpty)
                      TextButton(
                        onPressed: () => launchUrl(Uri.parse(e.factSource)),
                        child: Text(widget.ru ? 'Источник' : 'Source'.tr),
                      ),
                    TextButton(
                      onPressed: () => launchUrl(Uri.parse(e.source)),
                      child: Text(e.credit),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
        return LayoutBuilder(
          builder: (context, box) {
            final columns = (box.maxWidth / 325).floor().clamp(1, 4);
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: TextField(
                      onChanged: (q) => setState(
                        () => _flagQuery = q.trim().toLowerCase().replaceAll(
                          'ё',
                          'е',
                        ),
                      ),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: widget.ru
                            ? 'Найти страну'
                            : 'Find a country'.tr,
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ),
                if (flags.isEmpty)
                  SliverToBoxAdapter(
                    child: Center(
                      child: Text(
                        widget.ru
                            ? 'Страна не найдена'
                            : 'No countries found'.tr,
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  sliver: SliverList.builder(
                    itemCount: (flags.length / columns).ceil(),
                    itemBuilder: (context, index) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (
                          int i = index * columns;
                          i < (index + 1) * columns;
                          i++
                        )
                          Expanded(
                            child: i < flags.length
                                ? flagCard(flags[i])
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      }
      return ListView(
        padding: EdgeInsets.symmetric(
          horizontal: max(16, (MediaQuery.sizeOf(context).width - 900) / 2),
          vertical: 16,
        ),
        children: [
          for (final entry in entries) ...[
            Card(
              key: Key('picture-theory-${entry.questionKey}'),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final path = entry.asset;
                    final paired =
                        box.maxWidth >= 540 &&
                        entry.audio == null &&
                        path != null &&
                        entry.imageUrl == null &&
                        entry.illustration == null &&
                        entry.flag == null;
                    final content = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        if (entry.prompt case final String prompt
                            when prompt.isNotEmpty && prompt != entry.name)
                          Text(
                            prompt,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        if (entry.locationLabel.isNotEmpty)
                          Text(
                            entry.locationLabel,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        if (entry.tagId case final id?
                            when widget.topic != _PictureTopic.dumplings)
                          CatalogCardTags(id: id),
                        if (entry.audio != null && _hasVisual(entry)) ...[
                          const SizedBox(height: 12),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final player = _pictureMedia(entry, widget.ru);
                              final portrait = SizedBox(
                                height: 176,
                                child: Center(
                                  child: _entryVisual(entry, widget.ru)!,
                                ),
                              );
                              if (constraints.maxWidth < 640) {
                                return Column(
                                  children: [
                                    player,
                                    const SizedBox(height: 12),
                                    portrait,
                                  ],
                                );
                              }
                              return Row(
                                children: [
                                  Expanded(child: player),
                                  const SizedBox(width: 24),
                                  SizedBox(width: 210, child: portrait),
                                ],
                              );
                            },
                          ),
                        ] else if (entry.audio != null) ...[
                          const SizedBox(height: 12),
                          _pictureMedia(entry, widget.ru),
                        ] else if (!paired && _hasVisual(entry)) ...[
                          const SizedBox(height: 12),
                          if (entry.asset case final String path
                              when entry.imageUrl == null &&
                                  entry.illustration == null &&
                                  entry.flag == null)
                            _GuidePhoto(
                              path: path,
                              caption: entry.name,
                              compact: widget.topic == _PictureTopic.dumplings,
                            )
                          else
                            SizedBox(
                              height: 250,
                              child: Center(
                                child: _entryVisual(entry, widget.ru)!,
                              ),
                            ),
                        ],
                        if (entry.tagId?.startsWith('sport-team-') == true)
                          TeamProfile(entry.tagId!),
                        for (final text in _articleParagraphs({
                          entry.fact.trim(),
                          for (final extra
                              in details[entry.questionKey] ??
                                  const <PictureEntry>[])
                            extra.fact.trim(),
                          editorial[entry.asset ?? '']
                                  ?.elementAtOrNull(widget.ru ? 0 : 1)
                                  ?.trim() ??
                              '',
                        }))
                          if (text.isNotEmpty &&
                              text != entry.name &&
                              text != '${entry.name}.')
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                text,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(height: 1.45),
                              ),
                            ),
                        if (entry.artist.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            key: Key('artist-dossier-${entry.questionKey}'),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => _ArtistDossier(
                                  artist: entry.artist,
                                  artistSource: entry.artistSource,
                                  collection: entry.collection,
                                  fallbackArtwork: entry,
                                  russian: widget.ru,
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.account_circle_outlined),
                            label: Text(
                              widget.ru
                                  ? 'Об авторе и его работах'
                                  : 'About the artist and their works'.tr,
                            ),
                          ),
                        ],
                        if (entry.lyrics case final String lyrics
                            when lyrics.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            widget.ru ? 'ТЕКСТ ФРАГМЕНТА' : 'EXCERPT LYRICS'.tr,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(lyrics),
                        ],
                        if (_performanceTopic(widget.topic)) ...[
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            key: Key('performance-link-${entry.questionKey}'),
                            onPressed: () => launchUrl(
                              _youtubePerformanceSearch(entry),
                              mode: LaunchMode.externalApplication,
                            ),
                            icon: const Icon(Icons.play_circle_outline),
                            label: Text(
                              widget.ru
                                  ? 'Найти исполнение: ${entry.name}'
                                  : uiText('Find a performance: {0}', [
                                      entry.name,
                                    ]),
                            ),
                          ),
                        ],
                        if (entry.credit.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            entry.credit,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                        Wrap(
                          spacing: 8,
                          children: [
                            for (final (url, label) in [
                              (
                                entry.audio == null
                                    ? entry.source
                                    : recordingPage(entry.source),
                                entry.audio == null
                                    ? (widget.ru ? 'Источник' : 'Source'.tr)
                                    : (widget.ru
                                          ? 'Полная запись'
                                          : 'Full recording'.tr),
                              ),
                              (
                                entry.licenseUrl,
                                widget.ru ? 'Лицензия' : 'License'.tr,
                              ),
                              (
                                entry.lyricsSource,
                                widget.ru
                                    ? 'Источник текста'
                                    : 'Lyrics source'.tr,
                              ),
                              for (final url in {
                                entry.factSource,
                                for (final extra
                                    in details[entry.questionKey] ??
                                        const <PictureEntry>[])
                                  extra.factSource,
                              })
                                if (url.isNotEmpty && url != entry.source)
                                  (
                                    url,
                                    widget.ru ? 'Подробнее' : 'Read more'.tr,
                                  ),
                              if (entry.portraitCredit.isNotEmpty)
                                (
                                  entry.portraitSource,
                                  widget.ru
                                      ? 'Портрет: ${entry.portraitCredit}'
                                      : uiText('Portrait: {0}', [
                                          entry.portraitCredit,
                                        ]),
                                ),
                            ])
                              if (Uri.tryParse(url) case final Uri uri
                                  when uri.scheme == 'https')
                                TextButton(
                                  onPressed: () => launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  child: Text(label),
                                ),
                          ],
                        ),
                      ],
                    );
                    if (!paired) return content;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: box.maxWidth * .34,
                          child: _GuidePhoto(
                            path: path,
                            caption: entry.name,
                            compact: true,
                          ),
                        ),
                        const SizedBox(width: 18),
                        Expanded(child: content),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ],
      );
    },
  );
}

class _ArtistDossier extends StatelessWidget {
  const _ArtistDossier({
    required this.artist,
    required this.artistSource,
    required this.collection,
    required this.fallbackArtwork,
    required this.russian,
  });

  final String artist, artistSource, collection;
  final PictureEntry fallbackArtwork;
  final bool russian;

  Future<Map<String, dynamic>?> _profile() async {
    final raw = await rootBundle.loadString(
      'assets/quizipedia/painter_profiles.json',
    );
    final rows = jsonDecode(raw) as List;
    for (final value in rows) {
      final row = Map<String, dynamic>.from(value as Map);
      if (row['artist_ru'] == artist || row['artist_en'] == artist) return row;
    }
    return null;
  }

  static Future<void> _open(String value) async {
    final uri = Uri.tryParse(value);
    if (uri?.scheme == 'https') {
      await launchUrl(uri!, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(artist)),
    body: FutureBuilder<Map<String, dynamic>?>(
      future: _profile(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text(
              russian
                  ? 'Не удалось открыть сведения об авторе'
                  : 'Artist details could not be opened'.tr,
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        final profile = snapshot.data;
        final name = profile == null
            ? artist
            : (profile[russian ? 'name_ru' : 'name_en'] as String? ?? artist);
        final bio = profile == null
            ? ''
            : (profile[russian ? 'bio_ru' : 'bio_en'] as String? ?? '');
        final source = profile == null
            ? artistSource
            : (profile['source'] as String? ?? artistSource);
        final sourceLabel =
            profile?['source_label'] as String? ??
            (russian ? 'Страница картины' : 'Artwork record'.tr);
        final portrait = profile?['portrait_url'] as String? ?? '';
        final works = (profile?['works'] as List? ?? const <Object>[])
            .cast<Map>()
            .map((value) => Map<String, dynamic>.from(value))
            .toList();
        if (works.isEmpty) {
          works.add({
            'title_ru': fallbackArtwork.name,
            'title_en': fallbackArtwork.name,
            'date': '',
            'source': fallbackArtwork.source,
            'asset': fallbackArtwork.asset,
          });
        }
        final theme = Theme.of(context);
        return ListView(
          padding: EdgeInsets.symmetric(
            horizontal: max(16, (MediaQuery.sizeOf(context).width - 760) / 2),
            vertical: 16,
          ),
          children: [
            if (portrait.isNotEmpty)
              Semantics(
                button: source.isNotEmpty,
                label: russian
                    ? 'Изображение автора $name'
                    : uiText('Artist image: {0}', [name]),
                child: InkWell(
                  onTap: source.isEmpty ? null : () => _open(source),
                  child: SizedBox(
                    height: 240,
                    child: Image.network(
                      portrait,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => _fallbackArt(),
                    ),
                  ),
                ),
              )
            else
              SizedBox(height: 180, child: _fallbackArt()),
            const SizedBox(height: 12),
            Text(name, style: theme.textTheme.headlineSmall),
            if (bio.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(bio),
            ] else ...[
              const SizedBox(height: 8),
              Text(
                russian
                    ? 'Проверенный биографический профиль пока не добавлен. Ниже — работы из учебной подборки.'
                    : 'A verified biographical profile is not available yet. The learning collection works are listed below.'
                          .tr,
              ),
            ],
            if (collection.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                russian
                    ? 'Коллекция: $collection'
                    : uiText('Collection: {0}', [collection]),
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (source.isNotEmpty)
              TextButton.icon(
                onPressed: () => _open(source),
                icon: const Icon(Icons.open_in_new_rounded),
                label: Text(
                  sourceLabel.isNotEmpty
                      ? sourceLabel
                      : (russian
                            ? 'Источник биографии'
                            : 'Biography source'.tr),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              russian ? 'Работы в подборке' : 'Works in this collection'.tr,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            for (final work in works)
              Card(
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: _workThumbnail(work),
                  title: Text(
                    work[russian ? 'title_ru' : 'title_en'] as String? ?? '',
                  ),
                  subtitle: Text(work['date'] as String? ?? ''),
                  trailing: const Icon(Icons.open_in_new_rounded),
                  onTap: () => _open(work['source'] as String? ?? ''),
                ),
              ),
          ],
        );
      },
    ),
  );

  Widget _fallbackArt() =>
      _entryVisual(fallbackArtwork, russian) ??
      const Icon(Icons.palette_outlined, size: 72);

  Widget _workThumbnail(Map<String, dynamic> work) {
    final asset = work['asset'] as String? ?? '';
    if (asset.isEmpty) return const Icon(Icons.image_outlined);
    return Image.asset(
      asset,
      width: 64,
      height: 64,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const Icon(Icons.image_not_supported_outlined),
    );
  }
}

bool _hasVisual(PictureEntry entry) =>
    (entry.illustration?.isNotEmpty ?? false) ||
    (entry.imageUrl?.isNotEmpty ?? false) ||
    entry.flag != null ||
    (entry.audio == null && entry.asset != null);

Widget? _entryVisual(PictureEntry entry, bool ru) => switch ((
  entry.flag,
  entry.imageUrl,
  entry.illustration,
  entry.audio == null ? entry.asset : null,
)) {
  (final String encoded, _, _, _) => _flagVisual(encoded),
  (_, final String imageUrl, _, _) when imageUrl.isNotEmpty => Image.network(
    imageUrl,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
    errorBuilder: (_, _, _) => Center(
      child: Text(ru ? 'Изображение недоступно' : 'Image unavailable'.tr),
    ),
  ),
  (_, _, final String asset, _) when asset.isNotEmpty => Image.asset(
    asset,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  ),
  (_, _, _, final String asset) => Image.asset(
    asset,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  ),
  _ => null,
};

Widget _flagVisual(String encoded, {bool large = false}) => Center(
  child: ConstrainedBox(
    constraints: BoxConstraints(
      maxWidth: large ? 280 : 220,
      maxHeight: large ? 156 : 112,
    ),
    child: Image.memory(
      base64Decode(encoded),
      fit: BoxFit.scaleDown,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    ),
  ),
);

String recordingPage(String source) {
  final uri = Uri.tryParse(source);
  if (uri?.host != 'citizen-dj.labs.loc.gov') return source;
  final item = uri!.queryParameters['itemId'] ?? '';
  return RegExp(r'^jukebox-[0-9]+$').hasMatch(item)
      ? 'https://www.loc.gov/item/$item/'
      : source;
}

Widget _pictureMedia(
  PictureEntry entry,
  bool ru, {
  bool autoplay = false,
  ValueChanged<bool>? onAutoplay,
  String? recording,
}) => switch ((entry.audio, entry.flag, entry.imageUrl)) {
  (final String audio, _, _) => Builder(
    builder: (context) => TickerMode.of(context)
        ? AudioExcerptPlayer(
            key: ValueKey(audio),
            asset: audio,
            autoplay: autoplay,
            onAutoplay: onAutoplay,
            recording: recording,
            ru: ru,
            knownDuration: entry.durationSeconds == null
                ? null
                : Duration(seconds: entry.durationSeconds!),
          )
        : const SizedBox.shrink(),
  ),
  (_, final String encoded, _) => _flagVisual(encoded, large: true),
  (_, _, final String imageUrl) => Image.network(
    imageUrl,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
    errorBuilder: (_, _, _) => Center(
      child: Text(
        ru ? 'Репродукция недоступна' : 'Artwork image unavailable'.tr,
      ),
    ),
  ),
  _ => Image.asset(
    entry.asset!,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  ),
};

class _PictureRound extends StatefulWidget {
  const _PictureRound({
    required this.topic,
    required this.ru,
    this.region,
    this.group,
    this.entries,
    this.optionEntries = const [],
    this.embedded = false,
    this.title,
    this.fullRound = false,
    this.promptKeys,
  });
  final Set<String>? promptKeys;
  final _PictureTopic topic;
  final bool ru;
  final String? region, group;
  final List<PictureEntry>? entries;
  final List<PictureEntry> optionEntries;
  final bool embedded;
  final String? title;
  final bool fullRound;

  @override
  State<_PictureRound> createState() => _PictureRoundState();
}

class _QuestionColumns extends StatelessWidget {
  const _QuestionColumns({required this.prompt, required this.choices});
  final Widget prompt, choices;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      if (box.maxWidth < 840)
        return GlassPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [prompt, choices],
          ),
        );
      return GlassPanel(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(child: prompt),
            const SizedBox(width: 30),
            Expanded(child: choices),
          ],
        ),
      );
    },
  );
}

class _PictureRoundState extends State<_PictureRound> {
  bool _autoplay = true;
  final _revealKey = GlobalKey();
  final _random = Random();
  late Future<List<PictureEntry>> _deck;
  List<PictureQuestion>? _round;
  Map<String, PictureEntry>? _visualOptions;
  bool _choosePicture = false;
  int _index = 0, _score = 0;
  String? _selected;

  Timer? _advance;
  @override
  void dispose() {
    _advance?.cancel();
    super.dispose();
  }

  void _selectAnswer(PictureEntry answer, String option) {
    if (_selected != null) return;
    setState(() {
      _selected = option;
      if (option == answer.name) _score++;
      if (_index + 1 == _round?.length)
        QuizOutcomeScope.report(context, _score, _index + 1);
    });
    if (option == answer.name &&
        answer.parentKey == null &&
        answer.audio == null &&
        answer.flag == null &&
        answer.reveal == null &&
        !widget.topic.isTest) {
      final activeRound = _round;
      final activeIndex = _index;
      _advance?.cancel();
      _advance = Timer(const Duration(milliseconds: 650), () {
        if (!mounted ||
            _round != activeRound ||
            _index != activeIndex ||
            _selected != option)
          return;
        setState(() {
          _index++;
          _selected = null;
        });
      });
      return;
    }
    if (answer.reveal == null && answer.flag == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_revealKey.currentContext case final target?) {
        Scrollable.ensureVisible(
          target,
          duration: const Duration(milliseconds: 220),
        );
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadDeck();
  }

  @override
  void didUpdateWidget(covariant _PictureRound oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.topic == oldWidget.topic &&
        widget.group == oldWidget.group &&
        widget.region == oldWidget.region &&
        widget.ru == oldWidget.ru &&
        widget.entries == oldWidget.entries &&
        widget.optionEntries == oldWidget.optionEntries &&
        widget.fullRound == oldWidget.fullRound) {
      return;
    }
    _round = null;
    _visualOptions = null;
    _choosePicture = false;
    _index = _score = 0;
    _selected = null;
    _loadDeck();
  }

  void _loadDeck() {
    final entries = widget.entries;
    _deck = entries != null
        ? Future.value(entries)
        : _entries(
            DefaultAssetBundle.of(context),
            widget.topic,
            widget.ru,
          ).then(
            (items) => items
                .where(
                  (item) =>
                      (widget.region == null || item.region == widget.region) &&
                      (widget.topic == _PictureTopic.athletes ||
                          widget.group == null ||
                          item.comparisonGroup == widget.group),
                )
                .toList(),
          );
  }

  @override
  Widget build(BuildContext context) {
    final ru = widget.ru;
    return Scaffold(
      appBar: widget.embedded
          ? null
          : AppBar(
              title: Text(
                widget.title ?? (ru ? widget.topic.ru : widget.topic.en.tr),
              ),
              actions: [
                if (switch (widget.topic) {
                      _PictureTopic.athletes => 'athletes',
                      _PictureTopic.sportsTeams => 'clubs',
                      _PictureTopic.childhoodPhotos => 'childhoodPhotos',
                      _PictureTopic.presenters ||
                      _PictureTopic.notablePeople => 'notablePeople',
                      _PictureTopic.worldDishes => 'worldDishes',
                      _PictureTopic.pasta ||
                      _PictureTopic.salads ||
                      _PictureTopic.dumplings ||
                      _PictureTopic.bread => 'foodVarieties',
                      _PictureTopic.cocktails => 'drinks',
                      _PictureTopic.rarePlants => 'rarePlants',
                      _PictureTopic.landmarks => 'landmarks',
                      _ => null,
                    }
                    case final collection?)
                  IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    tooltip: ru ? 'Квиз по тегам' : 'Quiz by tags'.tr,
                    onPressed: () => context.push(catalogTagsRoute(collection)),
                  ),
              ],
            ),
      body: FutureBuilder(
        key: ObjectKey(_deck),
        future: _deck,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                ru
                    ? 'Не удалось открыть подборку'
                    : 'Could not open this topic'.tr,
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final visualOptions = _visualOptions ??= _pictureOptions(
            snapshot.data!,
          );
          final canChoosePicture = visualOptions.length >= 4;
          final round = _round ??= buildPictureRound(
            snapshot.data!,
            _random,
            optionEntries: widget.optionEntries,
            pictureOptionsOnly: _choosePicture,
            questionGroup: widget.topic == _PictureTopic.athletes
                ? widget.group
                : null,
            promptKeys: widget.promptKeys,
            maxQuestions: widget.promptKeys != null || widget.fullRound
                ? min(25, widget.promptKeys?.length ?? snapshot.data!.length)
                : _roundQuestionLimit(widget.topic),
          );
          if (round.isEmpty) {
            return Center(
              child: Text(
                ru
                    ? 'Мало изображений для раунда'
                    : 'Not enough pictures for a round'.tr,
              ),
            );
          }
          if (_index == round.length) {
            return Center(
              child: SingleChildScrollView(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipOval(
                          child: Image.asset(
                            'assets/categories/cat-atlas/${_score * 2 >= round.length ? 'holiday' : 'preparation'}.webp',
                            width: 150,
                            height: 150,
                            cacheWidth: 450,
                            excludeFromSemantics: true,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ru ? 'Верных ответов' : 'Correct answers'.tr,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          '$_score / ${round.length}',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => setState(() {
                            _round = null;
                            _index = _score = 0;
                            _selected = null;
                          }),
                          child: Text(ru ? 'Ещё раунд' : 'Play again'.tr),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }
          final question = round[_index];
          final answer = question.answer;
          final answered = _selected != null;
          final correct = _selected == answer.name;
          final reveal = answer.reveal;
          final colors = Theme.of(context).colorScheme;
          final dark = Theme.of(context).brightness == Brightness.dark;
          final success = dark
              ? const Color(0xff99d8a1)
              : const Color(0xff28713a);
          final successBg = dark
              ? const Color(0xff1d3e29)
              : const Color(0xffe2f3df);
          final prompt = answer.parentKey != null
              ? null
              : ru
              ? widget.topic.questionRu
              : widget.topic.questionEn;
          final media = switch ((
            answer.prompt,
            answer.audio,
            answer.flag,
            answer.imageUrl,
          )) {
            (final String prompt, _, _, _) => Text(
              prompt,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            _
                when !answered &&
                    (answer.asset?.startsWith(QuizEmblem.prefix) ?? false) =>
              QuizEmblem(answer.asset!),
            _ => _pictureMedia(
              answer,
              ru,
              autoplay: _autoplay,
              onAutoplay: (value) => setState(() => _autoplay = value),
              recording: answered && answer.audio != null
                  ? recordingPage(answer.source)
                  : null,
            ),
          };
          return Column(
            children: [
              Expanded(
                child: ListView(
                  key: ValueKey(_index),
                  padding: const EdgeInsets.all(16),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: _choosePicture ? 820 : 1250,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (canChoosePicture) ...[
                              SegmentedButton<bool>(
                                segments: [
                                  ButtonSegment(
                                    value: false,
                                    icon: const Icon(Icons.text_fields_rounded),
                                    label: Text(ru ? 'Назвать' : 'Name it'.tr),
                                  ),
                                  ButtonSegment(
                                    value: true,
                                    icon: const Icon(Icons.grid_view_rounded),
                                    label: Text(
                                      ru ? 'Выбрать фото' : 'Pick an image'.tr,
                                    ),
                                  ),
                                ],
                                selected: {_choosePicture},
                                onSelectionChanged: (mode) => setState(() {
                                  _choosePicture = mode.single;
                                  _round = null;
                                  _index = _score = 0;
                                  _selected = null;
                                }),
                              ),
                              const SizedBox(height: 12),
                            ],
                            Row(
                              children: [
                                Text(
                                  '${_index + 1} / ${round.length}',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: LinearProgressIndicator(
                                    value: (_index + 1) / round.length,
                                    minHeight: 8,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  color: success,
                                  size: 20,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$_score',
                                  semanticsLabel: ru
                                      ? 'Верно: $_score'
                                      : uiText('Correct: {0}', [_score]),
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_choosePicture) ...[
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final wide =
                                      constraints.maxWidth >= 500 &&
                                      MediaQuery.sizeOf(context).height < 520;
                                  return GridView.count(
                                    crossAxisCount:
                                        question.options.length > 4 &&
                                            constraints.maxWidth >= 460
                                        ? 3
                                        : wide
                                        ? 4
                                        : 2,
                                    crossAxisSpacing: 8,
                                    mainAxisSpacing: 8,
                                    childAspectRatio: wide ? 1.9 : 1.22,
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    children: [
                                      for (final (i, option)
                                          in question.options.indexed)
                                        OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.all(5),
                                            backgroundColor:
                                                colors.surfaceContainerLow,
                                            side: BorderSide(
                                              width:
                                                  answered &&
                                                      (option == answer.name ||
                                                          option == _selected)
                                                  ? 2
                                                  : 1,
                                              color:
                                                  answered &&
                                                      option == answer.name
                                                  ? success
                                                  : answered &&
                                                        option == _selected
                                                  ? colors.error
                                                  : colors.outlineVariant,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                          ),
                                          onPressed: answered
                                              ? null
                                              : () => _selectAnswer(
                                                  answer,
                                                  option,
                                                ),
                                          child: Semantics(
                                            label: answered
                                                ? option
                                                : (ru
                                                      ? 'Изображение ${i + 1}'
                                                      : uiText('Image {0}', [
                                                          i + 1,
                                                        ])),
                                            child: Stack(
                                              fit: StackFit.expand,
                                              children: [
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(11),
                                                  child:
                                                      !answered &&
                                                          (visualOptions[option]!
                                                                  .asset
                                                                  ?.startsWith(
                                                                    QuizEmblem
                                                                        .prefix,
                                                                  ) ??
                                                              false)
                                                      ? QuizEmblem(
                                                          visualOptions[option]!
                                                              .asset!,
                                                        )
                                                      : _entryVisual(
                                                          visualOptions[option]!,
                                                          ru,
                                                        )!,
                                                ),
                                                if (answered &&
                                                    (option == answer.name ||
                                                        option == _selected))
                                                  Align(
                                                    alignment:
                                                        AlignmentDirectional
                                                            .topEnd,
                                                    child: CircleAvatar(
                                                      radius: 15,
                                                      backgroundColor:
                                                          option == answer.name
                                                          ? successBg
                                                          : colors
                                                                .errorContainer,
                                                      child: Icon(
                                                        option == answer.name
                                                            ? Icons
                                                                  .check_rounded
                                                            : Icons
                                                                  .close_rounded,
                                                        size: 19,
                                                        color:
                                                            option ==
                                                                answer.name
                                                            ? success
                                                            : colors
                                                                  .onErrorContainer,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 12),
                              Text(
                                ru
                                    ? 'Какое изображение подходит?'
                                    : 'Which image matches?'.tr,
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              Text(
                                answer.name,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ] else ...[
                              _QuestionColumns(
                                prompt: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (prompt != null)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 8,
                                        ),
                                        child: Text(
                                          prompt,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge,
                                        ),
                                      ),
                                    if (widget.topic.isAudio ||
                                        widget.topic.isTest ||
                                        answer.prompt != null)
                                      media
                                    else
                                      SizedBox(
                                        height:
                                            MediaQuery.sizeOf(context).height *
                                            (MediaQuery.sizeOf(context).width >=
                                                    900
                                                ? .52
                                                : .35),
                                        child: media,
                                      ),
                                    if (answer.prompt != null &&
                                        _hasVisual(answer))
                                      Padding(
                                        padding: const EdgeInsets.only(top: 10),
                                        child: SizedBox(
                                          height:
                                              (MediaQuery.sizeOf(context)
                                                          .height *
                                                      (MediaQuery.sizeOf(
                                                                context,
                                                              ).width >=
                                                              900
                                                          ? .42
                                                          : .26))
                                                  .clamp(128.0, 400.0),
                                          child: _entryVisual(answer, ru),
                                        ),
                                      ),
                                    const SizedBox(height: 12),
                                  ],
                                ),
                                choices: LayoutBuilder(
                                  builder: (context, box) {
                                    final paired =
                                        question.options.length >= 5 &&
                                        box.maxWidth >=
                                            320 *
                                                MediaQuery.textScalerOf(context)
                                                    .scale(15) /
                                                15;
                                    final answerStyle = Theme.of(context)
                                        .textTheme
                                        .labelLarge!;
                                    double height = 48;
                                    if (paired) {
                                      for (final option in question.options) {
                                        final painter =
                                            TextPainter(
                                              text: TextSpan(
                                                text: option,
                                                style: answerStyle,
                                              ),
                                              textDirection: Directionality.of(
                                                context,
                                              ),
                                              textScaler:
                                                  MediaQuery.textScalerOf(
                                                    context,
                                                  ),
                                            )..layout(
                                              maxWidth:
                                                  (box.maxWidth - 8) / 2 - 48,
                                            );
                                        if (painter.height + 28 > height)
                                          height = painter.height + 28;
                                        painter.dispose();
                                      }
                                    }
                                    return Wrap(
                                      spacing: 8,
                                      children: [
                                        for (final (place, option)
                                            in question.options.indexed)
                                          SizedBox(
                                            width: paired
                                                ? (box.maxWidth - 8) / 2
                                                : box.maxWidth,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: 6,
                                              ),
                                              child: OutlinedButton(
                                                style: OutlinedButton.styleFrom(
                                                  alignment:
                                                      AlignmentDirectional
                                                          .centerStart,
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: paired
                                                        ? 10
                                                        : 18,
                                                    vertical: 12,
                                                  ),
                                                  minimumSize: Size.fromHeight(
                                                    height,
                                                  ),
                                                  backgroundColor:
                                                      answered &&
                                                          option == answer.name
                                                      ? successBg
                                                      : answered &&
                                                            option == _selected
                                                      ? colors.errorContainer
                                                      : colors
                                                            .surfaceContainerLow,
                                                  foregroundColor:
                                                      answered &&
                                                          option == answer.name
                                                      ? success
                                                      : answered &&
                                                            option == _selected
                                                      ? colors.onErrorContainer
                                                      : colors.onSurface,
                                                  disabledBackgroundColor:
                                                      option == answer.name
                                                      ? successBg
                                                      : option == _selected
                                                      ? colors.errorContainer
                                                      : colors
                                                            .surfaceContainerLow,
                                                  disabledForegroundColor:
                                                      colors.onSurface,
                                                  side: BorderSide(
                                                    color:
                                                        answered &&
                                                            option ==
                                                                answer.name
                                                        ? success
                                                        : answered &&
                                                              option ==
                                                                  _selected
                                                        ? colors.error
                                                        : colors.outlineVariant,
                                                    width: answered ? 1.5 : 1,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          14,
                                                        ),
                                                  ),
                                                ),
                                                onPressed: answered
                                                    ? null
                                                    : () => _selectAnswer(
                                                        answer,
                                                        option,
                                                      ),
                                                child: Row(
                                                  children: [
                                                    if (!paired) ...[
                                                      GlassLetter(place),
                                                      const SizedBox(width: 12),
                                                    ],
                                                    Expanded(
                                                      child: Text(option),
                                                    ),
                                                    if (answered &&
                                                        option == answer.name)
                                                      Icon(
                                                        Icons
                                                            .check_circle_rounded,
                                                        color: success,
                                                        semanticLabel: ru
                                                            ? 'Правильно'
                                                            : 'Correct'.tr,
                                                      )
                                                    else if (answered &&
                                                        option == _selected)
                                                      Icon(
                                                        Icons.cancel_rounded,
                                                        color: colors.error,
                                                        semanticLabel: ru
                                                            ? 'Ошибка'
                                                            : 'Incorrect'.tr,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                            if (!answered &&
                                (_choosePicture ||
                                    widget.topic.isAudio ||
                                    answer.imageUrl != null))
                              TextButton(
                                onPressed: () => _selectAnswer(answer, ''),
                                child: Text(
                                  ru ? 'Не знаю' : 'Reveal answer'.tr,
                                ),
                              ),
                            if (answered &&
                                (!correct ||
                                    answer.audio != null ||
                                    answer.flag != null ||
                                    answer.parentKey != null ||
                                    answer.reveal != null ||
                                    widget.topic.isTest)) ...[
                              Text(
                                key: answer.flag != null && reveal == null
                                    ? _revealKey
                                    : null,
                                correct
                                    ? (ru ? 'Верно!' : 'Correct!'.tr)
                                    : '${ru ? 'Ответ' : 'Answer'.tr}: ${answer.name}',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              if (reveal != null) ...[
                                if (correct) Text(answer.name),
                                const SizedBox(height: 8),
                                KeyedSubtree(
                                  key: _revealKey,
                                  child: reveal(context),
                                ),
                              ],
                              if (answer.fact.isNotEmpty) Text(answer.fact),
                              if (answer.flag != null &&
                                  answer.factSource.isNotEmpty)
                                TextButton(
                                  onPressed: () =>
                                      launchUrl(Uri.parse(answer.factSource)),
                                  child: Text(
                                    ru ? 'О флаге' : 'Flag history'.tr,
                                  ),
                                ),
                              if (answer.tagId?.startsWith('sport-team-') ==
                                  true)
                                TeamProfile(answer.tagId!),
                              if (answer.tagId case final id?)
                                CatalogCardTags(id: id),
                              if (answer.lyrics case final String lyrics
                                  when lyrics.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  ru ? 'Текст фрагмента' : 'Excerpt lyrics'.tr,
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                Text(lyrics),
                              ],
                              if (answer.credit.isNotEmpty) Text(answer.credit),
                              if (Uri.tryParse(answer.factSource)
                                  case final Uri uri when uri.scheme == 'https')
                                TextButton(
                                  onPressed: () => launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  child: Text(
                                    ru ? 'Источник факта' : 'Fact reference'.tr,
                                  ),
                                ),
                              if (Uri.tryParse(answer.source) case final Uri uri
                                  when uri.scheme == 'https')
                                TextButton(
                                  onPressed: () => launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  child: Text(
                                    widget.topic.isTest && answer.asset == null
                                        ? (ru ? 'Источник' : 'Source'.tr)
                                        : (ru
                                              ? 'Источник и лицензия'
                                              : 'Source and licence'.tr),
                                  ),
                                ),
                              if (Uri.tryParse(answer.licenseUrl)
                                  case final Uri uri when uri.scheme == 'https')
                                TextButton(
                                  onPressed: () => launchUrl(
                                    uri,
                                    mode: LaunchMode.externalApplication,
                                  ),
                                  child: Text(
                                    ru
                                        ? 'Условия лицензии'
                                        : 'Licence terms'.tr,
                                  ),
                                ),
                              if (_choosePicture &&
                                  question.options.any(
                                    (name) =>
                                        name != answer.name &&
                                        visualOptions[name]!.source.isNotEmpty,
                                  ))
                                ExpansionTile(
                                  title: Text(
                                    ru
                                        ? 'Источники остальных фото'
                                        : 'Other image credits'.tr,
                                  ),
                                  children: [
                                    for (final name in question.options)
                                      if (Uri.tryParse(
                                            visualOptions[name]!.source,
                                          )
                                          case final Uri uri
                                          when name != answer.name &&
                                              uri.scheme == 'https')
                                        ListTile(
                                          title: Text(name),
                                          subtitle: Text(
                                            visualOptions[name]!.credit,
                                          ),
                                          onTap: () => launchUrl(
                                            uri,
                                            mode:
                                                LaunchMode.externalApplication,
                                          ),
                                        ),
                                  ],
                                ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (answered &&
                  (!correct ||
                      answer.audio != null ||
                      answer.flag != null ||
                      answer.parentKey != null ||
                      widget.topic.isTest))
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () => setState(() {
                            _index++;
                            _selected = null;
                          }),
                          child: Text(ru ? 'Далее' : 'Next'.tr),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class AudioExcerptPlayer extends StatefulWidget {
  const AudioExcerptPlayer({
    super.key,
    required this.asset,
    required this.ru,
    this.knownDuration,
    this.autoplay = false,
    this.onAutoplay,
    this.recording,
  });

  final String asset;
  final bool ru;
  final Duration? knownDuration;
  final bool autoplay;
  final ValueChanged<bool>? onAutoplay;
  final String? recording;

  @override
  State<AudioExcerptPlayer> createState() => _AudioExcerptPlayerState();
}

class _AudioExcerptPlayerState extends State<AudioExcerptPlayer> {
  final _player = AudioPlayer();
  bool _busy = false;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    if (widget.autoplay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            !_busy &&
            widget.autoplay &&
            _player.state == PlayerState.stopped) {
          unawaited(_toggle(automatic: true));
        }
      });
    }
    _player.onPositionChanged.listen((position) {
      if (mounted) setState(() => _position = position);
    });
    _player.onDurationChanged.listen((duration) {
      if (mounted) setState(() => _duration = duration);
    });
    _player.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _position = Duration.zero);
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle({bool automatic = false}) async {
    setState(() => _busy = true);
    try {
      final state = _player.state;
      if (state == PlayerState.playing) {
        await _player.pause();
      } else if (state == PlayerState.paused) {
        await _player.resume();
      } else {
        await _player.play(
          AssetSource(widget.asset.substring('assets/'.length)),
          position: _position == Duration.zero ? null : _position,
        );
      }
    } catch (_) {
      if (mounted && !automatic) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.ru
                  ? 'Не удалось включить запись'
                  : 'Could not play this recording'.tr,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _time(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _seek(Duration position) {
    setState(() => _position = position);
    if (_player.state == PlayerState.playing ||
        _player.state == PlayerState.paused) {
      unawaited(_player.seek(position));
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<PlayerState>(
    stream: _player.onPlayerStateChanged,
    builder: (context, snapshot) {
      final playing = snapshot.data == PlayerState.playing;
      final duration = _duration == Duration.zero
          ? widget.knownDuration ?? Duration.zero
          : _duration;
      final maximum = duration.inMilliseconds.toDouble();
      final current = _position.inMilliseconds
          .clamp(0, duration.inMilliseconds)
          .toDouble();
      return Semantics(
        label: widget.ru ? 'Проигрыватель фрагмента' : 'Excerpt player'.tr,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                FilledButton.tonalIcon(
                  onPressed: _busy ? null : () => _toggle(),
                  icon: Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  ),
                  label: Text(
                    playing
                        ? (widget.ru ? 'Пауза' : 'Pause'.tr)
                        : (widget.ru ? 'Слушать фрагмент' : 'Play excerpt'.tr),
                  ),
                ),
                if (widget.onAutoplay != null)
                  FilterChip(
                    label: Text(widget.ru ? 'Автозапуск' : 'Autoplay'.tr),
                    selected: widget.autoplay,
                    onSelected: widget.onAutoplay,
                  ),
                if (widget.recording case final String url
                    when url.startsWith('https://'))
                  OutlinedButton.icon(
                    onPressed: () {
                      if (_player.state == PlayerState.playing) {
                        unawaited(_player.pause());
                      }
                      launchUrl(
                        Uri.parse(url),
                        mode: LaunchMode.externalApplication,
                      );
                    },
                    icon: const Icon(Icons.open_in_new_rounded),
                    label: Text(
                      widget.ru ? 'Полная запись' : 'Full recording'.tr,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  _time(_position),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                Expanded(
                  child: Slider(
                    value: maximum == 0 ? 0 : current,
                    max: maximum == 0 ? 1 : maximum,
                    semanticFormatterCallback: (milliseconds) =>
                        _time(Duration(milliseconds: milliseconds.round())),
                    onChanged: maximum == 0 || _busy
                        ? null
                        : (milliseconds) => _seek(
                            Duration(milliseconds: milliseconds.round()),
                          ),
                  ),
                ),
                Text(
                  _time(duration),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

// Use the same eligibility rule for counts and for chapter membership.
/// A portrait needs enough matching alternatives to be playable.
List<PictureEntry> _eligiblePrompts(List<PictureEntry> all) {
  final people = <String, int>{};
  for (final entry in all) {
    if (entry.genderKey case final key?)
      people.update(key, (v) => v + 1, ifAbsent: () => 1);
  }
  return {
    for (final e in all)
      if (e.genderKey == null ||
          (e.genderKey!.isNotEmpty && (people[e.genderKey] ?? 0) >= 4))
        e.questionKey: e,
  }.values.toList();
}

Future<List<QuizChapter>> pictureChapters(
  AssetBundle bundle,
  String id,
  bool ru,
) async {
  final topic = _PictureTopic.values.byName(id);
  final all = await _entries(bundle, topic, ru);
  final eligible = _eligiblePrompts(all);
  final entries = eligible.where((e) => e.parentKey == null).toList();
  final details = <String, List<PictureEntry>>{};
  for (final e in eligible) {
    if (e.parentKey case final key?) details.putIfAbsent(key, () => []).add(e);
  }
  List<PictureEntry> withDetails(List<PictureEntry> rows) => [
    for (final e in rows) ...[e, ...?details[e.questionKey]],
  ];
  final sections = <String, (String, String, int)>{};
  const collections = {
    'landmarks',
    'cars',
    'cats',
    'dogs',
    'birds',
    'animals',
    'bread',
    'salads',
    'plants',
    'rarePlants',
    'rareAnimals',
    'worldDishes',
    'sportsTeams',
    'cocktails',
  };
  String entryId(PictureEntry e) => (e.tagId ?? e.asset ?? '').split('/').last;
  if (collections.contains(id)) {
    final data = jsonDecode(
      await bundle.loadString('assets/quizipedia/quiz_themes.json'),
    ) as Map;
    for (final group in data[id] as List) {
      for (final key in group[2] as List) {
        sections[key as String] = (
          group[0] as String,
          group[1] as String,
          topicLevel(id),
        );
      }
    }
  }
  if (id == 'pasta' || id == 'dumplings') {
    final dishes = jsonDecode(
      await bundle.loadString('assets/quizipedia/food_varieties.json'),
    ) as List;
    for (final dish in dishes.where((row) => row['kind'] == id)) {
      final group = switch (dish['round_group']) {
        'long_filled' => (
          'Длинная паста и паста с начинкой',
          'Long and filled pasta',
          2,
        ),
        'short' => (
          'Короткая паста и фигурные формы',
          'Short pasta and special shapes',
          1,
        ),
        'asia' => ('Азия и Кавказ', 'Asia and the Caucasus', 2),
        'europe' => (
          'Европа и Ближний Восток',
          'Europe and the Middle East',
          2,
        ),
        _ => null,
      };
      if (group != null) sections[dish['asset'] as String] = group;
    }
  }
  if (id == 'athletes') {
    for (final (title, english, level, sports) in const [
      (
        'Футбол и регби',
        'Football and rugby',
        1,
        'Футбол|Регби|Американский футбол',
      ),
      (
        'Баскетбол, волейбол, гандбол и крикет',
        'Basketball, volleyball, handball and cricket',
        1,
        'Баскетбол|Волейбол|Гандбол|Крикет',
      ),
      (
        'Хоккей и кёрлинг',
        'Hockey and curling',
        2,
        'Хоккей|Хоккей на траве|Кёрлинг',
      ),
      (
        'Игры с ракеткой',
        'Racket sports',
        2,
        'Теннис|Настольный теннис|Теннис на колясках|Сквош|Бадминтон',
      ),
      (
        'Автогонки и велоспорт',
        'Motor racing and cycling',
        2,
        'Автоспорт|Ралли|Велоспорт',
      ),
      (
        'Лёгкая атлетика и триатлон',
        'Athletics and triathlon',
        2,
        'Лёгкая атлетика|Триатлон',
      ),
      (
        'Гимнастика, тяжёлая атлетика и скалолазание',
        'Gymnastics, weightlifting and climbing',
        3,
        'Спортивная гимнастика|Тяжёлая атлетика|Спортивное скалолазание',
      ),
      (
        'Бокс, борьба и другие единоборства',
        'Boxing, wrestling and other combat sports',
        2,
        'Бокс|Дзюдо|Борьба|Единоборства',
      ),
      (
        'Шахматы, стрельба из лука и фехтование',
        'Chess, archery and fencing',
        3,
        'Шахматы|Стрельба из лука|Фехтование',
      ),
      (
        'Плавание в бассейне и на открытой воде',
        'Swimming in pools and open water',
        2,
        'Плавание|Параплавание|Плавание на открытой воде',
      ),
      (
        'Прыжки в воду, артистическое плавание, гребля и сёрфинг',
        'Diving, artistic swimming, rowing and surfing',
        3,
        'Прыжки в воду|Артистическое плавание|Гребля|Сёрфинг',
      ),
      (
        'Лыжные дисциплины и биатлон',
        'Nordic skiing and biathlon',
        2,
        'Лыжные гонки|Лыжное двоеборье|Прыжки с трамплина|Биатлон',
      ),
      (
        'Горные лыжи, сноуборд и санные трассы',
        'Alpine skiing, snowboarding and sliding sports',
        3,
        'Горнолыжный спорт|Сноуборд|Санный спорт|Бобслей|Скелетон',
      ),
      (
        'Фигурное катание, конькобежный спорт и шорт-трек',
        'Figure skating, speed skating and short track',
        2,
        'Фигурное катание|Конькобежный спорт|Шорт-трек',
      ),
    ]) {
      for (final sport in sports.split('|')) {
        sections[sport] = (title, english, level);
      }
    }
  } else if (id == 'flags') {
    final facts = jsonDecode(
      await bundle.loadString('assets/quizipedia/country_facts.json'),
    );
    final byCode = {for (final row in facts['countries']) row['id']: row};
    final catalog = jsonDecode(
      await bundle.loadString('assets/quizipedia/catalog.json'),
    );
    for (final country in catalog['countries']) {
      final row = byCode[country['id']];
      if (row == null) continue;
      final name = ru
          ? country['name_ru'] as String
          : (country['name_en'] as String).trName;
      sections[name] = switch ((row['region'], row['subregion'])) {
        ('Europe', 'Northern Europe' || 'Western Europe' || 'Eastern Europe') =>
          (
            'Север, запад и восток Европы',
            'Northern, Western and Eastern Europe',
            1,
          ),
        ('Europe', _) ||
        ('Asia', _) when row['id'] == 'TR' || row['region'] == 'Europe' => (
          'Центральная и Южная Европа, Балканы и Турция',
          'Central and Southern Europe, the Balkans and Türkiye',
          1,
        ),
        ('Asia', 'Western Asia' || 'Central Asia') => (
          'Западная и Центральная Азия',
          'Western and Central Asia',
          2,
        ),
        ('Asia', _) || ('Oceania', _) => (
          'Юг и восток Азии, Океания',
          'Southern and Eastern Asia, Oceania',
          2,
        ),
        ('Africa', 'Northern Africa' || 'Western Africa') => (
          'Северная и Западная Африка',
          'Northern and Western Africa',
          2,
        ),
        ('Africa', _) => (
          'Центр, восток и юг Африки',
          'Central, Eastern and Southern Africa',
          3,
        ),
        ('Americas', _) => ('Северная и Южная Америка', 'The Americas', 1),
        _ => ('Другие регионы', 'Other regions', 2),
      };
    }
  }
  (String, String, int)? section(PictureEntry e) =>
      sections[collections.contains(id)
          ? entryId(e)
          : id == 'pasta' || id == 'dumplings'
          ? e.asset
          : id == 'flags'
          ? e.name
          : e.comparisonGroup];
  String subject(PictureEntry e) {
    if (section(e) case final group?) return ru ? group.$1 : group.$2.tr;
    if (e.region.isNotEmpty)
      return e.region == 'ru'
          ? (ru ? 'Россия' : 'Russia'.tr)
          : (ru ? 'Мировая музыка' : 'World music'.tr);
    if (id == 'painters' || id == 'paintings') return '';
    return switch (e.comparisonGroup) {
      'aria' => ru ? 'Арии' : 'Arias'.tr,
      'work' => ru ? 'Произведения' : 'Works'.tr,
      'gin' => ru ? 'Джин' : 'Gin'.tr,
      'rum' => ru ? 'Ром' : 'Rum'.tr,
      'vodka' => ru ? 'Водка' : 'Vodka'.tr,
      'whiskey' => ru ? 'Виски' : 'Whiskey'.tr,
      'cocktail' => ru ? 'Коктейли' : 'Cocktails'.tr,
      'flower' => ru ? 'Цветы' : 'Flowers'.tr,
      'culture' => ru ? 'Культура' : 'Culture'.tr,
      'science' => ru ? 'Наука' : 'Science'.tr,
      'public' => ru ? 'Общество' : 'Society'.tr,
      'tv' => ru ? 'Телевидение' : 'TV'.tr,
      final g => g,
    };
  }

  String key(PictureEntry e) =>
      '${_sportFamily(e.comparisonGroup) ?? ''}/${subject(e)}/${(e.year ?? 0).toString().padLeft(5, '0')}/${e.name}';
  // Authored question sets have a deliberate order. Sorting by answer
  // destroys that order and leaks answers in the chapter chooser.
  if (!topic.isTest && !topic.isAudio)
    entries.sort((a, b) => key(a).compareTo(key(b)));
  String label(List<PictureEntry> rows, int index) {
    final years = rows.map((e) => e.year).whereType<int>().toList()..sort();
    final groups = rows.map(subject).where((e) => e.isNotEmpty).toSet();
    final span = years.isEmpty
        ? ''
        : chapterRange('${years.first}', '${years.last}');
    String t(String a, String b) => ru ? a : b.tr;
    final round = t('Раунд ${index + 1}', 'Round ${index + 1}');
    if (span.isNotEmpty) {
      final prefix = switch (id) {
        'paintings' => t('Картины', 'Paintings'),
        'painters' => t('Авторы картин', 'Artists'),
        'presenters' => t(
          'Ведущие по году рождения',
          'Presenters by birth year',
        ),
        _ => groups.take(3).join(' · '),
      };
      return [if (prefix.isNotEmpty) prefix, span].join(' · ');
    }
    final pair = switch (id) {
      'classicalTest' => [
        t('Инструменты и язык музыки', 'Instruments and notation'),
        t('Узнай композитора по произведению', 'Composers and their works'),
      ],
      'operaTest' => [
        t('«Кармен» и знаменитые арии', 'Carmen and famous arias'),
        t('Оперные герои и сюжеты', 'Opera characters and plots'),
      ],
      'balletTest' => [
        t('Балеты и их композиторы', 'Ballets and composers'),
        t('Движения и язык балета', 'Ballet steps and terminology'),
      ],
      'artTest' => [
        t('Сюжеты картин и их авторы', 'Subjects and artists'),
        t('Мастера и приёмы живописи', 'Artists and techniques'),
      ],
      'deviceTest' => [
        t('Узнай прибор по описанию', 'Name the device'),
        t(
          'Как работали изобретения прошлого?',
          'How did these inventions work?',
        ),
      ],
      'ariaWorks' => [
        t('Узнай арию по голосу', 'Recognise an aria by voice'),
        t('Арии в исторических записях', 'Arias in historic recordings'),
      ],
      _ => const <String>[],
    };
    if (index < pair.length) return pair[index];
    final name = switch (id) {
      'works' => t('Узнай произведение на слух', 'Name the work by ear'),
      'composers' => t('Кто написал эту музыку?', 'Who composed this music?'),
      'performers' => t(
        'Чей голос или оркестр звучит?',
        'Name the voice or orchestra',
      ),
      'songTitles' => t('Узнай песню по фрагменту', 'Name the song'),
      'songPerformers' => t('Кто исполняет песню?', 'Name the performer'),
      _ =>
        groups.isEmpty
            ? (ru ? topic.ru : topic.en.tr)
            : groups.take(2).join(' · '),
    };
    return '$name · $round';
  }

  const sportsArt = {
    'Автогонки и велоспорт': 'motors',
    'Бокс, борьба и другие единоборства': 'combat',
    'Гимнастика, тяжёлая атлетика и скалолазание': 'gymnastics',
    'Лёгкая атлетика и триатлон': 'athletics',
    'Плавание в бассейне и на открытой воде': 'swimming',
    'Прыжки в воду, артистическое плавание, гребля и сёрфинг': 'aquatic',
    'Футбол и регби': 'football',
    'Хоккей и кёрлинг': 'hockey',
    'Шахматы, стрельба из лука и фехтование': 'chess',
    'Фигурное катание, конькобежный спорт и шорт-трек': 'skating',
    'Игры с ракеткой': 'rackets',
    'Горные лыжи, сноуборд и санные трассы': 'alpine',
    'Баскетбол, волейбол, гандбол и крикет': 'basketball',
    'Лыжные дисциплины и биатлон': 'nordic',
  };
  final themed = <String, List<PictureEntry>>{};
  for (final e in entries) {
    if (section(e) != null) themed.putIfAbsent(subject(e), () => []).add(e);
  }
  final curated = themed.isNotEmpty && entries.every((e) => section(e) != null);
  final groups = curated
      ? themed.values.toList()
      : chapterGroups(entries, subject);
  return [
    for (final (index, originals) in groups.indexed)
      for (final rows in [withDetails(originals)])
        QuizChapter(
          curated ? subject(originals.first) : label(originals, index),
          rows.length,
          section(rows.first)?.$3 ?? topicLevel(id),
          (context) => _PictureRound(
            topic: topic,
            ru: ru,
            entries: all,
            promptKeys: rows.map((e) => e.questionKey).toSet(),
          ),
          read: (_) => _PictureTopicPage(
            topic: topic,
            ru: ru,
            entries: rows,
            optionEntries: all,
            fullRound: true,
          ),
          art: id == 'athletes' && sportsArt[section(rows.first)?.$1] != null
              ? 'assets/quizipedia/lesson-cat-sport-${sportsArt[section(rows.first)?.$1]}.webp'
              : rows
                    .map((e) => e.illustration ?? e.asset)
                    .whereType<String>()
                    .where(
                      (s) =>
                          s.startsWith('assets/') &&
                          RegExp(r'\.(webp|png|jpg|jpeg)$').hasMatch(s),
                    )
                    .firstOrNull,
        ),
  ];
}
