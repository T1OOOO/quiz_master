part of 'main.dart';

// Share each cover between the reading and the corresponding round.
const _subjectPhotos = {
  'gastronomy-animal-products': 'cover-animal-products.webp',
  'gastronomy-cooking-techniques': 'cover-cooking-techniques.webp',
  'gastronomy-drinks-and-alcohol': 'cover-drinks-and-alcohol.webp',
  'gastronomy-fruits-and-vegetables': 'cover-fruits-and-vegetables.webp',
  'gastronomy-1': 'cover-world.webp',
  'gastronomy-spices-and-ingredients': 'cover-spices-and-ingredients.webp',
  'gastronomy-sweets-and-desserts': 'cover-sweets-and-desserts.webp',
  'gastronomy-traditions-and-etiquette': 'cover-traditions-and-etiquette.webp',

  'guinea-pigs': 'cavy-cover.webp',
  'animals': 'media-thumb-animals-tiger.jpg',
  'cats': 'media-thumb-animals-maine_coon.jpg',
  'cats-behavior-and-psychology': 'media-thumb-animals-burmese_cat.jpg',
  'cats-biology-anatomy': 'media-thumb-animals-bengal_cat.jpg',
  'cats-biology-senses-part-1': 'media-thumb-animals-donskoy_cat.jpg',
  'cats-biology-senses-part-2': 'media-thumb-animals-korat_cat.jpg',
  'cats-biology-senses-part-3': 'media-thumb-animals-manx_cat.jpg',
  'cats-biology-senses-part-4': 'media-thumb-animals-norwegian_forest_cat.jpg',
  'cats-breeds': 'media-thumb-animals-abyssinian_cat.jpg',
  'cats-history-culture': 'media-thumb-animals-balinese_cat.jpg',
  'cats-trivia-records': 'media-thumb-animals-bombay_cat.jpg',
  'dogs': 'media-thumb-animals-border_collie.jpg',
  'dogs-biology-anatomy': 'media-thumb-animals-beagle.jpg',
  'dogs-biology-senses-part-1': 'media-thumb-animals-bernese_mountain_dog.jpg',
  'dogs-biology-senses-part-2': 'media-thumb-animals-english_bulldog.jpg',
  'dogs-biology-senses-part-3': 'media-thumb-animals-poodle.jpg',
  'dogs-breeds': 'media-thumb-animals-siberian_husky.jpg',
  'dogs-history-culture': 'media-thumb-animals-french_bulldog.jpg',
  'dogs-science-and-experiments': 'media-thumb-animals-boxer_dog.jpg',
  'dogs-trivia-records-and-sports-part-1':
      'media-thumb-animals-papillon_dog.jpg',
  'dogs-trivia-records-and-sports-part-2':
      'media-thumb-animals-shetland_sheepdog.jpg',
  'dogs-trivia-records-and-sports-part-3':
      'media-thumb-animals-maltese_dog.jpg',
  'fact-animals': 'media-thumb-animals-fennec_fox.jpg',
  'fact-countries': 'flag-jp.png',
  'flags': 'flag-br.png',
  'nature': 'media-thumb-animals-monarch_butterfly.jpg',
  'nature-evolution': 'media-thumb-animals-emperor_penguin.jpg',
  'nature-raccoons-anatomy': 'rare-animal-pygmy_raccoon-thumb.webp',
  'new-year-arts-literature':
      'media-thumb-countries-walt-disney-concert-hall.jpg',
  'new-year-cinema-intl': 'media-thumb-countries-cape-town-film-studios.jpg',
  'new-year-cinema-ru': 'media-thumb-countries-mosfilm-studios-cinema-city.jpg',
  'new-year-food-drinks': 'drink-mulled-wine-thumb.webp',
  'phobias-animals': 'rare-animal-fen_raft_spider-thumb.webp',
  'prep-flags-africa': 'flag-ke.png',
  'prep-flags-americas': 'flag-ca.png',
  'prep-flags-asia-oceania': 'flag-au.png',
  'prep-flags-europe': 'flag-it.png',
  'prep-flags-world': 'flag-za.png',
  'prep-opera': 'media-thumb-countries-oslo-opera-house.jpg',
  'science-ecology': 'media-thumb-animals-polar_bear.jpg',
  'theme-harry-potter':
      'media-thumb-countries-alnwick-castle-hogwarts-flying.jpg',
};

