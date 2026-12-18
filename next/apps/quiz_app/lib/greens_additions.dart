part of 'main.dart';

/// Extra entries for the `greens` collection.  Kept separate so the food
/// catalog can grow without turning the general expansion file into a second
/// source of truth.  Each row has the same contract as `_expandedRows`:
/// Russian name, English name, recognition/use note, image asset.
const greensAdditions = <(String, String, String, String)>[
  (
    'Водяной кресс',
    'Watercress',
    'Водяной кресс — водолюбивое растение с небольшими округлыми тёмно-зелёными листьями на сочных стеблях и перечным, чуть горчичным вкусом. Его не следует путать с микрозеленью: водяной кресс едят сырым в салатах и супах или быстро увядают в соусе и омлете. В отличие от листового салата он растёт у чистой проточной воды или на очень влажном субстрате. Перед подачей листья промывают и обсушивают: избыток воды быстро разбавляет заправку и делает хрупкие стебли вялыми.',
    'assets/quizipedia/greens-watercress.png',
  ),
  (
    'Фризе',
    'Frisée',
    'Кудрявый эндивий с очень тонкими зубчатыми листьями: наружные части зелёные и заметно горчат, сердцевина светло-жёлтая и нежнее. Во французских салатах фризе держит тёплый винегрет, бекон или яйцо пашот лучше, чем мягкий листовой салат. Ищите не круглый кочан, а рыхлую пушистую розетку с ломкими завитками. Горечь уравновешивают сладковатой горчицей, орехами, яйцом или жирной заправкой; листья рвут руками и заправляют непосредственно перед едой.',
    'assets/quizipedia/greens-frisee.png',
  ),
  (
    'Радиккьо',
    'Radicchio',
    'Итальянский цикорий с винно-красными листьями и белыми жилками; компактный кочан легко отличить от краснокочанной капусты по форме листа и горчинке. Его едят сырым, запекают на гриле или добавляют в ризотто: нагрев делает вкус мягче, но не превращает радиккьо в капусту. В салате разберите кочан на плотные лодочки, а для гриля разрежьте на дольки, сохранив основание — оно удерживает листья вместе. Белые рёбра остаются хрустящими и после короткой тепловой обработки.',
    'assets/quizipedia/greens-radicchio.png',
  ),
  (
    'Мизуна',
    'Mizuna',
    'Японская горчичная зелень с длинными глубоко изрезанными листьями и тонкими светлыми стеблями. Она хрустящая и умеренно острая; её используют в салатных смесях, набэ и быстром обжаривании, добавляя в самом конце, чтобы листья не потеряли форму. Мизуну легко узнать по перистому силуэту: это не руккола, у которой доли шире и вкус обычно резче. Молодые листья едят сырыми, крупные готовят считанные минуты с кунжутным маслом, соевым соусом, чесноком или бульоном.',
    'assets/quizipedia/greens-mizuna.png',
  ),
  (
    'Тацой',
    'Tatsoi',
    'Низкая круглая розетка ложковидных тёмно-зелёных, слегка глянцевых листьев — характерная форма тацоя. Это родственник пак-чоя из группы brassica: молодой лист идёт в салат, а взрослые листья и короткие черешки хорошо переносят вок и суп. От пак-чоя тацой отличается отсутствием длинных белых черешков и почти плоской розеткой. Его удобно готовить целиком: сначала прогреть более плотные основания, затем добавить листья на минуту, чтобы сохранить мягкость и лёгкий горчичный оттенок.',
    'assets/quizipedia/greens-tatsoi.png',
  ),
  (
    'Хризантема съедобная',
    'Chrysanthemum greens (shungiku)',
    'Лопастные ароматные листья съедобной хризантемы, известной в Японии как сюнгику. Их узнают по травянистому, немного цветочному запаху и рассечённому краю; зелень часто добавляют в японские набэ и китайский хот-пот лишь на последние минуты. Это не декоративный букет: для еды используют специально выращенные молодые побеги и листья. Долгая варка усиливает горечь и разрушает аромат, поэтому зелень опускают в горячий бульон перед самой подачей или быстро обжаривают с чесноком.',
    'assets/quizipedia/greens-chrysanthemum.png',
  ),
  (
    'Щавель',
    'Sorrel',
    'Длинные ярко-зелёные листья щавеля часто имеют стреловидное основание; вкус резко кислит благодаря щавелевой кислоте. Во французской и восточноевропейской кухне его используют в супах, соусах и начинках, но не тушат долго, чтобы не потерять свежую кислотность. Щавель не заменяет шпинат: его вкус работает как лимонный акцент, поэтому большую горсть обычно сочетают со сливками, яйцом, картофелем или рыбой. Молодой лист нежнее, а у крупных листьев стоит срезать плотную центральную жилку.',
    'assets/quizipedia/greens-sorrel.png',
  ),
  (
    'Портулак огородный',
    'Purslane',
    'Хрустящие мясистые овальные листья и красноватые стебли отличают портулак от обычной салатной зелени. Его едят свежим в Средиземноморье и на Ближнем Востоке, маринуют или быстро готовят; сочная текстура остаётся заметной даже в салате с кислой заправкой. У портулака нет тонкой плоской листовой пластинки, как у шпината: листья похожи на маленькие суккуленты и содержат много влаги. Берите культурный продукт у надёжного продавца, а не неизвестные растения с обочины, и подавайте вскоре после нарезки.',
    'assets/quizipedia/greens-purslane.png',
  ),
  (
    'Сисо',
    'Shiso (perilla)',
    'Лист периллы с зазубренным краем и выраженной сеткой жилок бывает зелёным или пурпурным. Сисо пахнет одновременно мятно, цитрусово и пряно; в японской кухне им оборачивают сашими, кладут к темпуре и используют для солений, а не заменяют им базилик один к одному. Зелёный аодзисо чаще подают свежим, а красноватый акадзисо нередко окрашивает умэбоси и маринады. Цельный лист служит ароматной съедобной подложкой, а нарезанный добавляют в рис, лапшу или холодный тофу уже перед подачей.',
    'assets/quizipedia/greens-shiso.png',
  ),
];

