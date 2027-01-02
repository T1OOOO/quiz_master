part of 'main.dart';

const _quizPreparationDirectory = 'assets/study/quiz-prep/';
const _quizPreparations = {
  'prep-ballet': (title: 'Балет', cover: 'music.jpg'),
  'gastronomy-cooking-techniques': (
    title: 'Секреты шеф-повара',
    cover: 'food.jpg',
  ),
  'prep-opera': (title: 'Опера', cover: 'music.jpg'),
  'prep-compositions': (
    title: 'Музыкальные произведения — композиторы',
    cover: 'music.jpg',
  ),
  'prep-musicals': (title: 'Мюзиклы', cover: 'music.jpg'),
  'prep-wave20-paintings': (
    title: 'Картины: детали и контекст',
    cover: 'history-art-cover.webp',
  ),
  'prep-greek-mythology': (
    title: 'Греция: боги и герои',
    cover: 'mythology-greece-cover.webp',
  ),
  'prep-history-events': (
    title: 'События, которые изменили мир',
    cover: 'history.jpg',
  ),
  'prep-capitals-1': (
    title: 'Столицы: отличай известный город от столицы',
    cover: 'geography-capitals-cover.webp',
  ),
  'prep-film-actors-1': (
    title: 'Кино и актёры: роли в популярных фильмах',
    cover: 'cinema.jpg',
  ),
  'preparation-books-classic': (
    title: 'Литература: классика — авторы',
    cover: 'philology.jpg',
  ),
  'prep-capitals-africa': (
    title: 'Столицы Африки',
    cover: 'geography-capitals-cover.webp',
  ),
  'prep-capitals-americas': (
    title: 'Столицы Северной и Южной Америки',
    cover: 'geography-capitals-cover.webp',
  ),
  'prep-capitals-asia-oceania': (
    title: 'Столицы Азии и Океании',
    cover: 'geography-capitals-cover.webp',
  ),
  'prep-capitals-europe': (
    title: 'Столицы Европы',
    cover: 'geography-capitals-cover.webp',
  ),
  'prep-capitals-world': (
    title: 'Столицы мира: 195 стран',
    cover: 'geography-capitals-cover.webp',
  ),
  'prep-film-directors-1': (
    title: 'Кино и режиссёры: 40 фильмов',
    cover: 'cinema.jpg',
  ),
  'prep-flags-africa': (
    title: 'Флаги Африки',
    cover: 'geography-flags-cover.webp',
  ),
  'prep-flags-americas': (
    title: 'Флаги Северной и Южной Америки',
    cover: 'geography-flags-cover.webp',
  ),
  'prep-flags-asia-oceania': (
    title: 'Флаги Азии и Океании',
    cover: 'geography-flags-cover.webp',
  ),
  'prep-flags-europe': (
    title: 'Флаги Европы',
    cover: 'geography-flags-cover.webp',
  ),
  'prep-flags-world': (
    title: 'Флаги мира: 195 вопросов',
    cover: 'geography-flags-cover.webp',
  ),
  'prep-folklore': (
    title: 'Фольклор — герои и предания',
    cover: 'mythology.jpg',
  ),
  'prep-norse-mythology': (
    title: 'Скандинавия: боги и предания',
    cover: 'mythology.jpg',
  ),
  'preparation-books-modern': (
    title: 'Литература: послевоенная и современная — авторы',
    cover: 'philology.jpg',
  ),
  'animation-studios-pixar-dreamworks': (
    title: 'Анимация Pixar и DreamWorks',
    cover: 'cinema.jpg',
  ),
  'cinema-science-fiction-worlds': (
    title: 'Кинофантастика: «Звёздные войны» и «Терминатор»',
    cover: 'cinema.jpg',
  ),
  'dogs-science-and-experiments': (
    title: 'Собаки в науке',
    cover: 'nature.jpg',
  ),
  'gastronomy-spices-and-ingredients': (
    title: 'Специи и соусы',
    cover: 'food.jpg',
  ),
  'gastronomy-sweets-and-desserts': (
    title: 'Сладкие истории',
    cover: 'food.jpg',
  ),
  'planet-paradoxes-20261010': (
    title: 'Планетные парадоксы: почему всё устроено иначе',
    cover: 'nature.jpg',
  ),
  'prep-film-actors-2': (
    title: 'Кино — актёры и роли: большой экран',
    cover: 'cinema.jpg',
  ),
  'theme-game-worlds': (title: 'Игровые миры', cover: 'cinema.jpg'),
  'theme-tv-series': (
    title: 'Телесериалы: «Игра престолов» и другие миры',
    cover: 'cinema.jpg',
  ),
  'vocabulary-foreign': (
    title: 'Иностранные заимствования',
    cover: 'philology.jpg',
  ),
  'vocabulary-society': (title: 'Этикет и общество', cover: 'philology.jpg'),
  'home-alone-1-part-1': (
    title: 'Один дома. Семья и отъезд',
    cover: 'cinema.jpg',
  ),
  'home-alone-1-part-2': (
    title: 'Один дома. Реквизит и развязка',
    cover: 'cinema.jpg',
  ),
  'home-alone-1-part-3': (
    title: 'Один дома. Съёмки и сцены',
    cover: 'cinema.jpg',
  ),
  'home-alone-1-part-4': (
    title: 'Один дома. Виннетка и соседи',
    cover: 'cinema.jpg',
  ),
  'home-alone-1-part-5': (
    title: 'Один дома. Реквизит и фильм внутри фильма',
    cover: 'cinema.jpg',
  ),
  'nature-raccoons-anatomy': (
    title: 'Еноты. Анатомия и способности',
    cover: 'nature.jpg',
  ),
  'nature-raccoons-behavior': (
    title: 'Еноты. Привычки и поведение',
    cover: 'nature.jpg',
  ),
  'nature-raccoons-habitat': (
    title: 'Еноты. Ареал и среда обитания',
    cover: 'nature.jpg',
  ),
  'tf-animation-series': (
    title: 'Трансформеры. Мультвселенная',
    cover: 'cinema.jpg',
  ),
  'tf-general': (title: 'Трансформеры. Вселенная', cover: 'cinema.jpg'),
  'tf-movies-bayverse': (
    title: 'Трансформеры. Эпоха Майкла Бэя',
    cover: 'cinema.jpg',
  ),
  'tf-movies-modern': (
    title: 'Трансформеры. Новые герои и предыстории',
    cover: 'cinema.jpg',
  ),
  'theme-harry-potter': (
    title: 'Гарри Поттер. Хогвартс и книжный канон',
    cover: 'cinema.jpg',
  ),
  'cats-behavior-and-psychology': (
    title: 'Поведение и психология кошек',
    cover: 'nature.jpg',
  ),
  'cats-biology-senses-part-1': (
    title: 'Органы чувств кошек. Часть 1',
    cover: 'nature.jpg',
  ),
  'cats-biology-senses-part-2': (
    title: 'Органы чувств кошек. Часть 2',
    cover: 'nature.jpg',
  ),
  'cats-biology-senses-part-3': (
    title: 'Органы чувств кошек. Часть 3',
    cover: 'nature.jpg',
  ),
  'cats-biology-senses-part-4': (
    title: 'Органы чувств кошек. Часть 4',
    cover: 'nature.jpg',
  ),
  'dogs-biology-senses-part-1': (
    title: 'Органы чувств собак. Часть 1',
    cover: 'nature.jpg',
  ),
  'dogs-biology-senses-part-2': (
    title: 'Органы чувств собак. Часть 2',
    cover: 'nature.jpg',
  ),
  'dogs-biology-senses-part-3': (
    title: 'Органы чувств собак. Часть 3',
    cover: 'nature.jpg',
  ),
  'nature-raccoons-culture': (
    title: 'Еноты. Поп-культура и легенды',
    cover: 'nature.jpg',
  ),
  'nature-raccoons-science': (
    title: 'Еноты. Наука и классификация',
    cover: 'nature.jpg',
  ),
  'nature-raccoons-trivia': (
    title: 'Еноты. Продвинутая эрудиция',
    cover: 'nature.jpg',
  ),
  'tf-animation-unicron-tech': (
    title: 'Трансформеры. Юникрон и технологии',
    cover: 'cinema.jpg',
  ),
  'tf-hardcore': (
    title: 'Трансформеры. Хардкорная викторина',
    cover: 'cinema.jpg',
  ),
  'tf-lore': (title: 'Трансформеры. Комиксы и легенды', cover: 'cinema.jpg'),
  'tf-toys': (
    title: 'Трансформеры. Японские сериалы и игрушки',
    cover: 'cinema.jpg',
  ),
  'gastronomy-animal-products': (
    title: 'Продукты животного происхождения',
    cover: 'food.jpg',
  ),
  'gastronomy-drinks-and-alcohol': (title: 'Мир напитков', cover: 'food.jpg'),
  'gastronomy-fruits-and-vegetables': (
    title: 'Сад и огород',
    cover: 'food.jpg',
  ),
  'home-alone-2': (
    title: 'Один дома 2. Затерянный в Нью-Йорке',
    cover: 'cinema.jpg',
  ),
  'new-year-arts-literature': (
    title: 'Новогодние музыка и литература',
    cover: 'music.jpg',
  ),
  'new-year-cinema-intl': (
    title: 'Зарубежное новогоднее кино',
    cover: 'cinema.jpg',
  ),
  'new-year-cinema-ru': (
    title: 'Отечественное новогоднее кино',
    cover: 'cinema.jpg',
  ),
  'new-year-food-drinks': (
    title: 'Праздничная еда и напитки',
    cover: 'food.jpg',
  ),
  'philias-abstract-other': (
    title: 'Филии. Абстрактные и необычные понятия',
    cover: 'philology.jpg',
  ),
  'philias-animals': (
    title: 'Филии. Любовь к животным',
    cover: 'philology.jpg',
  ),
  'philias-people': (title: 'Филии. Отношение к людям', cover: 'philology.jpg'),
  'cats-biology-anatomy': (
    title: 'Кошки: биология и анатомия',
    cover: 'nature.jpg',
  ),
  'cats-breeds': (title: 'Кошки: породы и происхождение', cover: 'nature.jpg'),
  'cats-history-culture': (
    title: 'Кошки в истории, мифах и культуре',
    cover: 'nature.jpg',
  ),
  'cats-trivia-records': (title: 'Кошки: факты и рекорды', cover: 'nature.jpg'),
  'cinema-people-20261011': (
    title: 'Кино: люди, роли, звук и ремесло',
    cover: 'cinema.jpg',
  ),
  'dogs-biology-anatomy': (
    title: 'Собаки: биология и анатомия',
    cover: 'nature.jpg',
  ),
  'dogs-breeds': (title: 'Собаки: породы и назначение', cover: 'nature.jpg'),
  'dogs-history-culture': (
    title: 'Собаки в истории, мифах и службе',
    cover: 'nature.jpg',
  ),
  'dogs-trivia-records-and-sports-part-1': (
    title: 'Собачий спорт и факты (ч. 1)',
    cover: 'nature.jpg',
  ),
  'dogs-trivia-records-and-sports-part-2': (
    title: 'Собачий спорт и факты (ч. 2)',
    cover: 'nature.jpg',
  ),
  'dogs-trivia-records-and-sports-part-3': (
    title: 'Собачий спорт и факты (ч. 3)',
    cover: 'nature.jpg',
  ),
  'gastronomy-1': (title: 'Гастрономия: общие факты', cover: 'food.jpg'),
  'gastronomy-traditions-and-etiquette': (
    title: 'Гастрономический этикет',
    cover: 'food.jpg',
  ),
  'lotr-trilogy': (title: 'Средиземье: книги и фильмы', cover: 'cinema.jpg'),
  'music-people-20261011': (
    title: 'Музыка: голоса, студии и записи',
    cover: 'music.jpg',
  ),
  'new-year-history-science-1': (
    title: 'История и наука Нового года. Часть 1',
    cover: 'holiday.jpg',
  ),
  'new-year-history-science-2': (
    title: 'История и наука Нового года. Часть 2',
    cover: 'holiday.jpg',
  ),
  'new-year-mythology': (
    title: 'Новогодняя мифология и фольклор',
    cover: 'mythology.jpg',
  ),
  'new-year-traditions-1': (
    title: 'Традиции народов мира. Часть 1',
    cover: 'holiday.jpg',
  ),
  'new-year-traditions-2': (
    title: 'Традиции народов мира. Часть 2',
    cover: 'holiday.jpg',
  ),
  'philias-lifestyle-part-1': (
    title: 'Филии: вкус, цвет и ритм',
    cover: 'philology.jpg',
  ),
  'philias-lifestyle-part-2': (
    title: 'Филии: привычки и увлечения',
    cover: 'philology.jpg',
  ),
  'philias-nature': (title: 'Филии: природа и стихии', cover: 'philology.jpg'),
  'phobias-animals': (
    title: 'Страхи и фобии: животные',
    cover: 'psychology.jpg',
  ),
  'phobias-celebrities': (
    title: 'Личные истории о страхах',
    cover: 'psychology.jpg',
  ),
  'phobias-general': (
    title: 'Фобии: общие и природные',
    cover: 'psychology.jpg',
  ),
  'phobias-medical': (title: 'Медицинские страхи', cover: 'psychology.jpg'),
  'pub-connections-20261014': (
    title: 'Смешанный квиз: связи и логика',
    cover: 'cinema.jpg',
  ),
  'vocabulary-art-intellectual': (
    title: 'Лексика культуры и интеллектуальной речи',
    cover: 'philology.jpg',
  ),
  'vocabulary-historical': (
    title: 'Архаизмы и церковнославянизмы',
    cover: 'philology.jpg',
  ),
};

