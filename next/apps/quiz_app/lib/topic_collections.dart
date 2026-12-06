import 'package:flutter/material.dart';

import 'animal_atlas.dart';
import 'picture_quiz.dart';
import 'topic_directory.dart';

class TopicCollections extends StatelessWidget {
  const TopicCollections({super.key, this.collection});

  final String? collection;

  static const _groups = <TopicLink>[
    (
      'dances',
      Icons.music_note_outlined,
      'Танцы',
      'Dances',
      'Балет, вальс, сальса и другие стили',
      'Ballet, waltz, salsa and more',
    ),
    (
      'language',
      Icons.translate_outlined,
      'Языковые термины',
      'Language terms',
      'От фонем до фразеологизмов',
      'From phonemes to idioms',
    ),
    (
      'fruits',
      Icons.eco_outlined,
      'Редкие фрукты',
      'Unusual fruits',
      'Рамбутан, жаботикаба и другие',
      'Rambutan, jaboticaba and more',
    ),
    (
      'salads',
      Icons.restaurant_outlined,
      'Виды салатов',
      'Salads',
      'Греческий, нисуаз, табуле и другие',
      'Greek salad, Niçoise, tabbouleh and more',
    ),
    (
      'animals',
      Icons.pets_outlined,
      'Редкие животные',
      'Rare animals',
      'Виды, особенности и места обитания',
      'Species, adaptations and habitats',
    ),
    (
      'opera',
      Icons.theater_comedy_outlined,
      'Номера в операх',
      'Opera numbers',
      'Арии, дуэты и отдельные номера',
      'Arias, duets and individual numbers',
    ),
    (
      'musicals',
      Icons.queue_music_outlined,
      'Мюзиклы',
      'Musicals',
      'Спектакли, персонажи и песни',
      'Shows, characters and songs',
    ),
    (
      "arias",
      Icons.audiotrack_outlined,
      "Арии",
      "Arias",
      "Хабанера, Nessun dorma и другие номера",
      "Habanera, Nessun dorma and more",
    ),
    (
      "trials",
      Icons.gavel_outlined,
      "Исторические судебные процессы",
      "Historical trials",
      "Афины, Салем и Нюрнберг",
      "Athens, Salem and Nuremberg",
    ),
    (
      "missions",
      Icons.rocket_launch_outlined,
      "Космические миссии",
      "Space missions",
      "Луна, внешние планеты, астероиды",
      "The Moon, outer planets and asteroids",
    ),
    (
      "astronauts",
      Icons.person_outline,
      "Космонавты и астронавты",
      "Cosmonauts and astronauts",
      "Гагарин, Терешкова, Армстронг и Райд",
      "Gagarin, Tereshkova, Armstrong and Ride",
    ),
    (
      "sayings",
      Icons.format_quote_outlined,
      "Поговорки и крылатые фразы",
      "Sayings and quotations",
      "Значения и происхождение выражений",
      "Meanings and origins",
    ),
    (
      "poems",
      Icons.auto_stories_outlined,
      "Популярные стихи",
      "Popular poems",
      "Пушкин, Лермонтов, Тютчев и Фет",
      "Pushkin, Lermontov, Tyutchev and Fet",
    ),
    (
      "songs",
      Icons.headphones_outlined,
      "Культовые песни",
      "Iconic songs",
      "Queen, Леннон, Майкл Джексон и Nirvana",
      "Queen, Lennon, Michael Jackson and Nirvana",
    ),
  ];