/// English reading text, keyed by the precise card asset.  The regular reader
/// can merge this map into its asset-to-English-description lookup.
const greensEnglish = <String, String>{
  'assets/quizipedia/greens-watercress.png': 'Watercress is an aquatic leafy green with small round dark leaves, juicy stems and a peppery bite. It is a full-grown crop rather than generic microgreens, and works raw in salads or briefly wilted in soups, sauces and eggs. Unlike lettuce, it grows in clean running water or reliably wet ground. Wash and dry a bunch just before serving: excess water quickly dilutes dressing and makes its delicate stems limp.',
  'assets/quizipedia/greens-frisee.png': 'Frisée is curly endive: its fine, frilled leaves have a pleasant bitterness, while the blanched yellow centre is milder. Its sturdy texture is a classic match for warm vinaigrette, bacon and poached egg in French salads. Look for a loose, feathery rosette rather than a round head. Mustard, nuts, egg and a richer dressing balance the bitterness; tear the leaves and dress them immediately before eating.',
  'assets/quizipedia/greens-radicchio.png': 'Radicchio is an Italian chicory with wine-red leaves and white ribs, not red cabbage. Its bitter edge is useful raw, grilled or stirred into risotto, where heat softens but does not erase the distinctive flavour. Pull a head apart into firm leaf cups for salad, or grill wedges with the root end left attached so the layers stay together. The pale ribs remain crisp after a short cook.',
  'assets/quizipedia/greens-mizuna.png': 'Mizuna is a Japanese mustard green with long, finely serrated leaves and pale stems. Young leaves are crisp in salads; mature leaves are lightly peppery and are commonly added at the end of stir-fries and hot pots. Its feathery silhouette distinguishes it from rocket, whose lobes are broader and flavour is often sharper. Cook larger leaves for only a few minutes with sesame oil, soy sauce, garlic or broth.',
  'assets/quizipedia/greens-tatsoi.png': 'Tatsoi forms a low rosette of glossy, spoon-shaped dark leaves. A brassica related to bok choy, it is eaten young in salads or cooked briefly in soups and stir-fries, where both leaf and short stem stay tender. It differs from bok choy by lacking long white stalks and by its nearly flat rosette. Cook it whole when possible: warm the denser bases first, then add the leaves for a minute to preserve their tenderness.',
  'assets/quizipedia/greens-chrysanthemum.png': 'Edible chrysanthemum greens, called shungiku in Japan, have lobed aromatic leaves with a floral-herb scent. They are often dropped into Japanese nabe or Chinese hot pot just before serving rather than cooked for a long time. This is a culinary crop, not an ornamental bouquet: use young edible leaves and shoots. Prolonged boiling makes the flavour bitter and flat, so add it last or stir-fry briefly with garlic.',
  'assets/quizipedia/greens-sorrel.png': 'Sorrel has bright, often arrow-shaped leaves and a clean sour taste from oxalic acid. It is used in French and Eastern European soups, sauces and fillings, and is best added briefly so its fresh acidity remains clear. It is not simply spinach with a different shape: sorrel acts like a lemony accent, so it pairs naturally with cream, egg, potato or fish. Younger leaves are tenderer; remove the tough central rib from large leaves.',
  'assets/quizipedia/greens-purslane.png': 'Purslane is recognisable by its small fleshy oval leaves and reddish, succulent stems. It is eaten fresh, pickled or briefly cooked across Mediterranean and Middle Eastern cuisines, bringing a crisp, juicy texture to salads. It does not have a thin, flat blade like spinach: the leaves resemble small succulents and hold considerable moisture. Buy a cultivated bunch from a reliable seller and serve soon after cutting for the clearest crunch.',
  'assets/quizipedia/greens-shiso.png': 'Shiso, or perilla, has serrated veined leaves that may be green or purple and an aroma between mint, citrus and spice. Japanese cooking uses it with sashimi, tempura and pickles; it is not a one-for-one substitute for basil. Green aojiso is commonly served fresh, while reddish akajiso is used to colour umeboshi and pickles. A whole leaf can be an edible aromatic base; sliced leaves are added to rice, noodles or cold tofu at the end.',
};