// The study tables use official names, some different from the atlas labels.
const _studyFlagImages = <String, String>{
  "Австралия": "assets/quizipedia/flag-au.png",
  "Австрия": "assets/quizipedia/flag-at.png",
  "Азербайджан": "assets/quizipedia/flag-az.png",
  "Албания": "assets/quizipedia/flag-al.png",
  "Алжир": "assets/quizipedia/flag-dz.png",
  "Ангола": "assets/quizipedia/flag-ao.png",
  "Андорра": "assets/quizipedia/flag-ad.png",
  "Антигуа и Барбуда": "assets/quizipedia/flag-ag.png",
  "Аргентина": "assets/quizipedia/flag-ar.png",
  "Армения": "assets/quizipedia/flag-am.png",
  "Афганистан, флаг де-факто властей": "assets/quizipedia/flag-af.png",
  "Багамские Острова": "assets/quizipedia/flag-bs.png",
  "Бангладеш": "assets/quizipedia/flag-bd.png",
  "Барбадос": "assets/quizipedia/flag-bb.png",
  "Бахрейн": "assets/quizipedia/flag-bh.png",
  "Беларусь": "assets/quizipedia/flag-by.png",
  "Белиз": "assets/quizipedia/flag-bz.png",
  "Бельгия": "assets/quizipedia/flag-be.png",
  "Бенин": "assets/quizipedia/flag-bj.png",
  "Болгария": "assets/quizipedia/flag-bg.png",
  "Боливия (Многонациональное Государство)": "assets/quizipedia/flag-bo.png",
  "Босния и Герцеговина": "assets/quizipedia/flag-ba.png",
  "Ботсвана": "assets/quizipedia/flag-bw.png",
  "Бразилия": "assets/quizipedia/flag-br.png",
  "Бруней-Даруссалам": "assets/quizipedia/flag-bn.png",
  "Буркина-Фасо": "assets/quizipedia/flag-bf.png",
  "Бурунди": "assets/quizipedia/flag-bi.png",
  "Бутан": "assets/quizipedia/flag-bt.png",
  "Вануату": "assets/quizipedia/flag-vu.png",
  "Венгрия": "assets/quizipedia/flag-hu.png",
  "Венесуэла (Боливарианская Республика)": "assets/quizipedia/flag-ve.png",
  "Вьетнам": "assets/quizipedia/flag-vn.png",
  "Габон": "assets/quizipedia/flag-ga.png",
  "Гаити": "assets/quizipedia/flag-ht.png",
  "Гайана": "assets/quizipedia/flag-gy.png",
  "Гамбия": "assets/quizipedia/flag-gm.png",
  "Гана": "assets/quizipedia/flag-gh.png",
  "Гватемала": "assets/quizipedia/flag-gt.png",
  "Гвинея": "assets/quizipedia/flag-gn.png",
  "Гвинея-Бисау": "assets/quizipedia/flag-gw.png",
  "Германия": "assets/quizipedia/flag-de.png",
  "Гондурас": "assets/quizipedia/flag-hn.png",
  "Государство Палестина": "assets/quizipedia/flag-ps.png",
  "Гренада": "assets/quizipedia/flag-gd.png",
  "Греция": "assets/quizipedia/flag-gr.png",
  "Грузия": "assets/quizipedia/flag-ge.png",
  "Дания": "assets/quizipedia/flag-dk.png",
  "Демократическая Республика Конго": "assets/quizipedia/flag-cd.png",
  "Джибути": "assets/quizipedia/flag-dj.png",
  "Доминика": "assets/quizipedia/flag-dm.png",
  "Доминиканская Республика": "assets/quizipedia/flag-do.png",
  "Египет": "assets/quizipedia/flag-eg.png",
  "Замбия": "assets/quizipedia/flag-zm.png",
  "Зимбабве": "assets/quizipedia/flag-zw.png",
  "Израиль": "assets/quizipedia/flag-il.png",
  "Индия": "assets/quizipedia/flag-in.png",
  "Индонезия": "assets/quizipedia/flag-id.png",
  "Иордания": "assets/quizipedia/flag-jo.png",
  "Ирак": "assets/quizipedia/flag-iq.png",
  "Иран (Исламская Республика)": "assets/quizipedia/flag-ir.png",
  "Ирландия": "assets/quizipedia/flag-ie.png",
  "Исландия": "assets/quizipedia/flag-is.png",
  "Испания": "assets/quizipedia/flag-es.png",
  "Италия": "assets/quizipedia/flag-it.png",
  "Йемен": "assets/quizipedia/flag-ye.png",
  "Кабо-Верде": "assets/quizipedia/flag-cv.png",
  "Казахстан": "assets/quizipedia/flag-kz.png",
  "Камбоджа": "assets/quizipedia/flag-kh.png",
  "Камерун": "assets/quizipedia/flag-cm.png",
  "Канада": "assets/quizipedia/flag-ca.png",
  "Катар": "assets/quizipedia/flag-qa.png",
  "Кения": "assets/quizipedia/flag-ke.png",
  "Кипр": "assets/quizipedia/flag-cy.png",
  "Кирибати": "assets/quizipedia/flag-ki.png",
  "Китай": "assets/quizipedia/flag-cn.png",
  "Колумбия": "assets/quizipedia/flag-co.png",
  "Коморские Острова": "assets/quizipedia/flag-km.png",
  "Конго": "assets/quizipedia/flag-cg.png",
  "Корейская Народно-Демократическая Республика":
      "assets/quizipedia/flag-kp.png",
  "Коста-Рика": "assets/quizipedia/flag-cr.png",
  "Кот-д'Ивуар": "assets/quizipedia/flag-ci.png",
  "Куба": "assets/quizipedia/flag-cu.png",
  "Кувейт": "assets/quizipedia/flag-kw.png",
  "Кыргызстан": "assets/quizipedia/flag-kg.png",
  "Лаосская Народно-Демократическая Республика":
      "assets/quizipedia/flag-la.png",
  "Латвия": "assets/quizipedia/flag-lv.png",
  "Лесото": "assets/quizipedia/flag-ls.png",
  "Либерия": "assets/quizipedia/flag-lr.png",
  "Ливан": "assets/quizipedia/flag-lb.png",
  "Ливия": "assets/quizipedia/flag-ly.png",
  "Литва": "assets/quizipedia/flag-lt.png",
  "Лихтенштейн": "assets/quizipedia/flag-li.png",
  "Люксембург": "assets/quizipedia/flag-lu.png",
  "Маврикий": "assets/quizipedia/flag-mu.png",
  "Мавритания": "assets/quizipedia/flag-mr.png",
  "Мадагаскар": "assets/quizipedia/flag-mg.png",
  "Малави": "assets/quizipedia/flag-mw.png",
  "Малайзия": "assets/quizipedia/flag-my.png",
  "Мали": "assets/quizipedia/flag-ml.png",
  "Мальдивские Острова": "assets/quizipedia/flag-mv.png",
  "Мальта": "assets/quizipedia/flag-mt.png",
  "Марокко": "assets/quizipedia/flag-ma.png",
  "Маршалловы Острова": "assets/quizipedia/flag-mh.png",
  "Мексика": "assets/quizipedia/flag-mx.png",
  "Микронезия (Федеративные Штаты)": "assets/quizipedia/flag-fm.png",
  "Мозамбик": "assets/quizipedia/flag-mz.png",
  "Монако": "assets/quizipedia/flag-mc.png",
  "Монголия": "assets/quizipedia/flag-mn.png",
  "Мьянма": "assets/quizipedia/flag-mm.png",
  "Намибия": "assets/quizipedia/flag-na.png",
  "Наоэро": "assets/quizipedia/flag-nr.png",
  "Непал": "assets/quizipedia/flag-np.png",
  "Нигер": "assets/quizipedia/flag-ne.png",
  "Нигерия": "assets/quizipedia/flag-ng.png",
  "Нидерланды (Королевство)": "assets/quizipedia/flag-nl.png",
  "Никарагуа": "assets/quizipedia/flag-ni.png",
  "Новая Зеландия": "assets/quizipedia/flag-nz.png",
  "Норвегия": "assets/quizipedia/flag-no.png",
  "Объединенная Республика Танзания": "assets/quizipedia/flag-tz.png",
  "Объединенные Арабские Эмираты": "assets/quizipedia/flag-ae.png",
  "Оман": "assets/quizipedia/flag-om.png",
  "Пакистан": "assets/quizipedia/flag-pk.png",
  "Палау": "assets/quizipedia/flag-pw.png",
  "Панама": "assets/quizipedia/flag-pa.png",
  "Папуа-Новая Гвинея": "assets/quizipedia/flag-pg.png",
  "Парагвай": "assets/quizipedia/flag-py.png",
  "Перу": "assets/quizipedia/flag-pe.png",
  "Польша": "assets/quizipedia/flag-pl.png",
  "Португалия": "assets/quizipedia/flag-pt.png",
  "Республика Корея": "assets/quizipedia/flag-kr.png",
  "Республика Молдова": "assets/quizipedia/flag-md.png",
  "Российская Федерация": "assets/quizipedia/flag-ru.png",
  "Руанда": "assets/quizipedia/flag-rw.png",
  "Румыния": "assets/quizipedia/flag-ro.png",
  "Сальвадор": "assets/quizipedia/flag-sv.png",
  "Самоа": "assets/quizipedia/flag-ws.png",
  "Сан-Марино": "assets/quizipedia/flag-sm.png",
  "Сан-Томе и Принсипи": "assets/quizipedia/flag-st.png",
  "Саудовская Аравия": "assets/quizipedia/flag-sa.png",
  "Святой Престол": "assets/quizipedia/flag-va.png",
  "Северная Македония": "assets/quizipedia/flag-mk.png",
  "Сейшельские Острова": "assets/quizipedia/flag-sc.png",
  "Сенегал": "assets/quizipedia/flag-sn.png",
  "Сент-Винсент и Гренадины": "assets/quizipedia/flag-vc.png",
  "Сент-Китс и Невис": "assets/quizipedia/flag-kn.png",
  "Сент-Люсия": "assets/quizipedia/flag-lc.png",
  "Сербия": "assets/quizipedia/flag-rs.png",
  "Сингапур": "assets/quizipedia/flag-sg.png",
  "Сирийская Арабская Республика": "assets/quizipedia/flag-sy.png",
  "Словакия": "assets/quizipedia/flag-sk.png",
  "Словения": "assets/quizipedia/flag-si.png",
  "Соединенное Королевство Великобритании и Северной Ирландии":
      "assets/quizipedia/flag-gb.png",
  "Соединенные Штаты Америки": "assets/quizipedia/flag-us.png",
  "Соломоновы Острова": "assets/quizipedia/flag-sb.png",
  "Сомали": "assets/quizipedia/flag-so.png",
  "Судан": "assets/quizipedia/flag-sd.png",
  "Суринам": "assets/quizipedia/flag-sr.png",
  "Сьерра-Леоне": "assets/quizipedia/flag-sl.png",
  "Таджикистан": "assets/quizipedia/flag-tj.png",
  "Таиланд": "assets/quizipedia/flag-th.png",
  "Тимор-Лешти": "assets/quizipedia/flag-tl.png",
  "Того": "assets/quizipedia/flag-tg.png",
  "Тонга": "assets/quizipedia/flag-to.png",
  "Тринидад и Тобаго": "assets/quizipedia/flag-tt.png",
  "Тувалу": "assets/quizipedia/flag-tv.png",
  "Тунис": "assets/quizipedia/flag-tn.png",
  "Туркменистан": "assets/quizipedia/flag-tm.png",
  "Турция": "assets/quizipedia/flag-tr.png",
  "Уганда": "assets/quizipedia/flag-ug.png",
  "Узбекистан": "assets/quizipedia/flag-uz.png",
  "Украина": "assets/quizipedia/flag-ua.png",
  "Уругвай": "assets/quizipedia/flag-uy.png",
  "Фиджи": "assets/quizipedia/flag-fj.png",
  "Филиппины": "assets/quizipedia/flag-ph.png",
  "Финляндия": "assets/quizipedia/flag-fi.png",
  "Франция": "assets/quizipedia/flag-fr.png",
  "Хорватия": "assets/quizipedia/flag-hr.png",
  "Центральноафриканская Республика": "assets/quizipedia/flag-cf.png",
  "Чад": "assets/quizipedia/flag-td.png",
  "Черногория": "assets/quizipedia/flag-me.png",
  "Чехия": "assets/quizipedia/flag-cz.png",
  "Чили": "assets/quizipedia/flag-cl.png",
  "Швейцария": "assets/quizipedia/flag-ch.png",
  "Швеция": "assets/quizipedia/flag-se.png",
  "Шри-Ланка": "assets/quizipedia/flag-lk.png",
  "Эквадор": "assets/quizipedia/flag-ec.png",
  "Экваториальная Гвинея": "assets/quizipedia/flag-gq.png",
  "Эритрея": "assets/quizipedia/flag-er.png",
  "Эсватини": "assets/quizipedia/flag-sz.png",
  "Эстония": "assets/quizipedia/flag-ee.png",
  "Эфиопия": "assets/quizipedia/flag-et.png",
  "Южная Африка": "assets/quizipedia/flag-za.png",
  "Южный Судан": "assets/quizipedia/flag-ss.png",
  "Ямайка": "assets/quizipedia/flag-jm.png",
  "Япония": "assets/quizipedia/flag-jp.png",
};
final _quizPreparationMarkdown = FutureProvider.autoDispose
    .family<String, String>((_, id) async {
      final article = await rootBundle.loadString(
        '$_quizPreparationDirectory$id.md',
      );
      // The quiz already has a separate practice pane. Preserve the
      // reference tables and sources that follow an exercise.
      return article
          .split(RegExp(r'(?=^## )', multiLine: true))
          .where(
            (section) =>
                !RegExp(r'^## (Перед стартом|Самопроверка|Упражнение на )')
                    .hasMatch(section),
          )
          .join();
    });

