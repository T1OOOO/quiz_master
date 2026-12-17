part of 'main.dart';

const _originalSets = <String, List<(String, String, String)>>{
  'insects': _insectsCards,
  'marine': _marineCards,
  'freshwater': _freshwaterCards,
  'conifers': _conifersCards,
  'flowers': _flowersCards,

  "burgers": [
    (
      "Гамбургер",
      "Hamburger",
      "Одна говяжья котлета в разрезанной булочке. В этом варианте к ней добавили только овощи.",
    ),
    (
      "Чизбургер",
      "Cheeseburger",
      "Сыр плавится прямо на горячей котлете. Здесь под овощами виден один ломтик чеддера.",
    ),
  ],
  "sandwiches": [
    (
      "Клаб-сэндвич",
      "Club sandwich",
      "Многоэтажный бутерброд из тостов c птицей, беконом и овощами часто скрепляют шпажкой.",
    ),
    (
      "Грилд чиз",
      "Grilled cheese",
      "Между двумя поджаренными ломтиками хлеба тянется расплавленный сыр.",
    ),
    (
      "Крок-мадам",
      "Croque madame",
      "Французский горячий сэндвич с ветчиной и сыром. Яичница сверху отличает его от крок-месье.",
    ),
    (
      "Панини",
      "Panini",
      "Горячий пресс сжимает хлеб и оставляет на корочке параллельные полосы.",
    ),
    (
      "Бань ми",
      "Bánh mì",
      "Во вьетнамском багете встречаются свежая кинза, огурец и полоски маринованных овощей.",
    ),
    (
      "Лобстер-ролл",
      "Lobster roll",
      "Мягкую булочку с разрезом сверху наполняют кусочками мяса омара.",
    ),
    (
      "Филли-чизстейк",
      "Philly cheesesteak",
      "В длинной булочке тонко нарезанная говядина и расплавленный сыр. Название связано с Филадельфией.",
    ),
    (
      "Капрезе",
      "Caprese",
      "Красный помидор, белая моцарелла и зелёный базилик повторяют цвета итальянского флага.",
    ),
    (
      "Смёрребрёд",
      "Smørrebrød",
      "Датский открытый бутерброд. Здесь на тёмном хлебе сельдь, лук и укроп.",
    ),
    (
      "Брускетта",
      "Bruschetta",
      "На ломтике поджаренного хлеба лежат нарезанные кубиками помидоры и базилик.",
    ),
    (
      "Жамбон-бёр",
      "Jambon-beurre",
      "Французское название перечисляет начинку багета — ветчину и сливочное масло.",
    ),
    (
      "Рубен",
      "Reuben",
      "Между ломтиками ржаного хлеба — солонина, квашеная капуста и сыр.",
    ),
    (
      "Бейгл с лососем",
      "Salmon bagel",
      "Кольцо с отверстием в центре разрезают вдоль. На сливочный сыр кладут тонкие ломтики рыбы.",
    ),
    (
      "Кацу-сандо",
      "Katsu sando",
      "На срезе японского сэндвича видна толстая отбивная в панировке. Корки мягкого хлеба часто срезают.",
    ),
    (
      "Пи-би-энд-джей (PB&J)",
      "PB and J",
      "В сокращении PB&J зашифрованы арахисовая паста и фруктовое желе.",
    ),
    (
      "Огуречный сэндвич",
      "Cucumber sandwich",
      "Тонкие ломтики огурца укладывают между полосками белого хлеба без корок.",
    ),
  ],
  "drinks": [
    (
      "Виски",
      "Whisky",
      "Зерновой дистиллят с выдержкой в деревянных бочках. Здесь на происхождение указывают ячмень и бочка.",
    ),
    (
      "Коньяк",
      "Cognac",
      "Виноградный бренди из определённого региона Франции. На иллюстрации показан бокал с широкой чашей.",
    ),
    (
      "Водка",
      "Vodka",
      "Прозрачный крепкий напиток. Зерно — один из возможных видов сырья, здесь показана пшеница.",
    ),
    ("Джин", "Gin", "Ключ к аромату этого напитка — ягоды можжевельника."),
    ("Текила", "Tequila", "Мексиканский дистиллят из голубой агавы."),
    (
      "Ром",
      "Rum",
      "Сырьём служит сахарный тростник или продукты его переработки.",
    ),
    (
      "Саке",
      "Sake",
      "Японский напиток из риса. Характерная пара посуды — керамический кувшинчик и маленькая чашка.",
    ),
    (
      "Абсент",
      "Absinthe",
      "В букете присутствует полынь. Узнаваемый аксессуар — плоская ложка с прорезями для сахара.",
    ),
    (
      "Светлый лагер",
      "Pale lager",
      "Светлое пиво низового брожения. На рисунке рядом с кружкой лежат шишки хмеля.",
    ),
    (
      "Стаут",
      "Stout",
      "Тёмное пиво с выраженными нотами обжаренного зерна и плотной пеной.",
    ),
    ("Сидр", "Cider", "В основе этого напитка — перебродивший яблочный сок."),
    (
      "Медовуха",
      "Mead",
      "Основным источником сахаров при брожении служит мёд.",
    ),
    (
      "Красное вино",
      "Red wine",
      "Тёмная кожица винограда отдаёт цвет соку во время контакта с ним. На рисунке обычное столовое вино.",
    ),
    (
      "Белое вино",
      "White wine",
      "Сок часто отделяют от кожицы до брожения. Для светлого вина можно взять даже тёмный виноград.",
    ),
    (
      "Игристое вино",
      "Sparkling wine",
      "Из вина поднимаются цепочки пузырьков углекислого газа. Узкий бокал помогает их рассмотреть.",
    ),
    (
      "Портвейн",
      "Port",
      "Креплёное вино из долины Дору в Португалии. Здесь показан рубиновый вариант.",
    ),
  ],
  "weather": [
    (
      "Молния",
      "Lightning",
      "Электрический разряд на мгновение освещает канал в воздухе. Быстрое расширение нагретого воздуха вызывает гром.",
    ),
    (
      "Радуга",
      "Rainbow",
      "Солнечный свет преломляется и отражается внутри капель воды. У основной дуги красный цвет снаружи.",
    ),
    (
      "Туман",
      "Fog",
      "У самой поверхности земли взвешены мелкие капли воды. Верхушки деревьев могут остаться на солнце.",
    ),
    (
      "Град",
      "Hail",
      "Кусочки льда растут в мощных грозовых облаках, где сильные потоки воздуха поднимают капли вверх.",
    ),
    (
      "Смерч над сушей",
      "Tornado over land",
      "Вращающийся столб воздуха связывает грозовое облако с землёй.",
    ),
    (
      "Пыльная буря",
      "Dust storm",
      "Сильный ветер поднимает частицы сухой почвы, образуя плотную движущуюся стену.",
    ),
    ("Роса", "Dew", "На холодных травинках водяной пар превращается в капли."),
    (
      "Иней",
      "Hoarfrost",
      "На охлаждённой поверхности водяной пар образует кристаллы льда.",
    ),
    (
      "Сосульки",
      "Icicles",
      "Стекающая вода постепенно замерзает. Новые капли удлиняют ледяной кончик.",
    ),
    (
      "Метель",
      "Blizzard",
      "Ветер несёт снег вдоль поверхности земли. Снег может подниматься и с уже выпавшего покрова.",
    ),
    (
      "Полярное сияние",
      "Aurora",
      "В верхней атмосфере заряженные частицы возбуждают атомы и молекулы. Зелёное свечение часто даёт кислород.",
    ),
    (
      "Солнечное гало",
      "Solar halo",
      "Свет проходит через кристаллы льда высоко в атмосфере. Светлое кольцо окружает само Солнце.",
    ),
    (
      "Перистые облака",
      "Cirrus",
      "Тонкие нити высоко в небе образованы кристаллами льда.",
    ),
    (
      "Кучевые облака",
      "Cumulus",
      "Над сравнительно плоским основанием вырастают белые округлые вершины.",
    ),
    (
      "Кучево-дождевое облако",
      "Cumulonimbus",
      "Мощная грозовая башня наверху растекается в стороны и становится похожа на наковальню.",
    ),
    (
      "Водяной смерч",
      "Waterspout",
      "Воронка спускается к воде. У поверхности видны брызги, подхваченные вращающимся воздухом.",
    ),
  ],
  "fruit": [
    (
      "Рамбутан",
      "Rambutan",
      "Кожура с длинными мягкими выростами скрывает полупрозрачную мякоть с одной косточкой.",
    ),
    (
      "Личи",
      "Lychee",
      "У этого плода бугристая красноватая оболочка без длинных волосков.",
    ),
    (
      "Мангостин",
      "Mangosteen",
      "Под толстой фиолетовой коркой белая мякоть разделена на дольки.",
    ),
    (
      "Питахайя",
      "Dragon fruit",
      "Плод кактуса с яркими чешуйками. Мелкие чёрные семена распределены по всей мякоти.",
    ),
    (
      "Маракуйя",
      "Passion fruit",
      "Внутри плода множество семян в ароматной желеобразной оболочке.",
    ),
    (
      "Карамбола",
      "Star fruit",
      "Продольные рёбра образуют звезду на поперечном срезе.",
    ),
    (
      "Кивано",
      "Horned melon",
      "За оранжевыми шипами скрывается зелёная мякоть, похожая на желе. Это родственник огурца.",
    ),
    (
      "Салак",
      "Salak",
      "Из-за коричневых блестящих чешуек его называют змеиным фруктом.",
    ),
    (
      "Гуава",
      "Guava",
      "У этого сорта зелёная тонкая кожура и розовая мякоть с мелкими твёрдыми семенами.",
    ),
    (
      "Манго",
      "Mango",
      "Внутри плоская косточка. Мякоть по бокам удобно надрезать сеткой и вывернуть наружу.",
    ),
    (
      "Папайя",
      "Papaya",
      "В центре оранжевой мякоти находится полость с множеством чёрных округлых семян.",
    ),
    (
      "Сахарное яблоко",
      "Sugar apple",
      "Зелёная поверхность состоит из выпуклых сегментов. Внутри светлая сладкая мякоть с тёмными косточками.",
    ),
    (
      "Дуриан",
      "Durian",
      "За крупными острыми шипами прячутся большие кремовые дольки с сильным запахом.",
    ),
    (
      "Джекфрут",
      "Jackfruit",
      "Крупное соплодие содержит множество жёлтых долек. Плоды могут расти прямо на стволе.",
    ),
    (
      "Лонган",
      "Longan",
      "Сквозь прозрачную мякоть видна тёмная косточка. Другое название — глаз дракона.",
    ),
    (
      "Инжир",
      "Fig",
      "У сочного соплодия множество маленьких цветков развивается внутри полого разросшегося соцветия.",
    ),
  ],
  "apples": [
    (
      "Гренни Смит",
      "Granny Smith",
      "Ярко-зелёное кислое яблоко. Австралийский сорт назван в честь Марии Энн Смит.",
    ),
    (
      "Голден Делишес",
      "Golden Delicious",
      "Жёлтое сладкое яблоко из Западной Виргинии. В названии есть намёк на золото.",
    ),
    (
      "Ред Делишес",
      "Red Delicious",
      "Тёмно-красная вытянутая форма с пятью выраженными выступами в нижней части.",
    ),
    (
      "Гала",
      "Gala",
      "Сорт из Новой Зеландии. Оранжево-красные полосы лежат на жёлтом фоне.",
    ),
    (
      "Фуджи",
      "Fuji",
      "Сладкое крупное яблоко из Японии, названное в честь города Фудзисаки.",
    ),
    (
      "Пинк Леди",
      "Pink Lady",
      "Розовый румянец и кисло-сладкий вкус. Изначально под этой маркой продавали яблоки австралийского сорта Криппс Пинк.",
    ),
    (
      "Хани Крисп",
      "Honeycrisp",
      "Сорт из Миннесоты знаменит хрустящей мякотью. В английском названии есть слово «мёд».",
    ),
    (
      "Макинтош",
      "McIntosh",
      "Старинный канадский сорт. Плоды приплюснутые, с красным румянцем и зелёными участками.",
    ),
    (
      "Белый налив",
      "White Transparent",
      "Раннее летнее яблоко. По мере созревания светлая кожица кажется почти прозрачной.",
    ),
    (
      "Антоновка",
      "Antonovka",
      "Душистое кисловатое яблоко, известное в России по традиции мочения и рассказу Бунина.",
    ),
    (
      "Арканзас Блэк",
      "Arkansas Black",
      "Американское яблоко с очень тёмной бордовой кожицей. В названии — штат на юге США.",
    ),
    (
      "Эгремонт Рассет",
      "Egremont Russet",
      "У этого английского сорта кожица почти полностью покрыта сухой золотисто-коричневой сеточкой.",
    ),
    (
      "Кокс Оранж Пиппин",
      "Cox’s Orange Pippin",
      "Английский десертный сорт с оранжевым румянцем, выведенный Ричардом Коксом.",
    ),
    (
      "Брамли",
      "Bramley",
      "Крупный кислый английский сорт для выпечки. При нагревании мякоть легко превращается в пюре.",
    ),
    (
      "Джонаголд",
      "Jonagold",
      "Гибрид Джонатана и Голден Делишес унаследовал от родителей и цвет, и части их названий.",
    ),
    (
      "Редлав",
      "Redlove",
      "Серия яблок с красной мякотью. Даже после разрезания яркий цвет остаётся внутри.",
    ),
  ],
  "branding": [
    (
      "Apple",
      "Apple",
      "Фрукт с характерной выемкой стал знаком создателей iPhone.",
    ),
    (
      "Audi",
      "Audi",
      "Четыре кольца напоминают об объединении четырёх автопроизводителей.",
    ),
    ("BMW", "BMW", "Бело-голубые сектора отсылают к цветам Баварии."),
    (
      "Converse",
      "Converse",
      "Звезда рядом с шевроном встречается на обуви марки, известной моделью Chuck Taylor.",
    ),
    (
      "Electronic Arts",
      "Electronic Arts",
      "Издатель игр The Sims и Need for Speed.",
    ),
    (
      "Gucci",
      "Gucci",
      "Вензель из двух букв повторяет инициалы основателя флорентийского модного дома.",
    ),
    (
      "Adidas",
      "Adidas",
      "Спортивную марку с тремя полосками основал Адольф Дасслер.",
    ),
    (
      "McDonald’s",
      "McDonald’s",
      "Золотые арки когда-то были частью архитектуры ресторанов быстрого питания.",
    ),
    (
      "Mercedes-Benz",
      "Mercedes-Benz",
      "Трёхлучевая звезда связана с идеей двигателей для суши, воды и воздуха.",
    ),
    (
      "Nike",
      "Nike",
      "Спортивная марка названа в честь греческой богини победы.",
    ),
    (
      "Pepsi",
      "Pepsi",
      "Марка газировки, чей круглый знак напоминает красно-сине-белый мяч.",
    ),
    (
      "PlayStation",
      "PlayStation",
      "У этого семейства консолей Sony в объёмном знаке спрятаны две буквы.",
    ),
    (
      "Spotify",
      "Spotify",
      "Шведский стриминговый сервис с тремя изогнутыми линиями на зелёном круге.",
    ),
    (
      "Ubisoft",
      "Ubisoft",
      "Французский издатель игр о Рэмане и серии Just Dance.",
    ),
    (
      "Volkswagen",
      "Volkswagen",
      "В круге одна над другой расположены две буквы немецкого названия народного автомобиля.",
    ),
    (
      "Warner Bros.",
      "Warner Bros.",
      "Киностудия со щитом на заставке, основанная четырьмя братьями.",
    ),
    (
      "Windows",
      "Windows",
      "У этой операционной системы четыре прямоугольника образуют окно.",
    ),
    (
      "YouTube",
      "YouTube",
      "Видеоплатформа, на эмблеме которой видна кнопка воспроизведения.",
    ),
  ],
  "mixes": [
    ("Мохито", "Mojito", "Ром, лайм и мята"),
    ("Негрони", "Negroni", "Джин, биттер и вермут"),
    ("Дайкири", "Daiquiri", "Ром, лайм и сахар"),
    ("Маргарита", "Margarita", "Текила, апельсиновый ликёр и лайм"),
    ("Московский мул", "Moscow Mule", "Водка, лайм и имбирное пиво"),
    ("Куба либре", "Cuba Libre", "Белый ром, кола и лайм"),
    ("Эспрессо мартини", "Espresso Martini", "Водка, кофе и кофейный ликёр"),
    ("Пина колада", "Piña Colada", "Ром, ананас и кокос"),
    ("Апероль шприц", "Aperol Spritz", "Просекко, Aperol и содовая"),
    ("Виски сауэр", "Whiskey Sour", "Бурбон, лимон и сироп"),
    ("Американо", "Americano cocktail", "Биттер, вермут и содовая"),
    ("Космополитен", "Cosmopolitan", "Цитрусовая водка, клюква и лайм"),
    ("Манхэттен", "Manhattan", "Ржаной виски, вермут и биттер"),
    ("Сайдкар", "Sidecar", "Коньяк, трипл-сек и лимон"),
    ("Беллини", "Bellini", "Просекко и белый персик"),
    ("Олд-фэшенд", "Old Fashioned", "Виски, сахар и биттер"),
    ("Сухой мартини", "Dry Martini", "Джин и сухой вермут"),
    ("Френч 75", "French 75", "Джин, лимон и шампанское"),
    ("Кровавая Мэри", "Bloody Mary", "Водка, томатный сок и специи"),
    ("Кайпиринья", "Caipirinha", "Кашаса, лайм и тростниковый сахар"),
    ("Палома", "Paloma", "Текила, лайм и грейпфрутовая содовая"),
    ("Чёрный русский", "Black Russian", "Водка и кофейный ликёр"),
    ("Авиация", "Aviation", "Джин, мараскино, лимон и фиалка"),
    ("Бульвардье", "Boulevardier", "Виски, Campari и сладкий вермут"),
    ("Александер", "Alexander", "Коньяк, какао и сливки"),
    ("Ангельское лицо", "Angel Face", "Джин, абрикос и кальвадос"),
    ("Биз Низ", "Bee’s Knees", "Джин, лимон и мёд"),
    ("Брамбл", "Bramble", "Джин, лимон и ежевика"),
    ("Кловер-клаб", "Clover Club", "Джин, малина и лимон"),
    ("Корпс-ревайвер № 2", "Corpse Reviver No. 2", "Джин, аперитив и цитрус"),
    ("Дарк-н-сторми", "Dark ’n’ Stormy", "Тёмный ром и имбирное пиво"),
    ("Фернандито", "Fernandito", "Фернет и кола"),
    ("Французский мартини", "French Martini", "Водка, ананас и малина"),
    ("Гарибальди", "Garibaldi", "Campari и апельсин"),
    ("Джин-бэзил-смэш", "Gin Basil Smash", "Джин, базилик и лимон"),
    ("Джин-физ", "Gin Fizz", "Джин, лимон и содовая"),
    ("Кузнечик", "Grasshopper", "Мятный и какао-ликёры со сливками"),
    ("Хэнки-пэнки", "Hanky Panky", "Джин, вермут и фернет"),
    ("Ирландский кофе", "Irish Coffee", "Кофе, ирландский виски и сливки"),
    ("Джон Коллинз", "John Collins", "Джин, лимон и содовая"),
    ("Кир", "Kir", "Белое вино и чёрная смородина"),
    ("Последнее слово", "Last Word", "Джин, шартрёз, мараскино и лайм"),
    (
      "Лемон-дроп мартини",
      "Lemon Drop Martini",
      "Лимонная водка, трипл-сек и лимон",
    ),
    (
      "Лонг-айленд айс-ти",
      "Long Island Iced Tea",
      "Крепкий микс с колой и лимоном",
    ),
    ("Май тай", "Mai Tai", "Ром, оржат, кюрасао и лайм"),
    ("Мартинес", "Martinez", "Джин, вермут и мараскино"),
    ("Мэри Пикфорд", "Mary Pickford", "Ром, ананас и гранат"),
    ("Мимоза", "Mimosa", "Игристое вино и апельсин"),
    ("Мятный джулеп", "Mint Julep", "Бурбон, мята и колотый лёд"),
    (
      "Нейкед энд фэймос",
      "Naked and Famous",
      "Мескаль, Aperol, шартрёз и лайм",
    ),
    ("Олд-кьюбан", "Old Cuban", "Выдержанный ром, мята и брют"),
    ("Бумажный самолёт", "Paper Plane", "Бурбон, два биттера и лимон"),
    ("Пенициллин", "Penicillin", "Виски, лимон, мёд и имбирь"),
    ("Писко сауэр", "Pisco Sour", "Писко, цитрус и белковая пена"),
    ("Сазерак", "Sazerac", "Коньяк, абсент и биттер"),
    ("Морской бриз", "Sea Breeze", "Водка, клюква и грейпфрут"),
    ("Сингапурский слинг", "Singapore Sling", "Джин, вишнёвый ликёр и ананас"),
    ("Стингер", "Stinger", "Коньяк и белый мятный ликёр"),
    ("Текила санрайз", "Tequila Sunrise", "Текила, апельсин и гренадин"),
    ("Веспер", "Vesper", "Джин, водка и Lillet Blanc"),
    ("Белая леди", "White Lady", "Джин, трипл-сек и лимон"),
  ],
  "beverages": [
    ("Домашний лимонад", "Homemade lemonade", "Лимон, вода и сироп"),
    ("Колд-брю", "Cold brew coffee", "Кофе холодного заваривания"),
    ("Матча усуча", "Usucha matcha", "Японский взбитый чай"),
    ("Масала-чай", "Masala chai", "Чёрный чай, молоко и пряности"),
    ("Горячий шоколад", "Hot chocolate", "Молоко и тёмный шоколад"),
    ("Холодный каркаде", "Hibiscus iced tea", "Гибискус и лёд"),
    ("Имбирный чай", "Ginger tea", "Свежий имбирь и лимон"),
    ("Айран", "Ayran", "Йогурт, вода и соль"),
    ("Манговый ласси", "Mango lassi", "Манго и йогурт"),
    ("Персиковый компот", "Peach kompot", "Сваренный фруктовый напиток"),
    ("Ширли Темпл", "Shirley Temple", "Имбирный эль и гренадин"),
    ("Арнольд Палмер", "Arnold Palmer", "Холодный чай и лимонад"),
    ("Красный глинтвейн", "Mulled wine", "Вино, апельсин и пряности"),
    ("Шведский глёг", "Swedish glögg", "Красное вино, кардамон и изюм"),
    ("Горячий тодди", "Hot toddy", "Виски, лимон и мёд"),
    (
      "Красная сангрия",
      "Red sangria",
      "Красное вино, фрукты и газированная вода",
    ),
    (
      "Тинто де верано",
      "Tinto de verano",
      "Испанское красное вино с лимонной газировкой",
    ),
    ("Калимочо", "Kalimotxo", "Красное вино и кола"),
    ("Ребухито", "Rebujito", "Сухой херес и цитрусовая газировка"),
    (
      "Мексиканский рождественский пунш с ромом",
      "Mexican Christmas punch with rum",
      "Тёплый фруктовый пунш с ромом при подаче",
    ),
    (
      "Горячий ром с маслом",
      "Hot buttered rum",
      "Тёмный ром, сливочное масло и пряности",
    ),
    ("Чёрный бархат", "Black Velvet", "Стаут и сухое игристое вино"),
    ("Мичелада", "Michelada", "Светлое пиво, лайм и острые соусы"),
    ("Мексиканская орчата", "Mexican rice horchata", "Рис, корица и молоко"),
    ("Мугитя", "Mugicha", "Японский чай из жареного ячменя"),
    (
      "Марокканский мятный чай",
      "Moroccan mint tea",
      "Зелёный чай, свежая мята и сахар",
    ),
    ("Те-тарик", "Teh tarik", "Крепкий чёрный чай со сгущённым молоком"),
    (
      "Тайский чай со льдом",
      "Thai iced tea",
      "Пряный чёрный чай и сгущённое молоко",
    ),
    ("Кафе-де-ойя", "Café de olla", "Мексиканский кофе с корицей и пилонсильо"),
    ("Салеп", "Salep", "Горячий молочный напиток с корицей"),
    ("Мате", "Yerba mate", "Парагвайский падуб, калебас и бомбилья"),
    ("Терерé", "Tereré", "Холодный мате с водой и льдом"),
    ("Мазагран", "Mazagran", "Холодный кофе с лимоном"),
    ("Кафе бомбон", "Café bombón", "Эспрессо и сгущённое молоко"),
    (
      "Винный шпритцер",
      "Wine spritzer",
      "Белое вино и газированная минеральная вода",
    ),
    ("Кир рояль", "Kir royal", "Игристое вино с черносмородиновым ликёром"),
    ("Пиммс-кап", "Pimm’s Cup", "Pimm’s No. 1, лимонная газировка и огурец"),
    ("Хьюго", "Hugo spritz", "Просекко, бузинный сироп и мята"),
    (
      "Лимончелло-спритц",
      "Limoncello spritz",
      "Лимонный ликёр, просекко и содовая",
    ),
    ("Фаризей", "Pharisäer", "Северогерманский кофе с тёмным ромом и сливками"),
    (
      "Кофе по-рюдесхаймски",
      "Rüdesheimer Kaffee",
      "Кофе, немецкий бренди и сливки",
    ),
    (
      "Карахильо с бренди",
      "Brandy carajillo",
      "Испанский горячий эспрессо с бренди",
    ),
    ("Бомбардино", "Bombardino", "Итальянский горячий яичный ликёр с бренди"),
    ("Сноуболл", "Snowball", "Яичный ликёр, лайм и лимонад"),
    (
      "Эгг-ног с бурбоном",
      "Bourbon eggnog",
      "Яично-молочный праздничный напиток с бурбоном",
    ),
    (
      "Белый глинтвейн",
      "White mulled wine",
      "Белое вино с грушей и кардамоном",
    ),
    ("Снейкбайт", "Snakebite", "Английский микс лагера и алкогольного сидра"),
    (
      "Монако",
      "Monaco beer cocktail",
      "Французский пивной напиток с лимонадом и гренадином",
    ),
    (
      "Подводная лодка",
      "U-Boot",
      "Немецкий вариант подачи пива с травяным ликёром",
    ),
    ("Бойлермейкер", "Boilermaker", "Американская пара из пива и виски"),
    (
      "Пунш плантатора",
      "Planter’s punch",
      "Ямайский ром, лайм и тростниковый сок",
    ),
    ("Джин-тоник", "Gin and tonic", "Сухой джин и тоник"),
    ("Водка-тоник", "Vodka tonic", "Водка, тоник и лайм"),
    ("Сомэк", "Somaek", "Корейский микс светлого пива и соджу"),
    (
      "Саке-бомб с пивом",
      "Sake and beer",
      "Светлое пиво с отдельной порцией саке",
    ),
    ("Хересный кобблер", "Sherry cobbler", "Херес, апельсин и колотый лёд"),
    ("Отвёртка", "Screwdriver", "Водка и апельсиновый сок"),
    ("Грейхаунд", "Greyhound", "Водка и грейпфрут"),
    ("Солёная собака", "Salty dog", "Джин, грейпфрут и солевой ободок"),
    (
      "Харви Уоллбенгер",
      "Harvey Wallbanger",
      "Водка, апельсин и травяной ликёр Galliano",
    ),
    ("Белый русский", "White Russian", "Водка, кофейный ликёр и сливки"),
    ("Крёстный отец", "Godfather", "Шотландский виски и амаретто"),
    (
      "Ржавый гвоздь",
      "Rusty nail",
      "Шотландский виски и медовый ликёр Drambuie",
    ),
    ("Голубая лагуна", "Blue Lagoon", "Водка, голубой кюрасао и лимонад"),
    ("Кейп-коддер", "Cape Codder", "Водка, клюквенный сок и лайм"),
    ("Яблочный мартини", "Appletini", "Водка, яблочный ликёр и лимон"),
    ("Клубничный дайкири", "Strawberry Daiquiri", "Белый ром, клубника и лайм"),
    ("Бренди краста", "Brandy Crusta", "Коньяк, кюрасао, лимон и биттер"),
    ("Порто-флип", "Porto Flip", "Портвейн, бренди и желток"),
  ],
  'cakes': [
    (
      'Медовик',
      'Honey cake',
      'Тонкие медовые коржи пропитываются кремом. Снаружи торт часто покрывают крошкой из тех же коржей.',
    ),
    (
      'Шварцвальд',
      'Black Forest cake',
      'Между шоколадными коржами видны взбитые сливки и вишня. Сверху — тёмная шоколадная стружка.',
    ),
    (
      'Красный бархат',
      'Red velvet',
      'Красный бисквит резко контрастирует со светлым сливочным кремом. В тесто обычно добавляют немного какао.',
    ),
    (
      'Захер',
      'Sachertorte',
      'У венского шоколадного торта под гладкой глазурью прячется тонкий слой абрикосового конфитюра.',
    ),
    (
      'Наполеон',
      'Napoleon',
      'Слоёное тесто легко узнать по ломким золотистым пластинкам. Между ними — заварной крем.',
    ),
    (
      'Чизкейк',
      'Cheesecake',
      'Толстый слой нежной сырной начинки опирается на тонкое основание из крошки.',
    ),
    (
      'Морковный торт',
      'Carrot cake',
      'В разрезе заметны волокна тёртой моркови, в тесте часто встречаются орехи и корица.',
    ),
    (
      'Тирамису',
      'Tiramisu',
      'Продолговатые савоярди пропитывают кофе и прячут под кремом из маскарпоне. Сверху — слой какао.',
    ),
    (
      'Павлова',
      'Pavlova',
      'Под хрупкой корочкой меренги остаётся мягкая середина. Сливки и кислые фрукты оттеняют сладость.',
    ),
    (
      'Принцесса',
      'Prinsesstårta',
      'Зелёный купол из марципана и розочка скрывают шведский торт с высокой шапкой взбитых сливок.',
    ),
    (
      'Добош',
      'Dobos torte',
      'Гладкую карамельную крышку венгерского торта делят на треугольники, пока она не успела затвердеть.',
    ),
    (
      'Радужный торт',
      'Rainbow cake',
      'Кондитер окрашивает коржи по отдельности. Под белым кремом цвета становятся видны только на срезе.',
    ),
    (
      'Баумкухен',
      'Baumkuchen',
      'Тесто послойно запекают на вращающемся валике. На срезе получаются годовые кольца, как у дерева.',
    ),
    (
      'Бандт',
      'Bundt cake',
      'Название связано с формой для выпечки. Она оставляет рельефные края и отверстие в центре.',
    ),
    (
      'Блинный торт',
      'Crêpe cake',
      'Вместо бисквита здесь десятки тонких блинчиков, каждый промазан кремом.',
    ),
    (
      'Баттенберг',
      'Battenberg cake',
      'Квадраты бисквита двух цветов складывают в шахматном порядке и оборачивают марципаном.',
    ),
  ],
  'pastries': [
    (
      'Эклер',
      'Éclair',
      'Удлинённая оболочка из заварного теста при выпечке становится полой. Внутрь помещают крем.',
    ),
    (
      'Макарон',
      'Macaron',
      'Две миндальные половинки соединены начинкой. У края каждой заметна кружевная «юбочка».',
    ),
    (
      'Канноло',
      'Cannolo',
      'Сицилийскую хрустящую трубочку обычно наполняют сладкой рикоттой перед подачей, чтобы она не размокла.',
    ),
    (
      'Ягодная тарталетка',
      'Berry tartlet',
      'Невысокая песочная корзинка с рифлёным краем удерживает крем и свежие ягоды.',
    ),
    (
      'Мильфей',
      'Mille-feuille',
      'Название переводится как «тысяча листов». Между пластами слоёного теста лежит крем, на глазури часто рисуют шевроны.',
    ),
    (
      'Пари-Брест',
      'Paris-Brest',
      'Кольцо из заварного теста напоминает велосипедное колесо. Внутри обычно ореховый крем пралине.',
    ),
    (
      'Брауни',
      'Brownie',
      'Плотную шоколадную выпечку нарезают квадратами. Под тонкой корочкой середина часто остаётся влажной.',
    ),
    (
      'Лимонная тарталетка с меренгой',
      'Lemon meringue tartlet',
      'Под подрумяненными пиками меренги прячется кислый лимонный крем.',
    ),
    (
      'Канеле',
      'Canelé',
      'Тёмная карамельная корочка с вертикальными канавками окружает нежную пористую серединку.',
    ),
    (
      'Капкейк',
      'Cupcake',
      'Небольшой кекс в бумажной форме легко узнать по высокой шапочке крема.',
    ),
    (
      'Мадлен',
      'Madeleine',
      'Это мягкое французское печенье выпекают в форме морской раковины.',
    ),
    (
      'Пахлава',
      'Baklava',
      'Между тонкими листами теста видны молотые орехи. Выпечку пропитывают сиропом.',
    ),
    (
      'Профитроль',
      'Profiterole',
      'Маленькая круглая заварная булочка. В отличие от вытянутого эклера, её удобно съесть за один-два укуса.',
    ),
    (
      'Трубочка с кремом',
      'Cream horn',
      'Полоска теста обвивает форму по спирали, а полость после выпечки наполняют кремом.',
    ),
    (
      'Чуррос',
      'Churros',
      'Звёздчатая насадка оставляет на полосках теста продольные рёбра. К ним часто подают горячий шоколад.',
    ),
    (
      'Паштел-де-ната',
      'Pastel de nata',
      'Португальская корзинка из слоёного теста с яичным кремом и тёмными карамельными пятнышками.',
    ),
  ],
  'hair': [
    (
      'Пикси',
      'Pixie cut',
      'Виски и затылок короткие, а на макушке остаются более длинные подвижные пряди.',
    ),
    (
      'Каре с чёлкой',
      'Bob with bangs',
      'Чёткий ровный срез у подбородка повторяет прямую линию чёлки.',
    ),
    (
      'Ирокез',
      'Mohawk',
      'Волосы оставляют узкой полосой от лба к затылку. Бока выбриты или очень коротко подстрижены.',
    ),
    (
      'Маллет',
      'Mullet',
      'Спереди и на висках волосы короткие, сзади заметно длиннее. Лучше всего контраст виден в профиль.',
    ),
    (
      'Коса',
      'Single braid',
      'Три пряди поочерёдно перекладывают через середину, получая одно плетение.',
    ),
    (
      'Две косы',
      'Twin braids',
      'Пробор делит волосы на две части, каждая заплетена отдельно.',
    ),
    (
      'Конский хвост',
      'Ponytail',
      'Волосы собирают в одной точке, оставляя всю длину свободной.',
    ),
    (
      'Балетный пучок',
      'Ballet bun',
      'Волосы плотно укладывают вокруг основания хвоста и закрепляют в гладкий круглый пучок.',
    ),
    (
      'Афро',
      'Afro',
      'Мелкие упругие завитки образуют объёмный округлый силуэт вокруг головы.',
    ),
    (
      'Дреды',
      'Locs',
      'Волосы собраны в отдельные плотные жгуты со спутанной внутренней структурой.',
    ),
    (
      'Брейды по голове',
      'Cornrows',
      'Тонкие косички идут плотными рядами вдоль кожи головы. Пряди добавляют по ходу плетения.',
    ),
    (
      'Два пучка',
      'Space buns',
      'По обе стороны пробора волосы скручены в симметричные пучки.',
    ),
    (
      'Помпадур',
      'Pompadour',
      'Передние пряди приподняты над лбом и зачёсаны назад. Объём сосредоточен спереди.',
    ),
    (
      'Холодная волна',
      'Finger waves',
      'Пряди укладывают в плоские S-образные волны, обрамляющие лицо.',
    ),
    (
      'Французская ракушка',
      'French twist',
      'Волосы сворачивают внутрь по вертикали, оставляя на затылке гладкий валик.',
    ),
    (
      'Стрижка под машинку',
      'Buzz cut',
      'Волосы очень короткие по всей голове, силуэт повторяет форму черепа.',
    ),
  ],
};

