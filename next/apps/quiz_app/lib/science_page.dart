import 'package:flutter/material.dart';

import 'topic_directory.dart';

class SciencePage extends StatelessWidget {
  const SciencePage({super.key});

  static const _disciplines = [
    (
      'biology',
      Icons.biotech_outlined,
      'Биология',
      'Biology',
      'Как ДНК хранит информацию',
      'How DNA stores information',
    ),
    (
      'chemistry',
      Icons.science_outlined,
      'Химия',
      'Chemistry',
      'Что определяет химический элемент',
      'What defines a chemical element',
    ),
    (
      'physics',
      Icons.speed_outlined,
      'Физика',
      'Physics',
      'Как сила меняет скорость',
      'How force changes velocity',
    ),
    (
      'astronomy',
      Icons.nights_stay_outlined,
      'Астрономия',
      'Astronomy',
      'Почему Луна меняет форму на небе',
      'Why the Moon changes shape in the sky',
    ),
    (
      'geology',
      Icons.terrain_outlined,
      'Геология',
      'Geology',
      'Как образуются горные породы',
      'How rocks form',
    ),
    (
      'ecology',
      Icons.eco_outlined,
      'Экология',
      'Ecology',
      'Как читать пищевую сеть',
      'How to read a food web',
    ),
  ];

  @override
  Widget build(BuildContext context) => TopicDirectory(
    title: ('Наука', 'Science'),
    items: [
      for (final (id, icon, ru, en, topicRu, topicEn) in _disciplines)
        ('/study/science-$id', icon, ru, en, topicRu, topicEn),
    ],
  );
}