/// Fact sources keyed by card asset.  Generated illustrations are original
/// Quiz Master assets; these links support the botanical and culinary facts.
const greensSources = <String, String>{
  'assets/quizipedia/greens-watercress.png':
      'https://www.rhs.org.uk/plants/207521/cardamine-fontanum/details',
  'assets/quizipedia/greens-frisee.png': 'https://www.udel.edu/content/dam/udelImages/canr/pdfs/extension/weed-science/2019-Vegetable-Production-Recommendations-10-Dec-18.pdf#page=336',
  'assets/quizipedia/greens-radicchio.png':
      'https://ucanr.edu/sites/default/files/2020-09/336318.pdf#page=4',
  'assets/quizipedia/greens-mizuna.png':
      'https://www.rhs.org.uk/vegetables/mizuna-mibuna/grow-your-own?type=v',
  'assets/quizipedia/greens-tatsoi.png':
      'https://www.bbg.org/article/grow_mizuna_and_other_asian_greens',
  'assets/quizipedia/greens-chrysanthemum.png': 'https://www.udel.edu/content/dam/udelImages/canr/pdfs/extension/weed-science/2019-Vegetable-Production-Recommendations-10-Dec-18.pdf#page=336',
  'assets/quizipedia/greens-sorrel.png': 'https://www.udel.edu/content/dam/udelImages/canr/pdfs/extension/weed-science/2019-Vegetable-Production-Recommendations-10-Dec-18.pdf#page=336',
  'assets/quizipedia/greens-purslane.png': 'https://www.udel.edu/content/dam/udelImages/canr/pdfs/extension/weed-science/2019-Vegetable-Production-Recommendations-10-Dec-18.pdf#page=336',
  'assets/quizipedia/greens-shiso.png':
      'https://ceac.arizona.edu/sites/default/files/Ch2_0.pdf#page=10',
};