  static const _chapters =
      <String, List<(String, String, String, String, String)>>{
        'dances': [
          (
            'dance-ballet',
            'Классический балет',
            'Classical ballet',
            'Па-де-де и язык движений',
            'Pas de deux and movement terms',
          ),
          (
            'dance-waltz',
            'Вальс',
            'Waltz',
            'Счёт на три, медленный и венский',
            'Triple metre, slow and Viennese',
          ),
          (
            'dance-tango',
            'Аргентинское танго',
            'Argentine tango',
            'Рио-де-ла-Плата и милонга',
            'The Río de la Plata and milongas',
          ),
          (
            'dance-salsa',
            'Сальса',
            'Salsa',
            'Нью-Йорк, Карибы и стиль Кали',
            'New York, the Caribbean and Cali style',
          ),
          (
            'dance-flamenco',
            'Фламенко',
            'Flamenco',
            'Пение, движение и сопровождение',
            'Song, dance and accompaniment',
          ),
          (
            'dance-breaking',
            'Брейкинг',
            'Breaking',
            'Топрок, футворк и фризы',
            'Toprock, footwork and freezes',
          ),
          (
            'dance-merengue',
            'Меренге',
            'Merengue',
            'Парный танец Доминиканы',
            'A Dominican partner dance',
          ),
          (
            'dance-irish-step',
            'Ирландский степ',
            'Irish step dance',
            'Мягкая и жёсткая обувь, рил и джига',
            'Soft and hard shoes, reels and jigs',
          ),
        ],
        'language': [
          (
            'terms-phoneme',
            'Фонема и аллофон',
            'Phoneme and allophone',
            'Звуки, которые различают слова',
            'Sounds that distinguish words',
          ),
          (
            'terms-morpheme',
            'Морфема, корень и суффикс',
            'Morpheme, root and suffix',
            'Из чего складывается слово',
            'How words are built',
          ),
          (
            'terms-homonyms',
            'Омонимы, омофоны и омографы',
            'Homonyms, homophones and homographs',
            'Совпадение звучания или написания',
            'Shared spelling or pronunciation',
          ),
          (
            'terms-idiom',
            'Фразеологизм',
            'Idiom',
            'Устойчивые выражения',
            'Fixed expressions',
          ),
        ],
        'fruits': [
          (
            'fruit-rambutan',
            'Рамбутан',
            'Rambutan',
            'Плод с «волосатой» кожурой',
            'A fruit with a hairy-looking skin',
          ),
          (
            'fruit-jabuticaba',
            'Жаботикаба',
            'Jabuticaba',
            'Как плоды растут на стволе',
            'Fruit that grows on the trunk',
          ),
          (
            'fruit-jackfruit',
            'Джекфрут',
            'Jackfruit',
            'Крупное соплодие с отдельными дольками',
            'A large compound fruit with separate bulbs',
          ),
          (
            'fruit-breadfruit',
            'Плод хлебного дерева',
            'Breadfruit',
            'От соцветия к крахмалистому плоду',
            'From a flower cluster to a starchy fruit',
          ),
        ],
        'salads': [
          (
            'salad-greek',
            'Греческий салат',
            'Greek salad',
            'Хориатики с фетой и оливками',
            'Choriatiki with feta and olives',
          ),
          (
            'salad-nicoise',
            'Нисуаз',
            'Niçoise',
            'Ницца, овощи, тунец и анчоусы',
            'Nice, vegetables, tuna and anchovies',
          ),
          (
            'salad-tabbouleh',
            'Табуле',
            'Tabbouleh',
            'Петрушка, булгур и лимон',
            'Parsley, bulgur and lemon',
          ),
          (
            'salad-dakos',
            'Дакос',
            'Dakos',
            'Критский салат на ячменном сухаре',
            'A Cretan salad built on a barley rusk',
          ),
          (
            'salad-caesar',
            'Цезарь',
            'Caesar salad',
            'Тихуана, ромэн, пармезан и гренки',
            'Tijuana, romaine, Parmesan and croutons',
          ),
        ],
        'opera': [
          (
            'opera-forms',
            'Из чего состоит опера',
            'The parts of an opera',
            'Увертюра, ария, речитатив, дуэт и хор',
            'Overture, aria, recitative, duet and chorus',
          ),
          (
            'opera-carmen',
            'Кармен',
            'Carmen',
            'Хабанера, сегидилья, куплеты Тореадора и песня о цветке',
            'Habanera, Seguidilla, Toreador Song and Flower Song',
          ),
          (
            'opera-magic-flute',
            'Волшебная флейта',
            'The Magic Flute',
            'Ария Царицы ночи и дуэт Папагено и Папагены',
            'The Queen of the Night aria and the Papageno–Papagena duet',
          ),
        ],
        'musicals': [
          (
            'musical-cats',
            'Кошки',
            'Cats',
            'Гризабелла и Memory',
            'Grizabella and Memory',
          ),
          (
            'musical-phantom',
            'Призрак оперы',
            'The Phantom of the Opera',
            'Кристина и The Music of the Night',
            'Christine and The Music of the Night',
          ),
          (
            'musical-les-mis',
            'Отверженные',
            'Les Misérables',
            'Фантина и I Dreamed a Dream',
            'Fantine and I Dreamed a Dream',
          ),
          (
            'musical-mamma-mia',
            'Mamma Mia!',
            'Mamma Mia!',
            'История Софи под песни ABBA',
            'Sophie’s story told with songs by ABBA',
          ),
        ],
        "arias": [
          (
            "aria-habanera",
            "Хабанера",
            "Habanera",
            "Жорж Бизе · «Кармен», действие I",
            "Bizet’s Carmen, Act I",
          ),
          (
            "aria-queen",
            "Ария Царицы ночи",
            "Queen of the Night aria",
            "Моцарт · «Волшебная флейта», действие II",
            "Mozart’s The Magic Flute, Act II",
          ),
          (
            "aria-nessun-dorma",
            "Nessun dorma",
            "Nessun dorma",
            "Пуччини · «Турандот», действие III",
            "Puccini’s Turandot, Act III",
          ),
          (
            "aria-figaro",
            "Largo al factotum",
            "Largo al factotum",
            "Россини · «Севильский цирюльник», действие I",
            "Rossini’s The Barber of Seville, Act I",
          ),
        ],
        "trials": [
          (
            "trial-socrates",
            "Суд над Сократом",
            "Trial of Socrates",
            "Афины, 399 год до н. э.",
            "Athens, 399 BCE",
          ),
          (
            "trial-salem",
            "Салемские процессы",
            "Salem witch trials",
            "Массачусетс, 1692 год",
            "Massachusetts, 1692",
          ),
          (
            "trial-nuremberg",
            "Нюрнбергский процесс",
            "Nuremberg trial",
            "Международный военный трибунал, 1945–1946",
            "International Military Tribunal, 1945–1946",
          ),
        ],
        "missions": [
          (
            "mission-apollo11",
            "Аполлон-11",
            "Apollo 11",
            "Первая высадка людей на Луну",
            "The first crewed lunar landing",
          ),
          (
            "mission-voyager",
            "Вояджер",
            "Voyager",
            "Два аппарата и четыре планеты-гиганта",
            "Two spacecraft and four giant planets",
          ),
          (
            "mission-cassini",
            "Кассини — Гюйгенс",
            "Cassini–Huygens",
            "Сатурн и посадка на Титан",
            "Saturn and the Titan landing",
          ),
          (
            "mission-osiris",
            "OSIRIS-REx",
            "OSIRIS-REx",
            "Как образец Бенну доставили на Землю",
            "Sample return from asteroid Bennu",
          ),
        ],
        "astronauts": [
          (
            "astronaut-gagarin",
            "Юрий Гагарин",
            "Yuri Gagarin",
            "Первый человек в космосе",
            "The first human in space",
          ),
          (
            "astronaut-tereshkova",
            "Валентина Терешкова",
            "Valentina Tereshkova",
            "Первая женщина в космосе",
            "The first woman in space",
          ),
          (
            "astronaut-armstrong",
            "Нил Армстронг",
            "Neil Armstrong",
            "От «Джемини-8» до «Аполлона-11»",
            "From Gemini 8 to Apollo 11",
          ),
          (
            "astronaut-ride",
            "Салли Райд",
            "Sally Ride",
            "Первая американка в космосе",
            "The first American woman in space",
          ),
        ],
        "sayings": [
          (
            "sayings-work",
            "Пословицы о труде и терпении",
            "Proverbs about work and patience",
            "Четыре примера со значениями",
            "Four examples and what they mean",
          ),
          (
            "sayings-choices",
            "Поговорки и пословицы о решениях",
            "Sayings about decisions",
            "Четыре выражения для повседневных ситуаций",
            "Four everyday expressions",
          ),
          (
            "sayings-quotes",
            "Крылатые фразы из литературы",
            "Quotations from literature",
            "Грибоедов и Крылов: кто сказал и когда употребляют",
            "Griboyedov and Krylov in everyday speech",
          ),
        ],
        "poems": [
          (
            "poem-winter",
            "Зимнее утро",
            "Winter Morning",
            "Александр Пушкин",
            "Alexander Pushkin",
          ),
          (
            "poem-sail",
            "Парус",
            "The Sail",
            "Михаил Лермонтов",
            "Mikhail Lermontov",
          ),
          (
            "poem-storm",
            "Весенняя гроза",
            "Spring Thunderstorm",
            "Фёдор Тютчев",
            "Fyodor Tyutchev",
          ),
          (
            "poem-whisper",
            "Шёпот, робкое дыханье",
            "Whisper, Timid Breathing",
            "Афанасий Фет",
            "Afanasy Fet",
          ),
        ],
        "songs": [
          (
            "song-bohemian",
            "Bohemian Rhapsody",
            "Bohemian Rhapsody",
            "Queen · 1975",
            "Queen · 1975",
          ),
          (
            "song-imagine",
            "Imagine",
            "Imagine",
            "Джон Леннон и Йоко Оно · 1971",
            "John Lennon and Yoko Ono · 1971",
          ),
          (
            "song-billie-jean",
            "Billie Jean",
            "Billie Jean",
            "Майкл Джексон · Thriller",
            "Michael Jackson · Thriller",
          ),
          (
            "song-teen-spirit",
            "Smells Like Teen Spirit",
            "Smells Like Teen Spirit",
            "Nirvana · Nevermind, 1991",
            "Nirvana · Nevermind, 1991",
          ),
        ],
      };

