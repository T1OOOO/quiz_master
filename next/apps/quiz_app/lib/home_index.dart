part of 'main.dart';

// Only titles and routes are needed to browse. The full study catalogue is
// loaded on demand for article search, reading or starting a practice.
typedef _Leaf = ({
  String path,
  String title,
  String subject,
  String topic,
  String art,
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
        subject: ru ? 'Химия' : 'Chemistry',
        topic: game.topic,
        art: 'assets/quizipedia/${everyday ? 'home' : 'lesson'}-chemistry.webp',
        count: everyday ? everydayElements.length : propertyElements.length,
        reading: '/play/elements?read=1',
      ),
    ];
  }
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
        title: row[ru ? 0 : 1] == '' ? game.title : row[ru ? 0 : 1] as String,
        subject: game.title,
        topic: game.topic,
        art: 'assets/quizipedia/tile-${row[5]}.webp',
        count:
            kind == 'play' &&
                PictureQuizPage.games(false).any((g) => g.id == id)
            ? min(25, row[2] as int)
            : row[2] as int,
        reading: switch (kind) {
          'quiz' when _quizPreparations.containsKey(id) =>
            '/quiz/$id/prepare?read=1',
          'study' => '/series/study/$id?part=$i&read=1',
          'play' when PictureQuizPage.games(false).any((g) => g.id == id) =>
            '/series/play/$id?part=$i&read=1',
          'play' when !id.startsWith('fact-') => '/play/$id?read=1',
          _ => null,
        },
      ),
  ];
}

List<List<_Leaf>> _shelvesOfTen(List<_Leaf> rows) {
  if (rows.isEmpty) return [];
  final n = (rows.length + 9) ~/ 10;
  return [
    for (var i = 0; i < n; i++)
      rows.sublist(i * rows.length ~/ n, (i + 1) * rows.length ~/ n),
  ];
}
