import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'animal_atlas.dart';
import 'childhood_photo_pair.dart';
import 'culture_catalog.dart';
import 'photo_study_directory.dart';
import 'adult_performer_catalog.dart';
import 'picture_quiz.dart';
import 'topic_directory.dart';
import 'ui_text.dart';

class TopicCollections extends StatelessWidget {
  const TopicCollections({super.key, this.collection});

  final String? collection;

  static const groups = <TopicLink>[
    (
      'presenters',
      Icons.mic_outlined,
      'Телеведущие',
      'TV presenters',
      'Портреты и программы',
      'Portraits and programmes',
    ),
    (
      'notable-people',
      Icons.people_outline,
      'Известные люди',
      'Notable people',
      'Учёные, исследователи и общественные деятели',
      'Scientists, explorers and public figures',
    ),
    (
      'childhood-photos',
      Icons.photo_library_outlined,
      'В детстве и взрослыми',
      'Childhood and adult portraits',
      'Архивные фотографии известных людей',
      'Archival photos of notable people',
    ),
    (
      'pasta',
      Icons.restaurant_outlined,
      'Виды пасты',
      'Pasta shapes',
      'Ракушки, трубочки, ленты и спирали',
      'Shells, tubes, ribbons and spirals',
    ),
    (
      'dumplings',
      Icons.ramen_dining_outlined,
      'Пельмени и вареники мира',
      'Dumplings of the world',
      'От хинкали и мантов до димсамов',
      'From khinkali and manti to dim sum',
    ),
    (
      'bread',
      Icons.bakery_dining_outlined,
      'Хлеб и лепёшки',
      'Breads and flatbreads',
      'Багет, фокачча, инжера и другие',
      'Baguette, focaccia, injera and more',
    ),
    (
      'adult-performers',
      Icons.theaters_outlined,
      'Актрисы кино для взрослых',
      'Adult film actresses',
      'Биографии и портреты',
      'Biographies and portraits',
    ),
    (
      'athletes',
      Icons.emoji_events_outlined,
      'Известные спортсмены',
      'Famous athletes',
      'Портреты, достижения и виды спорта',
      'Portraits, achievements and sports',
    ),
    (
      'sports-teams',
      Icons.groups_outlined,
      'Команды и клубы',
      'Teams and clubs',
      'Клубы, сборные и домашние арены',
      'Clubs, national teams and home venues',
    ),
    (
      'world-dishes',
      Icons.restaurant_menu_outlined,
      'Блюда мира',
      'World dishes',
      'Необычные блюда по странам',
      'Distinctive dishes from around the world',
    ),
    (
      'cocktails',
      Icons.local_bar_outlined,
      'Коктейли',
      'Cocktails',
      'Пропорции, приготовление и подача',
      'Measures, mixing and serving',
    ),
    (
      'drinks',
      Icons.emoji_food_beverage_outlined,
      'Напитки',
      'Drinks',
      'Алкогольные и безалкогольные рецепты',
      'Alcoholic and alcohol-free recipes',
    ),
    (
      'rare-plants',
      Icons.local_florist_outlined,
      'Редкие растения',
      'Rare plants',
      'Фотографии и места обитания',
      'Photos and natural ranges',
    ),

    (
      "classical",
      Icons.piano_outlined,
      "Классические произведения",
      "Classical works",
      "Пьесы, увертюры и старые записи",
      "Pieces, overtures and old recordings",
    ),
    (
      "paintings",
      Icons.palette_outlined,
      "Известные картины",
      "Famous artworks",
      "Произведения из музейных каталогов",
      "Works from museum catalogues",
    ),
    (
      "statespeople",
      Icons.account_balance_outlined,
      "Политические деятели прошлого",
      "Historical political figures",
      "Реформы, власть и общественные движения",
      "Reform, government and political movements",
    ),
    (
      "television",
      Icons.tv_outlined,
      "Культовые телепередачи",
      "Iconic TV shows",
      "Викторины, документалистика и шоу",
      "Game shows, documentaries and variety",
    ),
    (
      "series",
      Icons.video_library_outlined,
      "Культовые сериалы",
      "Iconic series",
      "Истории и герои телевидения",
      "Stories and characters from TV",
    ),
    (
      "films",
      Icons.movie_outlined,
      "Культовые фильмы",
      "Iconic films",
      "Советское и мировое кино",
      "Soviet and world cinema",
    ),
    (
      "devices",
      Icons.precision_manufacturing_outlined,
      "Устройства из прошлого",
      "Devices from the past",
      "Исторические изобретения и их назначение",
      "Historical inventions and what they did",
    ),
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
      'rare-birds',
      Icons.flutter_dash_outlined,
      'Редкие птицы',
      'Rare birds',
      'Птицы с фотографиями и фактами',
      'Birds with photos and facts',
    ),
    (
      'rare-fish',
      Icons.set_meal_outlined,
      'Редкие рыбы',
      'Rare fish',
      'Обитатели рек, озёр и океанов',
      'Freshwater and marine species',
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

  static const _collectionCovers = <String, String>{
    'athletes': 'assets/quizipedia/sport-athlete-pele-thumb.webp',
    'sports-teams': 'assets/quizipedia/sport-team-ajax-thumb.webp',
    'world-dishes': 'assets/quizipedia/world-dish-lamington-thumb.webp',
    'cocktails': 'assets/quizipedia/drink-mojito-thumb.webp',
    'drinks': 'assets/quizipedia/drink-ayran-thumb.webp',
    'rare-plants': 'assets/quizipedia/rare-plant-wollemia-thumb.webp',
    'paintings': 'assets/quizipedia/picture-art-436535.webp',
    'animals': 'assets/quizipedia/rare-animal-anoa-thumb.webp',
    'rare-birds': 'assets/quizipedia/rare-animal-akikiki-thumb.webp',
    'rare-fish': 'assets/quizipedia/rare-animal-alabama_sturgeon-thumb.webp',
  };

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
            "aria-un-bel-di",
            "Un bel dì, vedremo",
            "Un bel dì, vedremo",
            "Пуччини · «Мадам Баттерфляй»",
            "Пуччини · «Мадам Баттерфляй»",
          ),
          (
            "aria-factotum",
            "Largo al factotum",
            "Largo al factotum",
            "Россини · «Севильский цирюльник»",
            "Россини · «Севильский цирюльник»",
          ),
          (
            "aria-vissi",
            "Vissi d’arte",
            "Vissi d’arte",
            "Пуччини · «Тоска», действие II",
            "Пуччини · «Тоска», действие II",
          ),
          (
            "aria-donna",
            "La donna è mobile",
            "La donna è mobile",
            "Верди · «Риголетто», действие III",
            "Верди · «Риголетто», действие III",
          ),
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
        "devices": [
          (
            "devices-curta",
            "Карманный калькулятор Curta",
            "Curta calculator",
            "Вычисления без батареек",
            "Вычисления без батареек",
          ),
          (
            "devices-otis-king",
            "Цилиндрическая линейка Отиса Кинга",
            "Otis King calculator",
            "Логарифмы на спирали",
            "Логарифмы на спирали",
          ),
          (
            "devices-hearing-stick",
            "Трость-слуховой аппарат",
            "Walking stick hearing aid",
            "Звук через рукоять",
            "Звук через рукоять",
          ),
          (
            "devices-camera-lucida",
            "Камера-люцида",
            "Camera lucida",
            "Рисование с призмой",
            "Рисование с призмой",
          ),
          (
            "devices-zoetrope",
            "Зоотроп",
            "Zoetrope",
            "Движение из рисунков",
            "Движение из рисунков",
          ),
          (
            "devices-planimeter",
            "Планиметр Санга",
            "Sang’s planimeter",
            "Площадь через обводку границы",
            "Площадь через обводку границы",
          ),
          (
            "devices-radiometer",
            "Радиометр Крукса",
            "Crookes radiometer",
            "Вращение в стеклянной колбе",
            "Вращение в стеклянной колбе",
          ),
          (
            "devices-astrolabe",
            "Астролябия Арсениуса",
            "Arsenius astrolabe",
            "Высота светил и время",
            "Высота светил и время",
          ),
        ],
        "films": [
          (
            "films-iron-tsar",
            "Иван Васильевич меняет профессию",
            "Ivan Vasilievich Changes Profession",
            "Леонид Гайдай · 1973",
            "Леонид Гайдай · 1973",
          ),
          (
            "films-diamond",
            "Бриллиантовая рука",
            "The Diamond Arm",
            "Леонид Гайдай · 1968",
            "Леонид Гайдай · 1968",
          ),
          (
            "films-solaris",
            "Солярис",
            "Solaris",
            "Андрей Тарковский · 1972",
            "Андрей Тарковский · 1972",
          ),
          (
            "films-stalker",
            "Сталкер",
            "Stalker",
            "Андрей Тарковский · 1979",
            "Андрей Тарковский · 1979",
          ),
          (
            "films-vertigo",
            "Головокружение",
            "Vertigo",
            "Альфред Хичкок · 1958",
            "Альфред Хичкок · 1958",
          ),
          (
            "films-seven",
            "Семь самураев",
            "Seven Samurai",
            "Акира Куросава · 1954",
            "Акира Куросава · 1954",
          ),
          (
            "films-spaceodyssey",
            "2001 год: Космическая одиссея",
            "2001: A Space Odyssey",
            "Стэнли Кубрик · 1968",
            "Стэнли Кубрик · 1968",
          ),
          (
            "films-godfather",
            "Крёстный отец",
            "The Godfather",
            "Фрэнсис Форд Коппола · 1972",
            "Фрэнсис Форд Коппола · 1972",
          ),
        ],
        "series": [
          (
            "series-breaking-bad",
            "Во все тяжкие",
            "Breaking Bad",
            "США · криминальная драма",
            "США · криминальная драма",
          ),
          (
            "series-stranger",
            "Очень странные дела",
            "Stranger Things",
            "США · фантастика",
            "США · фантастика",
          ),
          (
            "series-spring",
            "Семнадцать мгновений весны",
            "Seventeen Moments of Spring",
            "СССР · 1973",
            "СССР · 1973",
          ),
          (
            "series-meeting",
            "Место встречи изменить нельзя",
            "The Meeting Place Cannot Be Changed",
            "СССР · 1979",
            "СССР · 1979",
          ),
          (
            "series-sopranos",
            "Клан Сопрано",
            "The Sopranos",
            "HBO · США",
            "HBO · США",
          ),
          (
            "series-doctor-who",
            "Доктор Кто",
            "Doctor Who",
            "BBC · Великобритания",
            "BBC · Великобритания",
          ),
          (
            "series-fawlty",
            "Башни Фолти",
            "Fawlty Towers",
            "BBC · Великобритания",
            "BBC · Великобритания",
          ),
        ],
        "television": [
          (
            "television-sesame",
            "Улица Сезам",
            "Sesame Street",
            "США · детская передача",
            "США · детская передача",
          ),
          (
            "television-what-where-when",
            "Что? Где? Когда?",
            "What? Where? When?",
            "Россия · интеллектуальная игра",
            "Россия · интеллектуальная игра",
          ),
          (
            "television-kvn",
            "КВН",
            "KVN",
            "Россия · командное шоу",
            "Россия · командное шоу",
          ),
          (
            "television-field",
            "Поле чудес",
            "Field of Miracles",
            "Россия · телевикторина",
            "Россия · телевикторина",
          ),
          (
            "television-jeopardy",
            "Jeopardy!",
            "Jeopardy!",
            "США · телевикторина",
            "США · телевикторина",
          ),
          (
            "television-monty",
            "Летающий цирк Монти Пайтона",
            "Monty Python’s Flying Circus",
            "BBC · скетч-шоу",
            "BBC · скетч-шоу",
          ),
          (
            "television-planet",
            "Планета Земля",
            "Planet Earth",
            "BBC · документальный цикл",
            "BBC · документальный цикл",
          ),
          (
            "television-top-gear",
            "Top Gear",
            "Top Gear",
            "BBC · автомобили",
            "BBC · автомобили",
          ),
        ],
        "statespeople": [
          (
            "statespeople-peter",
            "Пётр I",
            "Peter the Great",
            "Россия · 1672–1725",
            "Россия · 1672–1725",
          ),
          (
            "statespeople-catherine",
            "Екатерина II",
            "Catherine the Great",
            "Россия · 1729–1796",
            "Россия · 1729–1796",
          ),
          (
            "statespeople-lincoln",
            "Авраам Линкольн",
            "Abraham Lincoln",
            "США · 1809–1865",
            "США · 1809–1865",
          ),
          (
            "statespeople-mandela",
            "Нельсон Мандела",
            "Nelson Mandela",
            "Южная Африка · 1918–2013",
            "Южная Африка · 1918–2013",
          ),
          (
            "statespeople-tokugawa",
            "Токугава Иэясу",
            "Tokugawa Ieyasu",
            "Япония · 1543–1616",
            "Япония · 1543–1616",
          ),
          (
            "statespeople-bolivar",
            "Симон Боливар",
            "Simón Bolívar",
            "Южная Америка · 1783–1830",
            "Южная Америка · 1783–1830",
          ),
          (
            "statespeople-toussaint",
            "Туссен-Лувертюр",
            "Toussaint Louverture",
            "Сен-Доменг · ок. 1743–1803",
            "Сен-Доменг · ок. 1743–1803",
          ),
          (
            "statespeople-washington",
            "Джордж Вашингтон",
            "George Washington",
            "США · 1732–1799",
            "США · 1732–1799",
          ),
        ],
        "paintings": [
          (
            "paintings-nga-46",
            "Благовещение",
            "The Annunciation",
            "Ян ван Эйк · c. 1434/1436",
            "Ян ван Эйк · c. 1434/1436",
          ),
          (
            "paintings-nga-60",
            "Девушка в красной шляпе",
            "Girl with the Red Hat",
            "Ян Вермеер · c. 1669",
            "Ян Вермеер · c. 1669",
          ),
          (
            "paintings-nga-50724",
            "Джиневра де Бенчи",
            "Ginevra de' Benci [obverse]",
            "Леонардо да Винчи · c. 1474/1478",
            "Леонардо да Винчи · c. 1474/1478",
          ),
          (
            "paintings-nga-39729",
            "Конькобежец",
            "The Skater (Portrait of William Grant)",
            "Гилберт Стюарт · 1782",
            "Гилберт Стюарт · 1782",
          ),
          (
            "paintings-nga-26",
            "Мадонна Альба",
            "The Alba Madonna",
            "Рафаэль · c. 1510",
            "Рафаэль · c. 1510",
          ),
          (
            "paintings-nga-52450",
            "Путешествие жизни: детство",
            "The Voyage of Life: Childhood",
            "Томас Коул · 1842",
            "Томас Коул · 1842",
          ),
          (
            "paintings-nga-46637",
            "Старый музыкант",
            "The Old Musician",
            "Эдуар Мане · 1862",
            "Эдуар Мане · 1862",
          ),
          (
            "paintings-nga-74796",
            "Японский мостик",
            "The Japanese Footbridge",
            "Клод Моне · 1899",
            "Клод Моне · 1899",
          ),
        ],
        "classical": [
          (
            "classical-blue-danube",
            "На прекрасном голубом Дунае",
            "The Blue Danube",
            "Иоганн Штраус (сын)",
            "Иоганн Штраус (сын)",
          ),
          (
            "classical-moonlight",
            "Лунная соната",
            "Moonlight Sonata",
            "Людвиг ван Бетховен",
            "Людвиг ван Бетховен",
          ),
          (
            "classical-rhapsody",
            "Венгерская рапсодия № 12",
            "Hungarian Rhapsody No. 12",
            "Ференц Лист",
            "Ференц Лист",
          ),
          (
            "classical-william-tell",
            "Увертюра к «Вильгельму Теллю»",
            "William Tell Overture",
            "Джоаккино Россини",
            "Джоаккино Россини",
          ),
        ],
        "songs": [
          (
            "song-pack",
            "Пачка сигарет",
            "Pack of Cigarettes",
            "Кино · русский рок",
            "Кино · русский рок",
          ),
          (
            "song-million-roses",
            "Миллион алых роз",
            "A Million Scarlet Roses",
            "Алла Пугачёва · эстрада",
            "Алла Пугачёва · эстрада",
          ),
          (
            "song-katyusha",
            "Катюша",
            "Katyusha",
            "Матвей Блантер и Михаил Исаковский",
            "Матвей Блантер и Михаил Исаковский",
          ),
          (
            "song-moscow-nights",
            "Подмосковные вечера",
            "Moscow Nights",
            "Василий Соловьёв-Седой и Михаил Матусовский",
            "Василий Соловьёв-Седой и Михаил Матусовский",
          ),
          (
            "song-vladivostok",
            "Владивосток 2000",
            "Vladivostok 2000",
            "Мумий Тролль · «Морская»",
            "Мумий Тролль · «Морская»",
          ),
          (
            "song-colonel",
            "Полковнику никто не пишет",
            "No One Writes to the Colonel",
            "Би-2 · саундтрек",
            "Би-2 · саундтрек",
          ),
          (
            "song-not-gonna",
            "Нас не догонят",
            "Not Gonna Get Us",
            "t.A.T.u. · поп",
            "t.A.T.u. · поп",
          ),
          (
            "song-black-sea",
            "У Чёрного моря",
            "By the Black Sea",
            "Леонид Утёсов · эстрада",
            "Леонид Утёсов · эстрада",
          ),
          (
            "song-hey-jude",
            "Hey Jude",
            "Hey Jude",
            "The Beatles · 1968",
            "The Beatles · 1968",
          ),
          (
            "song-dancing-queen",
            "Dancing Queen",
            "Dancing Queen",
            "ABBA · Arrival",
            "ABBA · Arrival",
          ),
          (
            "song-rolling-stone",
            "Like a Rolling Stone",
            "Like a Rolling Stone",
            "Боб Дилан · 1965",
            "Боб Дилан · 1965",
          ),
          (
            "song-always-love",
            "I Will Always Love You",
            "I Will Always Love You",
            "Уитни Хьюстон · «Телохранитель»",
            "Уитни Хьюстон · «Телохранитель»",
          ),
          (
            "song-satisfaction",
            "(I Can’t Get No) Satisfaction",
            "(I Can’t Get No) Satisfaction",
            "The Rolling Stones · 1965",
            "The Rolling Stones · 1965",
          ),
          (
            "song-respect",
            "Respect",
            "Respect",
            "Арета Франклин · 1967",
            "Арета Франклин · 1967",
          ),
          (
            "song-rainbow",
            "Over the Rainbow",
            "Over the Rainbow",
            "Джуди Гарленд · «Волшебник страны Оз»",
            "Джуди Гарленд · «Волшебник страны Оз»",
          ),
          (
            "song-johnny",
            "Johnny B. Goode",
            "Johnny B. Goode",
            "Чак Берри · рок-н-ролл",
            "Чак Берри · рок-н-ролл",
          ),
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
          (
            "song-recording-kalinka",
            "Калинка",
            "Kalinka",
            "Альберт Янпольский",
            "Альберт Янпольский",
          ),
          (
            "song-recording-boatmen",
            "Эй, ухнем!",
            "Song of the Volga Boatmen",
            "Фёдор Шаляпин",
            "Фёдор Шаляпин",
          ),
          (
            "song-recording-ne-vecher",
            "Ой, да не вечер",
            "Oi, da ne vecher",
            "Лена Селянина",
            "Лена Селянина",
          ),
          (
            "song-recording-vorot",
            "Как у наших у ворот",
            "Kak u nashikh u vorot",
            "Gnosandes",
            "Gnosandes",
          ),
          (
            "song-recording-auld",
            "Auld Lang Syne",
            "Auld Lang Syne",
            "Оркестр Армии США",
            "Оркестр Армии США",
          ),
          (
            "song-recording-grace",
            "Amazing Grace",
            "Amazing Grace",
            "Airmen of Note",
            "Airmen of Note",
          ),
          (
            "song-recording-tipperary",
            "It’s a Long Way to Tipperary",
            "It’s a Long Way to Tipperary",
            "Альберт Фаррингтон",
            "Альберт Фаррингтон",
          ),
          (
            "song-recording-over-there",
            "Over There",
            "Over There",
            "Энрико Карузо",
            "Энрико Карузо",
          ),
          (
            "song-recording-funiculi",
            "Funiculì, Funiculà",
            "Funiculì, Funiculà",
            "Франческо Дадди",
            "Франческо Дадди",
          ),
          (
            "song-recording-marseillaise",
            "Марсельеза",
            "La Marseillaise",
            "Историческая мелодия",
            "Историческая мелодия",
          ),
          (
            "song-recording-greensleeves",
            "Greensleeves",
            "Greensleeves",
            "Историческая мелодия",
            "Историческая мелодия",
          ),
        ],
      };

  @override
  Widget build(BuildContext context) {
    if (const {'animals', 'rare-birds', 'rare-fish'}.contains(collection)) {
      return AnimalsPage(
        key: ValueKey(collection),
        rareOnly: true,
        initialGroup: switch (collection) {
          'rare-birds' => 'Птицы',
          'rare-fish' => 'Рыбы',
          _ => null,
        },
        photoPractice: (context, group) =>
            PictureQuizPage.collectionRound(context, 'animals', group: group),
      );
    }
    if (collection == 'rare-plants') {
      return PhotoStudyDirectory(
        title: const ('Редкие растения', 'Rare plants'),
        asset: 'picture_rare_plants',
        practice: (context) =>
            PictureQuizPage.collectionRound(context, 'rare-plants'),
      );
    }
    if (collection == 'cocktails') {
      return PhotoStudyDirectory(
        key: const ValueKey('cocktails'),
        title: const ('Коктейли', 'Cocktails'),
        asset: 'study_drinks',
        kind: 'cocktail',
        practiceLabel: const ('Угадай по составу', 'Identify by ingredients'),
        practice: (context) => PictureQuizPage.collectionRound(
          context,
          'cocktails',
          startInPractice: true,
        ),
      );
    }
    if (collection == 'drinks') {
      return const PhotoStudyDirectory(
        key: ValueKey('drinks'),
        title: ('Напитки', 'Drinks'),
        asset: 'study_drinks',
        kind: 'drink',
      );
    }
    if (collection == 'athletes' || collection == 'sports-teams') {
      final athletes = collection == 'athletes';
      return PhotoStudyDirectory(
        key: ValueKey(collection),
        title: athletes
            ? const ('Известные спортсмены', 'Famous athletes')
            : const ('Команды и клубы', 'Teams and clubs'),
        asset: athletes ? 'sports_athletes' : 'sports_teams',
        practice: (context) =>
            PictureQuizPage.collectionRound(context, collection!),
      );
    }
    if (collection == 'adult-performers') {
      return const AdultPerformerCatalog();
    }
    if (collection == 'childhood-photos') {
      return PhotoStudyDirectory(
        title: const ('В детстве и взрослыми', 'Childhood and adult portraits'),
        asset: 'childhood_photos',
        practice: PictureQuizPage.childhoodRound,
        practiceLabel: const (
          'Угадай по детскому фото',
          'Guess from a childhood photo',
        ),
        detailBuilder: (row) => ChildhoodPhotoPairPage(entry: row),
      );
    }
    if (collection == 'world-dishes') {
      return PhotoStudyDirectory(
        title: const ('Блюда мира', 'World dishes'),
        asset: 'world_dishes',
        practice: (context) =>
            PictureQuizPage.collectionRound(context, 'world-dishes'),
      );
    }
    if (collection == 'art-catalog') return const CultureCatalogPage(art: true);
    if (collection == 'music-catalog') return const CultureCatalogPage();
    if (collection == 'classical-catalog') {
      return const CultureCatalogPage(classical: true);
    }
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final group = groups.where((item) => item.$1 == collection).firstOrNull;
    final photoCollection = switch (collection) {
      'pasta' || 'dumplings' || 'bread' => ('food_varieties', collection!),
      'salad-varieties' => ('food_varieties', 'salads'),
      'presenters' => ('notable_people', 'tv'),
      'notable-people' => ('notable_people', 'notable'),
      _ => null,
    };
    if (photoCollection != null) {
      return PhotoStudyDirectory(
        key: ValueKey(collection),
        title: group == null
            ? const ('Виды салатов', 'Salads')
            : (group.$3, group.$4),
        asset: photoCollection.$1,
        kind: photoCollection.$2,
        practiceLabel: const ('Начать тренировку', 'Start practice'),
        practice: (context) => PictureQuizPage.collectionRound(
          context,
          collection!,
          startInPractice: true,
        ),
        detailBuilder: (entry) => PhotoStudyDetail(entry: entry),
      );
    }
    if (group == null) {
      return TopicDirectory(
        title: const ('Тематические подборки', 'Topic collections'),
        header: Card(
          key: const Key('topic-audio-preview'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ru ? 'Музыкальный фрагмент' : 'Music excerpt'.tr,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  ru
                      ? '«Волшебная флейта» — из классической подборки'
                      : 'The Magic Flute — from the classical collection'.tr,
                ),
                const SizedBox(height: 12),
                if (ModalRoute.isCurrentOf(context) != false)
                  AudioExcerptPlayer(
                    asset: 'assets/quizipedia/classical-clip-01.mp3',
                    ru: ru,
                  ),
              ],
            ),
          ),
        ),
        mediaAssets: _collectionCovers,
        items: [
          for (final (id, icon, ru, en, detailRu, detailEn) in groups)
            ('/topics/$id', icon, ru, en, detailRu, detailEn),
        ],
      );
    }
    final showCatalog = const {
      'songs',
      'classical',
      'paintings',
    }.contains(group.$1);
    final catalogLink = showCatalog
        ? ListTile(
            key: const Key('culture-catalog-link'),
            leading: const Icon(Icons.library_books_outlined),
            title: Text(
              group.$1 == 'paintings'
                  ? (ru
                        ? 'Каталог работ, художников и галерей'
                        : 'Artworks, artists and galleries'.tr)
                  : (ru ? 'Музыкальный каталог' : 'Music catalogue'.tr),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(switch (group.$1) {
              'paintings' => '/topics/art-catalog',
              'classical' => '/topics/classical-catalog',
              _ => '/topics/music-catalog',
            }),
          )
        : null;
    return TopicDirectory(
      title: (group.$3, group.$4),
      items: [
        for (final (id, ru, en, detailRu, detailEn) in _chapters[group.$1]!)
          ('/study/$id', group.$2, ru, en, detailRu, detailEn),
      ],
      header: switch (group.$1) {
        'salads' => Card(
          child: ListTile(
            leading: const Icon(Icons.quiz_outlined),
            title: Text(
              ru ? 'Фотокаталог и квиз' : 'Photo catalogue and quiz'.tr,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/topics/salad-varieties'),
          ),
        ),
        'songs' => Card(
          child: Column(
            children: [
              ?catalogLink,
              for (final performer in [false, true])
                ListTile(
                  leading: Icon(
                    performer ? Icons.mic_outlined : Icons.headphones_rounded,
                  ),
                  title: Text(
                    performer
                        ? (ru ? 'Угадай исполнителя' : 'Name the performer'.tr)
                        : (ru ? 'Угадай песню' : 'Name the song'.tr),
                  ),
                  subtitle: Text(
                    ru
                        ? '8 вопросов по аудиофрагментам'
                        : '8 listening questions'.tr,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => PictureQuizPage.songRound(
                        context,
                        performer: performer,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        'arias' || 'classical' || 'paintings' || 'devices' => Card(
          child: Column(
            children: [
              ?catalogLink,
              ListTile(
                leading: const Icon(Icons.quiz_outlined),
                title: Text(switch (group.$1) {
                  'arias' =>
                    ru ? 'Угадай арию по записи' : 'Name the aria by ear'.tr,
                  'classical' =>
                    ru
                        ? 'Угадай произведение по записи'
                        : 'Name the work by ear'.tr,
                  'paintings' => ru ? 'Угадай картину' : 'Name the artwork'.tr,
                  _ =>
                    ru ? 'Угадай назначение' : 'Guess the device’s purpose'.tr,
                }),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) =>
                        PictureQuizPage.collectionRound(context, group.$1),
                  ),
                ),
              ),
            ],
          ),
        ),
        _ => null,
      },
      footer: switch (group.$1) {
        'dances' || 'opera' => ListTile(
          leading: const Icon(Icons.quiz_outlined),
          title: Text(
            group.$1 == 'opera'
                ? (ru ? 'Большой квиз по операм' : 'Opera quiz'.tr)
                : (ru ? 'Большой квиз по балету' : 'Ballet quiz'.tr),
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
