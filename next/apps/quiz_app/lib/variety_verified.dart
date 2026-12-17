part of 'main.dart';

const _verifiedRows = <String, List<(String, String, String, String)>>{
  "burgers": [
    (
      "Биг Мак",
      "Big Mac",
      "Двухъярусный бургер с фирменным соусом, листьями салата и кунжутной булочкой.",
      "assets/quizipedia/var-pack-25.bin#0,38980",
    ),
    (
      "Воппер",
      "Whopper",
      "Большой гриль-бургер с одной крупной котлетой, помидором, салатом и майонезом.",
      "assets/quizipedia/var-pack-25.bin#38980,38360",
    ),
    (
      "Дабл-Дабл (In-N-Out)",
      "Double-Double (In-N-Out)",
      "Две говяжьи котлеты и два ломтика американского сыра с салатом, помидором и фирменной пастой.",
      "assets/quizipedia/var-pack-25.bin#77340,33508",
    ),
    (
      "Бэконатор",
      "Baconator",
      "Две мясные котлеты, шесть полосок бекона и американский сыр в поджаренной булочке.",
      "assets/quizipedia/var-pack-25.bin#110848,38252",
    ),
    (
      "Биг Кинг",
      "Big King",
      "Две говяжьи котлеты, сыр, лук, солёные огурцы и соус King на булочке с кунжутом.",
      "assets/quizipedia/var-pack-25.bin#149100,37546",
    ),
    (
      "Куортер Паундер с сыром",
      "McDonald's Quarter Pounder with Cheese",
      "Крупная четвертьфунтовая говяжья котлета с сыром, луком и солёными огурцами.",
      "assets/quizipedia/var-pack-25.bin#186646,37140",
    ),
    (
      "Биг-эн-Тейсти",
      "Big N' Tasty",
      "Один большой говяжий бургер с сыром, салатом, помидором и соусом на мягкой булочке.",
      "assets/quizipedia/var-pack-25.bin#223786,37782",
    ),
    (
      "Гавайский бургер",
      "Hawaiian burger",
      "Кольцо ананаса с полосками от гриля лежит на котлете. Сладкий сок дополняет солёный соус.",
      "assets/quizipedia/var-pack-25.bin#261568,33716",
    ),
    (
      "Джуси Люси",
      "Jucy Lucy",
      "Миннеаполисская котлета с расплавленным сыром внутри, поэтому при разрезании начинка вытекает из центра.",
      "assets/quizipedia/var-pack-25.bin#295284,32282",
    ),
    (
      "Оклахомский луковый бургер",
      "Oklahoma onion burger",
      "Очень тонкий слой сырого лука жарится прямо под расплющенной котлетой, становясь карамелизированной частью мяса.",
      "assets/quizipedia/var-pack-25.bin#327566,35242",
    ),
    (
      "Слагбургер",
      "Slugburger",
      "В фарш добавляют крупу или крошки, а тонкую котлету жарят до хруста. Родина блюда — штат Миссисипи.",
      "assets/quizipedia/var-pack-25.bin#362808,30696",
    ),
    (
      "Баттербургер Висконсина",
      "Wisconsin butter burger",
      "Котлету готовят с заметным количеством сливочного масла, а булочку также могут подрумянить на масле.",
      "assets/quizipedia/var-pack-25.bin#393504,30286",
    ),
    (
      "Паровой чизбургер из Коннектикута",
      "Steamed cheeseburger",
      "Котлету и сыр готовят на пару в металлическом шкафу, поэтому мясо получается мягким, без гриля и жареной корочки.",
      "assets/quizipedia/var-pack-24.bin#1053062,21080",
    ),
    (
      "Чизбургер с зелёным чили",
      "Green Chile Cheeseburger",
      "Рубленый печёный перец лежит поверх сыра.",
      "assets/quizipedia/var-pack-25.bin#423790,40680",
    ),
    (
      "Фрита кубана",
      "Frita Cubana",
      "Над тонкой пряной котлетой возвышается целый стог тончайшей картофельной соломки.",
      "assets/quizipedia/var-pack-25.bin#464470,42710",
    ),
    (
      "Пастрами-бургер",
      "Pastrami Burger",
      "Между верхней булочкой и котлетой видны розовые складки пастрами с пряной тёмной каймой.",
      "assets/quizipedia/var-pack-25.bin#507180,42826",
    ),
    (
      "Оливковый бургер",
      "Olive Burger",
      "Зелёные оливки режут кольцами или рубят и смешивают с майонезом.",
      "assets/quizipedia/var-pack-25.bin#550006,36938",
    ),
    (
      "Каролинский бургер",
      "Carolina Burger",
      "Под холодной капустной стружкой виден горячий мясной соус чили.",
      "assets/quizipedia/var-pack-25.bin#586944,40464",
    ),
    (
      "Пименто-чизбургер",
      "Pimento Cheeseburger",
      "Над котлетой видны тёртый чеддер и красные кусочки сладкого перца пименто.",
      "assets/quizipedia/var-pack-25.bin#627408,40446",
    ),
    (
      "Рамен-бургер",
      "Ramen Burger",
      "Вместо хлеба котлету держат две круглые лепёшки из лапши.",
      "assets/quizipedia/var-pack-25.bin#667854,37310",
    ),
    (
      "Рисовый бургер MOS",
      "MOS Rice Burger",
      "В обеих половинках видны отдельные зёрна риса и следы обжарки.",
      "assets/quizipedia/var-pack-25.bin#705164,36870",
    ),
    (
      "Австралийский бургер «The Lot»",
      "Aussie Burger with the Lot",
      "Яркая бордовая полоска под ананасом — ломтик консервированной свёклы.",
      "assets/quizipedia/var-pack-25.bin#742034,41760",
    ),
    (
      "Джерси-бургер",
      "Jersey Burger",
      "Розовый круг под яичницей — обжаренный ломтик pork roll.",
      "assets/quizipedia/var-pack-25.bin#783794,42170",
    ),
    (
      "Патти-мелт",
      "Patty Melt",
      "Вместо круглой булочки здесь два плоских ломтика поджаренного хлеба, обычно ржаного.",
      "assets/quizipedia/var-pack-25.bin#825964,42698",
    ),
    (
      "Питтсбургский бургер",
      "Pittsburgh Burger",
      "Картофель фри лежит прямо внутри булочки, рядом с капустным салатом.",
      "assets/quizipedia/var-pack-25.bin#868662,41098",
    ),
  ],
  "sandwiches": [
    (
      "Патти-мелт",
      "Patty melt",
      "Тонкая котлета с плавленым сыром и жареным луком между двумя подрумяненными ломтиками хлеба, а не в булочке.",
      "assets/quizipedia/var-pack-24.bin#1074142,66622",
    ),
    (
      "Слоппи Джо",
      "Sloppy Joe",
      "Обжаренный фарш в густом томатном соусе выкладывают ложкой на разрезанную булочку.",
      "assets/quizipedia/var-pack-24.bin#1140764,45574",
    ),
  ],
  "whisky": [
    (
      "The Balvenie DoubleWood 12",
      "The Balvenie DoubleWood 12",
      "Односолодовый шотландский виски с двойной выдержкой: после традиционной бочки напиток получает финиш в другом типе древесины.",
      "assets/quizipedia/var-pack-18.bin#509720,56432",
    ),
    (
      "Redbreast 12",
      "Redbreast 12",
      "Ирландский pot still виски с сочетанием соложёного и несоложёного ячменя, выдержанный в бочках из-под бурбона и хереса.",
      "assets/quizipedia/var-pack-24.bin#1186338,24674",
    ),
    (
      "Bulleit Bourbon",
      "Bulleit Bourbon",
      "Американский bourbon с высоким содержанием ржи, узнаваемой прямой бутылкой и оранжевой этикеткой.",
      "assets/quizipedia/var-pack-24.bin#1211012,11742",
    ),
    (
      "Old Overholt Straight Rye Whiskey",
      "Old Overholt Straight Rye Whiskey",
      "Прямой американский ржаной виски с историческим брендом, выдержанный в новых обожжённых дубовых бочках.",
      "assets/quizipedia/var-pack-18.bin#651356,26520",
    ),
    (
      "George Dickel No. 8",
      "George Dickel No. 8",
      "Теннессийский виски с мягким профилем после угольной фильтрации, известный номерной этикеткой и характером ванили.",
      "assets/quizipedia/var-pack-18.bin#677876,42430",
    ),
    (
      "Canadian Club",
      "Canadian Club",
      "Канадский купажированный whisky с мягким зерновым характером и историей бренда, связанной с Виндзором в Онтарио.",
      "assets/quizipedia/var-pack-24.bin#1222754,8862",
    ),
    (
      "Yamazaki",
      "Yamazaki",
      "Японский односолодовый виски с многослойным фруктово-древесным профилем, происходящий из первой японской солодовой винокурни.",
      "assets/quizipedia/var-pack-24.bin#1231616,10264",
    ),
    (
      "Johnnie Walker Red Label",
      "Johnnie Walker Red Label",
      "Купажированный шотландский whisky с ярким, дымно-пряным профилем и красной этикеткой, созданный для смешивания.",
      "assets/quizipedia/var-pack-18.bin#868420,21712",
    ),
    (
      "Monkey Shoulder Original",
      "Monkey Shoulder Original",
      "Купажированный солодовый скотч в круглой бутылке с тремя обезьянами на этикетке.",
      "assets/quizipedia/var-pack-24.bin#1241880,15454",
    ),
    (
      "Amrut Indian Single Malt",
      "Amrut Indian Single Malt",
      "Индийский односолодовый виски из Бангалора. В тёплом климате спирт интенсивно взаимодействует с древесиной бочки.",
      "assets/quizipedia/var-pack-18.bin#999462,74286",
    ),
    (
      "Aberlour A'bunadh",
      "Aberlour A'bunadh",
      "Насыщенный односолодовый скотч бочковой крепости в тёмной бутылке с кремовой этикеткой.",
      "assets/quizipedia/var-pack-18.bin#1097412,31218",
    ),
    (
      "Blanton's Original Single Barrel",
      "Blanton's Original Single Barrel",
      "Бурбон из одной бочки в округлой бутылке с фигуркой жокея на пробке.",
      "assets/quizipedia/var-pack-24.bin#1257334,21384",
    ),
    (
      "Black Velvet Canadian Whisky",
      "Black Velvet Canadian Whisky",
      "Мягкий канадский виски в чёрной бутылке с золотой надписью и бархатным названием.",
      "assets/quizipedia/var-pack-18.bin#760450,23088",
    ),
    (
      "Wild Turkey bourbon",
      "Wild Turkey bourbon",
      "Кентуккийский бурбон в высокой бутылке с изображением дикой индейки и красной этикеткой.",
      "assets/quizipedia/var-pack-24.bin#1278718,12092",
    ),
    (
      "Laphroaig",
      "Laphroaig",
      "Островной односолодовый скотч с дымным торфяным ароматом в зелёной бутылке.",
      "assets/quizipedia/var-pack-24.bin#1290810,26362",
    ),
    (
      "Lagavulin",
      "Lagavulin",
      "Айлайский односолодовый скотч в грушевидной бутылке с выраженным дымом и торфом.",
      "assets/quizipedia/var-pack-24.bin#1317172,10150",
    ),
  ],
  "rice": [
    (
      "Бибинка",
      "Bibingka",
      "Филиппинский праздничный рисовый пирог, выпекаемый в листьях банана",
      "assets/quizipedia/var-pack-24.bin#1327322,24470",
    ),
    (
      "Ризи э бизи",
      "Risi e bisi",
      "Весеннее венецианское блюдо из риса и зелёного горошка",
      "assets/quizipedia/var-pack-24.bin#1351792,27388",
    ),
  ],
  "pastadishes": [
    (
      "Паста алла грича",
      "Pasta alla gricia",
      "Римская паста с гуанчале, пекорино и чёрным перцем без томатов",
      "assets/quizipedia/var-pack-24.bin#1379180,16370",
    ),
    (
      "Пиццоккери алла вальтеллинезе",
      "Pizzoccheri della Valtellina",
      "Гречневая лапша из Альп с картофелем, капустой и плавленым сыром",
      "assets/quizipedia/var-pack-24.bin#1395550,20042",
    ),
    (
      "Спагетти альо э ольо",
      "Spaghetti aglio e olio",
      "Простая неаполитанская паста с чесноком, оливковым маслом и чили",
      "assets/quizipedia/var-pack-24.bin#1415592,38636",
    ),
  ],
};
const _verifiedCredits = <String, (String, String, String, String)>{
  "assets/quizipedia/var-pack-24.bin#697116,42210": (
    "https://commons.wikimedia.org/wiki/File:Big_Mac_hamburger_-_Australia.jpg",
    "No machine-readable author provided. Matilda assumed (based on copyright claims). · CC BY-SA 2.5",
    "https://www.mcdonalds.com/us/en-us/product/big-mac.html",
    "https://creativecommons.org/licenses/by-sa/2.5",
  ),
  "assets/quizipedia/var-pack-24.bin#739326,22624": (
    "https://commons.wikimedia.org/wiki/File:Whopper.jpg",
    "Tokfo · CC0",
    "https://news.bk.com/blog-posts/burger-king-elevates-its-most-iconic-product-the-whopper-r",
    "http://creativecommons.org/publicdomain/zero/1.0/deed.en",
  ),
  "assets/quizipedia/var-pack-24.bin#761950,53974": (
    "https://commons.wikimedia.org/wiki/File:In-N-Out_Double-Double_with_Animal_Style_Fries.jpg",
    "Louiemantia · CC BY-SA 4.0",
    "https://www.in-n-out.com/menu/",
    "https://creativecommons.org/licenses/by-sa/4.0",
  ),
  "assets/quizipedia/var-pack-24.bin#815924,48492": (
    "https://commons.wikimedia.org/wiki/File:Baconator_-_Wendy%27s,_Brighton_2024-06-01.jpg",
    "Andy Li · CC0",
    "https://order.wendys.com/us/en/national/menu/hamburgers/baconator",
    "http://creativecommons.org/publicdomain/zero/1.0/deed.en",
  ),
  "assets/quizipedia/var-pack-24.bin#864416,29454": (
    "https://commons.wikimedia.org/wiki/File:BK_Big_King_(2014)_(crop_and_color_balance_correction).jpg",
    "jerem43 · CC BY-SA 3.0",
    "https://en.wikipedia.org/wiki/Big_King",
    "https://creativecommons.org/licenses/by-sa/3.0",
  ),
  "assets/quizipedia/var-pack-24.bin#893870,19366": (
    "https://commons.wikimedia.org/wiki/File:McDonald%27s_Quarter_Pounder_with_Cheese,_United_States.jpg",
    "Evan-Amos · CC0",
    "https://www.mcdonalds.com/us/en-us/product/quarter-pounder-with-cheese.html",
    "http://creativecommons.org/publicdomain/zero/1.0/deed.en",
  ),
  "assets/quizipedia/var-pack-24.bin#913236,22538": (
    "https://commons.wikimedia.org/wiki/File:McDonald%27s_Bigntasty.jpg",
    "مانفی · CC BY-SA 4.0",
    "https://en.wikipedia.org/wiki/Big_N%27_Tasty",
    "https://creativecommons.org/licenses/by-sa/4.0",
  ),
  "assets/quizipedia/var-pack-24.bin#935774,28274": (
    "https://commons.wikimedia.org/wiki/File:Inside_of_the_Juicy_Lucy_from_the_5-8_Club,_July_2011.jpg",
    "Kim · CC BY-SA 2.0",
    "https://www.exploreminnesota.com/food-drink/best-burgers-minnesota",
    "https://creativecommons.org/licenses/by-sa/2.0",
  ),
  "assets/quizipedia/var-pack-24.bin#964048,52926": (
    "https://commons.wikimedia.org/wiki/File:Fried_onion_burger.jpg",
    "Valereee · CC0",
    "https://www.oklahomahistory.net/oklahoma-onion-burger/",
    "http://creativecommons.org/publicdomain/zero/1.0/deed.en",
  ),
  "assets/quizipedia/var-pack-24.bin#1016974,15602": (
    "https://commons.wikimedia.org/wiki/File:Slug_burger.jpg",
    "Southern Foodways Alliance · CC BY 2.0",
    "https://mississippiencyclopedia.org/entries/slugburgers/",
    "https://creativecommons.org/licenses/by/2.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1032576,20486": (
    "https://commons.wikimedia.org/wiki/File:Butter_burger.jpg",
    "BanjoZebra · CC BY 4.0",
    "https://sollysbutterburgers.com/",
    "https://creativecommons.org/licenses/by/4.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1053062,21080": (
    "https://commons.wikimedia.org/wiki/File:Steamed_cheeseburger.jpg",
    "Connie Ma from United States of America · CC BY-SA 2.0",
    "https://www.tedsrestaurant.com/",
    "https://creativecommons.org/licenses/by-sa/2.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1074142,66622": (
    "https://commons.wikimedia.org/wiki/File:Finished_patty_melt,_cut_open.jpg",
    "Valereee · CC0",
    "https://www.saveur.com/article/Recipes/Patty-Melt/",
    "http://creativecommons.org/publicdomain/zero/1.0/deed.en",
  ),
  "assets/quizipedia/var-pack-24.bin#1140764,45574": (
    "https://commons.wikimedia.org/wiki/File:Sloppy_Joe_%22homemade%22.jpg",
    "Buck Blues · CC BY 2.0",
    "https://www.foodnetwork.com/recipes/food-network-kitchen/sloppy-joes-5349513",
    "https://creativecommons.org/licenses/by/2.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1186338,24674": (
    "https://commons.wikimedia.org/wiki/File:Redbreast12.jpg",
    "Tasma3197 · CC BY-SA 3.0",
    "https://www.redbreastwhiskey.com/en-us/whiskeys/redbreast-12",
    "https://creativecommons.org/licenses/by-sa/3.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1211012,11742": (
    "https://commons.wikimedia.org/wiki/File:Bulleit_Bourbon_Frontier_Whiskey.jpg",
    "Ethan Prater · CC BY 2.0",
    "https://www.bulleit.com/en-us/whiskeys/bulleit-bourbon/",
    "https://creativecommons.org/licenses/by/2.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1222754,8862": (
    "https://commons.wikimedia.org/wiki/File:Canadian_Club_1.14L,_Canada_(obverse),_2026-03-11.jpg",
    "Chris Woodrich · CC BY 4.0",
    "https://www.canadianclub.com/en-ca/our-whiskies/",
    "https://creativecommons.org/licenses/by/4.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1231616,10264": (
    "https://commons.wikimedia.org/wiki/File:The_Yamazaki_Single_Malt_Whisky_Aged_12_years.JPG",
    "Look Sharp! · CC BY-SA 3.0",
    "https://www.suntory.com/brands/yamazaki/",
    "https://creativecommons.org/licenses/by-sa/3.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1241880,15454": (
    "https://commons.wikimedia.org/wiki/File:Monkey_Shoulder_Whisky.jpg",
    "DYVER · CC BY-SA 4.0",
    "https://www.williamgrant.com/gb/brands/monkey-shoulder",
    "https://creativecommons.org/licenses/by-sa/4.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1257334,21384": (
    "https://commons.wikimedia.org/wiki/File:Blanton%27s_Bourbon.jpg",
    "Fortkeeper · CC BY-SA 4.0",
    "https://www.buffalotracedistillery.com/our-brands/blantons-single-barrel/blantons-original-single-barrel/",
    "https://creativecommons.org/licenses/by-sa/4.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1278718,12092": (
    "https://commons.wikimedia.org/wiki/File:WildTurkeyBottle_no1.jpg",
    "Jamesthill · Public domain",
    "https://wildturkeybourbon.com/",
    "",
  ),
  "assets/quizipedia/var-pack-24.bin#1290810,26362": (
    "https://commons.wikimedia.org/wiki/File:Laphroaig_Qarter_Cask_Triple_Wood_Drams.jpg",
    "Lord van Tasm · CC BY-SA 3.0",
    "https://www.laphroaig.com/en-us/",
    "https://creativecommons.org/licenses/by-sa/3.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1317172,10150": (
    "https://commons.wikimedia.org/wiki/File:Lagavulin_Single_Islay_Malt_Whisky_16_years_old.jpg",
    "Pbrundel at Dutch Wikipedia (Original text: P. Brundel) · CC BY-SA 3.0",
    "https://www.malts.com/en-gb/brands/lagavulin",
    "http://creativecommons.org/licenses/by-sa/3.0/",
  ),
  "assets/quizipedia/var-pack-24.bin#1327322,24470": (
    "https://commons.wikimedia.org/wiki/File:Bebinca.jpg",
    "Kguirnela at English Wikipedia · CC BY-SA 3.0",
    "https://en.wikipedia.org/wiki/Bibingka",
    "http://creativecommons.org/licenses/by-sa/3.0/",
  ),
  "assets/quizipedia/var-pack-24.bin#1351792,27388": (
    "https://commons.wikimedia.org/wiki/File:Risi-e-Bisi.jpg",
    "Charles Haynes from Hobart, Australia · CC BY-SA 2.0",
    "https://en.wikipedia.org/wiki/Risi_e_bisi",
    "https://creativecommons.org/licenses/by-sa/2.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1379180,16370": (
    "https://commons.wikimedia.org/wiki/File:Pasta_alla_Gricia.jpg",
    "Luca Nebuloni from Milan, Italy · CC BY 2.0",
    "https://en.wikipedia.org/wiki/Pasta_alla_gricia",
    "https://creativecommons.org/licenses/by/2.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1395550,20042": (
    "https://commons.wikimedia.org/wiki/File:Esno4Wkmana_jul_2014_Cassnam_066.jpg",
    "Cassinam · CC BY-SA 4.0",
    "https://en.wikipedia.org/wiki/Pizzoccheri",
    "https://creativecommons.org/licenses/by-sa/4.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1415592,38636": (
    "https://commons.wikimedia.org/wiki/File:Aglio_e_olio.jpg",
    "Spaghetti_aglio_olio_e_peperoncino_by_matsuyuki_retouched.jpg derivative work: Jbarta (talk) · CC BY-SA 2.0",
    "https://en.wikipedia.org/wiki/Spaghetti_aglio_e_olio",
    "https://creativecommons.org/licenses/by-sa/2.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1454228,39668": (
    "https://commons.wikimedia.org/wiki/File:700_Becherovka.JPG",
    "Beemwej · CC BY-SA 3.0",
    "https://maspex.com/en/brands/becherovka/",
    "https://creativecommons.org/licenses/by-sa/3.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1493896,18908": (
    "https://commons.wikimedia.org/wiki/File:Absolut_Vodka_Red_500ml_50%25_(6711362143).jpg",
    "I G · CC BY-SA 2.0",
    "https://www.pernod-ricard.com/en/brands/absolut",
    "https://creativecommons.org/licenses/by-sa/2.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1512804,19754": (
    "https://commons.wikimedia.org/wiki/File:Guinness_Extra_Stout_and_Guinness_Draught.jpg",
    "Aneil Lutchman · CC BY-SA 2.0",
    "https://www.diageo.com/en/our-brands/guinness",
    "https://creativecommons.org/licenses/by-sa/2.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1532558,43128": (
    "https://commons.wikimedia.org/wiki/File:Corona-6Pack.JPG",
    "N-Lange.de · CC BY-SA 3.0",
    "https://www.ab-inbev.com/brands/corona",
    "https://creativecommons.org/licenses/by-sa/3.0",
  ),
  "assets/quizipedia/var-pack-24.bin#1575686,28528": (
    "https://commons.wikimedia.org/wiki/File:Hoegaarden_Wit.jpg",
    "Squirrelforest · CC BY-SA 4.0",
    "https://www.ab-inbev.com/brands/hoegaarden",
    "https://creativecommons.org/licenses/by-sa/4.0",
  ),
};
const _verifiedSource = {
  "assets/quizipedia/var-pack-25.bin#1148728,22306":
      "https://en.wikipedia.org/wiki/T%C3%AAte_de_Moine",
  "assets/quizipedia/var-pack-25.bin#1115296,33432":
      "https://en.wikipedia.org/wiki/Cotija_cheese",
  "assets/quizipedia/var-pack-25.bin#1098202,17094":
      "https://en.wikipedia.org/wiki/Paneer",
  "assets/quizipedia/var-pack-25.bin#1070362,27840":
      "https://en.wikipedia.org/wiki/Halloumi",
  "assets/quizipedia/var-pack-25.bin#1053874,16488":
      "https://en.wikipedia.org/wiki/Oaxaca_cheese",
  "assets/quizipedia/var-pack-25.bin#1025824,28050":
      "https://en.wikipedia.org/wiki/Ricotta",
  "assets/quizipedia/var-pack-25.bin#1008454,17370":
      "https://en.wikipedia.org/wiki/Burrata",
  "assets/quizipedia/var-pack-25.bin#992792,15662":
      "https://en.wikipedia.org/wiki/Mozzarella",
  "assets/quizipedia/var-pack-25.bin#962366,30426":
      "https://en.wikipedia.org/wiki/Mimolette",
  "assets/quizipedia/var-pack-25.bin#948722,13644":
      "https://en.wikipedia.org/wiki/Edam_cheese",
  "assets/quizipedia/var-pack-25.bin#923128,25594":
      "https://en.wikipedia.org/wiki/Camembert",
  "assets/quizipedia/var-pack-25.bin#909760,13368":
      "https://en.wikipedia.org/wiki/Brie",
  "assets/quizipedia/var-pack-25.bin#0,38980":
      "https://www.mcdonalds.com/us/en-us/product/big-mac.html",
  "assets/quizipedia/var-pack-25.bin#38980,38360": "https://news.bk.com/blog-posts/burger-king-elevates-its-most-iconic-product-the-whopper-r",
  "assets/quizipedia/var-pack-25.bin#77340,33508":
      "https://www.in-n-out.com/menu/",
  "assets/quizipedia/var-pack-25.bin#110848,38252":
      "https://order.wendys.com/us/en/national/menu/hamburgers/baconator",
  "assets/quizipedia/var-pack-25.bin#149100,37546":
      "https://en.wikipedia.org/wiki/Big_King",
  "assets/quizipedia/var-pack-25.bin#186646,37140": "https://www.mcdonalds.com/us/en-us/product/quarter-pounder-with-cheese.html",
  "assets/quizipedia/var-pack-25.bin#223786,37782":
      "https://en.wikipedia.org/wiki/Big_N%27_Tasty",
  "assets/quizipedia/var-pack-25.bin#261568,33716":
      "https://www.dartagnan.com/hawaiian-style-teriyaki-burger-recipe.html",
  "assets/quizipedia/var-pack-25.bin#295284,32282":
      "https://www.exploreminnesota.com/food-drink/best-burgers-minnesota",
  "assets/quizipedia/var-pack-25.bin#327566,35242":
      "https://www.oklahomahistory.net/oklahoma-onion-burger/",
  "assets/quizipedia/var-pack-25.bin#362808,30696":
      "https://mississippiencyclopedia.org/entries/slugburgers/",
  "assets/quizipedia/var-pack-25.bin#393504,30286":
      "https://sollysbutterburgers.com/",
  "assets/quizipedia/var-pack-25.bin#423790,40680":
      "https://burgerbeast.com/burger-styles/",
  "assets/quizipedia/var-pack-25.bin#464470,42710":
      "https://burgerbeast.com/burger-styles/",
  "assets/quizipedia/var-pack-25.bin#507180,42826":
      "https://burgerbeast.com/burger-styles/",
  "assets/quizipedia/var-pack-25.bin#550006,36938":
      "https://burgerbeast.com/burger-styles/",
  "assets/quizipedia/var-pack-25.bin#586944,40464":
      "https://burgerbeast.com/burger-styles/",
  "assets/quizipedia/var-pack-25.bin#627408,40446":
      "https://burgerbeast.com/burger-styles/",
  "assets/quizipedia/var-pack-25.bin#667854,37310":
      "https://www.shimamotonoodle.com/",
  "assets/quizipedia/var-pack-25.bin#705164,36870":
      "https://www.mos.jp/menu/global/english/",
  "assets/quizipedia/var-pack-25.bin#742034,41760":
      "https://loveburgers.com.au/recipes/aussie-burger-with-the-lot/",
  "assets/quizipedia/var-pack-25.bin#783794,42170": "https://www.toasttab.com/local/order/goodmoodburgers/item-jersey-burger_fcbcbd84-af57-4013-aa61-e9e28cfa022b",
  "assets/quizipedia/var-pack-25.bin#825964,42698": "https://www.foodnetwork.com/recipes/bobby-flay/patty-melt-recipe-1938976",
  "assets/quizipedia/var-pack-25.bin#868662,41098":
      "https://www.ubereats.com/store/smash-pub/99AkgoXxXumEu9YXnuj_lg",

  "assets/quizipedia/var-pack-18.bin#509720,56432":
      "https://www.thebalvenie.com/en-us/our-whisky/doublewood-12/",
  "assets/quizipedia/var-pack-18.bin#651356,26520":
      "https://www.jimbeam.com/en-us/whiskeys/old-overholt",
  "assets/quizipedia/var-pack-18.bin#677876,42430":
      "https://www.georgedickel.com/our-whiskies/george-dickel-no-8/",
  "assets/quizipedia/var-pack-18.bin#868420,21712": "https://www.johnniewalker.com/en-us/our-whisky/core-range/johnnie-walker-red-label",
  "assets/quizipedia/var-pack-18.bin#999462,74286":
      "https://amrutdistilleries.com/distillery/",
  "assets/quizipedia/var-pack-18.bin#1097412,31218":
      "https://www.aberlour.com/en/our-whisky/abunadh-scotch-whisky/",
  "assets/quizipedia/var-pack-18.bin#760450,23088":
      "https://heavenhill.com/brands/black-velvet/",
  "assets/quizipedia/var-pack-06.bin#674882,100554":
      "https://www.pernod-ricard.com/en/brands/jameson",
  "assets/quizipedia/var-pack-06.bin#775436,63568":
      "https://www.pernod-ricard.com/en/house-brands",
  "assets/quizipedia/var-pack-06.bin#863574,27948":
      "https://www.camparigroup.com/en/pages/brands",
  "assets/quizipedia/var-pack-06.bin#891522,18506":
      "https://www.camparigroup.com/en/pages/brands",
  "assets/quizipedia/var-pack-06.bin#910028,13886":
      "https://www.diageo.com/en/our-brands/baileys",
  "assets/quizipedia/var-pack-07.bin#0,53072":
      "https://www.pernod-ricard.com/en/brands/kahlua",
  "assets/quizipedia/var-pack-07.bin#53072,38346":
      "https://www.disaronno.com/en/",
  "assets/quizipedia/var-pack-07.bin#91418,25980":
      "https://www.remy-cointreau.com/en/our-brands/cointreau/",
  "assets/quizipedia/var-pack-07.bin#117398,18192":
      "https://www.camparigroup.com/en/pages/brands",
  "assets/quizipedia/var-pack-07.bin#135590,42022":
      "https://www.pernod-ricard.com/en/brands/malibu",
  "assets/quizipedia/var-pack-07.bin#177612,32318":
      "https://www.bacardilimited.com/our-brands/bacardi",
  "assets/quizipedia/var-pack-07.bin#243388,40264":
      "https://www.anora.com/en/brands/finlandia",
  "assets/quizipedia/var-pack-07.bin#283652,65010":
      "https://www.bacardilimited.com/our-brands/bombay-sapphire",
  "assets/quizipedia/var-pack-07.bin#348662,28178":
      "https://www.diageo.com/en/our-brands/gordons",
  "assets/quizipedia/var-pack-07.bin#376840,95786":
      "https://www.diageo.com/en/our-brands/tanqueray",
  "assets/quizipedia/var-pack-07.bin#472626,49766":
      "https://www.williamgrant.com/our-brands/hendricks-gin/",
  "assets/quizipedia/var-pack-07.bin#522392,48672":
      "https://www.lvmh.com/our-maisons/wines-spirits/hennessy/",
  "assets/quizipedia/var-pack-07.bin#571064,29008":
      "https://www.bacardilimited.com/our-brands/martini",
  "assets/quizipedia/var-pack-07.bin#641474,29638":
      "https://www.theheinekencompany.com/our-company/our-brands",
  "assets/quizipedia/var-pack-07.bin#732776,83470":
      "https://www.ab-inbev.com/brands/budweiser",
  "assets/quizipedia/var-pack-07.bin#871146,19696":
      "https://www.bacardilimited.com/our-brands/patron",
};
const _updatedPhotos = {
  "assets/quizipedia/var-pack-06.bin#839004,24570":
      "assets/quizipedia/var-pack-24.bin#1454228,39668",
  "assets/quizipedia/var-pack-07.bin#209930,33458":
      "assets/quizipedia/var-pack-24.bin#1493896,18908",
  "assets/quizipedia/var-pack-07.bin#600072,41402":
      "assets/quizipedia/var-pack-24.bin#1512804,19754",
  "assets/quizipedia/var-pack-07.bin#671112,61664":
      "assets/quizipedia/var-pack-24.bin#1532558,43128",
  "assets/quizipedia/var-pack-07.bin#816246,54900":
      "assets/quizipedia/var-pack-24.bin#1575686,28528",
};
const _excludedAssets = <String>{
  "beverages|assets/quizipedia/art-drink-carajillo.webp",
  "beverages|assets/quizipedia/art-drink-eggnog-bourbon.webp",
  "beverages|assets/quizipedia/art-drink-limoncello-spritz.webp",
  "beverages|assets/quizipedia/art-drink-mango-lassi.webp",
  "beverages|assets/quizipedia/art-drink-mulled-white-wine.webp",
  "beverages|assets/quizipedia/art-drink-peach-kompot.webp",
  "beverages|assets/quizipedia/art-drink-ponche-navideno.webp",
  "beverages|assets/quizipedia/art-drink-strawberry-daiquiri.webp",
  "beverages|assets/quizipedia/art-drink-vodka-tonic.webp",
  "cider|assets/quizipedia/var-pack-18.bin#1371854,18982",
  "cider|assets/quizipedia/var-pack-18.bin#1502312,33830",
  "cider|assets/quizipedia/var-pack-19.bin#1067070,19432",
  "cider|assets/quizipedia/var-pack-19.bin#1086502,15804",
  "cider|assets/quizipedia/var-pack-19.bin#1113796,16526",
  "cider|assets/quizipedia/var-pack-19.bin#1147986,15276",
  "cider|assets/quizipedia/var-pack-19.bin#1181166,16970",
  "cider|assets/quizipedia/var-pack-19.bin#1198136,19916",
  "cider|assets/quizipedia/var-pack-19.bin#1218052,21490",
  "cider|assets/quizipedia/var-pack-19.bin#1239542,16474",
  "cider|assets/quizipedia/var-pack-19.bin#1256016,16732",
  "cider|assets/quizipedia/var-pack-19.bin#1313966,20026",
  "cider|assets/quizipedia/var-pack-19.bin#1333992,24122",
  "cuts|assets/quizipedia/var-pack-21.bin#1146552,26434",
  "cuts|assets/quizipedia/var-pack-21.bin#1172986,19986",
  "cuts|assets/quizipedia/var-pack-21.bin#1192972,13914",
  "cuts|assets/quizipedia/var-pack-21.bin#1206886,26364",
  "cuts|assets/quizipedia/var-pack-21.bin#1233250,20666",
  "cuts|assets/quizipedia/var-pack-21.bin#1253916,29138",
  "cuts|assets/quizipedia/var-pack-21.bin#1283054,18578",
  "cuts|assets/quizipedia/var-pack-21.bin#1301632,10640",
  "cuts|assets/quizipedia/var-pack-21.bin#1312272,26932",
  "cuts|assets/quizipedia/var-pack-21.bin#1339204,16762",
  "cuts|assets/quizipedia/var-pack-21.bin#1355966,21812",
  "cuts|assets/quizipedia/var-pack-21.bin#1377778,16908",
  "drinks|assets/quizipedia/variety-drinks-10.webp",
  "drinks|assets/quizipedia/variety-drinks-16.webp",
  "hair|assets/quizipedia/var-pack-05.bin#571026,68134",
  "hair|assets/quizipedia/var-pack-06.bin#414670,11088",
  "hair|assets/quizipedia/var-pack-06.bin#463162,21528",
  "hair|assets/quizipedia/variety-hair-06.webp",
  "hair|assets/quizipedia/variety-hair-12.webp",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1540952,29336",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1570288,24618",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1622958,23240",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1646198,23658",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1669856,22320",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1692176,26202",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1718378,24186",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1742564,28254",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1770818,24318",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1795136,25328",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1820464,26122",
  "pastadishes|assets/quizipedia/var-pack-23.bin#1846586,26328",
  "pastries|assets/quizipedia/var-pack-04.bin#275274,15982",
  "pastries|assets/quizipedia/var-pack-04.bin#291256,30888",
  "pastries|assets/quizipedia/var-pack-04.bin#523038,33860",
  "pastries|assets/quizipedia/var-pack-05.bin#52900,32110",
  "pastries|assets/quizipedia/variety-pastries-04.webp",
  "pastries|assets/quizipedia/variety-pastries-08.webp",
  "pastries|assets/quizipedia/variety-pastries-14.webp",
  "pizza|assets/quizipedia/var-pack-23.bin#961962,36482",
  "salads|assets/quizipedia/quiz-salads-1310911.webp",
  "salads|assets/quizipedia/quiz-salads-16651451.webp",
  "salads|assets/quizipedia/quiz-salads-1950442.webp",
  "salads|assets/quizipedia/quiz-salads-199795.webp",
  "salads|assets/quizipedia/quiz-salads-21792468.webp",
  "salads|assets/quizipedia/quiz-salads-263656.webp",
  "salads|assets/quizipedia/quiz-salads-39929318.webp",
  "salads|assets/quizipedia/quiz-salads-4151647.webp",
  "salads|assets/quizipedia/quiz-salads-4151690.webp",
  "salads|assets/quizipedia/quiz-salads-425055.webp",
  "salads|assets/quizipedia/quiz-salads-5068428.webp",
  "salads|assets/quizipedia/quiz-salads-8875410.webp",
  "sandwiches|assets/quizipedia/variety-sandwiches-08.webp",
  "sandwiches|assets/quizipedia/variety-sandwiches-13.webp",
  "sandwiches|assets/quizipedia/variety-sandwiches-16.webp",
  "shawarma|assets/quizipedia/var-pack-22.bin#1432862,26194",
  "shawarma|assets/quizipedia/var-pack-22.bin#1459056,17880",
  "shawarma|assets/quizipedia/var-pack-22.bin#1476936,18632",
  "shawarma|assets/quizipedia/var-pack-22.bin#1495568,24658",
  "shawarma|assets/quizipedia/var-pack-22.bin#1520226,24230",
  "shawarma|assets/quizipedia/var-pack-22.bin#1544456,26002",
  "shawarma|assets/quizipedia/var-pack-22.bin#1570458,24038",
  "shawarma|assets/quizipedia/var-pack-22.bin#1594496,22118",
  "shawarma|assets/quizipedia/var-pack-22.bin#1616614,27268",
  "shawarma|assets/quizipedia/var-pack-22.bin#1643882,26354",
  "shawarma|assets/quizipedia/var-pack-22.bin#1670236,21932",
  "shawarma|assets/quizipedia/var-pack-22.bin#1763444,26548",
  "shawarma|assets/quizipedia/var-pack-22.bin#1888008,25322",
  "shawarma|assets/quizipedia/var-pack-22.bin#1913330,25330",
  "shawarma|assets/quizipedia/var-pack-23.bin#23722,21958",
  "whisky|assets/quizipedia/var-pack-18.bin#1073748,23664",
  "whisky|assets/quizipedia/var-pack-18.bin#1097412,31218",
  "whisky|assets/quizipedia/var-pack-18.bin#1128630,54348",
  "whisky|assets/quizipedia/var-pack-18.bin#1182978,14204",
  "whisky|assets/quizipedia/var-pack-18.bin#509720,56432",
  "whisky|assets/quizipedia/var-pack-18.bin#566152,27062",
  "whisky|assets/quizipedia/var-pack-18.bin#593214,58142",
  "whisky|assets/quizipedia/var-pack-18.bin#651356,26520",
  "whisky|assets/quizipedia/var-pack-18.bin#677876,42430",
  "whisky|assets/quizipedia/var-pack-18.bin#720306,40144",
  "whisky|assets/quizipedia/var-pack-18.bin#760450,23088",
  "whisky|assets/quizipedia/var-pack-18.bin#783538,15620",
  "whisky|assets/quizipedia/var-pack-18.bin#799158,41512",
  "whisky|assets/quizipedia/var-pack-18.bin#840670,27750",
  "whisky|assets/quizipedia/var-pack-18.bin#868420,21712",
  "whisky|assets/quizipedia/var-pack-18.bin#890132,27572",
  "whisky|assets/quizipedia/var-pack-18.bin#917704,57098",
  "whisky|assets/quizipedia/var-pack-18.bin#974802,24660",
  "whisky|assets/quizipedia/var-pack-18.bin#999462,74286",
  "worldDishes|assets/quizipedia/world-dish-arancini.webp",
  "worldDishes|assets/quizipedia/world-dish-bibimbap.webp",
  "worldDishes|assets/quizipedia/world-dish-cepelinai.webp",
  "worldDishes|assets/quizipedia/world-dish-gallo-pinto.webp",
  "worldDishes|assets/quizipedia/world-dish-jollof.webp",
  "worldDishes|assets/quizipedia/world-dish-kabsa.webp",
  "worldDishes|assets/quizipedia/world-dish-khachapuri.webp",
  "worldDishes|assets/quizipedia/world-dish-lamington.webp",
  "worldDishes|assets/quizipedia/world-dish-larb.webp",
  "worldDishes|assets/quizipedia/world-dish-mandazi.webp",
  "worldDishes|assets/quizipedia/world-dish-mansaf.webp",
  "worldDishes|assets/quizipedia/world-dish-momo.webp",
  "worldDishes|assets/quizipedia/world-dish-pastel-de-nata.webp",
  "worldDishes|assets/quizipedia/world-dish-pelmeni.webp",
  "worldDishes|assets/quizipedia/world-dish-pho.webp",
  "worldDishes|assets/quizipedia/world-dish-pupusa.webp",
  "worldDishes|assets/quizipedia/world-dish-rewena.webp",
  "worldDishes|assets/quizipedia/world-dish-shopska.webp",
  "worldDishes|assets/quizipedia/world-dish-smorrebrod.webp",
  "worldDishes|assets/quizipedia/world-dish-thieboudienne.webp",
  "worldDishes|assets/quizipedia/world-dish-xiaolongbao.webp",
};
const _retitled = <String, (String, String)>{
  "assets/quizipedia/var-pack-09.bin#367956,22372": (
    "Кхао ниао мамуанг",
    "Khao niao mamuang",
  ),
  "assets/quizipedia/var-pack-22.bin#1409128,23734": ("Шаурма", "Shawarma"),
  "assets/quizipedia/var-pack-23.bin#1410672,32878": (
    "Паста кон ле сарде",
    "Pasta con le sarde",
  ),
  "assets/quizipedia/var-pack-23.bin#1594906,28052": (
    "Паста э фаджоли",
    "Pasta e fagioli",
  ),
};