const _roundMaterialsAsset = 'assets/study/round-materials.json';

class _QuizRoundMaterial {
  const _QuizRoundMaterial({
    required this.quizId,
    required this.round,
    required this.title,
    required this.description,
    required this.explanations,
  });

  final String quizId, title, description;
  final int round;
  final List<_ReadingEntry> explanations;
}

class _QuizRoundMaterials {
  const _QuizRoundMaterials(this.rounds);
  final List<_QuizRoundMaterial> rounds;

  factory _QuizRoundMaterials.decode(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map ||
        decoded['schema_version'] != 'qm-round-materials/v1' ||
        decoded['rounds'] is! List) {
      throw const FormatException('round materials catalog');
    }
    final rounds = <_QuizRoundMaterial>[];
    for (final item in decoded['rounds'] as List) {
      if (item is! Map) throw const FormatException('round material');
      final row = Map<String, dynamic>.from(item);
      final quizId = row['quiz_id'];
      final round = row['round'];
      final title = row['title_ru'];
      final description = row['description_ru'];
      final materials = row['materials'];
      if (quizId is! String ||
          quizId.isEmpty ||
          round is! int ||
          title is! String ||
          materials is! List) {
        throw const FormatException('round material fields');
      }
      final explanations = <_ReadingEntry>[];
      for (final value in materials) {
        if (value is! Map || value['explanation'] is! String) {
          throw const FormatException('round explanation');
        }
        final explanation = value['explanation'] as String;
        if (explanation.trim().isEmpty ||
            explanation.contains('Другие варианты:') ||
            explanation.contains('Other options:')) {
          throw const FormatException('unsafe round explanation');
        }
        explanations.add(_ReadingEntry(value));
      }
      if (explanations.isEmpty) throw const FormatException('empty round');
      rounds.add(
        _QuizRoundMaterial(
          quizId: quizId,
          round: round,
          title: title,
          description: description is String ? description : '',
          explanations: explanations,
        ),
      );
    }
    return _QuizRoundMaterials(rounds);
  }

  _QuizRoundMaterial? forRound(String quizId, int round) {
    for (final material in rounds) {
      if (material.quizId == quizId && material.round == round) {
        return material;
      }
    }
    return null;
  }
}

