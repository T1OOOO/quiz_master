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
  const subjects = {
    "cats": [
      "assets/quizipedia/media-thumb-animals-maine_coon.jpg",
      "assets/quizipedia/media-thumb-animals-siamese.jpg",
      "assets/quizipedia/media-thumb-animals-siberian_cat.jpg",
      "assets/quizipedia/media-thumb-animals-neva_masquerade.jpg",
      "assets/quizipedia/media-thumb-animals-russian_blue.jpg",
      "assets/quizipedia/media-thumb-animals-kurilian_bobtail.jpg",
      "assets/quizipedia/media-thumb-animals-donskoy_cat.jpg",
      "assets/quizipedia/media-thumb-animals-peterbald.jpg",
    ],
    "dogs": [
      "assets/quizipedia/media-thumb-animals-beagle.jpg",
      "assets/quizipedia/media-thumb-animals-poodle.jpg",
      "assets/quizipedia/media-thumb-animals-german_shepherd.jpg",
      "assets/quizipedia/media-thumb-animals-belgian_malinois.jpg",
      "assets/quizipedia/media-thumb-animals-border_collie.jpg",
      "assets/quizipedia/media-thumb-animals-welsh_corgi_pembroke.jpg",
      "assets/quizipedia/media-thumb-animals-australian_shepherd.jpg",
      "assets/quizipedia/media-thumb-animals-rough_collie.jpg",
    ],
    "birds": [
      "assets/quizipedia/media-thumb-animals-budgerigar.jpg",
      "assets/quizipedia/media-thumb-animals-macaw.jpg",
      "assets/quizipedia/media-thumb-animals-african_grey_parrot.jpg",
      "assets/quizipedia/media-thumb-animals-cockatiel.jpg",
      "assets/quizipedia/media-thumb-animals-sulphur_crested_cockatoo.jpg",
      "assets/quizipedia/media-thumb-animals-kakapo.jpg",
      "assets/quizipedia/media-thumb-animals-kea_parrot.jpg",
      "assets/quizipedia/media-thumb-animals-rosy_faced_lovebird.jpg",
    ],
    "fish": [
      "assets/quizipedia/media-thumb-animals-goldfish.jpg",
      "assets/quizipedia/media-thumb-animals-clownfish.jpg",
      "assets/quizipedia/media-thumb-animals-siamese_fighting_fish.jpg",
      "assets/quizipedia/media-thumb-animals-koi_carp.jpg",
      "assets/quizipedia/media-thumb-animals-telescope_goldfish.jpg",
      "assets/quizipedia/media-thumb-animals-oranda_goldfish.jpg",
      "assets/quizipedia/media-thumb-animals-flowerhorn_cichlid.jpg",
      "assets/quizipedia/media-thumb-animals-guppy_fish.jpg",
    ],
    "animals": [
      "assets/quizipedia/media-thumb-animals-lion.jpg",
      "assets/quizipedia/media-thumb-animals-tiger.jpg",
      "assets/quizipedia/media-thumb-animals-amur_leopard.jpg",
      "assets/quizipedia/media-thumb-animals-snow_leopard.jpg",
      "assets/quizipedia/media-thumb-animals-pallas_cat.jpg",
      "assets/quizipedia/media-thumb-animals-cheetah.jpg",
      "assets/quizipedia/media-thumb-animals-jaguar.jpg",
      "assets/quizipedia/media-thumb-animals-eurasian_lynx.jpg",
    ],
    "rareAnimals": [
      "assets/quizipedia/media-thumb-animals-axolotl.jpg",
      "assets/quizipedia/media-thumb-animals-olm_proteus.jpg",
      "assets/quizipedia/media-thumb-animals-chinese_giant_salamander.jpg",
      "assets/quizipedia/media-thumb-animals-red_eyed_tree_frog.jpg",
      "assets/quizipedia/media-thumb-animals-golden_poison_frog.jpg",
      "assets/quizipedia/media-thumb-animals-komodo_dragon.jpg",
      "assets/quizipedia/media-thumb-animals-tuatara.jpg",
      "assets/quizipedia/media-thumb-animals-galapagos_giant_tortoise.jpg",
    ],
    "insects": [
      "assets/quizipedia/media-thumb-animals-monarch_butterfly.jpg",
      "assets/quizipedia/media-thumb-animals-blue_morpho.jpg",
      "assets/quizipedia/media-thumb-animals-atlas_moth.jpg",
      "assets/quizipedia/media-thumb-animals-deaths_head_hawkmoth.jpg",
      "assets/quizipedia/media-thumb-animals-madagascar_sunset_moth.jpg",
      "assets/quizipedia/media-thumb-animals-old_world_swallowtail.jpg",
      "assets/quizipedia/media-thumb-animals-apollo_butterfly.jpg",
      "assets/quizipedia/media-thumb-animals-hercules_beetle.jpg",
    ],
  };
  final covers = subjects[id];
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
        art: covers == null
            ? 'assets/quizipedia/tile-${row[5]}.webp'
            : covers[i % covers.length],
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
  if (rows.isEmpty) return [];
  final n = (rows.length + 9) ~/ 10;
  return [
    for (var i = 0; i < n; i++)
      rows.sublist(i * rows.length ~/ n, (i + 1) * rows.length ~/ n),
  ];
}