const _originalImages = <String, List<String>>{
  "insects": [
    "assets/quizipedia/media-animals-monarch_butterfly.jpg",
    "assets/quizipedia/media-animals-blue_morpho.jpg",
    "assets/quizipedia/media-animals-atlas_moth.jpg",
    "assets/quizipedia/media-animals-deaths_head_hawkmoth.jpg",
    "assets/quizipedia/media-animals-madagascar_sunset_moth.jpg",
    "assets/quizipedia/media-animals-old_world_swallowtail.jpg",
    "assets/quizipedia/media-animals-apollo_butterfly.jpg",
    "assets/quizipedia/media-animals-hercules_beetle.jpg",
    "assets/quizipedia/media-animals-goliath_beetle.jpg",
    "assets/quizipedia/media-animals-stag_beetle.jpg",
    "assets/quizipedia/media-animals-titan_beetle.jpg",
    "assets/quizipedia/media-animals-sacred_scarab.jpg",
    "assets/quizipedia/media-animals-bombardier_beetle.jpg",
    "assets/quizipedia/media-animals-seven_spot_ladybird.jpg",
    "assets/quizipedia/media-animals-common_glow_worm.jpg",
    "assets/quizipedia/media-animals-western_honey_bee.jpg",
    "assets/quizipedia/media-animals-buff_tailed_bumblebee.jpg",
    "assets/quizipedia/media-animals-asian_giant_hornet.jpg",
    "assets/quizipedia/media-animals-leafcutter_ant.jpg",
    "assets/quizipedia/media-animals-honeypot_ant.jpg",
    "assets/quizipedia/media-animals-bullet_ant.jpg",
    "assets/quizipedia/media-animals-european_mantis.jpg",
    "assets/quizipedia/media-animals-orchid_mantis.jpg",
    "assets/quizipedia/media-animals-giant_stick_insect.jpg",
    "assets/quizipedia/media-animals-emperor_dragonfly.jpg",
    "assets/quizipedia/media-animals-desert_locust.jpg",
    "assets/quizipedia/media-animals-periodical_cicada.jpg",
    "assets/quizipedia/media-animals-giant_weta.jpg",
  ],
  "marine": [
    "assets/quizipedia/media-animals-clownfish.jpg",
    "assets/quizipedia/media-animals-great_white_shark.jpg",
    "assets/quizipedia/media-animals-whale_shark.jpg",
    "assets/quizipedia/media-animals-great_hammerhead.jpg",
    "assets/quizipedia/media-animals-giant_oceanic_manta_ray.jpg",
    "assets/quizipedia/media-animals-atlantic_bluefin_tuna.jpg",
    "assets/quizipedia/media-animals-indo_pacific_sailfish.jpg",
    "assets/quizipedia/media-animals-ocean_sunfish.jpg",
    "assets/quizipedia/media-animals-west_indian_ocean_coelacanth.jpg",
    "assets/quizipedia/media-animals-leafy_seadragon.jpg",
    "assets/quizipedia/media-animals-lined_seahorse.jpg",
    "assets/quizipedia/media-animals-red_lionfish.jpg",
    "assets/quizipedia/media-animals-mandarin_dragonet.jpg",
    "assets/quizipedia/media-animals-japanese_pufferfish.jpg",
    "assets/quizipedia/media-animals-exocoetus_volitans.jpg",
    "assets/quizipedia/media-animals-humpback_anglerfish.jpg",
    "assets/quizipedia/rare-animal-red_handfish.webp",
    "assets/quizipedia/rare-animal-goblin_shark.webp",
    "assets/quizipedia/rare-animal-megamouth.webp",
    "assets/quizipedia/rare-animal-zebra_shark.webp",
    "assets/quizipedia/rare-animal-angelshark.webp",
    "assets/quizipedia/rare-animal-greenland_shark.webp",
    "assets/quizipedia/rare-animal-sandtiger_shark.webp",
    "assets/quizipedia/rare-animal-reef_manta.webp",
  ],
  "freshwater": [
    "assets/quizipedia/media-animals-goldfish.jpg",
    "assets/quizipedia/media-animals-siamese_fighting_fish.jpg",
    "assets/quizipedia/media-animals-koi_carp.jpg",
    "assets/quizipedia/media-animals-telescope_goldfish.jpg",
    "assets/quizipedia/media-animals-oranda_goldfish.jpg",
    "assets/quizipedia/media-animals-flowerhorn_cichlid.jpg",
    "assets/quizipedia/media-animals-guppy_fish.jpg",
    "assets/quizipedia/media-animals-discus_fish.jpg",
    "assets/quizipedia/media-animals-freshwater_angelfish.jpg",
    "assets/quizipedia/media-animals-neon_tetra.jpg",
    "assets/quizipedia/media-animals-zebrafish.jpg",
    "assets/quizipedia/media-animals-green_swordtail.jpg",
    "assets/quizipedia/media-animals-oscar_fish.jpg",
    "assets/quizipedia/media-animals-asian_arowana.jpg",
    "assets/quizipedia/media-animals-electric_eel.jpg",
    "assets/quizipedia/media-animals-red_bellied_piranha.jpg",
    "assets/quizipedia/media-animals-arapaima.jpg",
    "assets/quizipedia/media-animals-baikal_oilfish.jpg",
    "assets/quizipedia/rare-animal-devils_hole_pupfish.webp",
    "assets/quizipedia/rare-animal-giant_freshwater_stingray.webp",
    "assets/quizipedia/rare-animal-lake_sturgeon.webp",
    "assets/quizipedia/rare-animal-american_paddlefish.webp",
    "assets/quizipedia/rare-animal-mekong_giant_catfish.webp",
    "assets/quizipedia/rare-animal-butterfly_splitfin.webp",
    "assets/quizipedia/rare-animal-tequila_splitfin.webp",
  ],
  "conifers": [
    "assets/quizipedia/rare-plant-wollemia.webp",
    "assets/quizipedia/rare-plant-metasequoia.webp",
    "assets/quizipedia/rare-plant-giant-sequoia.webp",
    "assets/quizipedia/rare-plant-kauri.webp",
    "assets/quizipedia/rare-plant-jail-island-pine.webp",
    "assets/quizipedia/rare-plant-firs-of-sicily.webp",
    "assets/quizipedia/rare-plant-abies-numidica.webp",
    "assets/quizipedia/rare-plant-taiwania.webp",
    "assets/quizipedia/rare-plant-aucuba.webp",
    "assets/quizipedia/rare-plant-prumnopitys.webp",
    "assets/quizipedia/rare-plant-glyptostrobus.webp",
    "assets/quizipedia/rare-plant-austrocedrus.webp",
    "assets/quizipedia/rare-plant-monkey-puzzle.webp",
    "assets/quizipedia/rare-plant-cunninghamia-konishii.webp",
    "assets/quizipedia/rare-plant-mexican-yellow-cypress.webp",
    "assets/quizipedia/rare-plant-pinus-torreyana.webp",
    "assets/quizipedia/rare-plant-pinus-maximartinezii.webp",
    "assets/quizipedia/rare-plant-abies-fraseri.webp",
    "assets/quizipedia/rare-plant-abies-guatemalensis.webp",
    "assets/quizipedia/rare-plant-araucaria-bidwillii.webp",
    "assets/quizipedia/rare-plant-araucaria-columnaris.webp",
    "assets/quizipedia/rare-plant-picea-omorika.webp",
    "assets/quizipedia/rare-plant-picea-breweriana.webp",
    "assets/quizipedia/rare-plant-picea-morrisonicola.webp",
    "assets/quizipedia/rare-plant-microbiota.webp",
    "assets/quizipedia/rare-plant-fitzroya.webp",
    "assets/quizipedia/rare-plant-tetraclinis.webp",
    "assets/quizipedia/rare-plant-cupressus-dupreziana.webp",
    "assets/quizipedia/rare-plant-sabina-cedrus.webp",
  ],
  "flowers": [
    "assets/quizipedia/rare-plant-titan-arum.webp",
    "assets/quizipedia/rare-plant-nepenthes-rajah.webp",
    "assets/quizipedia/rare-plant-franklinia.webp",
    "assets/quizipedia/rare-plant-amborella.webp",
    "assets/quizipedia/rare-plant-jellyfish-tree.webp",
    "assets/quizipedia/rare-plant-stenophylla.webp",
    "assets/quizipedia/rare-plant-kokia.webp",
    "assets/quizipedia/rare-plant-hibiscus-clayi.webp",
    "assets/quizipedia/rare-plant-hibiscus-insularis.webp",
    "assets/quizipedia/rare-plant-ghost-orchid.webp",
    "assets/quizipedia/rare-plant-rothschild-slipper.webp",
    "assets/quizipedia/rare-plant-dracula-simia.webp",
    "assets/quizipedia/rare-plant-blue-vanda.webp",
    "assets/quizipedia/rare-plant-lady-slipper-kentucky.webp",
    "assets/quizipedia/rare-plant-st-helena-redwood.webp",
    "assets/quizipedia/rare-plant-magnolia-zenii.webp",
    "assets/quizipedia/rare-plant-magnolia-wilsonii.webp",
    "assets/quizipedia/rare-plant-saraca-asoca.webp",
    "assets/quizipedia/rare-plant-lotus-berthelotii.webp",
    "assets/quizipedia/rare-plant-isoplexis.webp",
    "assets/quizipedia/rare-plant-cypripedium-calceolus.webp",
    "assets/quizipedia/rare-plant-cypripedium-macranthos.webp",
    "assets/quizipedia/rare-plant-cattleya-trianae.webp",
    "assets/quizipedia/rare-plant-eucalyptus-morrisbyi.webp",
    "assets/quizipedia/rare-plant-eucalyptus-caesia.webp",
    "assets/quizipedia/rare-plant-banksia-brownii.webp",
  ],

  "branding": [
    "assets/quizipedia/media-brands-apple.png",
    "assets/quizipedia/media-brands-audi.png",
    "assets/quizipedia/media-brands-bmw.png",
    "assets/quizipedia/media-brands-converse.png",
    "assets/quizipedia/media-brands-electronic-arts.png",
    "assets/quizipedia/media-brands-gucci.png",
    "assets/quizipedia/media-brands-adidas.png",
    "assets/quizipedia/media-brands-mcdonalds.png",
    "assets/quizipedia/media-brands-mercedes-benz.png",
    "assets/quizipedia/media-brands-nike.png",
    "assets/quizipedia/media-brands-pepsi.png",
    "assets/quizipedia/media-brands-playstation.png",
    "assets/quizipedia/media-brands-spotify.png",
    "assets/quizipedia/media-brands-ubisoft.png",
    "assets/quizipedia/media-brands-volkswagen.png",
    "assets/quizipedia/media-brands-warner-bros.png",
    "assets/quizipedia/media-brands-windows.png",
    "assets/quizipedia/media-brands-youtube.png",
  ],
  "mixes": [
    "assets/quizipedia/drink-mojito.webp",
    "assets/quizipedia/drink-negroni.webp",
    "assets/quizipedia/drink-daiquiri.webp",
    "assets/quizipedia/drink-margarita.webp",
    "assets/quizipedia/drink-moscow-mule.webp",
    "assets/quizipedia/drink-cuba-libre.webp",
    "assets/quizipedia/drink-espresso-martini.webp",
    "assets/quizipedia/drink-pina-colada.webp",
    "assets/quizipedia/drink-aperol-spritz.webp",
    "assets/quizipedia/drink-whiskey-sour.webp",
    "assets/quizipedia/drink-americano.webp",
    "assets/quizipedia/drink-cosmopolitan.webp",
    "assets/quizipedia/drink-manhattan.webp",
    "assets/quizipedia/drink-sidecar.webp",
    "assets/quizipedia/drink-bellini.webp",
    "assets/quizipedia/drink-old-fashioned.webp",
    "assets/quizipedia/drink-dry-martini.webp",
    "assets/quizipedia/drink-french-75.webp",
    "assets/quizipedia/drink-bloody-mary.webp",
    "assets/quizipedia/drink-caipirinha.webp",
    "assets/quizipedia/drink-paloma.webp",
    "assets/quizipedia/drink-black-russian.webp",
    "assets/quizipedia/drink-aviation.webp",
    "assets/quizipedia/drink-boulevardier.webp",
    "assets/quizipedia/drink-alexander.webp",
    "assets/quizipedia/drink-angel-face.webp",
    "assets/quizipedia/drink-bees-knees.webp",
    "assets/quizipedia/drink-bramble.webp",
    "assets/quizipedia/drink-clover-club.webp",
    "assets/quizipedia/drink-corpse-reviver.webp",
    "assets/quizipedia/drink-dark-n-stormy.webp",
    "assets/quizipedia/drink-fernandito.webp",
    "assets/quizipedia/drink-french-martini.webp",
    "assets/quizipedia/drink-garibaldi.webp",
    "assets/quizipedia/drink-gin-basil-smash.webp",
    "assets/quizipedia/drink-gin-fizz.webp",
    "assets/quizipedia/drink-grasshopper.webp",
    "assets/quizipedia/drink-hanky-panky.webp",
    "assets/quizipedia/drink-irish-coffee.webp",
    "assets/quizipedia/drink-john-collins.webp",
    "assets/quizipedia/drink-kir.webp",
    "assets/quizipedia/drink-last-word.webp",
    "assets/quizipedia/drink-lemon-drop-martini.webp",
    "assets/quizipedia/drink-long-island.webp",
    "assets/quizipedia/drink-mai-tai.webp",
    "assets/quizipedia/drink-martinez.webp",
    "assets/quizipedia/drink-mary-pickford.webp",
    "assets/quizipedia/drink-mimosa.webp",
    "assets/quizipedia/drink-mint-julep.webp",
    "assets/quizipedia/drink-naked-famous.webp",
    "assets/quizipedia/drink-old-cuban.webp",
    "assets/quizipedia/drink-paper-plane.webp",
    "assets/quizipedia/drink-penicillin.webp",
    "assets/quizipedia/drink-pisco-sour.webp",
    "assets/quizipedia/drink-sazerac.webp",
    "assets/quizipedia/drink-sea-breeze.webp",
    "assets/quizipedia/drink-singapore-sling.webp",
    "assets/quizipedia/drink-stinger.webp",
    "assets/quizipedia/drink-tequila-sunrise.webp",
    "assets/quizipedia/drink-vesper.webp",
    "assets/quizipedia/drink-white-lady.webp",
  ],
  "beverages": [
    "assets/quizipedia/art-drink-lemonade.webp",
    "assets/quizipedia/art-drink-cold-brew.webp",
    "assets/quizipedia/art-drink-matcha.webp",
    "assets/quizipedia/art-drink-masala-chai.webp",
    "assets/quizipedia/art-drink-hot-chocolate.webp",
    "assets/quizipedia/art-drink-hibiscus.webp",
    "assets/quizipedia/art-drink-ginger-tea.webp",
    "assets/quizipedia/art-drink-ayran.webp",
    "assets/quizipedia/art-drink-mango-lassi.webp",
    "assets/quizipedia/art-drink-peach-kompot.webp",
    "assets/quizipedia/art-drink-shirley-temple.webp",
    "assets/quizipedia/art-drink-arnold-palmer.webp",
    "assets/quizipedia/art-drink-mulled-wine.webp",
    "assets/quizipedia/art-drink-glogg.webp",
    "assets/quizipedia/art-drink-hot-toddy.webp",
    "assets/quizipedia/art-drink-sangria-red.webp",
    "assets/quizipedia/art-drink-tinto-verano.webp",
    "assets/quizipedia/art-drink-kalimotxo.webp",
    "assets/quizipedia/art-drink-rebujito.webp",
    "assets/quizipedia/art-drink-ponche-navideno.webp",
    "assets/quizipedia/art-drink-hot-buttered-rum.webp",
    "assets/quizipedia/art-drink-black-velvet.webp",
    "assets/quizipedia/art-drink-michelada.webp",
    "assets/quizipedia/art-drink-horchata.webp",
    "assets/quizipedia/art-drink-mugicha.webp",
    "assets/quizipedia/art-drink-moroccan-tea.webp",
    "assets/quizipedia/art-drink-teh-tarik.webp",
    "assets/quizipedia/art-drink-thai-iced-tea.webp",
    "assets/quizipedia/art-drink-cafe-de-olla.webp",
    "assets/quizipedia/art-drink-salep.webp",
    "assets/quizipedia/art-drink-mate.webp",
    "assets/quizipedia/art-drink-terere.webp",
    "assets/quizipedia/art-drink-mazagran.webp",
    "assets/quizipedia/art-drink-cafe-bombon.webp",
    "assets/quizipedia/art-drink-spritzer.webp",
    "assets/quizipedia/art-drink-kir-royal.webp",
    "assets/quizipedia/art-drink-pimms-cup.webp",
    "assets/quizipedia/art-drink-hugo-spritz.webp",
    "assets/quizipedia/art-drink-limoncello-spritz.webp",
    "assets/quizipedia/art-drink-pharisaer.webp",
    "assets/quizipedia/art-drink-rudesheimer-kaffee.webp",
    "assets/quizipedia/art-drink-carajillo.webp",
    "assets/quizipedia/art-drink-bombardino.webp",
    "assets/quizipedia/art-drink-snowball.webp",
    "assets/quizipedia/art-drink-eggnog-bourbon.webp",
    "assets/quizipedia/art-drink-mulled-white-wine.webp",
    "assets/quizipedia/art-drink-snakebite.webp",
    "assets/quizipedia/art-drink-monaco-beer.webp",
    "assets/quizipedia/art-drink-submarino.webp",
    "assets/quizipedia/art-drink-boilermaker.webp",
    "assets/quizipedia/art-drink-punch-planter.webp",
    "assets/quizipedia/art-drink-gin-and-tonic.webp",
    "assets/quizipedia/art-drink-vodka-tonic.webp",
    "assets/quizipedia/art-drink-manga-soju.webp",
    "assets/quizipedia/art-drink-sake-bomb.webp",
    "assets/quizipedia/art-drink-sherry-cobbler.webp",
    "assets/quizipedia/art-drink-screwdriver.webp",
    "assets/quizipedia/art-drink-greyhound.webp",
    "assets/quizipedia/art-drink-salty-dog.webp",
    "assets/quizipedia/art-drink-harvey-wallbanger.webp",
    "assets/quizipedia/art-drink-white-russian.webp",
    "assets/quizipedia/art-drink-godfather.webp",
    "assets/quizipedia/art-drink-rusty-nail.webp",
    "assets/quizipedia/art-drink-blue-lagoon.webp",
    "assets/quizipedia/art-drink-cape-codder.webp",
    "assets/quizipedia/art-drink-apple-martini.webp",
    "assets/quizipedia/art-drink-strawberry-daiquiri.webp",
    "assets/quizipedia/art-drink-brandy-crusta.webp",
    "assets/quizipedia/art-drink-porto-flip.webp",
  ],
};