final _roundMaterialsLoads = Expando<Future<_QuizRoundMaterials>>();
Future<_QuizRoundMaterials> loadQuizRoundMaterials(AssetBundle bundle) =>
    _roundMaterialsLoads[bundle] ??= bundle
        .loadString(_roundMaterialsAsset)
        .then(_QuizRoundMaterials.decode);

class QuizRoundMaterialsPage extends StatelessWidget {
  const QuizRoundMaterialsPage({super.key, required this.material});
  final _QuizRoundMaterial material;

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final preparation = _quizPreparations[material.quizId];

    final title = _roundHeadings[material.quizId]?.elementAtOrNull(
      material.round,
    );
    return SourceScaffold(
      backLocation:
          '/series/quiz/${Uri.encodeComponent(material.quizId)}?read=1',
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              _StudyArticleCard(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ru
                            ? title ?? material.title
                            : 'Study material for part ${material.round + 1}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      if (title != null || !ru) Text(material.title),
                      if ((!ru ||
                              !homeChapterIndex.containsKey(
                                'quiz/${material.quizId}',
                              )) &&
                          material.description.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(material.description),
                      ],
                      const SizedBox(height: 12),

                      FilledButton.icon(
                        onPressed: () => context.push(
                          _quizLocation(
                            material.quizId,
                            material.round,
                            null,
                            play: true,
                          ),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(ru ? 'Играть' : 'Play'.tr),
                      ),
                      if (preparation != null) ...[
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          onPressed: () => context.push(
                            '/quiz/${Uri.encodeComponent(material.quizId)}/prepare?read=1',
                          ),
                          icon: const Icon(Icons.article_outlined),
                          label: Text(
                            ru
                                ? 'Открыть полную статью'
                                : 'Open full article'.tr,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              _QuestionArticles(material.explanations),
              if (ru && homeChapterIndex.containsKey('quiz/${material.quizId}'))
                ExpansionTile(
                  title: const Text('Обзор темы'),
                  children: [TopicEssay('quiz/${material.quizId}')],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuestionArticles extends StatefulWidget {
  const _QuestionArticles(this.articles, {this.sections = const {}});
  final List<_ReadingEntry> articles;

  /// Round banners, keyed by the index of the round's first article.
  final Map<int, Widget> sections;
  @override
  State<_QuestionArticles> createState() => _QuestionArticlesState();
}

class _QuestionArticlesState extends State<_QuestionArticles> {
  String query = '';

  void _open(int i, _ReadingEntry article, bool ru) => Navigator.of(context)
      .push(
        MaterialPageRoute<void>(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: Text(
                ru ? 'Вопрос ${i + 1}' : uiText('Question {0}', [i + 1]),
              ),
            ),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          article.question,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      _RoundAnswer(article),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final theme = Theme.of(context);
    final results = widget.articles.indexed
        .where((r) => r.$2.search.contains(query))
        .toList();
    // Template titles such as «Сюжет и музыка» repeat on every card of a
    // quiz; such cards lead with the answer instead.
    final titles = <String, int>{};
    for (final article in widget.articles) {
      if (article.reading?['title'] case final String title) {
        titles[title] = (titles[title] ?? 0) + 1;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: ru
                  ? 'Найти вопрос или ответ'
                  : 'Search questions and answers'.tr,
              suffixText: '${results.length} / ${widget.articles.length}',
            ),
            onChanged: (s) => setState(
              () => query = s.toLowerCase().trim().replaceAll('ё', 'е'),
            ),
          ),
        ),
        if (results.isEmpty) Text(ru ? 'Ничего не найдено' : 'No matches'.tr),
        // ponytail: every card is built up front (195 at most today); move
        // the reader to slivers if a quiz grows far beyond that.
        for (final (i, article) in results) ...[
          if (query.isEmpty) ?widget.sections[i],
          _card(theme, ru, i, article, titles),
        ],
      ],
    );
  }

  Widget _card(
    ThemeData theme,
    bool ru,
    int i,
    _ReadingEntry article,
    Map<String, int> titles,
  ) {
    final title = article.reading?['title'] as String?;
    final lead = title != null && titles[title] == 1 ? title : article.answer;
    return Card(
      key: ValueKey(i),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 6, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (article.reading?['country'] case final String code)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, right: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.asset(
                        'assets/quizipedia/flag-${code.toLowerCase()}.png',
                        key: Key('prepare-flag-$i'),
                        width: 60,
                        height: 40,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}. $lead',
                        key: Key('prepare-lead-$i'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        article.question,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: ru ? 'Открыть статью' : 'Open article'.tr,
                  icon: const Icon(Icons.open_in_new_rounded),
                  onPressed: () => _open(i, article, ru),
                ),
              ],
            ),
          ),
          if (article.reading?['country'] case final String code)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: StudyArtPicture('capital-${code.toUpperCase()}'),
            ),
          if (article.reading?['media'] case final String media)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: AtlasMedia(
                scope: media.split(':').first,
                entityId: media.split(':').last,
                hideWhenMissing: true,
              ),
            ),
          _RoundAnswer(article, lead: lead),
        ],
      ),
    );
  }
}