const _subjectIcons = {
  'animation-studios-pixar-dreamworks': Icons.draw,
  'balletTest': Icons.directions_walk,
  'bones': Icons.accessibility,
  'cinema-people-20261011': Icons.recent_actors,
  'cinema-science-fiction-worlds': Icons.rocket_launch,
  'classicalTest': Icons.queue_music,
  'composers': Icons.history_edu,
  'fact-brands': Icons.storefront,
  'fact-egypt': Icons.change_history,
  'fact-endocrine': Icons.biotech,
  'fact-food': Icons.restaurant,
  'fact-greek': Icons.account_balance,
  'fact-history': Icons.history,
  'fact-music': Icons.piano,
  'fact-norse': Icons.ac_unit,
  'fact-notions': Icons.style,
  'fact-mesopotamia': Icons.grid_on,
  'fact-slavic': Icons.forest,
  'fact-celtic': Icons.grass,
  'fact-japan': Icons.wb_sunny,
  'fact-india': Icons.local_florist,
  'fact-mesoamerica': Icons.change_history,
  'fact-organs': Icons.monitor_heart,
  'fact-people': Icons.groups,
  'fact-religions': Icons.temple_hindu,
  'fact-vascular': Icons.favorite,
  'fact-works': Icons.auto_stories,
  'gastronomy-1': Icons.restaurant,
  'gastronomy-animal-products': Icons.set_meal,
  'gastronomy-cooking-techniques': Icons.soup_kitchen,
  'gastronomy-drinks-and-alcohol': Icons.local_bar,
  'gastronomy-fruits-and-vegetables': Icons.eco,
  'gastronomy-spices-and-ingredients': Icons.grass,
  'gastronomy-sweets-and-desserts': Icons.cake,
  'gastronomy-traditions-and-etiquette': Icons.dinner_dining,
  'guinea-pigs': Icons.pets,
  'home-alone-1-part-1': Icons.home,
  'home-alone-1-part-2': Icons.flight,
  'home-alone-1-part-3': Icons.shopping_basket,
  'home-alone-1-part-4': Icons.door_front_door,
  'home-alone-1-part-5': Icons.family_restroom,
  'home-alone-2': Icons.location_city,
  'lotr-trilogy': Icons.landscape,
  'map-preview': Icons.map,
  'music-people-20261011': Icons.queue_music,
  'name-element': Icons.grid_on,
  'nature-raccoons-behavior': Icons.nightlight,
  'nature-raccoons-culture': Icons.theater_comedy,
  'nature-raccoons-habitat': Icons.forest,
  'nature-raccoons-science': Icons.biotech,
  'nature-raccoons-trivia': Icons.extension,
  'new-year-history-science-1': Icons.history_edu,
  'new-year-history-science-2': Icons.science,
  'new-year-mythology': Icons.auto_awesome,
  'new-year-traditions-1': Icons.redeem,
  'new-year-traditions-2': Icons.celebration,
  'operaTest': Icons.theater_comedy,
  'performers': Icons.piano,
  'philias-abstract-other': Icons.interests,
  'philias-animals': Icons.pets,
  'philias-lifestyle-part-1': Icons.directions_bike,
  'philias-lifestyle-part-2': Icons.self_improvement,
  'philias-nature': Icons.park,
  'philias-people': Icons.groups,
  'phobias-celebrities': Icons.record_voice_over,
  'phobias-general': Icons.psychology,
  'phobias-medical': Icons.medical_services,
  'planet-paradoxes-20261010': Icons.public,
  'prep-ballet': Icons.theater_comedy,
  'prep-capitals-1': Icons.location_on,
  'prep-capitals-africa': Icons.wb_sunny,
  'prep-capitals-americas': Icons.apartment,
  'prep-capitals-asia-oceania': Icons.temple_buddhist,
  'prep-capitals-europe': Icons.castle,
  'prep-capitals-world': Icons.public,
  'prep-compositions': Icons.piano,
  'prep-film-actors-1': Icons.recent_actors,
  'prep-film-actors-2': Icons.portrait,
  'prep-film-directors-1': Icons.movie_creation,
  'prep-folklore': Icons.local_fire_department,
  'prep-greek-mythology': Icons.account_balance,
  'prep-history-events': Icons.history,
  'prep-musicals': Icons.mic,
  'prep-norse-mythology': Icons.thunderstorm,
  'prep-wave20-paintings': Icons.color_lens,
  'preparation-books-classic': Icons.auto_stories,
  'preparation-books-modern': Icons.library_books,
  'pub-connections-20261014': Icons.hub,
  'science-astronomy': Icons.dark_mode,
  'science-biology': Icons.biotech,
  'science-chemistry': Icons.science,
  'science-geology': Icons.landscape,
  'science-physics': Icons.bolt,
  'songPerformers': Icons.mic,
  'songTitles': Icons.library_music,
  'tf-animation-series': Icons.animation,
  'tf-animation-unicron-tech': Icons.precision_manufacturing,
  'tf-general': Icons.smart_toy,
  'tf-hardcore': Icons.settings,
  'tf-lore': Icons.menu_book,
  'tf-movies-bayverse': Icons.local_movies,
  'tf-movies-modern': Icons.theaters,
  'tf-toys': Icons.toys,
  'theme-game-worlds': Icons.sports_esports,
  'theme-tv-series': Icons.live_tv,
  'vocabulary-art-intellectual': Icons.palette,
  'vocabulary-foreign': Icons.translate,
  'vocabulary-historical': Icons.history_edu,
  'vocabulary-society': Icons.diversity_3,
  'works': Icons.music_note,
};

