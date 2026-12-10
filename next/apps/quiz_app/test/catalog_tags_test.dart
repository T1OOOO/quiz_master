import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_app/catalog_tags.dart';
import 'package:quiz_app/picture_quiz.dart';

void main() {
  final index = CatalogTagIndex({
    'labels': {
      'Q1': {'ru': 'Страна А', 'en': 'Country A'},
    },
    'collections': {
      'athletes': {
        'entries': {
          for (var i = 0; i < 5; i++)
            'athlete-$i': {
              'name': 'Игрок $i',
              'tags': {
                'sport': [i.isEven ? 'Футбол' : 'Хоккей'],
                'citizenship': [i == 3 ? 'Q2' : 'Q1'],
                'birth_year': [1980 + i],
                'occupation': ['Тренер', 'Спортсмен'],
              },
            },
        },
      },
    },
  });

  test('filter intersects properties and unions their values', () {
    final rows = index.collections['athletes']!.values;
    expect(index.label('Q1', true), 'Страна А');
    expect(
      rows
          .where(
            (entry) => entry.matches({
              (facet: 'citizenship', value: 'Q1'),
              (facet: 'sport', value: 'Футбол'),
              (facet: 'sport', value: 'Хоккей'),
            }),
          )
          .map((entry) => entry.id),
      ['athlete-0', 'athlete-1', 'athlete-2', 'athlete-4'],
    );
  });

  test('selection quiz uses only matching cards and can play one question', () {
    final batch = index.round(
      'athletes',
      {(facet: 'citizenship', value: 'Q2'), (facet: 'sport', value: 'Хоккей')},
      true,
      Random(7),
    );
    final question = batch.single;
    expect(question.id, 'athlete-3');
    expect(question.answer, '1983');
    expect(question.prompt, startsWith('Год рождения'));
    expect(question.choices.toSet(), hasLength(4));
    expect(question.choices, contains(question.answer));
    final round = buildPictureRound([
      PictureEntry(
        name: question.answer,
        prompt: question.prompt,
        questionId: question.id,
        choices: question.choices,
      ),
    ], Random(7));
    expect(round, hasLength(1));
    expect(round.single.options.toSet(), question.choices.toSet());
  });
}