/// Opens a round inside the question list with its chapter artwork.
class _RoundBanner extends StatelessWidget {
  const _RoundBanner(this.title, this.range, this.image);
  final String title, range;
  final String? image;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            if (image case final image?)
              Positioned.fill(
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                  cacheWidth: 900,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            Container(
              width: double.infinity,
              constraints: BoxConstraints(minHeight: image == null ? 0 : 168),
              alignment: Alignment.bottomLeft,
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x33081425), Color(0xe6081425)],
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    range,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadingEntry {
  _ReadingEntry(Map row)
    : text = row['explanation'] as String,
      reading = row['reading'] as Map?,
      related = (row['related'] as List?)?.cast<String>(),
      original = row['originalExplanation'] as String?;
  final String text;
  final String? original;
  final Map? reading;
  final List<String>? related;
  String get question => text.split('\nОтвет: ').first;
  String get answer => text.split('\nОтвет: ').last.split('\n').first;
  String get detail =>
      text.split('\nОтвет: ').last.split('\n').skip(1).join('\n');
  String get search => [
    text,
    reading?['title'],
    reading?['body'],
    reading?['fact'],
  ].whereType<String>().join(' ').toLowerCase().replaceAll('ё', 'е');
}

class _RoundAnswer extends StatelessWidget {
  const _RoundAnswer(this.entry, {this.lead});
  final _ReadingEntry entry;