  @override
  Widget build(BuildContext context) {
    if (collection == 'animals') return const AnimalsPage(rareOnly: true);
    final group = _groups.where((item) => item.$1 == collection).firstOrNull;
    if (group == null) {
      return TopicDirectory(
        title: const ('Тематические подборки', 'Topic collections'),
        items: [
          for (final (id, icon, ru, en, detailRu, detailEn) in _groups)
            ('/topics/$id', icon, ru, en, detailRu, detailEn),
        ],
      );
    }
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    return TopicDirectory(
      title: (group.$3, group.$4),
      items: [
        for (final (id, ru, en, detailRu, detailEn) in _chapters[group.$1]!)
          ('/study/$id', group.$2, ru, en, detailRu, detailEn),
      ],
      footer: switch (group.$1) {
        'dances' || 'opera' => ListTile(
          leading: const Icon(Icons.quiz_outlined),
          title: Text(
            group.$1 == 'opera'
                ? (ru ? 'Большой квиз по операм' : 'Opera quiz')
                : (ru ? 'Большой квиз по балету' : 'Ballet quiz'),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => group.$1 == 'opera'
                  ? PictureQuizPage.operaRound(context)
                  : PictureQuizPage.balletRound(context),
            ),
          ),
        ),
        _ => null,
      },
    );
  }
}
