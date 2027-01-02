part of 'main.dart';

// Only titles and routes are needed to browse. The full study catalogue is
// loaded on demand for article search, reading or starting a practice.
typedef _Leaf = ({
  String path,
  String title,
  String subject,
  String topic,
  String art,
  String shelf,
  int count,
  String? reading,
});
List<_Leaf> _leaves(_GameLink game, Map<String, dynamic> index, bool ru) {
  final uri = Uri.parse(game.path);
  final id = uri.pathSegments[1];
  final kind = uri.pathSegments.first;
  final key = kind == 'atlas'
      ? 'play/${uri.queryParameters['practice']}'
      : '$kind/$id';
  if (kind == 'play' && (id == 'elements' || id == 'name-element')) {
    final everyday = id == 'elements';
    return [
      (
        path: game.path,
        title: game.title,
        subject: ru ? 'Химия' : 'Chemistry'.tr,
        topic: game.topic,
        shelf: ru ? 'Периодическая таблица' : 'Periodic table'.tr,
        art: 'assets/quizipedia/${everyday ? 'home' : 'lesson'}-chemistry.webp',
        count: everyday ? everydayElements.length : propertyElements.length,
        reading: '/play/$id?read=1',
      ),
    ];
  }
  // An illustrated collection is one card: its round draws on every entry.
  if (kind == 'varieties') {
    final item = _varietyItems.where((i) => i.game == game.path).firstOrNull;
    if (item == null) return [];
    final section = ru
        ? item.section
        : (_varietySectionEnglish[item.section] ?? item.section).tr;
    return [
      (
        path: game.path,
        title: game.title,
        subject: section,
        topic: game.topic,
        art: item.cover,
        shelf: section,
        count: game.questionCount,
        reading: item.guideOnly
            ? _guidePath(item.slug)
            : '/varieties/${item.slug}',
      ),
    ];
  }
  // Keep country exercises together on both the overview and topic grids.
  final countryShelf = switch (key) {
    'play/flags' => ru ? 'Флаги мира' : 'World flags'.tr,
    'play/find' ||
    'play/outline' => ru ? 'Страны на карте' : 'Countries on the map'.tr,
    'study/geography-countries' ||
    'play/fact-countries' => ru ? 'Страноведение' : 'Country profiles'.tr,
    _ when key.startsWith('quiz/prep-flags-') =>
      ru ? 'Флаги мира' : 'World flags'.tr,
    _ when key.startsWith('quiz/prep-capitals-') =>
      ru ? 'Столицы мира' : 'World capitals'.tr,
    // Light party rounds stay together ahead of the serious New Year quizzes.
    _ when key.startsWith('study/fun-') =>
      ru ? 'Весёлые квизы' : 'Party quizzes'.tr,
    _ => null,
  };
  final parts = index[key] as List?;
  if (parts == null || uri.queryParameters.containsKey('group')) return [];
  return [
    for (final (i, row) in parts.indexed)
      (
        path: switch (kind) {
          'atlas' => game.path,
          'quiz' => _quizLocation(id, i, null, play: true),
          'play' when id.startsWith('fact-') =>
            row[4] == '' ? game.path : '${game.path}?fields=${row[4]}',
          'play' when id == 'organs' || id == 'bones' => game.path,
          _ => '/series/$kind/$id?part=$i',
        },
        title: row[ru ? 0 : 1] == ''
            ? game.title
            : ru
            ? row[0] as String
            : (row[1] as String).tr,
        subject: game.title,
        topic: game.topic,
        art: 'assets/quizipedia/${row[5]}',
        shelf: countryShelf ?? (ru ? row[6] as String : game.title),
        count:
            kind == 'play' &&
                PictureQuizPage.games(false).any((g) => g.id == id)
            ? min(25, row[2] as int)
            : row[2] as int,
        reading: switch (kind) {
          'atlas' => ru ? '/lesson/$key' : null,
          'quiz' when _quizPreparations.containsKey(id) =>
            '/quiz/$id/prepare?read=1',
          'study' => '/series/study/$id?part=$i&read=1',
          'play' when PictureQuizPage.games(false).any((g) => g.id == id) =>
            '/series/play/$id?part=$i&read=1',
          'play' when id.startsWith('fact-') => Uri(
            path: game.path,
            queryParameters: {
              'read': '1',
              if (row[4] != '') 'fields': row[4] as String,
            },
          ).toString(),
          'play' => '/play/$id?read=1',
          _ => null,
        },
      ),
  ];
}

List<List<_Leaf>> _shelvesOfTen(List<_Leaf> rows) {
  final shelves = <String, List<_Leaf>>{};
  for (final card in rows) {
    (shelves[card.shelf] ??= []).add(card);
  }
  return [
    for (final group in [
      for (final title in const [
        'Весёлые квизы',
        'Party quizzes',
        'Флаги мира',
        'World flags',
        'Столицы мира',
        'World capitals',
        'Страны на карте',
        'Countries on the map',
        'Страноведение',
        'Country profiles',
      ])
        if (shelves.remove(title) case final cards?) cards,
      ...shelves.values,
    ])
      for (int i = 0; i < group.length; i += 10)
        group.sublist(i, min(i + 10, group.length)),
  ];
}