  /// The heading the surrounding card already shows; it is not repeated.
  final String? lead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final read = entry.reading;
    Widget heading(String title) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 6),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(color: colors.primary),
      ),
    );
    Widget body(String text) =>
        Text(text, style: theme.textTheme.bodyLarge?.copyWith(height: 1.52));
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      child: SelectionArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (entry.answer != lead)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 20,
                          color: colors.onPrimaryContainer,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Ответ: ${entry.answer}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            if (entry.detail.isNotEmpty &&
                read?['kind'] != 'questionArticle') ...[
              const SizedBox(height: 12),
              body(entry.detail),
            ],
            if (read != null) ...[
              if (read['title'] != lead)
                heading(read['title'] as String)
              else
                const SizedBox(height: 12),
              if (read['kind'] == 'accepted')
                MarkdownBody(data: read['body'] as String)
              else
                body(read['body'] as String),
              if (read['fact'] case final String fact)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                size: 18,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                ru
                                    ? 'Дополнительный факт'
                                    : 'Additional fact'.tr,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colors.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          body(fact),
                        ],
                      ),
                    ),
                  ),
                ),
              if (read['source'] case final String link)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: Text(ru ? 'Источник' : 'Source'.tr),
                    onPressed: () => launchUrl(
                      Uri.parse(link),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
            ],
            if (entry.related case final related?) ...[
              heading(ru ? 'По этой теме' : 'Related question'.tr),
              Text(related[0], style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              body(related[1]),
              if (related[2] != related[1]) body(related[2]),
            ],
          ],
        ),
      ),
    );
  }
}

