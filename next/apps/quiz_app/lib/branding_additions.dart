part of 'main.dart';

class BrandingAddition {
  const BrandingAddition({
    required this.nameRu,
    required this.nameEn,
    required String factRu,
    required String factEn,
    required this.whereRu,
    required this.whereEn,
    required this.noteRu,
    required this.noteEn,
    required this.asset,
    required this.source,
  }) : _factRu = factRu,
       _factEn = factEn;

  final String nameRu, nameEn, whereRu, whereEn, noteRu, noteEn, asset, source;
  final String _factRu, _factEn;

  String get factRu => '$_factRu $whereRu $noteRu';
  String get factEn => '$_factEn $whereEn $noteEn';
}

const brandingAdditions = <BrandingAddition>[
  BrandingAddition(
    nameRu: 'IKEA',
    nameEn: 'IKEA',
    factRu:
        'Синие буквы в жёлтом овале — марка шведского мебельного ритейлера.',
    factEn: 'Blue letters in a yellow oval identify the Swedish furniture retailer.',
    whereRu: 'Мебель, товары для дома и фирменные магазины IKEA.',
    whereEn: 'Furniture, home goods, and IKEA stores.',
    noteRu: 'Название — акроним имени основателя Ингвара Кампрада, фермы Elmtaryd и деревни Agunnaryd, где он вырос. В одноцветной версии надпись узнаётся по широким засечкам и почти заполняет овал. Сам овал вписан в прямоугольник. На вывесках магазинов синий и жёлтый повторяют цвета флага Швеции, где началась история компании.',
    noteEn: 'The name is an acronym of founder Ingvar Kamprad, the Elmtaryd farm, and Agunnaryd, the village where he grew up. Look at the heavy serifs and how the four broad letters almost fill the oval. The oval itself sits inside a rectangle. Even when the mark is printed in a single colour this arrangement survives. The blue and yellow on store signs echo the colours of the Swedish flag.',
    asset: 'assets/quizipedia/branding/ikea.png',
    source: 'https://www.ikea.com/global/en/our-business/ikea-history/',
  ),
  BrandingAddition(
    nameRu: 'FedEx',
    nameEn: 'FedEx',
    factRu: 'В словесной марке FedEx между буквами E и x спрятана стрелка.',
    factEn: 'The FedEx wordmark contains a hidden arrow between E and x.',
    whereRu: 'Международные курьерские отправления и логистика.',
    whereEn: 'International courier deliveries and logistics.',
    noteRu: 'Стрелка — известная деталь логотипа: она визуально поддерживает идею движения и доставки, но не является отдельной буквой. Закройте пальцем нижнюю часть строчной x. Наконечник тут же исчезнет, хотя все цветные штрихи остались на месте. Так дизайнер Линдон Лидер использовал пустое пространство. Фирменное сокращение заменило более длинное Federal Express.',
    noteEn: 'The arrow is a deliberate negative-space detail: it suggests movement and delivery, but it is not a separate letter. Cover the lower half of the x and the point of the arrow disappears. Designer Lindon Leader used the negative space between two letterforms to build a second image into the word. The short name replaced the much longer Federal Express in the company identity.',
    asset: 'assets/quizipedia/branding/fedex.png',
    source: 'https://www.fedex.com/en-us/about/our-history.html',
  ),
  BrandingAddition(
    nameRu: 'Mastercard',
    nameEn: 'Mastercard',
    factRu: 'Два пересекающихся красный и жёлтый круга — знак платёжной сети Mastercard.',
    factEn: 'Two overlapping red and yellow circles identify the Mastercard payment network.',
    whereRu: 'Банковские карты, платежи в магазинах и онлайн.',
    whereEn: 'Bank cards, point-of-sale payments, and online checkout.',
    noteRu: 'Круги остались главным узнаваемым элементом и после того, как компания стала использовать знак без слова Mastercard в части материалов. Посмотрите, как устроено пересечение. В полноцветной версии оно оранжевое, а на одноцветном знаке его выделяют две дуги. В 2019 году компания объявила, что на картах и в пунктах приёма платежей эти круги могут появляться без подписи.',
    noteEn: 'The circles remain the main recognition element even where Mastercard uses the symbol without its wordmark. In the full colour design the intersection is orange. The single colour version uses two curved lines to keep that overlap visible. In 2019 the company announced that the circles could stand alone on cards and on signs showing where payments are accepted.',
    asset: 'assets/quizipedia/branding/mastercard.png',
    source:
        'https://www.mastercard.com/global/en/vision/corporate-timeline.html',
  ),
  BrandingAddition(
    nameRu: 'Visa',
    nameEn: 'Visa',
    factRu: 'Синяя словесная марка Visa встречается на платёжных картах и в точках приёма оплаты.',
    factEn: 'The blue Visa wordmark appears on payment cards and merchant acceptance points.',
    whereRu: 'Безналичная оплата картой, телефоном и в интернете.',
    whereEn: 'Card, phone, and online cashless payments.',
    noteRu: 'Visa — платёжная сеть: она задаёт правила и инфраструктуру проведения операций, тогда как карту выпускает банк или другой эмитент. Буквы наклонены вправо, а у первой буквы V есть характерный росчерк влево. Его можно разглядеть даже на небольшом значке у кассы. История системы началась с программы BankAmericard, запущенной в Калифорнии в 1958 году. Название Visa появилось в 1976 году.',
    noteEn: 'Visa is a payment network: it provides rules and infrastructure, while a bank or another issuer provides the card itself. The letters slant to the right. The long stroke extending to the left from the top of the V is still visible on small acceptance signs at a checkout. The network grew out of BankAmericard, a programme introduced in California in 1958. It adopted the shorter name Visa in 1976.',
    asset: 'assets/quizipedia/branding/visa.png',
    source: 'https://corporate.visa.com/en/about-visa/our-business.html',
  ),
  BrandingAddition(
    nameRu: 'KFC',
    nameEn: 'KFC',
    factRu: 'Красно-белая марка KFC связана с образом полковника Харланда Сандерса.',
    factEn: 'The red-and-white KFC mark is associated with Colonel Harland Sanders.',
    whereRu: 'Рестораны быстрого питания и блюда из курицы.',
    whereEn: 'Quick-service restaurants and chicken dishes.',
    noteRu: 'Аббревиатура означает Kentucky Fried Chicken; портрет Сандерса используется как персонаж бренда и отсылка к его рецепту курицы. На маленькой вывеске можно встретить всего три наклонные буквы с засечками. Полная эмблема добавляет очки, белую бородку и чёрный галстук Сандерса. Первый ресторан по его франшизе открылся в 1952 году неподалёку от Солт-Лейк-Сити в штате Юта.',
    noteEn: 'The initials mean Kentucky Fried Chicken; Sanders’s portrait works as a brand character and recalls his chicken recipe. The small wordmark consists of three sloping letters with serifs. In the portrait version look for the white goatee, dark glasses and string tie. The first franchise serving the chicken opened in 1952 near Salt Lake City in Utah, a long way from Kentucky.',
    asset: 'assets/quizipedia/branding/kfc.png',
    source: 'https://global.kfc.com/our-history',
  ),
  BrandingAddition(
    nameRu: 'Burger King',
    nameEn: 'Burger King',
    factRu: 'Название Burger King расположено между двумя половинами булочки.',
    factEn:
        'Burger King is lettered between two bun halves in its current mark.',
    whereRu: 'Рестораны быстрого питания, особенно бургеры на огне.',
    whereEn: 'Quick-service restaurants, especially flame-grilled burgers.',
    noteRu: 'Современный знак, представленный в 2021 году, опирается на характерный логотип 1969 года и подчёркивает «огненный» способ приготовления. Обратите внимание на длину строк. Верхнее слово шире, нижнее короче, поэтому надпись повторяет контур бургера. В 2021 году сеть вернула этот принцип оформления. У предыдущего знака снаружи проходила синяя дуга, а сам бургер располагался под углом.',
    noteEn: 'The 2021 identity revisits the recognisable 1969 mark and emphasises the brand’s flame-grilling positioning. Look at the length of the two lines. The top word spans a wider space and the bottom one is shorter, so the type follows the curve of the bun. The chain returned to this arrangement in 2021. Its previous design tilted the whole sandwich and surrounded it with a blue swoosh.',
    asset: 'assets/quizipedia/branding/burger-king.png',
    source:
        'https://news.bk.com/blog-posts/burger-king-reveals-new-brand-identity',
  ),
  BrandingAddition(
    nameRu: 'Puma',
    nameEn: 'PUMA',
    factRu: 'Прыгающая пума над словом PUMA — знак спортивного бренда.',
    factEn: 'A leaping puma above PUMA identifies the sports brand.',
    whereRu: 'Спортивная обувь, одежда и экипировка.',
    whereEn: 'Sports footwear, clothing, and equipment.',
    noteRu: 'Компания PUMA была основана Рудольфом Дасслером в 1948 году; силуэт животного работает как образ скорости и прыжка. У кошки длинный хвост с загнутым кончиком, а передние лапы вытянуты в прыжке. В 1967 году художник Лутц Бакес изобразил пуму над правым углом названия компании. На одежде тот же силуэт часто помещают отдельно, без букв.',
    noteEn: 'Rudolf Dassler founded PUMA in 1948; the animal silhouette works as a visual metaphor for speed and a leap. Look for the long tail with its curved tip and the front paws extended in midair. In 1967 artist Lutz Backes drew the animal leaping across the upper right corner of the company name. On clothing and accessories the silhouette often appears on its own, with the letters left out.',
    asset: 'assets/quizipedia/branding/puma.png',
    source: 'https://about.puma.com/en/this-is-puma/history',
  ),
  BrandingAddition(
    nameRu: 'LG',
    nameEn: 'LG',
    factRu:
        'Круглый знак с буквами L и G образует стилизованное улыбающееся лицо.',
    factEn: 'The circular L and G mark forms a stylised smiling face.',
    whereRu: 'Телевизоры, бытовая техника, дисплеи и электроника.',
    whereEn: 'Televisions, home appliances, displays, and electronics.',
    noteRu: 'LG расшифровывается как Lucky Goldstar — имя, под которым группа объединила ранние бренды Lucky и GoldStar при ребрендинге 1995 года. Попробуйте прочитать знак внутри круга. Вертикальная линия с короткой перекладиной образует L и одновременно напоминает нос. Внешняя линия складывается в G и рисует контур лица. Круглая точка слева от носа становится глазом.',
    noteEn: 'LG stands for Lucky Goldstar, the name adopted when the group combined the earlier Lucky and GoldStar brands in 1995. Read the small symbol inside the circle as a pair of initials. The vertical line with a short foot makes an L that also suggests a nose. The outer stroke traces a G and forms the outline of a face. A single dot to the left of the nose becomes the eye.',
    asset: 'assets/quizipedia/branding/lg.png',
    source: 'https://www.lg.com/global/about-lg/company-history/',
  ),
  BrandingAddition(
    nameRu: 'UNIQLO',
    nameEn: 'UNIQLO',
    factRu: 'Белые буквы UNIQLO в красном квадрате — знак японского бренда повседневной одежды.',
    factEn: 'White UNIQLO letters in a red square identify the Japanese casualwear brand.',
    whereRu: 'Повседневная одежда, базовые вещи и магазины UNIQLO.',
    whereEn: 'Casual clothing, wardrobe basics, and Fast Retailing stores.',
    noteRu: 'Название произошло от Unique Clothing Warehouse; первый магазин с этим именем открылся в Хиросиме в 1984 году. Дизайнер Касива Сато подготовил парные знаки. На одном название записано латиницей в две строки по три буквы, на другом стоят четыре японских знака катаканы. На фасаде магазина квадраты часто висят рядом. Сетка сохраняет одинаковую высоту обеих вывесок.',
    noteEn: 'The name came from Unique Clothing Warehouse; the first store under that name opened in Hiroshima in 1984. Designer Kashiwa Sato developed a pair of square marks. One sets the six Latin letters in two rows of three. The other arranges four Japanese katakana characters in a square. The two signs often hang side by side on shop fronts, with a shared grid keeping their outlines aligned.',
    asset: 'assets/quizipedia/branding/uniqlo.png',
    source: 'https://www.fastretailing.com/eng/about/history/',
  ),
];
