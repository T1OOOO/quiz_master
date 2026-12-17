part of 'main.dart';

String? _recognitionHint(PictureEntry entry, bool ru) {
  final hint = _identifiers[entry.asset];
  return ru ? hint?.$1 : hint?.$2;
}

const _identifiers = <String, (String, String)>{
  "assets/quizipedia/var-pack-18.bin#1536142,73554": (
    "Ломкий скол и кристаллы",
    "Grainy fracture and crystals",
  ),
  "assets/quizipedia/var-pack-25.bin#909760,13368": (
    "Большой круг с белой коркой",
    "Large white-rind wheel",
  ),
  "assets/quizipedia/var-pack-25.bin#923128,25594": (
    "Маленькая круглая головка",
    "Small white-rind wheel",
  ),
  "assets/quizipedia/var-pack-18.bin#1651082,31372": (
    "Сине-зелёные жилки, мягкий срез",
    "Soft paste with blue-green veins",
  ),
  "assets/quizipedia/var-pack-18.bin#1682454,9804": (
    "Овечье молоко, синие полости",
    "Sheep’s milk and blue pockets",
  ),
  "assets/quizipedia/var-pack-18.bin#1692258,38328": (
    "Плотный срез без крупных глазков",
    "Firm, close texture",
  ),
  "assets/quizipedia/var-pack-25.bin#948722,13644": (
    "Шар, часто в красном воске",
    "Ball, often in red wax",
  ),
  "assets/quizipedia/var-pack-19.bin#0,12146": (
    "Гладкий срез, округлые глазки",
    "Smooth paste, rounded eyes",
  ),
  "assets/quizipedia/var-pack-19.bin#12146,27710": (
    "Плотная мякоть, буроватая корка",
    "Dense paste and brown rind",
  ),
  "assets/quizipedia/var-pack-25.bin#992792,15662": (
    "Упругий белый шар в рассоле",
    "Springy white ball in brine",
  ),
  "assets/quizipedia/var-pack-25.bin#1008454,17370": (
    "Тонкий мешочек со сливками",
    "Pouch with a creamy centre",
  ),
  "assets/quizipedia/var-pack-25.bin#1025824,28050": (
    "Рыхлые хлопья из сыворотки",
    "Loose whey curds",
  ),
  "assets/quizipedia/var-pack-19.bin#151854,13072": (
    "Итальянский сыр с плато Венето",
    "From the Asiago plateau",
  ),
  "assets/quizipedia/var-pack-19.bin#164926,29258": (
    "Ломкие белые пласты в рассоле",
    "Crumbly white slabs in brine",
  ),
  "assets/quizipedia/var-pack-25.bin#1070362,27840": (
    "Держит форму на гриле",
    "Keeps its shape on the grill",
  ),
  "assets/quizipedia/var-pack-25.bin#1098202,17094": (
    "Прессованные кубики в карри",
    "Pressed cubes in curry",
  ),
  "assets/quizipedia/var-pack-19.bin#338378,99790": (
    "Плетёный узор на корке",
    "Basket pattern on the rind",
  ),
  "assets/quizipedia/var-pack-19.bin#438168,33916": (
    "Солёный овечий сыр для тёрки",
    "Salty sheep’s cheese for grating",
  ),
  "assets/quizipedia/var-pack-19.bin#472084,23472": (
    "Синие жилки под грубой коркой",
    "Blue veins and a rough rind",
  ),
  "assets/quizipedia/var-pack-19.bin#495556,36198": (
    "Оранжевый цвет от аннато",
    "Annatto-orange paste",
  ),
  "assets/quizipedia/var-pack-19.bin#531754,12128": (
    "Светлый крошащийся срез",
    "Pale crumbly paste",
  ),
  "assets/quizipedia/var-pack-25.bin#962366,30426": (
    "Рябая корка, оранжевая мякоть",
    "Pitted rind, orange centre",
  ),
  "assets/quizipedia/var-pack-19.bin#585932,17824": (
    "Мягкий диск из Савойи",
    "Soft disc from Savoy",
  ),
  "assets/quizipedia/var-pack-19.bin#603756,19748": (
    "Выдержанный круг из Юры",
    "Aged wheel from the Jura",
  ),
  "assets/quizipedia/var-pack-19.bin#623504,36326": (
    "Квадрат с розовой коркой",
    "Square with a pink rind",
  ),
  "assets/quizipedia/var-pack-25.bin#1148728,22306": (
    "Тонкая стружка в виде розеток",
    "Scraped into fine rosettes",
  ),
  "assets/quizipedia/var-pack-25.bin#1115296,33432": (
    "Сухая крошка на мексиканских блюдах",
    "Crumbled over Mexican dishes",
  ),
  "assets/quizipedia/var-pack-25.bin#1053874,16488": (
    "Клубок длинных сырных лент",
    "Ball of long cheese ribbons",
  ),
  "assets/quizipedia/var-pack-19.bin#798722,17766": (
    "Эластичный сыр из долины Аоста",
    "Supple cheese from Aosta",
  ),
  "assets/quizipedia/var-pack-19.bin#816488,43304": (
    "Резкий запах, мытая корка",
    "Pungent washed rind",
  ),
  "assets/quizipedia/var-pack-19.bin#859792,44956": (
    "Плотный белый брусок в рассоле",
    "Firm white block in brine",
  ),
  "assets/quizipedia/var-pack-19.bin#904748,10324": (
    "Слои тянутся при нагреве",
    "Layers stretch when warm",
  ),
  "assets/quizipedia/var-pack-19.bin#915072,43842": (
    "Следы корзины на белой головке",
    "Basket marks on white curd",
  ),
  "assets/quizipedia/var-pack-19.bin#958914,31304": (
    "Карамельный цвет уваренной сыворотки",
    "Brown reduced whey",
  ),
  "assets/quizipedia/var-pack-19.bin#990218,33704": (
    "Датский сыр с голубой плесенью",
    "Danish blue cheese",
  ),
  "assets/quizipedia/var-pack-19.bin#1023922,43148": (
    "Груша с перетяжкой у горлышка",
    "Pear shape with a tied neck",
  ),
  "assets/quizipedia/variety-drinks-01.webp": (
    "Зерно и выдержка в бочке",
    "Grain and barrel ageing",
  ),
  "assets/quizipedia/variety-drinks-02.webp": (
    "Виноградный дистиллят из Франции",
    "French grape distillate",
  ),
  "assets/quizipedia/variety-drinks-03.webp": (
    "Нейтральный спирт и вода",
    "Neutral spirit and water",
  ),
  "assets/quizipedia/variety-drinks-04.webp": (
    "Ягоды можжевельника",
    "Juniper berries",
  ),
  "assets/quizipedia/variety-drinks-05.webp": (
    "Голубая агава из Мексики",
    "Mexican blue agave",
  ),
  "assets/quizipedia/variety-drinks-06.webp": (
    "Сахарный тростник или меласса",
    "Sugar cane or molasses",
  ),
  "assets/quizipedia/variety-drinks-07.webp": (
    "Рис и плесневая культура кодзи",
    "Rice and koji",
  ),
  "assets/quizipedia/variety-drinks-08.webp": (
    "Полынь и анис",
    "Wormwood and anise",
  ),
  "assets/quizipedia/variety-drinks-09.webp": (
    "Светлый солод, низовое брожение",
    "Pale malt, bottom fermentation",
  ),
  "assets/quizipedia/variety-drinks-11.webp": (
    "Сброженный яблочный сок",
    "Fermented apple juice",
  ),
  "assets/quizipedia/variety-drinks-12.webp": (
    "Брожение мёда с водой",
    "Fermented honey and water",
  ),
  "assets/quizipedia/variety-drinks-13.webp": (
    "Сок бродит с тёмной кожицей",
    "Fermented on dark grape skins",
  ),
  "assets/quizipedia/variety-drinks-14.webp": (
    "Сусло обычно отделяют от кожицы",
    "Juice usually separated from skins",
  ),
  "assets/quizipedia/variety-drinks-15.webp": (
    "Углекислый газ образует пузырьки",
    "Bubbles of carbon dioxide",
  ),
  "assets/quizipedia/food-kind-q2679937.webp": (
    "Ушки с мясом, концы соединены",
    "Meat-filled ears with joined tips",
  ),
  "assets/quizipedia/food-kind-q697800.webp": (
    "Польский полумесяц с защипом",
    "Polish crescent with a crimp",
  ),
  "assets/quizipedia/food-kind-q13147213.webp": (
    "Полумесяц с начинкой, часто ягодной",
    "Half-moon, often filled with fruit",
  ),
  "assets/quizipedia/food-kind-q971820.webp": (
    "Складки, хвостик и бульон",
    "Pleats, top knot and broth",
  ),
  "assets/quizipedia/food-kind-q134092.webp": (
    "Тибетские мешочки или полумесяцы",
    "Tibetan pouches or crescents",
  ),
  "assets/quizipedia/food-kind-q640769.webp": (
    "Китайский полумесяц со складками",
    "Pleated Chinese crescent",
  ),
  "assets/quizipedia/food-kind-q553905.webp": (
    "Тонкое тесто со свободными краями",
    "Thin wrapper with loose edges",
  ),
  "assets/quizipedia/food-kind-q2901547.webp": (
    "Открытая сверху корзинка",
    "Open-topped basket",
  ),
  "assets/quizipedia/food-kind-q702662.webp": (
    "Тонкая оболочка с бульоном",
    "Thin skin with soup inside",
  ),
  "assets/quizipedia/food-kind-q1703243.webp": (
    "Конвертики в курином бульоне",
    "Parcels in chicken broth",
  ),
  "assets/quizipedia/food-kind-q20057.webp": (
    "Маленькое кольцо из пасты",
    "Small ring of pasta",
  ),
  "assets/quizipedia/food-kind-q20053.webp": (
    "Два слоя пасты с плоским швом",
    "Two pasta sheets, flat seam",
  ),
  "assets/quizipedia/food-kind-q284983.webp": (
    "Корейская начинка, часто с кимчи",
    "Korean filling, often kimchi",
  ),
  "assets/quizipedia/food-kind-q519753.webp": (
    "Круглое отверстие сверху",
    "Round opening at the top",
  ),
  "assets/quizipedia/food-kind-q4822752.webp": (
    "Зелень внутри, мясной соус сверху",
    "Greens inside, meat sauce on top",
  ),
  "assets/quizipedia/quiz-dumplings-25215140.webp": (
    "Тирольский полумесяц с ржаной мукой",
    "Tyrolean rye crescent",
  ),
  "assets/quizipedia/quiz-dumplings-72573693.webp": (
    "Шар из картофельного теста",
    "Ball of potato dough",
  ),
  "assets/quizipedia/quiz-dumplings-11752888.webp": (
    "Плоский жареный полумесяц",
    "Flat fried crescent",
  ),
  "assets/quizipedia/quiz-dumplings-55058194.webp": (
    "Польские картофельные шарики",
    "Polish potato balls",
  ),
  "assets/quizipedia/quiz-dumplings-1863849.webp": (
    "Удлинённая форма дирижабля",
    "Elongated airship shape",
  ),
  "assets/quizipedia/quiz-dumplings-1964100.webp": (
    "Пышная вьетнамская булочка на пару",
    "Fluffy Vietnamese steamed bun",
  ),
  "assets/quizipedia/quiz-dumplings-60068156.webp": (
    "На срезе видны кусочки хлеба",
    "Bread pieces in the cut surface",
  ),
  "assets/quizipedia/quiz-dumplings-1134713.webp": (
    "Шведские шарики со свининой",
    "Swedish pork-filled dumplings",
  ),
  "assets/quizipedia/quiz-dumplings-18417212.webp": (
    "Рисовое тесто с кокосом",
    "Rice dough with coconut",
  ),
  "assets/quizipedia/quiz-dumplings-2155490.webp": (
    "Север Швеции, сырой картофель",
    "Northern Sweden, raw potato",
  ),
  "assets/quizipedia/quiz-dumplings-23813511.webp": (
    "Ребристый конус с острым верхом",
    "Fluted cone with a pointed tip",
  ),
  "assets/quizipedia/quiz-dumplings-47775306.webp": (
    "Креветка под прозрачным тестом",
    "Shrimp under clear skin",
  ),
  "assets/quizipedia/quiz-dumplings-32594464.webp": (
    "Целый абрикос под слоем крошки",
    "Whole apricot and crumbs",
  ),
  "assets/quizipedia/quiz-dumplings-73820454.webp": (
    "Рисовая пирамидка в листьях",
    "Rice pyramid in leaves",
  ),
  "assets/quizipedia/quiz-dumplings-16746791.webp": (
    "Круглая ямка в центре",
    "Round dent in the centre",
  ),
  "assets/quizipedia/quiz-dumplings-4229546.webp": (
    "Сливовая начинка и мак",
    "Plum filling and poppy seeds",
  ),
  "assets/quizipedia/quiz-dumplings-12580094.webp": (
    "Норвежские картофельные клёцки",
    "Norwegian potato dumplings",
  ),
  "assets/quizipedia/quiz-dumplings-46839842.webp": (
    "Прозрачная оболочка из тапиоки",
    "Translucent tapioca skin",
  ),
  "assets/quizipedia/quiz-dumplings-16606395.webp": (
    "Сладкая начинка, витой край",
    "Sweet filling and twisted edge",
  ),
  "assets/quizipedia/quiz-dumplings-3685429.webp": (
    "Рисовые шарики в сладком отваре",
    "Rice balls in sweet broth",
  ),
  "assets/quizipedia/quiz-dumplings-4669537.webp": (
    "Косые кусочки в форме копытец",
    "Slanted hoof-shaped pieces",
  ),
  "assets/quizipedia/quiz-dumplings-2827095.webp": (
    "Крупные свёртки на пару",
    "Large steamed parcels",
  ),
  "assets/quizipedia/art-drink-lemonade.webp": (
    "Лимонный сок, вода и сахар",
    "Lemon juice, water and sugar",
  ),
  "assets/quizipedia/art-drink-cold-brew.webp": (
    "Кофе настаивают без нагрева",
    "Coffee steeped without heat",
  ),
  "assets/quizipedia/art-drink-matcha.webp": (
    "Жидкий зелёный чай с мелкой пеной",
    "Thin whisked green tea",
  ),
  "assets/quizipedia/art-drink-masala-chai.webp": (
    "Чёрный чай с молоком и пряностями",
    "Spiced black tea with milk",
  ),
  "assets/quizipedia/art-drink-hot-chocolate.webp": (
    "Густой напиток из шоколада",
    "Rich melted chocolate drink",
  ),
  "assets/quizipedia/art-drink-hibiscus.webp": (
    "Рубиновый настой гибискуса",
    "Ruby hibiscus infusion",
  ),
  "assets/quizipedia/art-drink-ginger-tea.webp": (
    "Ломтики пряного корня",
    "Slices of spicy root",
  ),
  "assets/quizipedia/art-drink-ayran.webp": (
    "Кисломолочная основа, соль и вода",
    "Yogurt, salt and water",
  ),
  "assets/quizipedia/art-drink-shirley-temple.webp": (
    "Имбирный эль и гренадин",
    "Ginger ale and grenadine",
  ),
  "assets/quizipedia/art-drink-arnold-palmer.webp": (
    "Холодный чай пополам с лимонадом",
    "Iced tea and lemonade",
  ),
  "assets/quizipedia/art-drink-mulled-wine.webp": (
    "Подогретое вино со специями",
    "Heated wine with spices",
  ),
  "assets/quizipedia/art-drink-glogg.webp": (
    "Изюм и очищенный миндаль",
    "Raisins and blanched almonds",
  ),
  "assets/quizipedia/art-drink-hot-toddy.webp": (
    "Виски, горячая вода, лимон и мёд",
    "Whisky, hot water, lemon and honey",
  ),
  "assets/quizipedia/art-drink-sangria-red.webp": (
    "Кусочки фруктов в вине",
    "Fruit pieces in wine",
  ),
  "assets/quizipedia/art-drink-tinto-verano.webp": (
    "Красное вино с лимонной газировкой",
    "Red wine with lemon soda",
  ),
  "assets/quizipedia/art-drink-kalimotxo.webp": (
    "Красное вино с колой",
    "Red wine with cola",
  ),
  "assets/quizipedia/art-drink-rebujito.webp": (
    "Сухой херес с лимонной газировкой",
    "Dry sherry with lemon soda",
  ),
  "assets/quizipedia/art-drink-hot-buttered-rum.webp": (
    "Плавающий кусочек масла и специи",
    "Floating butter and spices",
  ),
  "assets/quizipedia/art-drink-black-velvet.webp": (
    "Стаут и игристое вино",
    "Stout and sparkling wine",
  ),
  "assets/quizipedia/art-drink-michelada.webp": (
    "Пиво, лайм и острые приправы",
    "Beer, lime and hot seasoning",
  ),
  "assets/quizipedia/art-drink-horchata.webp": (
    "Рисовая основа с корицей",
    "Rice drink with cinnamon",
  ),
  "assets/quizipedia/art-drink-mugicha.webp": (
    "Настой обжаренного ячменя",
    "Roasted barley infusion",
  ),
  "assets/quizipedia/art-drink-moroccan-tea.webp": (
    "Зелёный чай, свежая мята и сахар",
    "Green tea, mint and sugar",
  ),
  "assets/quizipedia/art-drink-teh-tarik.webp": (
    "Чай с молоком вспенивают переливанием",
    "Pulled milk tea with froth",
  ),
  "assets/quizipedia/art-drink-thai-iced-tea.webp": (
    "Оранжевый чай, молоко и лёд",
    "Orange tea, milk and ice",
  ),
  "assets/quizipedia/art-drink-cafe-de-olla.webp": (
    "Кофе с корицей из глиняного горшка",
    "Cinnamon coffee from a clay pot",
  ),
  "assets/quizipedia/art-drink-salep.webp": (
    "Густое молоко с мукой из клубней орхидей",
    "Milk thickened with orchid tubers",
  ),
  "assets/quizipedia/art-drink-mate.webp": (
    "Горячая вода и трубочка с фильтром",
    "Hot infusion with a filter straw",
  ),
  "assets/quizipedia/art-drink-terere.webp": (
    "Ледяная вода и листья падуба",
    "Iced yerba infusion",
  ),
  "assets/quizipedia/art-drink-mazagran.webp": (
    "Холодный кофе, часто с лимоном",
    "Cold coffee, often with lemon",
  ),
  "assets/quizipedia/art-drink-cafe-bombon.webp": (
    "Сгущённое молоко под эспрессо",
    "Condensed milk under espresso",
  ),
  "assets/quizipedia/art-drink-spritzer.webp": (
    "Вино с газированной водой",
    "Wine and sparkling water",
  ),
  "assets/quizipedia/art-drink-kir-royal.webp": (
    "Игристое и черносмородиновый ликёр",
    "Sparkling wine and cassis",
  ),
  "assets/quizipedia/art-drink-pimms-cup.webp": (
    "Фрукты, огурец и пряный ликёр",
    "Fruit, cucumber and spiced liqueur",
  ),
  "assets/quizipedia/art-drink-hugo-spritz.webp": (
    "Бузина, мята и просекко",
    "Elderflower, mint and prosecco",
  ),
  "assets/quizipedia/art-drink-pharisaer.webp": (
    "Кофе с ромом под сливками",
    "Coffee and rum under cream",
  ),
  "assets/quizipedia/art-drink-rudesheimer-kaffee.webp": (
    "Бренди поджигают перед добавлением кофе",
    "Brandy flambéed before coffee",
  ),
  "assets/quizipedia/art-drink-bombardino.webp": (
    "Тёплый яичный ликёр со сливками",
    "Warm egg liqueur with cream",
  ),
  "assets/quizipedia/art-drink-snowball.webp": (
    "Адвокат с лимонной газировкой",
    "Advocaat with fizzy lemonade",
  ),
  "assets/quizipedia/art-drink-snakebite.webp": (
    "Лагер пополам с сидром",
    "Equal parts lager and cider",
  ),
  "assets/quizipedia/art-drink-monaco-beer.webp": (
    "Пиво, лимонад и гренадин",
    "Beer, lemonade and grenadine",
  ),
  "assets/quizipedia/art-drink-submarino.webp": (
    "Рюмка внутри пивной кружки",
    "Shot glass inside a beer mug",
  ),
  "assets/quizipedia/art-drink-boilermaker.webp": (
    "Пиво в паре с порцией виски",
    "Beer paired with whisky",
  ),
  "assets/quizipedia/art-drink-punch-planter.webp": (
    "Ром, цитрусовый сок и сладкий сироп",
    "Rum, citrus juice and syrup",
  ),
  "assets/quizipedia/art-drink-gin-and-tonic.webp": (
    "Можжевеловый спирт и хинин",
    "Juniper spirit and quinine",
  ),
  "assets/quizipedia/art-drink-manga-soju.webp": (
    "Корейское соджу и пиво",
    "Korean soju and beer",
  ),
  "assets/quizipedia/art-drink-sake-bomb.webp": (
    "Японское рисовое вино и пиво",
    "Japanese rice wine and beer",
  ),
  "assets/quizipedia/art-drink-sherry-cobbler.webp": (
    "Херес, цитрусы и дроблёный лёд",
    "Sherry, citrus and crushed ice",
  ),
  "assets/quizipedia/art-drink-screwdriver.webp": (
    "Водка и апельсиновый сок",
    "Vodka and orange juice",
  ),
  "assets/quizipedia/art-drink-greyhound.webp": (
    "Грейпфрутовый сок без солёной кромки",
    "Grapefruit juice, no salt rim",
  ),
  "assets/quizipedia/art-drink-salty-dog.webp": (
    "Грейпфрутовый сок и соль на ободке",
    "Grapefruit juice and salt rim",
  ),
  "assets/quizipedia/art-drink-harvey-wallbanger.webp": (
    "Апельсиновый сок и ликёр Galliano",
    "Orange juice and Galliano",
  ),
  "assets/quizipedia/art-drink-white-russian.webp": (
    "Водка, кофейный ликёр и сливки",
    "Vodka, coffee liqueur and cream",
  ),
  "assets/quizipedia/art-drink-godfather.webp": (
    "Виски с миндальным амаретто",
    "Whisky with amaretto",
  ),
  "assets/quizipedia/art-drink-rusty-nail.webp": (
    "Скотч и медовый ликёр Drambuie",
    "Scotch and Drambuie",
  ),
  "assets/quizipedia/art-drink-blue-lagoon.webp": (
    "Голубой кюрасао и лимонад",
    "Blue curaçao and lemonade",
  ),
  "assets/quizipedia/art-drink-cape-codder.webp": (
    "Водка с клюквенным соком",
    "Vodka and cranberry juice",
  ),
  "assets/quizipedia/art-drink-apple-martini.webp": (
    "Яблочный ликёр в коктейльном бокале",
    "Apple liqueur in a cocktail glass",
  ),
  "assets/quizipedia/art-drink-brandy-crusta.webp": (
    "Широкая спираль цедры и сахарный край",
    "Wide peel spiral and sugar rim",
  ),
  "assets/quizipedia/art-drink-porto-flip.webp": (
    "Портвейн, бренди и желток",
    "Port, brandy and egg yolk",
  ),
  "assets/quizipedia/variety-burgers-01.webp": (
    "Одна котлета, овощи, без сыра",
    "Single patty and vegetables, no cheese",
  ),
  "assets/quizipedia/variety-burgers-02.webp": (
    "Один ломтик сыра на котлете",
    "A slice of cheese on the patty",
  ),
  "assets/quizipedia/var-pack-25.bin#0,38980": (
    "Три слоя хлеба, две котлеты",
    "Three bread layers, two patties",
  ),
  "assets/quizipedia/var-pack-25.bin#38980,38360": (
    "Широкая котлета, помидор и лук",
    "Wide patty, tomato and onion",
  ),
  "assets/quizipedia/var-pack-25.bin#77340,33508": (
    "Две котлеты, овощи внизу",
    "Two patties, vegetables below",
  ),
  "assets/quizipedia/var-pack-25.bin#110848,38252": (
    "Полоски бекона в двух слоях",
    "Two layers of bacon strips",
  ),
  "assets/quizipedia/var-pack-25.bin#149100,37546": (
    "Две котлеты под огурцами и луком",
    "Two patties, pickles and onion",
  ),
  "assets/quizipedia/var-pack-25.bin#186646,37140": (
    "Котлета между ломтиками сыра",
    "A patty between cheese slices",
  ),
  "assets/quizipedia/var-pack-25.bin#223786,37782": (
    "Помидор и соус с дымком",
    "Tomato and smoky sauce",
  ),
  "assets/quizipedia/var-pack-25.bin#261568,33716": (
    "Кольцо ананаса со следами гриля",
    "Grilled pineapple ring",
  ),
  "assets/quizipedia/var-pack-25.bin#295284,32282": (
    "Сыр вытекает из самой котлеты",
    "Cheese inside the patty",
  ),
  "assets/quizipedia/var-pack-25.bin#327566,35242": (
    "Тонкие нити поджаренного лука",
    "Fine strands of fried onion",
  ),
  "assets/quizipedia/var-pack-25.bin#362808,30696": (
    "Хрустящая котлета с крупой",
    "Crisp patty with cereal filler",
  ),
  "assets/quizipedia/var-pack-25.bin#393504,30286": (
    "Сливочное масло на котлете",
    "Butter melting on the patty",
  ),
  "assets/quizipedia/var-pack-24.bin#1053062,21080": (
    "Мясо и сыр из парового шкафа",
    "Steam-cooked beef and cheese",
  ),
  "assets/quizipedia/var-pack-25.bin#423790,40680": (
    "Кусочки печёного зелёного перца",
    "Chopped roasted green peppers",
  ),
  "assets/quizipedia/var-pack-25.bin#464470,42710": (
    "Тончайшая картофельная соломка",
    "Shoestring potatoes",
  ),
  "assets/quizipedia/var-pack-25.bin#507180,42826": (
    "Розовые складки копчёного мяса",
    "Folded pink cured meat",
  ),
  "assets/quizipedia/var-pack-25.bin#550006,36938": (
    "Зелёные колечки в белом соусе",
    "Green rings in white dressing",
  ),
  "assets/quizipedia/var-pack-25.bin#586944,40464": (
    "Капуста над горячим мясным соусом",
    "Slaw over hot meat chili",
  ),
  "assets/quizipedia/var-pack-25.bin#627408,40446": (
    "Сырная паста с красным перцем",
    "Cheddar spread with red pepper",
  ),
  "assets/quizipedia/var-pack-25.bin#667854,37310": (
    "Хрустящие диски из лапши",
    "Crisp noodle discs",
  ),
  "assets/quizipedia/var-pack-25.bin#705164,36870": (
    "Обжаренные лепёшки из зёрен",
    "Seared discs of pressed grains",
  ),
  "assets/quizipedia/var-pack-25.bin#742034,41760": (
    "Яичница, ананас и свёкла",
    "Fried egg, pineapple and beetroot",
  ),
  "assets/quizipedia/var-pack-25.bin#783794,42170": (
    "Ломтик свинины под яичницей",
    "Pork roll under a fried egg",
  ),
  "assets/quizipedia/var-pack-25.bin#825964,42698": (
    "Ржаные тосты с луком и сыром",
    "Toasted rye, onions and cheese",
  ),
  "assets/quizipedia/var-pack-25.bin#868662,41098": (
    "Картофель фри и капуста внутри",
    "Fries and slaw inside",
  ),
};