class _MoreAfterAnswer extends StatelessWidget {
  const _MoreAfterAnswer(this.reveal, this.beforeOpen);
  final Reveal reveal;
  final VoidCallback? beforeOpen;
  @override
  Widget build(BuildContext context) => FutureBuilder<_QuizRoundMaterials>(
    future: loadQuizRoundMaterials(DefaultAssetBundle.of(context)),
    builder: (context, snapshot) {
      final rounds = snapshot.data?.rounds;
      if (rounds == null) return const SizedBox.shrink();
      for (final round in rounds.where((r) => r.quizId == reveal.quizId)) {
        for (final entry in round.explanations) {
          if (entry.reading?['kind'] == 'accepted' ||
              (entry.related == null && entry.reading == null))
            continue;
          if (_normalize(entry.answer) != _normalize(reveal.answer) ||
              _normalize(entry.original ?? entry.detail) !=
                  _normalize(reveal.explanation))
            continue;
          return TextButton.icon(
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(
              Localizations.localeOf(context).languageCode == 'ru'
                  ? 'Подробнее по вопросу'
                  : 'Read more (Russian)'.tr,
            ),
            onPressed: () {
              beforeOpen?.call();
              showModalBottomSheet<void>(
                context: context,
                useSafeArea: true,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (ctx) => FractionallySizedBox(
                  heightFactor: .84,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: 30),
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          entry.question,
                          style: Theme.of(ctx).textTheme.titleLarge,
                        ),
                      ),
                      _RoundAnswer(entry),
                    ],
                  ),
                ),
              );
            },
          );
        }
      }
      return const SizedBox.shrink();
    },
  );
}

class _RoundIndex extends StatelessWidget {
  const _RoundIndex(this.id);
  final String id;
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_QuizRoundMaterials>(
      future: loadQuizRoundMaterials(DefaultAssetBundle.of(context)),
      builder: (context, snapshot) {
        final rounds = snapshot.data?.rounds
            .where((r) => r.quizId == id)
            .toList();
        if (rounds == null || rounds.isEmpty) return const SizedBox.shrink();
        final ru = Localizations.localeOf(context).languageCode == 'ru';
        final chapters = homeChapterIndex['quiz/$id'];
        final sections = <int, Widget>{};
        var first = 0;
        for (final (n, round) in rounds.indexed) {
          final last = first + round.explanations.length;
          final chapter = chapters?.length == rounds.length
              ? chapters![n]
              : null;
          final chapterTitle = chapter == null ? null : chapter[0] as String;
          final title = ru
              ? _roundHeadings[id]?.elementAtOrNull(round.round) ?? chapterTitle
              : (rounds.length > 1 ? 'Part ${n + 1}' : null);
          if (title != null) {
            sections[first] = _RoundBanner(
              title,
              '${ru ? 'Вопросы' : 'Questions'.tr} ${first + 1}–$last',
              chapter == null ? null : 'assets/quizipedia/${chapter[5]}',
            );
          }
          first = last;
        }
        return _QuestionArticles([
          for (final round in rounds) ...round.explanations,
        ], sections: sections);
      },
    );
  }
}

class _QuizPreparationPage extends ConsumerStatefulWidget {
  const _QuizPreparationPage({
    super.key,
    required this.quizId,
    required this.location,
  });

  final String quizId;
  final Uri location;

  @override
  ConsumerState<_QuizPreparationPage> createState() =>
      _QuizPreparationPageState();
}

class _QuizPreparationPageState extends ConsumerState<_QuizPreparationPage> {
  late bool _reading = widget.location.queryParameters['read'] != '0';