class VarietyPractice extends ConsumerStatefulWidget {
  const VarietyPractice({
    super.key,
    required this.kind,
    required this.play,
    this.initialQuery = '',
  });
  final String kind, initialQuery;
  final bool play;
  @override
  ConsumerState<VarietyPractice> createState() => _VarietyPracticeState();
}

class _VarietyPracticeState extends ConsumerState<VarietyPractice> {
  late final items = _visualSets[widget.kind]!;
  late final order = List.generate(items.length, (i) => i)..shuffle();
  final scroll = ScrollController();
  int step = 0, score = 0;
  int? answer;
  late List<int> choices;
  int get limit => min(20, items.length);
  String get keyPath => '/varieties/${widget.kind}';
  void prepare() {
    final other = List.generate(
      items.length,
      (i) => i,
    ).where((v) => v != order[step]).toList()..shuffle();
    choices = [order[step], ...other.take(5)]..shuffle();
  }

  @override
  void initState() {
    super.initState();
    prepare();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(_quizVisits.notifier).open({keyPath});
    });
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void reset() {
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      order.shuffle();
      step = score = 0;
      answer = null;

      prepare();
    });
  }

  @override
  Widget build(BuildContext context) {
    final item = _varietyItems.firstWhere((i) => i.slug == widget.kind);
    if (!widget.play) {
      return _VarietyReader(item: item, initialQuery: widget.initialQuery);
    }
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    String label(int i) => ru ? items[i].$1 : items[i].$2;
    Widget picture(int i, double size) => ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: widget.kind == "branding" ? Colors.white : Colors.transparent,
        child: widget.kind == 'branding'
            ? SizedBox.square(
                dimension: size,
                child: QuizEmblem(_visualImages[widget.kind]![i]),
              )
            : (_visualImages[widget.kind]?[i].contains('.bin#') ?? false)
            ? SizedBox.square(
                dimension: size,
                child: _PackedPhoto(_visualImages[widget.kind]![i]),
              )
            : Image.asset(
                _visualImages[widget.kind]?[i] ??
                    'assets/quizipedia/variety-${widget.kind}-${(i + 1).toString().padLeft(2, '0')}.webp',
                width: size,
                height: size,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
      ),
    );
    final done = step == limit;
    final current = done ? 0 : order[step];
    final clue =
        ru &&
        const {
          'apples',
          'mixes',
          'beverages',
          'drinks',
          'spirits',
          'beer',
          'wine',
          'grapes',
          'pilaf',
          'delicacies',
          'whisky',
          'burgers',
          'cider',
          'ham',
          'sausage',
          'cured',
          'sauces',
          'extra',
          'steaks',
          'shawarma',
          'pizza',
          'pastadishes',
          'beef',
          'pork',
          'peppers',
          'branding',
        }.contains(widget.kind);
    final images =
        (widget.kind == 'branding' ||
        (widget.kind == 'spirits' && !ru) ||
        (!clue && step.isOdd));

    final t = Theme.of(context);
    final scheme = t.colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/varieties/${item.slug}');
            }
          },
        ),
        title: Text(item.label(ru)),
        actions: const [_VarietyFeedback()],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, b) {
            final wide = b.maxWidth >= 660 && b.maxWidth > b.maxHeight;
            final size = min(266.0, min(b.maxWidth * .66, b.maxHeight * .36));
            final photo = Center(
              child: Card(
                elevation: 0,
                color: scheme.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: picture(
                    current,
                    wide ? min(350.0, b.maxHeight * .79) : size,
                  ),
                ),
              ),
            );
            final content = ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 66),
              children: [
                if (done) ...[
                  Text(
                    ru ? 'Результат' : 'Result',
                    style: t.textTheme.headlineMedium,
                  ),
                  Text('$score / $step', style: t.textTheme.displaySmall),
                  FilledButton(
                    onPressed: reset,
                    child: Text(ru ? 'Ещё раз' : 'Again'),
                  ),
                ] else ...[
                  LinearProgressIndicator(value: (step + 1) / limit),
                  const SizedBox(height: 6),
                  Text('${step + 1} / $limit', textAlign: TextAlign.center),
                  if (!wide && !images && !clue) photo,
                  const SizedBox(height: 8),
                  ...[
                    Text(
                      clue
                          ? items[current].$3
                          : images
                          ? (ru
                                ? 'Где «${label(current)}»?'
                                : 'Find ${label(current)}')
                          : (ru
                                ? 'Как это называется?'
                                : 'What is this called?'),
                      textAlign: TextAlign.center,
                      style: t.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      alignment: WrapAlignment.center,
                      runSpacing: 8,
                      spacing: 8,
                      children: [
                        for (final choice in choices)
                          SizedBox(
                            width: images
                                ? min(166.0, (min(600.0, b.maxWidth) - 44) / 2)
                                : double.infinity,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: scheme.primaryContainer,
                                foregroundColor: scheme.onPrimaryContainer,
                                padding: EdgeInsets.all(images ? 5 : 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                side:
                                    answer != null &&
                                        (choice == current || choice == answer)
                                    ? BorderSide(
                                        color: choice == current
                                            ? Colors.green
                                            : Colors.red,
                                        width: 3,
                                      )
                                    : null,
                              ),
                              onPressed: answer != null
                                  ? null
                                  : () {
                                      setState(() {
                                        answer = choice;
                                        if (choice == current) score++;
                                      });
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                            if (mounted &&
                                                scroll.hasClients &&
                                                answer != null) {
                                              scroll.animateTo(
                                                scroll.position.maxScrollExtent,
                                                duration: const Duration(
                                                  milliseconds: 220,
                                                ),
                                                curve: Curves.easeOut,
                                              );
                                            }
                                          });
                                      if (step == limit - 1) {
                                        ref.read(_quizVisits.notifier).open({
                                          keyPath,
                                        }, result: '$score/$limit');
                                      }
                                    },
                              child: images
                                  ? picture(choice, 156)
                                  : Text(
                                      label(choice),
                                      style: t.textTheme.titleMedium,
                                      textAlign: TextAlign.center,
                                    ),
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (answer != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      (answer == current
                              ? (ru ? 'Верно! ' : 'Correct! ')
                              : (ru ? 'Ответ: ' : 'Answer: ')) +
                          label(current),
                      style: t.textTheme.titleMedium,
                    ),
                    if (clue && !images) photo,
                    if (ru && !clue)
                      Text(items[current].$3, style: t.textTheme.bodyLarge),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              scroll.jumpTo(0);
                              setState(() {
                                step++;
                                answer = null;
                                if (step < limit) prepare();
                              });
                            },
                            child: Text(
                              step == limit - 1
                                  ? (ru ? 'Итог' : 'Results')
                                  : (ru ? 'Дальше' : 'Next'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ],
            );
            return wide && !images && !clue && !done
                ? Row(
                    children: [
                      Expanded(child: photo),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 560),
                            child: content,
                          ),
                        ),
                      ),
                    ],
                  )
                : Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: images ? 400 : 600),
                      child: content,
                    ),
                  );
          },
        ),
      ),
    );
  }
}