const _natureEnglish = {
  'Кошки': 'Cats',
  'Собаки': 'Dogs',
  'Морские свинки': 'Guinea pigs',
  'Птицы': 'Birds',
  'Еноты': 'Raccoons',
  'Дикие животные': 'Wild animals',
  'Растения': 'Plants',
  'Редкие растения': 'Rare plants',
  'Экология': 'Ecology',
  'Эволюция и природа': 'Nature and evolution',
};

class _NatureDirectory extends StatelessWidget {
  const _NatureDirectory({
    required this.summary,
    required this.sections,
    required this.label,
    required this.onSelect,
  });
  final List<String> sections;
  final String Function(String) summary;
  final String Function(String) label;
  final ValueChanged<String> onSelect;
  @override
  Widget build(BuildContext context) {
    const order = {
      'Кошки': 'cats',
      'Собаки': 'dogs',
      'Морские свинки': 'guinea-pigs',
      'Птицы': 'birds',
      'Еноты': 'nature-raccoons-anatomy',
      'Дикие животные': 'animals',
      'Растения': 'plants',
      'Редкие растения': 'rarePlants',
      'Экология': 'science-ecology',
      'Эволюция и природа': 'nature',
    };
    return LayoutBuilder(
      builder: (context, box) {
        final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final cols = (box.maxWidth / (285 * scale)).floor().clamp(1, 3);
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final section in [
                ...order.keys.where(sections.contains),
                ...sections.where((s) => !order.containsKey(s)),
              ])
                SizedBox(
                  width: (box.maxWidth - 10 * (cols - 1)) / cols,
                  child: Builder(
                    builder: (context) {
                      final id = order[section] ?? section;
                      final cover =
                          _gameCovers['/play/$id'] ?? _subjectPhotos[id];
                      return Card(
                        margin: EdgeInsets.zero,
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          key: ValueKey('nature:$id'),
                          onTap: () => onSelect(section),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          leading: _TopicThumb(
                            id: id,
                            topic: 'Природа',
                            image: cover == null
                                ? null
                                : 'assets/quizipedia/$cover',
                          ),
                          title: Text(
                            label(section),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(summary(section)),
                          trailing: const Icon(Icons.chevron_right_rounded),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
