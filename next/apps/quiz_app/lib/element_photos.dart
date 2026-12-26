// Sources: https://periodic-table.rsc.org/ and PubChem (see periodic_data.dart).
// Photo index https://github.com/Bowserinator/Periodic-Table-JSON (CC BY-SA 3.0).
// Each resized WebP retains the original image license specified in its credit.
const extraElementFacts = <int, String>{
  1: "У обычного водорода в ядре один протон и ни одного нейтрона. У дейтерия к протону добавляется нейтрон.",
  2: "При обычном атмосферном давлении жидкий гелий не затвердевает даже при охлаждении почти до абсолютного нуля.",
  3: "Красный цвет некоторых фейерверков дают соли лития. По той же окраске пламени литий узнают в лаборатории.",
  4: "Окна рентгеновских трубок делают из бериллия. Тонкий слой металла пропускает рентгеновские лучи.",
  5: "Добавка оксида бора помогает лабораторному стеклу переносить резкие перепады температуры.",
  6: "У алмаза и графита одинаковый химический состав. Разница в том, как атомы соединены друг с другом.",
  7: "В пачке чипсов часто находится азот. Он вытесняет кислород, поэтому жиры медленнее окисляются.",
  8: "Литр этого газа при табличной плотности имеет массу около 1,43 г.",
  9: "Флюорит дал имя явлению флуоресценции. Некоторые образцы этого минерала светятся под ультрафиолетом.",
  10: "Литр этого газа при табличной плотности имеет массу около 0,9 г.",
  11: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 0,97 кг.",
  12: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 1,74 кг.",
  13: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 2,7 кг.",
  14: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 2,33 кг.",
  15: "Красный фосфор находится на тёрке спичечного коробка. В обычной безопасной спичке его отделили от головки.",
  16: "Запах тухлых яиц связан с сероводородом. Чистая сера практически не пахнет.",
  17: "Литр этого газа при табличной плотности имеет массу около 3,21 г.",
  18: "В стеклопакетах аргон замедляет перенос тепла между стёклами.",
  19: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 0,89 кг.",
  20: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 1,54 кг.",
  21: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 2,99 кг.",
  22: "Белый цвет многим краскам и бумаге придаёт диоксид титана. Его частицы хорошо рассеивают свет.",
  23: "Куб со стороной 10 см при такой плотности весил бы около 6 кг.",
  24: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 7,15 кг.",
  25: "В стеклоделии соединения марганца помогали убрать нежелательный зеленоватый оттенок от примесей железа.",
  26: "Красную окраску поверхности Марса создают минералы, содержащие окисленное железо.",
  27: "Кобальтовая синь выдерживает высокую температуру обжига. Поэтому её можно увидеть на старинном фарфоре.",
  28: "В железных метеоритах вместе с железом часто встречается никель.",
  29: "Зелёная поверхность статуи Свободы — патина, которая образовалась на медной обшивке.",
  30: "Цинк защищает сталь даже на месте небольшой царапины, поскольку окисляется легче железа.",
  31: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 5,91 кг.",
  32: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 5,32 кг.",
  33: "В кристаллах арсенида галлия мышьяк вместе с галлием образует полупроводник для светодиодов.",
  34: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 4,81 кг.",
  35: "Бромид серебра чувствителен к свету: на нём много десятилетий держалась плёночная фотография.",
  36: "Литр этого газа при табличной плотности имеет массу около 3,73 г.",
  37: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 1,53 кг.",
  38: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 2,64 кг.",
  39: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 4,47 кг.",
  40: "Циркон и фианит — разные кристаллы. Первый представляет собой силикат циркония, второй — стабилизированный диоксид циркония.",
  41: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 8,57 кг.",
  42: "Дисульфид молибдена служит сухой смазкой. Его кристаллические слои легко скользят относительно друг друга.",
  43: "Спектральные линии технеция в звёздах стали свидетельством того, что внутри звёзд продолжают образовываться элементы.",
  44: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 12,1 кг.",
  45: "Родий хорошо отражает свет. Тонкое покрытие из него придаёт белому золоту яркий холодный блеск.",
  46: "Куб со стороной 10 см при такой плотности весил бы около 12 кг.",
  47: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 10,5 кг.",
  48: "Некоторые яркие жёлтые пигменты на картинах XIX века сделаны на основе сульфида кадмия.",
  49: "Проводящее прозрачное покрытие многих сенсорных экранов содержит оксиды индия и олова.",
  50: "У жести стальная основа. От коррозии её защищает тонкий слой олова.",
  51: "Древние мастера использовали тёмный минерал антимонит, сульфид сурьмы, как краску для век.",
  52: "Теллур и кадмий образуют полупроводник для тонкоплёночных солнечных батарей.",
  53: "Крахмал с раствором йода приобретает тёмно-синюю окраску. Она связана со спиральной структурой амилозы.",
  54: "В ионных двигателях спутников ксенон превращают в заряженные частицы и разгоняют электрическим полем.",
  55: "Секунду определяют через 9 192 631 770 периодов излучения, соответствующего переходу между уровнями атома цезия-133.",
  56: "В медицине сульфат бария служит контрастным веществом, поскольку хорошо задерживает рентгеновские лучи.",
  57: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 6,15 кг.",
  58: "Оксидом церия полируют стекло, в том числе оптические поверхности.",
  59: "Зелёные оттенки некоторых стёкол и керамических глазурей создают соединения празеодима.",
  60: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 7,01 кг.",
  61: "В старых автономных источниках питания энергию распада прометия-147 превращали в электричество.",
  62: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 7,52 кг.",
  63: "Некоторые защитные метки на банкнотах светятся под ультрафиолетом благодаря соединениям европия.",
  64: "Вблизи комнатной температуры гадолиний заметно нагревается при включении сильного магнитного поля.",
  65: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 8,23 кг.",
  66: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 8,55 кг.",
  67: "Тонкие линии поглощения оксида гольмия используют для проверки шкалы спектрофотометров.",
  68: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 9,07 кг.",
  69: "Радиоактивный тулий-170 служил источником излучения в переносных рентгеновских аппаратах.",
  70: "В мощных волоконных лазерах активной средой может служить стекловолокно с примесью иттербия.",
  71: "Кристаллы с лютецием превращают излучение в короткие вспышки света в детекторах ПЭТ.",
  72: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 13,3 кг.",
  73: "Тонкая оксидная плёнка на тантале позволяет делать компактные конденсаторы.",
  74: "На английском элемент называется tungsten, а буква W в таблице напоминает о другом названии — Wolfram.",
  75: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 20,8 кг.",
  76: "Осмий и иридий настолько близки по плотности, что для сравнения нужны очень точные измерения.",
  77: "Слой, обогащённый иридием, помог связать массовое вымирание в конце мелового периода с падением астероида.",
  78: "До 2019 года международным эталоном килограмма служил цилиндр из сплава платины и иридия.",
  79: "Тончайший лист золота пропускает свет. Если смотреть сквозь него, можно увидеть зеленовато-голубой оттенок.",
  80: "У ртути особенно высокое поверхностное натяжение, поэтому её капли легко принимают почти шарообразную форму.",
  81: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 11,8 кг.",
  82: "Содержание изотопов свинца в древних минералах помогает геологам определять их возраст.",
  83: "Если представить куб из этого вещества со стороной 10 см, его масса по табличной плотности составила бы около 9,81 кг.",
  84: "Первые два радиоактивных элемента, о которых супруги Кюри сообщили в 1898 году, — полоний и радий. Между ними в таблице три клетки.",
  85: "В группе галогенов астат стоит между йодом и теннессином. Ни у одного из двух нижних элементов этой группы нет стабильного изотопа.",
  86: "Радон образуется в цепочках распада других элементов и может выходить из горных пород в воздух.",
  87: "Франций завершает вертикальный ряд щелочных металлов, который начинается с лития. Это первый элемент седьмого периода.",
  88: "Радий и барий так похожи по химическим свойствам, что их разделение стало одной из главных трудностей для исследователей.",
  89: "Актиний дал название целому ряду элементов — актиноидам, которые обычно выносят в нижнюю строку таблицы.",
  90: "Имя тория пришло из скандинавской мифологии. Элемент назвали в честь бога грома Тора.",
  91: "Название протактиния означает «предшественник актиния». При распаде протактиния-231 образуется актиний-227.",
  92: "Два природных изотопа урана дают геологам две независимые шкалы времени для датировки одного кристалла циркона.",
  93: "В таблице нептуний стал первым элементом за ураном. Отсюда термин «трансурановые элементы» для всех атомов с числом протонов больше 92.",
  94: "Тепло от распада плутония-238 снабжало энергией космические аппараты «Вояджер» вдали от Солнца.",
  95: "Крошечные количества америция-241 работают в некоторых датчиках дыма: его излучение ионизирует воздух.",
  96: "Имя кюрия увековечило сразу двух учёных — Марию и Пьера Кюри.",
  97: "Символ Bk отличает берклий от бора B и брома Br. В латинском названии Berkelium буква k взята из середины слова.",
  98: "В портативных источниках нейтронов калифорний-252 помогает исследовать состав горных пород.",
  99: "Эйнштейний впервые обнаружили одновременно с фермием. Их порядковые номера отличаются на единицу.",
  100: "Название фермия напоминает об Энрико Ферми, который получил Нобелевскую премию по физике в 1938 году.",
  101: "На момент открытия менделевия исследователи располагали лишь считаными атомами нового элемента.",
  102: "Нобелий находится в одном столбце вынесенных рядов с иттербием. Оба могут проявлять степень окисления +2.",
  103: "Имя лоуренсия связано с Эрнестом Лоуренсом, изобретателем циклотрона — ускорителя заряженных частиц.",
  104: "Резерфордий открывает ряд переходных металлов седьмого периода. В его группе находятся титан, цирконий и гафний.",
  105: "В старых публикациях встречается обозначение Ha от названия «ганий». Сегодня за элементом 105 закреплён символ Db.",
  106: "В группе сиборгия расположены хром, молибден и вольфрам. Сравнить их можно даже тогда, когда у исследователей есть лишь отдельные атомы сиборгия.",
  107: "Борий назван в честь Нильса Бора. В его модели атома электрон мог занимать лишь определённые энергетические уровни.",
  108: "Хассий образует летучий оксид. Это роднит его с осмием, расположенным в той же группе.",
  109: "Лиза Мейтнер, чьё имя носит элемент, вместе с Отто Фришем объяснила деление атомного ядра.",
  110: "Дармштадтий назван в честь немецкого города, где также открыли соседние рентгений и коперниций.",
  111: "Вильгельм Рентген, в честь которого назвали этот элемент, стал первым лауреатом Нобелевской премии по физике.",
  112: "От Коперника элементу досталось имя, а символ Cn выбрали после обсуждения первоначального варианта Cp.",
  113: "Нихоний стал первым элементом, право на открытие которого международная комиссия признала за группой из Азии.",
  114: "Временный символ флеровия Uuq составили из первых букв корней, означающих «один», «один», «четыре».",
  115: "До утверждения постоянного имени элемент обозначали Uup. Три буквы соответствовали цифрам 1, 1 и 5 в его порядковом номере.",
  116: "В шестнадцатой группе у ливермория есть знакомые соседи по столбцу — кислород, сера и селен. Этот ряд называют халькогенами.",
  117: "Временное название элемента было «унунсептий», а обозначение — Uus. Они кодировали число 117.",
  118: "В последней клетке таблицы стоит самый тяжёлый представитель группы гелия и неона. Каким он выглядел бы в большом количестве, пока можно лишь рассчитать.",
};
const elementPhotos = <int, (String, String)>{
  1: (
    "User:Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/hydrogen.php",
    "https://upload.wikimedia.org/wikipedia/commons/d/d9/Hydrogenglow.jpg",
  ),
  10: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/neon.php",
    "https://upload.wikimedia.org/wikipedia/commons/f/f8/Neon-glow.jpg",
  ),
  11: (
    "The original uploader was Dnn87 at English Wikipedia., CC BY-SA 3.0 <https://creativecommons.org/licenses/by-sa/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/2/27/Na_%28Sodium%29.jpg",
  ),
  12: (
    "Warut Roonguthai, CC BY-SA 3.0 <https://creativecommons.org/licenses/by-sa/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/3/3f/Magnesium_crystals.jpg",
  ),
  13: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/aluminium.php ",
    "https://upload.wikimedia.org/wikipedia/commons/3/3e/Aluminium.jpg",
  ),
  14: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/silicon.php",
    "https://upload.wikimedia.org/wikipedia/commons/2/2c/Silicon.jpg",
  ),
  15: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/phosphorus.php",
    "https://upload.wikimedia.org/wikipedia/commons/6/6d/Phosphorus-purple.jpg",
  ),
  16: (
    "James St. John, CC BY 2.0 <https://creativecommons.org/licenses/by/2.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/2/23/Native_sulfur_%28Vodinskoe_Deposit%3B_quarry_near_Samara%2C_Russia%29_9.jpg",
  ),
  17: (
    "Benjah-bmm27, Public domain, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/9/9a/Chlorine-sample-flip.jpg",
  ),
  18: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/argon.php",
    "https://upload.wikimedia.org/wikipedia/commons/5/53/Argon-glow.jpg",
  ),
  19: (
    "Dnn87, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/b/b3/Potassium.JPG",
  ),
  2: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/helium.php",
    "https://upload.wikimedia.org/wikipedia/commons/0/00/Helium-glow.jpg",
  ),
  20: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/calcium.php",
    "https://upload.wikimedia.org/wikipedia/commons/7/72/Calcium.jpg",
  ),
  21: (
    "JanDerChemiker, CC BY-SA 3.0 <https://creativecommons.org/licenses/by-sa/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/f/f5/Scandium%2C_Sc.jpg",
  ),
  22: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/titanium.php",
    "https://upload.wikimedia.org/wikipedia/commons/e/ec/Titanium.jpg",
  ),
  23: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/vanadium.php",
    "https://upload.wikimedia.org/wikipedia/commons/0/0a/Vanadium-pieces.jpg",
  ),
  24: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/chromium.php",
    "https://upload.wikimedia.org/wikipedia/commons/a/a1/Chromium.jpg",
  ),
  25: (
    "W. Oelen, CC BY-SA 3.0 <https://creativecommons.org/licenses/by-sa/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/6/64/Manganese_element.jpg",
  ),
  26: (
    "Chemical ELements A Virtual Museum, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0> source: https://images-of-elements.com/iron.php",
    "https://images-of-elements.com/iron-2.jpg",
  ),
  27: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/cobalt.php",
    "https://upload.wikimedia.org/wikipedia/commons/6/62/Cobalt_ore_2.jpg",
  ),
  28: (
    "Materialscientist at English Wikipedia, CC BY-SA 3.0 <https://creativecommons.org/licenses/by-sa/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/5/57/Nickel_chunk.jpg",
  ),
  29: (
    "Native_Copper_Macro_Digon3.jpg: 'Jonathan Zander (Digon3)' derivative work: Materialscientist, CC BY-SA 2.5 <https://creativecommons.org/licenses/by-sa/2.5>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/f/f0/NatCopper.jpg",
  ),
  3: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/lithium.php",
    "https://upload.wikimedia.org/wikipedia/commons/e/e2/0.5_grams_lithium_under_argon.jpg",
  ),
  30: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/zinc.php",
    "https://upload.wikimedia.org/wikipedia/commons/b/ba/Zinc_%2830_Zn%29.jpg",
  ),
  31: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/gallium.php",
    "https://upload.wikimedia.org/wikipedia/commons/b/b1/Solid_gallium_%28Ga%29.jpg",
  ),
  32: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/germanium.php",
    "https://upload.wikimedia.org/wikipedia/commons/0/08/Polycrystalline-germanium.jpg",
  ),
  33: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/arsenic.php",
    "https://upload.wikimedia.org/wikipedia/commons/3/3b/Arsenic_%2833_As%29.jpg",
  ),
  34: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/selenium.php",
    "https://upload.wikimedia.org/wikipedia/commons/7/7f/Selenium.jpg",
  ),
  35: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/bromine.php",
    "https://upload.wikimedia.org/wikipedia/commons/8/87/Bromine-ampoule.jpg",
  ),
  36: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/krypton.php",
    "https://upload.wikimedia.org/wikipedia/commons/9/9c/Krypton-glow.jpg",
  ),
  37: (
    "Dnn87, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/c/c9/Rb5.JPG",
  ),
  38: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/strontium.php",
    "https://upload.wikimedia.org/wikipedia/commons/8/84/Strontium-1.jpg",
  ),
  39: (
    "Jan Anskeit, CC BY-SA 4.0 <https://creativecommons.org/licenses/by-sa/4.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/9/90/Piece_of_Yttrium.jpg",
  ),
  4: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/beryllium.php",
    "https://upload.wikimedia.org/wikipedia/commons/e/e2/Beryllium_%28Be%29.jpg",
  ),
  40: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/zirconium.php",
    "https://upload.wikimedia.org/wikipedia/commons/1/1d/Zirconium-pieces.jpg",
  ),
  41: (
    "Mauro Cateb, CC BY-SA 3.0 <https://creativecommons.org/licenses/by-sa/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/c/c2/Niobium_strips.JPG",
  ),
  42: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/molybdenum.php",
    "https://upload.wikimedia.org/wikipedia/commons/f/f0/Molybdenum.jpg",
  ),
  43: (
    "GFDL, CC BY-SA 4.0 <https://creativecommons.org/licenses/by-sa/4.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/a/ab/Technetium-sample-cropped.jpg",
  ),
  44: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/ruthenium.php",
    "https://upload.wikimedia.org/wikipedia/commons/a/a8/Ruthenium_crystal.jpg",
  ),
  45: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/rhodium.php",
    "https://upload.wikimedia.org/wikipedia/commons/5/54/Rhodium_%28Rh%29.jpg",
  ),
  46: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/palladium.php",
    "https://upload.wikimedia.org/wikipedia/commons/d/d7/Palladium_%2846_Pd%29.jpg",
  ),
  47: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: http://images-of-elements.com/silver.php",
    "https://upload.wikimedia.org/wikipedia/commons/e/e4/Silver-nugget.jpg",
  ),
  48: (
    "Chemical Elements A Virtual Museum under a Creative Commons Attribution 3.0 Unported License, source: https://images-of-elements.com/cadmium.php",
    "https://images-of-elements.com/cadmium-4.jpg",
  ),
  49: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: http://images-of-elements.com/indium.php",
    "https://images-of-elements.com/indium-2.jpg",
  ),
  5: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/boron.php",
    "https://upload.wikimedia.org/wikipedia/commons/a/a2/Boron.jpg",
  ),
  50: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: http://images-of-elements.com/tin.php",
    "https://upload.wikimedia.org/wikipedia/commons/6/6a/Tin-2.jpg",
  ),
  51: (
    "Unknown authorUnknown author, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/antimony.php",
    "https://upload.wikimedia.org/wikipedia/commons/5/5c/Antimony-4.jpg",
  ),
  52: (
    "Unknown authorUnknown author, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/tellurium.php",
    "https://upload.wikimedia.org/wikipedia/commons/c/c1/Tellurium2.jpg",
  ),
  53: (
    "Benjah-bmm27, Public domain, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/c/c2/Iodine-sample.jpg",
  ),
  54: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/xenon.php",
    "https://upload.wikimedia.org/wikipedia/commons/5/5d/Xenon-glow.jpg",
  ),
  55: (
    "Dnn87 Contact email: Dnn87yahoo.dk, CC BY-SA 3.0 <https://creativecommons.org/licenses/by-sa/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/3/3d/Cesium.jpg",
  ),
  56: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/barium.php",
    "https://upload.wikimedia.org/wikipedia/commons/f/f5/Barium_%2856_Ba%29.jpg",
  ),
  57: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/lanthanum.php",
    "https://upload.wikimedia.org/wikipedia/commons/f/f7/Lanthanum.jpg",
  ),
  58: (
    "Jurii, CC BY 1.0 <https://creativecommons.org/licenses/by/1.0>, via Wikimedia Commons, source: https://images-of-elements.com/cerium.php",
    "https://upload.wikimedia.org/wikipedia/commons/0/0d/Cerium2.jpg",
  ),
  59: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/praseodymium.php",
    "https://upload.wikimedia.org/wikipedia/commons/c/c7/Praseodymium.jpg",
  ),
  6: (
    "Texas Lane, CC BY-SA 4.0 <https://creativecommons.org/licenses/by-sa/4.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/6/68/Pure_Carbon.png",
  ),
  60: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/neodymium.php",
    "https://upload.wikimedia.org/wikipedia/commons/c/c9/Neodymium_%2860_Nd%29.jpg",
  ),
  62: (
    "Unknown authorUnknown author, CC BY 1.0 <https://creativecommons.org/licenses/by/1.0>, via Wikimedia Commons, source: https://images-of-elements.com/samarium.php",
    "https://upload.wikimedia.org/wikipedia/commons/8/88/Samarium-2.jpg",
  ),
  63: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/europium.php",
    "https://upload.wikimedia.org/wikipedia/commons/6/6a/Europium.jpg",
  ),
  64: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/gadolinium.php",
    "https://upload.wikimedia.org/wikipedia/commons/c/c2/Gadolinium-2.jpg",
  ),
  65: (
    "Unknown authorUnknown author, CC BY 1.0 <https://creativecommons.org/licenses/by/1.0>, via Wikimedia Commons, source: https://images-of-elements.com/terbium.php",
    "https://upload.wikimedia.org/wikipedia/commons/9/9a/Terbium-2.jpg",
  ),
  66: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/dysprosium.php",
    "https://upload.wikimedia.org/wikipedia/commons/5/55/Dysprosium-2.jpg",
  ),
  67: (
    "Unknown authorUnknown author, CC BY 1.0 <https://creativecommons.org/licenses/by/1.0>, via Wikimedia Commons, source: https://images-of-elements.com/holmium.php",
    "https://upload.wikimedia.org/wikipedia/commons/0/0a/Holmium2.jpg",
  ),
  68: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/erbium.php",
    "https://upload.wikimedia.org/wikipedia/commons/2/2a/Erbium-2.jpg",
  ),
  69: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/thulium.php",
    "https://upload.wikimedia.org/wikipedia/commons/6/6b/Thulium-2.jpg",
  ),
  7: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/nitrogen.php",
    "https://upload.wikimedia.org/wikipedia/commons/2/2d/Nitrogen-glow.jpg",
  ),
  70: (
    "Jurii, CC BY 1.0 <https://creativecommons.org/licenses/by/1.0>, via Wikimedia Commons, source: https://images-of-elements.com/ytterbium.php",
    "https://upload.wikimedia.org/wikipedia/commons/c/ce/Ytterbium-3.jpg",
  ),
  71: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/lutetium.php",
    "https://upload.wikimedia.org/wikipedia/commons/e/e8/Lutetium.jpg",
  ),
  72: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/hafnium.php",
    "https://upload.wikimedia.org/wikipedia/commons/1/17/Hafnium_%2872_Hf%29.jpg",
  ),
  73: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/tantalum.php",
    "https://upload.wikimedia.org/wikipedia/commons/6/61/Tantalum.jpg",
  ),
  74: (
    "Jurii, CC BY 1.0 <https://creativecommons.org/licenses/by/1.0>, via Wikimedia Commons, source: https://images-of-elements.com/tungsten.php",
    "https://upload.wikimedia.org/wikipedia/commons/c/c8/Tungsten_rod_with_oxidised_surface.jpg",
  ),
  75: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/rhenium.php",
    "https://upload.wikimedia.org/wikipedia/commons/d/d9/Pure_rhenium_bead%2C_arc_melted%2C_21_grams._Original_size_in_cm_-_1.5_x_1.7.jpg",
  ),
  76: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/osmium.php",
    "https://upload.wikimedia.org/wikipedia/commons/3/3c/Osmium-bead.jpg",
  ),
  77: (
    "Unknown authorUnknown author, CC BY 1.0 <https://creativecommons.org/licenses/by/1.0>, via Wikimedia Commons, source: https://images-of-elements.com/iridium.php",
    "https://upload.wikimedia.org/wikipedia/commons/a/a8/Iridium-2.jpg",
  ),
  78: (
    "Periodictableru, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/6/68/Platinum_crystals.jpg",
  ),
  79: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/gold.php",
    "https://upload.wikimedia.org/wikipedia/commons/8/8a/Gold_%2879_Au%29.jpg",
  ),
  8: (
    "Staff Sgt. Nika Glover, U.S. Air Force, Public domain, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/a/a0/Liquid_oxygen_in_a_beaker_%28cropped_and_retouched%29.jpg",
  ),
  80: (
    "Hi-Res Images of Chemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/mercury.php",
    "https://upload.wikimedia.org/wikipedia/commons/b/be/Hydrargyrum_%2880_Hg%29.jpg",
  ),
  81: (
    "Hi-Res Images ofChemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/thallium.php",
    "https://upload.wikimedia.org/wikipedia/commons/5/55/Thallium_%2881_Tl%29.jpg",
  ),
  82: (
    "Chemical Elements, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/lead.php",
    "https://upload.wikimedia.org/wikipedia/commons/6/63/Lead-2.jpg",
  ),
  83: (
    "Jurii, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons, source: https://images-of-elements.com/bismuth.php",
    "https://upload.wikimedia.org/wikipedia/commons/a/a5/Bismuth-2.jpg",
  ),
  84: (
    "Chemical ELements A Virtual Museum, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0> source: https://images-of-elements.com/polonium.php",
    "https://images-of-elements.com/polonium.jpg",
  ),
  85: (
    "Chemical ELements A Virtual Museum, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0> source: https://images-of-elements.com/astatine.php",
    "https://images-of-elements.com/astatine.jpg",
  ),
  86: (
    "Chemical ELements A Virtual Museum, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0> source: https://images-of-elements.com/radon.php",
    "https://images-of-elements.com/radon.jpg",
  ),
  87: (
    "Chemical ELements A Virtual Museum, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0> source: https://images-of-elements.com/francium.jpg",
    "https://images-of-elements.com/francium.jpg",
  ),
  88: (
    "grenadier, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/b/bb/Radium226.jpg",
  ),
  89: (
    "Oak Ridge National Laboratory, CC BY 2.0 <https://creativecommons.org/licenses/by/2.0>, via Wikimedia Commons, source: https://www.flickr.com/photos/oakridgelab/31481701837/",
    "https://upload.wikimedia.org/wikipedia/commons/2/27/Actinium_sample_%2831481701837%29.png",
  ),
  9: (
    "Fulvio314, CC BY-SA 3.0 <https://creativecommons.org/licenses/by-sa/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/2/2c/Fluoro_liquido_a_-196%C2%B0C_1.jpg",
  ),
  90: (
    "W. Oelen, CC BY-SA 3.0 <https://creativecommons.org/licenses/by-sa/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/f/f7/Thorium-1.jpg",
  ),
  91: (
    "ENERGY.GOV, Public domain, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/a/af/Protactinium-233.jpg",
  ),
  92: (
    "Unknown authorUnknown author, Public domain, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/b/b2/Ames_Process_uranium_biscuit.jpg",
  ),
  93: (
    "Los Alamos National Laboratory,, Public domain, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/e/e5/Neptunium2.jpg",
  ),
  95: (
    "Bionerd, CC BY 3.0 <https://creativecommons.org/licenses/by/3.0>, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/e/ee/Americium_microscope.jpg",
  ),
  97: (
    "ORNL, Department of Energy, Public domain, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/f/fc/Berkelium.jpg",
  ),
  98: (
    "United States Department of Energy (see File:Einsteinium.jpg), Public domain, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/9/93/Californium.jpg",
  ),
  99: (
    "Haire, R. G., US Department of Energy.Touched up by Materialscientist at en.wikipedia., Public domain, via Wikimedia Commons",
    "https://upload.wikimedia.org/wikipedia/commons/5/55/Einsteinium.jpg",
  ),
};
