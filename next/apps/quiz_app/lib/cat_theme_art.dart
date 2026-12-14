/// Decorative, AI-generated cat atlas covers for the top-level learning themes.
///
/// These images are atmosphere only: they are never used as factual quiz media.
const catThemeCovers = <String, String>{
  'Миксы': 'assets/quizipedia/lesson-cat-globe.webp',
  'Гастрономия': 'assets/categories/cat-atlas/food.webp',
  'Кино': 'assets/categories/cat-atlas/cinema.webp',
  'Новый Год': 'assets/categories/cat-atlas/holiday.webp',
  'Природа': 'assets/categories/cat-atlas/nature.webp',
  'Психология': 'assets/categories/cat-atlas/psychology.webp',
  'Филии': 'assets/categories/cat-atlas/philias.webp',
  'Филология': 'assets/categories/cat-atlas/philology.webp',
  'География': 'assets/categories/cat-atlas/geography.webp',
  'Музыка': 'assets/categories/cat-atlas/music.webp',
  'История': 'assets/categories/cat-atlas/history.webp',
  'Мифология': 'assets/categories/cat-atlas/mythology.webp',
  'Наука': 'assets/categories/cat-atlas/science.webp',
  'Биология': 'assets/categories/cat-atlas/biology.webp',
  'Искусство': 'assets/categories/cat-atlas/art.webp',
  'Люди': 'assets/categories/cat-atlas/people.webp',
  'Спорт': 'assets/categories/cat-atlas/sport.webp',
  'Техника': 'assets/categories/cat-atlas/technology.webp',
  'Игры': 'assets/categories/cat-atlas/games.webp',
  'Подготовка': 'assets/categories/cat-atlas/preparation.webp',
  'Литература': 'assets/categories/cat-atlas/literature.webp',
};

String catThemeArtAsset(String category) =>
    catThemeCovers[category.split('/').first] ?? catThemeCovers['Природа']!;