  String get quizId => widget.quizId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = widget.location.queryParameters;
    final (:title, :cover) = _quizPreparations[quizId]!;
    final start = Builder(
      builder: (context) => FilledButton.icon(
        style: _actionStyle,
        key: const Key('quiz-prep-start'),
        onPressed: () {
          DefaultTabController.of(context).animateTo(1);
        },
        icon: const Icon(Icons.play_arrow),
        label: Text(l10n.startQuiz),
      ),
    );
    final read = OutlinedButton.icon(
      style: _actionStyle,
      key: const Key('quiz-prep-read'),
      onPressed: () => setState(() => _reading = true),
      icon: const Icon(Icons.menu_book_outlined),
      label: Text(l10n.studyRead),
    );
    return SourceScaffold(
      compact: true,
      title: title,
      backLocation: Uri(
        path: '/library',
        queryParameters: {
          if (options['difficulty'] case final difficulty?)
            'difficulty': difficulty,
        },
      ).toString(),
      body: LearningTopicTabs(
        theory: (_) => _reading
            ? Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Builder(builder: (context) => _reader(context, ref)),
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 420,
                    child: Builder(
                      builder: (context) => IgnorePointer(
                        child: ShaderMask(
                          blendMode: BlendMode.dstIn,
                          shaderCallback: (bounds) => const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.white, Colors.transparent],
                            stops: [0.15, 1],
                          ).createShader(bounds),
                          child: Image.asset(
                            'assets/categories/$cover',
                            key: const Key('quiz-prep-backdrop'),
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            cacheWidth: 1200,
                            color: Theme.of(context).colorScheme.surface
                                .withValues(alpha: 0.78),
                            colorBlendMode: BlendMode.srcOver,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _landing(
                    title,
                    cover,
                    read,
                    start,
                    ref.watch(_quizPreparationMarkdown(quizId)).value,
                  ),
                ],
              ),
        practice: (_) => CatalogPage(
          embedded: true,
          quizId: quizId,
          round: options.containsKey('round')
              ? int.tryParse(options['round']!) ?? -1
              : null,
          difficulty: difficultyBandFromWire(options['difficulty']),
        ),
      ),
    );
  }

  Widget _landing(
    String title,
    String cover,
    Widget read,
    Widget start,
    String? markdown,
  ) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 992),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final theme = Theme.of(context);
            final colors = theme.colorScheme;
            final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
            final wide = constraints.maxWidth >= 780 * textScale;
            final artwork = SizedBox(
              width: double.infinity,
              height: wide ? 292 : 180,
              child: Image.asset(
                'assets/categories/$cover',
                key: const Key('quiz-prep-cover'),
                fit: BoxFit.contain,
                cacheWidth: wide ? 1000 : 820,
                excludeFromSemantics: true,
              ),
            );
            final actions = Padding(
              padding: EdgeInsets.all(wide ? 30 : 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style:
                          (wide
                                  ? theme.textTheme.headlineLarge
                                  : theme.textTheme.headlineSmall)
                              ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _actions(read, start),
                  if (quizId == 'preparation-books-classic' ||
                      quizId == 'preparation-books-modern')
                    TextButton.icon(
                      onPressed: () => context.push('/library/literature'),
                      icon: const Icon(Icons.menu_book_outlined),
                      label: Text(
                        _atlasQuizLabel(
                          context,
                          'Browse works and authors',
                          'Произведения и авторы',
                        ),
                      ),
                    ),
                ],
              ),
            );
            final intro = markdown == null ? null : _previewMarkdown(markdown);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Material(
                  color: colors.surfaceContainerLowest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(color: colors.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: wide
                      ? Row(
                          children: [
                            Expanded(flex: 11, child: actions),
                            Expanded(flex: 10, child: artwork),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [artwork, actions],
                        ),
                ),
                if (intro != null) ...[
                  const SizedBox(height: 20),
                  Card(
                    key: const Key('quiz-prep-preview'),
                    margin: EdgeInsets.zero,
                    color: colors.surfaceContainerLowest,
                    child: Padding(
                      padding: wide
                          ? const EdgeInsets.all(28)
                          : const EdgeInsetsDirectional.fromSTEB(
                              20,
                              20,
                              52,
                              20,
                            ),
                      child: MarkdownBody(
                        data: intro,
                        onTapLink: (_, url, _) => _openStudyUrl(url),
                        styleSheet: MarkdownStyleSheet.fromTheme(theme)
                            .copyWith(
                              h2: theme.textTheme.titleLarge,
                              p: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.55,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                      ),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    ),
  );

  static const _actionStyle = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(Size(0, 52)),
    padding: WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    ),
  );

  Widget _actions(Widget read, Widget start) => LayoutBuilder(
    builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final sideBySide = constraints.maxWidth >= 410 * textScale;
      if (!sideBySide) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [start, const SizedBox(height: 10), read],
        );
      }
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: start),
            const SizedBox(width: 12),
            Expanded(child: read),
          ],
        ),
      );
    },
  );

  String? _previewMarkdown(String markdown) {
    final blocks = markdown.split(RegExp(r'\r?\n[ \t]*\r?\n'));
    final metadata = RegExp(r'^(?:#|!\[|\[|\||>|<|```|[-+*] |\d+\. )');
    String? heading;
    for (final block in blocks) {
      final text = block.trim();
      if (text.startsWith('## ')) {
        heading = text;
      }
      final caption =
          text.startsWith('*') &&
          !text.startsWith('**') &&
          text.endsWith('*') &&
          !text.endsWith('**');
      if (text.isEmpty || metadata.hasMatch(text) || caption) continue;
      return heading == null ? text : '$heading\n\n$text';
    }
    return null;
  }

  Widget _reader(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final article = _quizPreparationMarkdown(quizId);
    return ref
        .watch(article)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.studyLoadError),
                TextButton(
                  onPressed: () => ref.invalidate(article),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
          data: (fullText) {
            final heading = RegExp(
              r'^## (Источники|Sources)\s*$',
              multiLine: true,
            ).firstMatch(fullText);
            final markdown = heading == null
                ? fullText
                : fullText.substring(0, heading.start);
            return SingleChildScrollView(
              key: const Key('quiz-prep-article'),
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: _StudyArticleCard(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LayoutBuilder(
                    builder: (context, constraints) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _RoundIndex(quizId),
                        // Illustrated context around the questions; stays
                        // empty for a quiz without a topic essay.
                        // The ticker stays off so its endless loading bar
                        // cannot keep the page animating.
                        TickerMode(
                          enabled: false,
                          child: TopicEssay('quiz/$quizId'),
                        ),
                        if (quizId.startsWith('prep-flags-'))
                          FilledButton.tonalIcon(
                            icon: const Icon(Icons.flag_outlined),
                            label: Text(
                              Localizations.localeOf(context).languageCode ==
                                      'ru'
                                  ? 'Флаги стран · даты и символика'
                                  : 'Country flags'.tr,
                            ),
                            onPressed: () => context.push('/play/flags?read=1'),
                          ),
                        SelectionArea(
                          child:
                              constraints.maxWidth >= 540 &&
                                  !quizId.startsWith('prep-flags-')
                              ? _markdownBody(context, markdown)
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    for (final block in _studyMobileBlocks(
                                      markdown,
                                    ))
                                      switch (block) {
                                        _StudyMarkdownBlock(:final markdown) =>
                                          _markdownBody(context, markdown),
                                        _StudyTableBlock(
                                          :final headers,
                                          :final rows,
                                        ) =>
                                          _StudyMobileTable(
                                            flags:
                                                quizId.startsWith('prep-flags-')
                                                ? _studyFlagImages
                                                : const {},
                                            headers: headers,
                                            rows: rows,
                                          ),
                                      },
                                  ],
                                ),
                        ),
                        if (heading != null)
                          ExpansionTile(
                            title: Text(heading.group(1)!),
                            leading: const Icon(Icons.link),
                            children: [
                              SelectionArea(
                                child: _markdownBody(
                                  context,
                                  fullText.substring(heading.end).trim(),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
  }

  Widget _markdownBody(BuildContext context, String markdown) => MarkdownBody(
    data: markdown,
    styleSheet: _studyMarkdownStyle(context),
    onTapLink: (_, url, _) => _openStudyUrl(url),
    imageBuilder: (uri, _, alt) {
      final asset = Uri(path: _quizPreparationDirectory).resolveUri(uri).path;
      if (uri.hasScheme ||
          uri.hasAuthority ||
          !(asset.startsWith('assets/categories/') ||
              asset.startsWith('assets/quizipedia/') ||
              asset.startsWith('assets/study/'))) {
        return _StudyImageFallback(label: alt);
      }
      return _ReadingImage(path: asset, caption: alt);
    },
  );
}
