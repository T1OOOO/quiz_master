part of 'main.dart';

// Illustrated selections from animals, atlas_media and picture_rare_plants.
const _insectsCards = <(String, String, String)>[
  (
    "Данаида монарх",
    "Monarch butterfly",
    "Знаменитая оранжево-чёрная бабочка, совершающая грандиозные трансконтинентальные миграции на расстояния до четырёх тысяч километров.",
  ),
  (
    "Голубой морфо",
    "Morpho peleides",
    "Крупная неотропическая бабочка с ослепительным сапфировым металлическим сиянием крыльев, обусловленным оптической дифракцией света.",
  ),
  (
    "Павлиноглазка атлас",
    "Attacus atlas",
    "Одна из крупнейших ночных бабочек мира с размахом крыльев до двадцати пяти сантиметров и верхушками в форме змеиных голов.",
  ),
  (
    "Бражник мёртвая голова",
    "Acherontia atropos",
    "Тяжёлая ночная бабочка со зловещим рисунком человеческого черепа на спинке, способная издавать громкий пронзительный писк.",
  ),
  (
    "Мадагаскарская урания",
    "Chrysiridia rhipheus",
    "Дневная эндемичная моль тропического острова с ослепительной радужной переливающейся палитрой крыльев, признанная одной из красивейших в мире.",
  ),
  (
    "Махаон",
    "Papilio machaon",
    "Ярко-жёлтый дневной парусник с чёрным узором, длинными хвостиками на задних крыльях и алыми глазчатыми пятнами.",
  ),
  (
    "Аполлон",
    "Parnassius apollo",
    "Редкий высокогорный парусник с полупрозрачными дымчатыми краями крыльев и ярко-красными круглыми пятнами с белым центром.",
  ),
  (
    "Жук-геркулес",
    "Hercules beetle",
    "Гигантский тропический жук-носорог с колоссальным зазубренным головным рогом, способный поднимать грузы во много раз тяжелее себя.",
  ),
  (
    "Жук-голиаф",
    "Goliathus goliatus",
    "Массивный африканский представитель бронзовок с контрастным бархатистым панцирем, считающийся одним из тяжелейших насекомых на Земле.",
  ),
  (
    "Жук-олень",
    "Lucanus cervus",
    "Крупнейший жук европейской фауны с гипертрофированными каштановыми верхними челюстями, напоминающими ветвистые короны лесных копытных.",
  ),
  (
    "Дровосек-титан",
    "Titan beetle",
    "Колоссальный обитатель амазонских дождевых лесов с челюстями, способными легко перекусить деревянный карандаш пополам.",
  ),
  (
    "Священный скарабей",
    "Scarabaeus sacer",
    "Знаменитый жук-навозник Средиземноморья, скатывающий идеальные шары из органики и транспортирующий их строго с востока на запад.",
  ),
  (
    "Жук-бомбардир",
    "Brachinus crepitans",
    "Удивительное членистоногое, защищающееся серией микровзрывов кипящей химической смеси температурой в сто градусов Цельсия.",
  ),
  (
    "Семиточечная божья коровка",
    "Coccinella septempunctata",
    "Широко распространённый полезный хищный жук с ярко-красными надкрыльями, семью чёрными крапинками и неутомимым аппетитом к тле.",
  ),
  (
    "Обыкновенный светляк",
    "Lampyris nocturna",
    "Удивительное членистоногое, чьи бескрылые личинокоподобные самки по ночам испускают ровное холодное зеленоватое биолюминесцентное сияние.",
  ),
  (
    "Медоносная пчела",
    "Western honey bee",
    "Важнейшее общественное перепончатокрылое-опылитель, производящее воск и общающееся с сородичами с помощью сложного фигурного танца.",
  ),
  (
    "Земляной шмель",
    "Bombus terrestris",
    "Крупное мохнатое общественное перепончатокрылое с жёлто-чёрными полосами и белым кончиком брюшка, способное летать при низких температурах.",
  ),
  (
    "Азиатский гигантский шершень",
    "Asian giant hornet",
    "Крупнейшая оса в мире с размахом крыльев более семи сантиметров, полусантиметровым жалом и высокотоксичным нервно-паралитическим ядом.",
  ),
  (
    "Муравей-листорез",
    "Atta cephalotes",
    "Тропическое общественное перепончатокрылое, срезающее кусочки зелени для культивирования подземных грибных плантаций.",
  ),
  (
    "Медовый муравей",
    "Myrmecocystus mexicanus",
    "Пустынный подземный обитатель, чья особая каста рабочих превращается в живые бочонки для долгосрочного хранения сладкого цветочного сиропа.",
  ),
  (
    "Муравей-пуля",
    "Paraponera clavata",
    "Крупный хищный обитатель неотропических лесов, чей ужасающий по силе укол сопоставим по боли с огнестрельным ранением.",
  ),
  (
    "Обыкновенный богомол",
    "European mantis",
    "Засадный хищник с треугольной подвижной головой, хватательными шипованными передними лапами и позой, напоминающей молитвенную.",
  ),
  (
    "Орхидейный богомол",
    "Hymenopus coronatus",
    "Богомол из тропиков Азии, чьё полупрозрачное розово-белое тело неотличимо от лепестков цветка.",
  ),
  (
    "Гигантский палочник",
    "Phobaeticus chani",
    "Один из длиннейших представителей класса насекомых на планете, мастерски маскирующийся под сухую древесную ветку.",
  ),
  (
    "Дозорщик-император",
    "Anax imperator",
    "Крупнейшая европейская разнокрылая стрекоза с сапфирово-зелёным брюшком, выдающимися фасеточными глазами и непревзойдённой маневренностью полёта.",
  ),
  (
    "Пустынная саранча",
    "Desert locust",
    "Опаснейшее стайное прямокрылое насекомое, способное образовывать многомиллиардные тучи и уничтожать всю растительность на тысячах квадратных километров.",
  ),
  (
    "Периодическая цикада",
    "Magicicada septendecim",
    "Удивительное североамериканское членистоногое, проводящее под землёй тринадцать или семнадцать лет и синхронно выходящее миллионными массами.",
  ),
  (
    "Гигантская уэта",
    "Deinacrida heteracantha",
    "Реликтовое бескрылое новозеландское прямокрылое колоссальных размеров, занявшее экологическую нишу мелких грызунов на изолированных островах.",
  ),
];
const _marineCards = <(String, String, String)>[
  (
    "Оцеллярис",
    "Amphiprion ocellaris",
    "Морская рыба Amphiprion ocellaris, связанная с актиниями.",
  ),
  (
    "Большая белая акула",
    "Great white shark",
    "Крупнейшая современная хищная рыба планеты: достигает длины свыше шести метров и развивает силу укуса челюстей до 18 тысяч ньютонов.",
  ),
  (
    "Китовая акула",
    "Whale shark",
    "Крупнейшая рыба на Земле: длина мирного гиганта достигает 18–20 метров при массе более 20 тонн, а питается она исключительно микроскопическим планктоном.",
  ),
  (
    "Гигантская акула-молот",
    "Great hammerhead",
    "Уникальная Т-образная голова («цефалофойл») обеспечивает панорамный обзор на 360 градусов и работает как подводное гидродинамическое антикрыло при маневрах.",
  ),
  (
    "Гигантский морской дьявол",
    "Giant oceanic manta ray",
    "Крупнейший скат планеты с размахом грудных плавников-крыльев до девяти метров и массой до трех тонн, обладающий самым большим мозгом среди всех рыб.",
  ),
  (
    "Атлантический голубой тунец",
    "Atlantic bluefin tuna",
    "Торпедообразный океанический гигант весом до 700 килограммов, развивающий скорость до 70 км/ч благодаря убирающимся в пазы плавникам и жесткому серповидному хвосту.",
  ),
  (
    "Индо-тихоокеанский парусник",
    "Indo-Pacific sailfish",
    "Официально признан быстрейшей рыбой Мирового океана, способной развивать в стремительном броске за косяком добычи скорость свыше 100 км/ч.",
  ),
  (
    "Обыкновенная рыба-луна",
    "Ocean sunfish",
    "Тяжелейшая костная рыба на планете: уплощенное дисковидное тело без типичного хвоста достигает массы свыше двух тонн при диаметре более трех метров.",
  ),
  (
    "Латимерия",
    "West Indian Ocean coelacanth",
    "Сенсационное «живое ископаемое»: палеонтологи считали кистеперых рыб полностью вымершими более 66 миллионов лет назад, пока живую особь случайно не выловили в 1938 году.",
  ),
  (
    "Лиственный морской дракон",
    "Leafy seadragon",
    "Обитатель южных морей Австралии: все его тело покрыто полупрозрачными кожистыми выростами, в точности копирующими слоевища бурых водорослей.",
  ),
  (
    "Обыкновенный морской конёк",
    "Lined seahorse",
    "Единственная группа животных на планете, у которой истинную беременность вынашивает самец: он принимает икру в брюшную сумку и рожает полностью сформированных мальков.",
  ),
  (
    "Крылатка-зебра",
    "Red lionfish",
    "Обитатель коралловых рифов с роскошными веерообразными плавниками, несущими в жестких иглах нервно-паралитический яд смертельно опасный для рыб и мучительный для человека.",
  ),
  (
    "Мандаринка",
    "Synchiropus splendidus",
    "Одна из редчайших рыб планеты, чей насыщенный синий цвет обусловлен не преломлением света, а истинным синим клеточным пигментом (цианофорами).",
  ),
  (
    "Бурый скалозуб",
    "Takifugu rubripes",
    "Основа культового японского деликатеса фугу: внутренние органы содержат смертельный нейротоксин тетродотоксин, который в 1200 раз ядовитее цианистого калия.",
  ),
  (
    "Двукрылая летучая рыба",
    "Exocoetus volitans",
    "Способна выпрыгивать из океанских волн и парить над водой на широких крыловидных грудных плавниках на расстояние до 400 метров со скоростью свыше 60 км/ч.",
  ),
  (
    "Глубоководный удильщик",
    "Humpback anglerfish",
    "Обитатель километровых глубин океана с модифицированным лучом плавника («иллицием»), на конце которого светится фонарик с биолюминесцентными бактериями.",
  ),
  (
    "Красная рыба-рука",
    "Red handfish",
    "Рыба опирается на грудные плавники и перемещается по морскому дну. Известные природные популяции находятся у Тасмании.",
  ),
  (
    "Акула-домовой",
    "Goblin shark",
    "У глубоководной акулы длинное уплощённое рыло и вытягивающиеся вперёд челюсти.",
  ),
  (
    "Большеротая акула",
    "Megamouth shark",
    "Пасть большеротой акулы находится ближе к концу головы, чем у многих других акул.",
  ),
  (
    "Зебровая акула",
    "Zebra shark",
    "У молодых акул светлые полосы на тёмном фоне, а у взрослых на светлой коже видны тёмные пятна.",
  ),
  (
    "Европейский морской ангел",
    "Squatina squatina",
    "Широкие грудные плавники и плоское тело помогают акуле скрываться на песчаном дне.",
  ),
  (
    "Гренландская полярная акула",
    "Greenland shark",
    "Этот вид встречается в холодных водах Северной Атлантики и Арктики.",
  ),
  (
    "Обыкновенная песчаная акула",
    "Sand tiger shark",
    "Длинные узкие зубы видны даже при почти закрытой пасти.",
  ),
  (
    "Рифовая манта",
    "Reef manta ray",
    "У рта манты есть парные головные лопасти, которые направляют воду с пищей.",
  ),
];
const _freshwaterCards = <(String, String, String)>[
  (
    "Золотая рыбка",
    "Goldfish",
    "Пресноводная рыба Carassius auratus; в неволе встречаются красная, чёрная и серебристая окраски.",
  ),
  (
    "Сиамский петушок",
    "Siamese fighting fish",
    "Лабиринтовая рыбка, способная дышать атмосферным воздухом с поверхности воды и выживать в бедных растворенным кислородом рисовых чеках Юго-Восточной Азии.",
  ),
  (
    "Парчовый карп кои",
    "Koi",
    "Одомашненная декоративная форма амурского сазана, выведенная в Японии: отдельные элитные особи живут более ста лет и продаются на аукционах за миллионы долларов.",
  ),
  (
    "Золотая рыбка телескоп",
    "Telescope (goldfish)",
    "Искусственно выведенная аквариумная форма с характерными крупными выпуклыми глазами шарообразной или конической формы, выступающими по бокам головы.",
  ),
  (
    "Золотая рыбка оранда",
    "Oranda",
    "Популярная порода с массивным зернистым наростом («вэнь») на темени и жаберных крышках, напоминающим спелую ягоду малины.",
  ),
  (
    "Флауэрхорн",
    "Flowerhorn cichlid",
    "Искусственный межвидовой гибрид южноамериканских цихлид, выведенный в Малайзии и ценящийся за колоссальный жировой горб (кок) на голове самцов.",
  ),
  (
    "Гуппи",
    "Guppy",
    "Миниатюрная живородящая рыбка, целенаправленно расселенная по пресным водоемам тропиков планеты для борьбы с малярией благодаря поеданию личинок комаров.",
  ),
  (
    "Дискус",
    "Blue discus",
    "«Король аквариума» из бассейна Амазонки: родители выкармливают потомство питательным белковым секретом кожи, который мальки склевывают прямо с боков взрослых рыб.",
  ),
  (
    "Скалярия",
    "Pterophyllum scalare",
    "Изящная южноамериканская цихлида с треугольным полулунным телом и длинными нитевидными брюшными плавниками, служащими органами осязания.",
  ),
  (
    "Голубой неон",
    "Neon tetra",
    "Миниатюрная стайная рыбка верховий Амазонки с люминесцирующей бирюзовой полосой, ярко отражающей свет в темных «черных водах» лесных рек.",
  ),
  (
    "Данио-рерио",
    "Zebrafish",
    "Важнейший модельный организм современной медицины и генетики: разделяет с человеком около 70 процентов генов и обладает абсолютно прозрачным эмбрионом.",
  ),
  (
    "Зелёный меченосец",
    "Green swordtail",
    "Нижний луч хвостового плавника самца преобразован в длинный остроконечный отросток («меч»), служащий главным фактором привлекательности для самок.",
  ),
  (
    "Астронотус",
    "Astronotus ocellatus",
    "Крупная южноамериканская цихлида с темным глазчатым пятном в оранжевой кайме у основания хвоста, отпугивающим нападающих сзади хищников.",
  ),
  (
    "Азиатская арована",
    "Asian arowana",
    "«Рыба-дракон» восточной мифологии: самая дорогая декоративная рыба мира, элитные особи редких морф которой продаются за сотни тысяч долларов.",
  ),
  (
    "Электрический угорь",
    "Electric eel",
    "Пресноводная рыба амазонских рек, три специализированных органа которой способны генерировать электрический разряд напряжением до 860 вольт.",
  ),
  (
    "Обыкновенная пиранья",
    "Red-bellied piranha",
    "Знаменитый речной хищник с мощнейшими челюстями: треугольные кинжальные зубы смыкаются с точностью бритвенных лезвий, срезая куски плоти.",
  ),
  (
    "Арапайма",
    "Arapaima",
    "Древнейший пресноводный гигант Амазонки длиной до трех метров: плавательный пузырь преобразован в легкое, требуя глотка атмосферного воздуха каждые 15 минут.",
  ),
  (
    "Байкальская голомянка",
    "Baikal oilfish",
    "Эндемик озера Байкал, тело которого почти на 40 процентов состоит из чистого жира: полупрозрачная рыба не имеет чешуи и плавательного пузыря и буквально тает на солнце.",
  ),
  (
    "Карпозубик Дьявольской Дыры",
    "Devils Hole pupfish",
    "Естественная среда этого маленького карпозубика — один затопленный провал в штате Невада.",
  ),
  (
    "Гигантский пресноводный скат",
    "Giant freshwater stingray",
    "Крупный скат с широким плоским диском обитает в реках Юго-Восточной Азии.",
  ),
  (
    "Озёрный осётр",
    "Lake sturgeon",
    "Этот североамериканский осётр большую часть жизни проводит в пресной воде.",
  ),
  (
    "Американский веслонос",
    "American paddlefish",
    "Длинное рыло напоминает весло и несёт чувствительные рецепторы.",
  ),
  (
    "Гигантский меконгский сом",
    "Mekong giant catfish",
    "Этот крупный сом принадлежит речной системе Меконга.",
  ),
  (
    "Бабочковая амека",
    "Butterfly splitfin",
    "Самцы отличаются жёлтым краем хвостового плавника.",
  ),
  (
    "Зоогонетикус текила",
    "Zoogoneticus tequila",
    "У самца по краю хвоста проходит яркая оранжевая полоса.",
  ),
];
const _conifersCards = <(String, String, String)>[
  (
    "Воллемия благородная",
    "Wollemi pine",
    "Живые воллемии обнаружили в 1994 году в ущелье национального парка Воллеми. Древнюю линию хвойных до этого связывали только с ископаемыми находками.",
  ),
  (
    "Метасеквойя глиптостробовидная",
    "Dawn redwood",
    "Метасеквойя сбрасывает хвою осенью. С наступлением холодов её мягкая хвоя меняет цвет.",
  ),
  (
    "Секвойядендрон гигантский",
    "Giant sequoia",
    "У секвойядендрона толстый ствол и волокнистая кора. Его природные рощи растут на западном склоне Сьерра-Невады.",
  ),
  (
    "Агатис южный",
    "Kauri",
    "Агатис южный, или каури, образует массивный прямой ствол. Природные леса с каури находятся в северной части Северного острова Новой Зеландии.",
  ),
  (
    "Араукария пышная",
    "Araucaria luxurians",
    "Этот вид араукарии образует узкую крону и встречается главным образом на приморских участках.",
  ),
  (
    "Пихта сицилийская",
    "Abies nebrodensis",
    "Дикие деревья сохранились в высокогорной долине на Сицилии. Молодые деревья высаживают для восстановления популяции.",
  ),
  (
    "Пихта нумидийская",
    "Abies numidica",
    "У этого североафриканского вида прямостоячие шишки. Его естественный ареал ограничен горным массивом Бабор.",
  ),
  (
    "Тайвания криптомериевидная",
    "Taiwania cryptomerioides",
    "Молодые листья шиловидные. У взрослых веточек листья мельче и плотнее прижаты к побегу.",
  ),
  (
    "Акмопиле Панчера",
    "Acmopyle pancheri",
    "У этого подокарпового растения плоские листья. Семя при созревании сидит на мясистом основании.",
  ),
  (
    "Прумнопитис андский",
    "Prumnopitys andina",
    "Семена окружает мясистая оболочка. По виду структуры напоминают плоды, хотя дерево относится к хвойным.",
  ),
  (
    "Глиптостробус повислый",
    "Glyptostrobus pensilis",
    "Дерево растёт на заболоченной почве и может формировать выступающие над поверхностью корни.",
  ),
  (
    "Австроцедрус чилийский",
    "Austrocedrus chilensis",
    "У этого дерева мелкие чешуевидные листья. В Патагонии оно встречается по обе стороны Анд.",
  ),
  (
    "Араукария чилийская",
    "Araucaria araucana",
    "Жёсткие треугольные листья густо покрывают ветви. У старых деревьев крона распластана наверху.",
  ),
  (
    "Куннингамия Кониси",
    "Cunninghamia konishii",
    "Этот вид узнаваем по плоским заострённым листьям. Он связан с горными лесами.",
  ),
  (
    "Кипарис Гуадалупе",
    "Cupressus guadalupensis",
    "Дерево образует небольшие округлые шишки. Восстановление популяции стало возможным после удаления одичавших коз с острова.",
  ),
  (
    "Сосна Торрея",
    "Pinus torreyana",
    "Длинные хвоинки собраны в пучки по пять. У прибрежных деревьев ветви часто наклонены из-за ветра.",
  ),
  (
    "Сосна Мартинеса",
    "Pinus maximartinezii",
    "Очень крупные шишки содержат тяжёлые семена, похожие на крупные орешки.",
  ),
  (
    "Пихта Фразера",
    "Abies fraseri",
    "Маленькие шишки стоят вверх. Из-под их чешуек выступают заметные прицветники.",
  ),
  (
    "Пихта гватемальская",
    "Abies guatemalensis",
    "Эта пихта растёт на значительной высоте в тропических широтах.",
  ),
  (
    "Араукария Бидвилла",
    "Araucaria bidwillii",
    "Зрелые шишки очень крупные и тяжёлые. После созревания они распадаются и высвобождают семена.",
  ),
  (
    "Араукария колонновидная",
    "Araucaria columnaris",
    "У этого дерева узкая вытянутая крона. Его часто выращивают за пределами естественного ареала.",
  ),
  (
    "Ель сербская",
    "Picea omorika",
    "От других елей её отличают узкая крона и светлые полосы на нижней стороне хвои.",
  ),
  (
    "Ель Бревера",
    "Picea breweriana",
    "У зрелых деревьев боковые веточки длинно свисают вниз, образуя характерные занавеси.",
  ),
  (
    "Ель тайваньская",
    "Picea morrisonicola",
    "Это ель с очень ограниченным природным ареалом. Её шишки свисают с веток.",
  ),
  (
    "Микробиота перекрёстнопарная",
    "Microbiota decussata",
    "Низкий хвойный кустарник распластывается по каменистым склонам. Его чешуйчатые листья могут бронзоветь зимой.",
  ),
  (
    "Фицройя кипарисовидная",
    "Fitzroya cupressoides",
    "У этого долговечного дерева мелкие чешуйчатые листья и толстая красноватая кора.",
  ),
  (
    "Тетраклинис членистый",
    "Tetraclinis articulata",
    "На округлой шишке заметны четыре крупные чешуи.",
  ),
  (
    "Кипарис Дюпре",
    "Cupressus dupreziana",
    "Дикие деревья растут среди сахарских скал в редких участках, где накапливается влага.",
  ),
  (
    "Можжевельник кедровый",
    "Juniperus cedrus",
    "Этот островной можжевельник образует красновато-коричневые шишкоягоды и колючие игловидные листья.",
  ),
];
const _flowersCards = <(String, String, String)>[
  (
    "Аморфофаллус титанический",
    "Titan arum",
    "Запах разлагающейся органики привлекает насекомых-опылителей. Внутри покрывала множество мелких цветков расположено на общем початке.",
  ),
  (
    "Непентес Раджа",
    "Rajah pitcher plant",
    "На концах листьев образуются крупные кувшины-ловушки. Крышечка нависает над устьем, а жидкость находится внутри кувшина.",
  ),
  (
    "Франклиния алатамаха",
    "Franklin tree",
    "Франклинию обнаружили у реки Алтамаха в Джорджии. Дерево узнают по белым цветкам с жёлтыми тычинками.",
  ),
  (
    "Амборелла волосистоножковая",
    "Amborella",
    "У амбореллы невзрачные мелкие цветки. Её родство с другими покрытосеменными помогает учёным исследовать раннюю эволюцию цветковых растений.",
  ),
  (
    "Медузагина супротивнолистная",
    "Jellyfish tree",
    "Название «дерево-медуза» связано с формой зрелого раскрытого плода. На фотографии запечатлены бутоны и цветки.",
  ),
  (
    "Кофе узколистный",
    "Stenophylla coffee",
    "Кофе узколистный — один из диких родственников арабики и робусты. Кью изучает образцы этого вида в Сьерра-Леоне.",
  ),
  (
    "Кокия Кука",
    "Kokia cookei",
    "Красноцветковое дерево сохранилось в культуре благодаря прививкам на родственные растения.",
  ),
  (
    "Гибискус Клея",
    "Hibiscus clayi",
    "У этого гавайского гибискуса красные лепестки и длинная выступающая колонка с тычинками.",
  ),
  (
    "Островной гибискус",
    "Hibiscus insularis",
    "Светлые цветки имеют заметную тёмную серединку и меняют окраску по мере старения.",
  ),
  (
    "Орхидея-призрак",
    "Dendrophylax lindenii",
    "У растения почти нет заметных листьев. Зелёные корни прикрепляются к коре и участвуют в фотосинтезе.",
  ),
  (
    "Венерин башмачок Ротшильда",
    "Paphiopedilum rothschildianum",
    "У цветка полосатая верхняя доля и длинные лепестки, отходящие почти горизонтально.",
  ),
  (
    "Орхидея дракула обезьянья",
    "Dracula simia",
    "В некоторых ракурсах рисунок и форма цветка напоминают мордочку обезьяны.",
  ),
  (
    "Ванда голубая",
    "Vanda coerulea",
    "На голубовато-лиловых долях цветка заметен рисунок из пересекающихся жилок.",
  ),
  (
    "Кентуккийский венерин башмачок",
    "Cypripedium kentuckiense",
    "Светлая раздутая губа напоминает башмачок. Вокруг неё расположены узкие тёмные части цветка.",
  ),
  (
    "Красное дерево Святой Елены",
    "Trochetiopsis erythroxylon",
    "Растение относится к мальвовым. Оно сохранилось в культуре, хотя исчезло в природе.",
  ),
  (
    "Магнолия Цзэня",
    "Magnolia zenii",
    "У этого китайского дерева светлые душистые цветки раскрываются до появления листьев.",
  ),
  (
    "Магнолия Уилсона",
    "Magnolia wilsonii",
    "У поникающих белых цветков заметен контраст между светлыми долями и красноватыми тычинками.",
  ),
  (
    "Сарака ашока",
    "Saraca asoca",
    "Оранжевые и красные цветки собраны в плотные соцветия. Их яркую окраску дают лепестковидные чашелистики.",
  ),
  (
    "Лядвенец Бертло",
    "Lotus berthelotii",
    "Длинные красноватые цветки похожи на изогнутые птичьи клювы.",
  ),
  (
    "Канарская наперстянка",
    "Isoplexis canariensis",
    "Оранжевые трубчатые цветки собраны в вертикальные кисти.",
  ),
  (
    "Венерин башмачок настоящий",
    "Cypripedium calceolus",
    "Жёлтая мешковидная губа хорошо заметна между тёмными вытянутыми долями цветка.",
  ),
  (
    "Башмачок крупноцветковый",
    "Cypripedium macranthos",
    "Крупная округлая губа цветка часто окрашена в розовые или пурпурные тона.",
  ),
  (
    "Каттлея Трианы",
    "Cattleya trianae",
    "У типичных цветков светлые лепестки и контрастная пурпурная губа с жёлтым горлом.",
  ),
  (
    "Эвкалипт Моррисби",
    "Eucalyptus morrisbyi",
    "Вид имеет очень небольшой природный ареал. Молодые листья отличаются от взрослых формой и оттенком.",
  ),
  (
    "Эвкалипт цезия",
    "Eucalyptus caesia",
    "У дерева эффектные розоватые цветки. Кора отслаивается узкими лентами.",
  ),
  (
    "Банксия Брауна",
    "Banksia brownii",
    "Мелко рассечённые листья напоминают перья. Цветки образуют плотные вертикальные соцветия.",
  ),
];
const _natureCredits = <String, (String, String, String)>{
  "assets/quizipedia/media-animals-monarch_butterfly.jpg": (
    "https://commons.wikimedia.org/wiki/File:Monarch_Butterfly_Danaus_plexippus_Male_2664px.jpg",
    "Photo by and (c)2007 Derek Ramsey (Ram-Man) · GFDL 1.2",
    "https://animaldiversity.org/accounts/Danaus_plexippus/",
  ),
  "assets/quizipedia/media-animals-blue_morpho.jpg": (
    "https://commons.wikimedia.org/wiki/File:Blue_Morpho_Butterfly_at_University_of_Florida.jpg",
    "Terry Foote · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Morpho_peleides/",
  ),
  "assets/quizipedia/media-animals-atlas_moth.jpg": (
    "https://commons.wikimedia.org/wiki/File:Attacus_atlas_qtl3.jpg",
    "Quartl · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Attacus_atlas/",
  ),
  "assets/quizipedia/media-animals-deaths_head_hawkmoth.jpg": (
    "https://commons.wikimedia.org/wiki/File:Acherontia_atropos_MHNT_dos.jpg",
    "Didier Descouens · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Acherontia_atropos/",
  ),
  "assets/quizipedia/media-animals-madagascar_sunset_moth.jpg": (
    "https://commons.wikimedia.org/wiki/File:Urania_riphaeus_engraving.jpg",
    "Wikimedia Commons · Public domain",
    "https://animaldiversity.org/accounts/Chrysiridia_rhipheus/",
  ),
  "assets/quizipedia/media-animals-old_world_swallowtail.jpg": (
    "https://commons.wikimedia.org/wiki/File:PapilioMachaon2016_001.JPG",
    "Entomolo · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Papilio_machaon/",
  ),
  "assets/quizipedia/media-animals-apollo_butterfly.jpg": (
    "https://commons.wikimedia.org/wiki/File:Parnassius_apollo_Pirineus.JPG",
    "Hinox · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Parnassius_apollo/",
  ),
  "assets/quizipedia/media-animals-hercules_beetle.jpg": (
    "https://commons.wikimedia.org/wiki/File:Dynastes_hercules_ecuatorianus_MHNT.jpg",
    "Didier Descouens · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Dynastes_hercules/",
  ),
  "assets/quizipedia/media-animals-goliath_beetle.jpg": (
    "https://commons.wikimedia.org/wiki/File:Goliathus_goliatus_vol.jpg",
    "Didier Descouens · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Goliathus_goliatus/",
  ),
  "assets/quizipedia/media-animals-stag_beetle.jpg": (
    "https://commons.wikimedia.org/wiki/File:Lucanus_cervus.jpg",
    "J.F. Gaffard · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Lucanus_cervus/",
  ),
  "assets/quizipedia/media-animals-titan_beetle.jpg": (
    "https://commons.wikimedia.org/wiki/File:Titanus_giganteus_MHNT.jpg",
    "Didier Descouens · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Titanus_giganteus/",
  ),
  "assets/quizipedia/media-animals-sacred_scarab.jpg": (
    "https://commons.wikimedia.org/wiki/File:Scarabaeus.sacer.jpg",
    "Sarefo · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Scarabaeus_sacer/",
  ),
  "assets/quizipedia/media-animals-bombardier_beetle.jpg": (
    "https://commons.wikimedia.org/wiki/File:Carabidae_-_Brachinus_crepitans.JPG",
    "Hectonichus · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Brachinus_crepitans/",
  ),
  "assets/quizipedia/media-animals-seven_spot_ladybird.jpg": (
    "https://commons.wikimedia.org/wiki/File:7-Spotted-Ladybug-Coccinella-septempunctata-sq1.jpg",
    "Photographer: Dominik Stodulski Graphic Processing: User:MathKnight · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Coccinella_septempunctata/",
  ),
  "assets/quizipedia/media-animals-common_glow_worm.jpg": (
    "https://commons.wikimedia.org/wiki/File:Lampyris_noctiluca_(Linn%C3%A9,_1758)_Male_(24900864522).png",
    "Udo Schmidt from Deutschland · CC BY-SA 2.0",
    "https://animaldiversity.org/accounts/Lampyris_nocturna/",
  ),
  "assets/quizipedia/media-animals-western_honey_bee.jpg": (
    "https://commons.wikimedia.org/wiki/File:Apis_mellifera_Western_honey_bee.jpg",
    "Andreas Trepte · CC BY-SA 2.5",
    "https://animaldiversity.org/accounts/Apis_mellifera/",
  ),
  "assets/quizipedia/media-animals-buff_tailed_bumblebee.jpg": (
    "https://commons.wikimedia.org/wiki/File:Bombus_terrestris.jpg",
    "Marco Almbauer · CC0",
    "https://animaldiversity.org/accounts/Bombus_terrestris/",
  ),
  "assets/quizipedia/media-animals-asian_giant_hornet.jpg": (
    "https://commons.wikimedia.org/wiki/File:Vespa_mandarinia.jpg",
    "Gary Alpert · CC BY 2.5",
    "https://animaldiversity.org/accounts/Vespa_mandarinia/",
  ),
  "assets/quizipedia/media-animals-leafcutter_ant.jpg": (
    "https://commons.wikimedia.org/wiki/File:Atta_cephalotes-pjt.jpg",
    "Pjt56 · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Atta_cephalotes/",
  ),
  "assets/quizipedia/media-animals-honeypot_ant.jpg": (
    "https://commons.wikimedia.org/wiki/File:Myrmecocystus_mexicanus_casent0005421_profile_1.jpg",
    "AntWeb.org · CC BY 4.0",
    "https://animaldiversity.org/accounts/Myrmecocystus_mexicanus/",
  ),
  "assets/quizipedia/media-animals-bullet_ant.jpg": (
    "https://commons.wikimedia.org/wiki/File:Paraponera_clavata.jpg",
    "Hans Hillewaert · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Paraponera_clavata/",
  ),
  "assets/quizipedia/media-animals-european_mantis.jpg": (
    "https://commons.wikimedia.org/wiki/File:European_praying_mantis_(Mantis_religiosa)_green_female_Dobruja.jpg",
    "Charles J. Sharp · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Mantis_religiosa/",
  ),
  "assets/quizipedia/media-animals-orchid_mantis.jpg": (
    "https://commons.wikimedia.org/wiki/File:Mantis_Hymenopus_coronatus_6_Luc_Viatour.jpg",
    "Luc Viatour · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Hymenopus_coronatus/",
  ),
  "assets/quizipedia/media-animals-giant_stick_insect.jpg": (
    "https://commons.wikimedia.org/wiki/File:Dryococelus_australis_02_Pengo.jpg",
    "Wikimedia Commons · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Phobaeticus_chani/",
  ),
  "assets/quizipedia/media-animals-emperor_dragonfly.jpg": (
    "https://commons.wikimedia.org/wiki/File:Anax_imperator_qtl2.jpg",
    "Quartl · CC BY 3.0",
    "https://animaldiversity.org/accounts/Anax_imperator/",
  ),
  "assets/quizipedia/media-animals-desert_locust.jpg": (
    "https://commons.wikimedia.org/wiki/File:SGR_laying.jpg",
    "Christiaan Kooyman · Public domain",
    "https://animaldiversity.org/accounts/Schistocerca_gregaria/",
  ),
  "assets/quizipedia/media-animals-periodical_cicada.jpg": (
    "https://commons.wikimedia.org/wiki/File:Magicicada_septendecim-female_ventral.jpg",
    "peterwchen · CC BY 4.0",
    "https://animaldiversity.org/accounts/Magicicada_septendecim/",
  ),
  "assets/quizipedia/media-animals-giant_weta.jpg": (
    "https://commons.wikimedia.org/wiki/File:Deinacrida_heteracantha_(female)_Holotype_specimen_from_the_Auckland_Museum.jpg",
    "Auckland Museum · CC BY 4.0",
    "https://animaldiversity.org/accounts/Deinacrida_heteracantha/",
  ),
  "assets/quizipedia/media-animals-clownfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Clown_fish_in_the_Andaman_Coral_Reef.jpg",
    "Ritiks · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Amphiprion_ocellaris/",
  ),
  "assets/quizipedia/media-animals-great_white_shark.jpg": (
    "https://commons.wikimedia.org/wiki/File:White_shark.jpg",
    "Pterantula (Terry Goss) at en.wikipedia · CC BY 2.5",
    "https://www.britannica.com/animal/white-shark",
  ),
  "assets/quizipedia/media-animals-whale_shark.jpg": (
    "https://commons.wikimedia.org/wiki/File:Similan_Dive_Center_-_great_whale_shark.jpg",
    "Abe Khao Lak · CC BY-SA 4.0",
    "https://www.britannica.com/animal/whale-shark",
  ),
  "assets/quizipedia/media-animals-great_hammerhead.jpg": (
    "https://commons.wikimedia.org/wiki/File:Great_hammerhead2.jpg",
    "Albert kok · CC BY-SA 4.0",
    "https://www.britannica.com/animal/hammerhead-shark",
  ),
  "assets/quizipedia/media-animals-giant_oceanic_manta_ray.jpg": (
    "https://commons.wikimedia.org/wiki/File:Manta_birostris-Thailand4.jpg",
    "jon hanson from london, UK · CC BY-SA 2.0",
    "https://www.britannica.com/animal/manta-ray",
  ),
  "assets/quizipedia/media-animals-atlantic_bluefin_tuna.jpg": (
    "https://commons.wikimedia.org/wiki/File:Bluefin-big.jpg",
    "Unknown authorUnknown author · Public domain",
    "https://www.britannica.com/animal/bluefin-tuna",
  ),
  "assets/quizipedia/media-animals-indo_pacific_sailfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Istiophorus_platypterus_101956558.jpg",
    "Robert Webster · CC BY-SA 4.0",
    "https://www.britannica.com/animal/sailfish",
  ),
  "assets/quizipedia/media-animals-ocean_sunfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Mola_mola.jpg",
    "U.S. National Oceanic and Atmospheric Administration · Public domain",
    "https://www.britannica.com/animal/ocean-sunfish",
  ),
  "assets/quizipedia/media-animals-west_indian_ocean_coelacanth.jpg": (
    "https://commons.wikimedia.org/wiki/File:Coelacanth_off_Pumula_on_the_KwaZulu-Natal_South_Coast,_South_Africa,_on_22_November_2019.png",
    "Bruce A.S. Henderson · CC BY 4.0",
    "https://www.britannica.com/animal/coelacanth",
  ),
  "assets/quizipedia/media-animals-leafy_seadragon.jpg": (
    "https://commons.wikimedia.org/wiki/File:Leafy_Seadragon_on_Kangaroo_Island.jpg",
    "James Rosindell · CC BY-SA 4.0",
    "https://animals.sandiegozoo.org/animals/leafy-seadragon",
  ),
  "assets/quizipedia/media-animals-lined_seahorse.jpg": (
    "https://commons.wikimedia.org/wiki/File:Lined_Seahorse-_Hippocampus_erectus_(6042886100).jpg",
    "MattSullivan from Boston, MA, USA · CC BY 2.0",
    "https://animaldiversity.org/accounts/Hippocampus_erectus/",
  ),
  "assets/quizipedia/media-animals-red_lionfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Pterois_volitans_Manado-e_edit.jpg",
    "Photo by Jens Petersen, Edited by User:Olegiwit (cloned in part of fins) and Fir0002 (removed spots and noise) · CC BY 2.5",
    "https://www.britannica.com/animal/lionfish",
  ),
  "assets/quizipedia/media-animals-mandarin_dragonet.jpg": (
    "https://commons.wikimedia.org/wiki/File:Synchiropus_splendidus_2_Luc_Viatour.jpg",
    "Luc Viatour · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Synchiropus_splendidus/",
  ),
  "assets/quizipedia/media-animals-japanese_pufferfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Fugu_in_Tank.jpg",
    "Wikimedia Commons · CC BY-SA 3.0",
    "https://www.britannica.com/animal/pufferfish",
  ),
  "assets/quizipedia/media-animals-exocoetus_volitans.jpg": (
    "https://commons.wikimedia.org/wiki/File:Exvol_u0.gif",
    "Wikimedia Commons · Public domain",
    "https://www.britannica.com/animal/flying-fish",
  ),
  "assets/quizipedia/media-animals-humpback_anglerfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Humpback_anglerfish.png",
    "Wikimedia Commons · Public domain",
    "https://www.britannica.com/animal/anglerfish",
  ),
  "assets/quizipedia/rare-animal-red_handfish.webp": (
    "https://commons.wikimedia.org/wiki/File:CSIRO_ScienceImage_2535_The_Red_Handfish.jpg",
    "Mark Green/CSIRO Marine Research, CSIRO · Wikimedia Commons, уменьшено · CC BY 3.0",
    "https://en.wikipedia.org/wiki/Red_handfish",
  ),
  "assets/quizipedia/rare-animal-goblin_shark.webp": (
    "https://commons.wikimedia.org/wiki/File:Goblin_shark_(Mitsukurina_owstoni).jpg",
    "Michigan State University/USFWS · Wikimedia Commons, уменьшено · Public domain",
    "https://en.wikipedia.org/wiki/Goblin_shark",
  ),
  "assets/quizipedia/rare-animal-megamouth.webp": (
    "https://commons.wikimedia.org/wiki/File:Megamouth_shark_Megachasma_pelagios.jpg",
    "opencage · Wikimedia Commons, уменьшено · CC BY-SA 2.5",
    "https://en.wikipedia.org/wiki/Megamouth_shark",
  ),
  "assets/quizipedia/rare-animal-zebra_shark.webp": (
    "https://commons.wikimedia.org/wiki/File:Zebra_Shark_at_Sydney_Sea_Life_Aquarium.png",
    "Felix Frost-Savage · Wikimedia Commons, уменьшено · CC BY-SA 4.0",
    "https://en.wikipedia.org/wiki/Zebra_shark",
  ),
  "assets/quizipedia/rare-animal-angelshark.webp": (
    "https://commons.wikimedia.org/wiki/File:Squatina_squatina_120867948.jpg",
    "Julien Renoult · Wikimedia Commons, уменьшено · CC BY 4.0",
    "https://en.wikipedia.org/wiki/Squatina_squatina",
  ),
  "assets/quizipedia/rare-animal-greenland_shark.webp": (
    "https://commons.wikimedia.org/wiki/File:Somniosus_microcephalus_okeanos.jpg",
    "NOAA Okeanos Explorer Program · Wikimedia Commons, уменьшено · Public domain",
    "https://en.wikipedia.org/wiki/Greenland_shark",
  ),
  "assets/quizipedia/rare-animal-sandtiger_shark.webp": (
    "https://commons.wikimedia.org/wiki/File:Sand_tiger_shark_(Carcharias_taurus).jpg",
    "Bryce Watts-Parker · Wikimedia Commons, уменьшено · CC BY 4.0",
    "https://en.wikipedia.org/wiki/Sand_tiger_shark",
  ),
  "assets/quizipedia/rare-animal-reef_manta.webp": (
    "https://commons.wikimedia.org/wiki/File:Dharavandhoo_Thila_-_Manata_Black_Pearl.JPG",
    "Shiyam ElkCloner · Wikimedia Commons, уменьшено · CC BY-SA 3.0",
    "https://en.wikipedia.org/wiki/Reef_manta_ray",
  ),
  "assets/quizipedia/media-animals-goldfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Gold_fish1.jpg",
    "לינה אבוגוש · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Carassius_auratus/",
  ),
  "assets/quizipedia/media-animals-siamese_fighting_fish.jpg": (
    "https://commons.wikimedia.org/wiki/File:HM_Orange_M_Sarawut.jpg",
    "Daniella Vereeken · CC BY 2.0",
    "https://www.britannica.com/animal/Betta-splendens",
  ),
  "assets/quizipedia/media-animals-koi_carp.jpg": (
    "https://commons.wikimedia.org/wiki/File:Ojiya_Nishikigoi_no_Sato_ac_(3).jpg",
    "Asturio Cantabrio · CC BY-SA 4.0",
    "https://www.britannica.com/animal/koi",
  ),
  "assets/quizipedia/media-animals-telescope_goldfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Black_Moor_Fish.jpg",
    "Riyad Youssef · CC BY 2.5",
    "https://animaldiversity.org/accounts/Carassius_auratus/",
  ),
  "assets/quizipedia/media-animals-oranda_goldfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Orange_Oranda.jpg",
    "Lawrencekhoo · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Carassius_auratus/",
  ),
  "assets/quizipedia/media-animals-flowerhorn_cichlid.jpg": (
    "https://commons.wikimedia.org/wiki/File:Gallery_19_68_148247.jpg",
    "Inkpassion · CC BY-SA 3.0",
    "https://www.fishbase.se/summary/Flowerhorn.html",
  ),
  "assets/quizipedia/media-animals-guppy_fish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Guppy_pho_0048.jpg",
    "Per Harald Olsen · CC BY 3.0",
    "https://www.britannica.com/animal/guppy",
  ),
  "assets/quizipedia/media-animals-discus_fish.jpg": (
    "https://commons.wikimedia.org/wiki/File:%D0%9D%D0%B8%D0%BA%D0%BE%D0%BB%D0%B0%D0%B5%D0%B2%D1%81%D0%BA%D0%B8%D0%B9_%D0%B7%D0%BE%D0%BE%D0%BF%D0%B0%D1%80%D0%BA._%D0%90%D0%BA%D0%B2%D0%B0%D1%80%D0%B8%D1%83%D0%BC.8_-_panoramio.jpg",
    "mramorn · CC BY-SA 3.0",
    "https://www.britannica.com/animal/discus-fish",
  ),
  "assets/quizipedia/media-animals-freshwater_angelfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Pterophyllum_scalare_Natural_History_Museum_University_of_Pisa.jpg",
    "Mattia Nocciola · CC BY-SA 4.0",
    "https://www.britannica.com/animal/angelfish",
  ),
  "assets/quizipedia/media-animals-neon_tetra.jpg": (
    "https://commons.wikimedia.org/wiki/File:Neonsalmler_Paracheirodon_innesi.jpg",
    "Holger Krisp · CC BY 3.0",
    "https://animaldiversity.org/accounts/Paracheirodon_innesi/",
  ),
  "assets/quizipedia/media-animals-zebrafish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Zebrafisch.jpg",
    "Azul · Copyrighted free use",
    "https://www.britannica.com/animal/zebrafish",
  ),
  "assets/quizipedia/media-animals-green_swordtail.jpg": (
    "https://commons.wikimedia.org/wiki/File:DSC_0690_-_Edited.jpg",
    "Corydoras-adolfoi · CC BY-SA 4.0",
    "https://animaldiversity.org/accounts/Xiphophorus_hellerii/",
  ),
  "assets/quizipedia/media-animals-oscar_fish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Astronotus_ocellatus.jpg",
    "Jón Helgi Jónsson (Amything) · CC BY-SA 3.0",
    "https://animaldiversity.org/accounts/Astronotus_ocellatus/",
  ),
  "assets/quizipedia/media-animals-asian_arowana.jpg": (
    "https://commons.wikimedia.org/wiki/File:Arowana.jpg",
    "Marcel Burkhard · CC BY-SA 3.0",
    "https://www.britannica.com/animal/bonytongue",
  ),
  "assets/quizipedia/media-animals-electric_eel.jpg": (
    "https://commons.wikimedia.org/wiki/File:Electric-eel.jpg",
    "Steven G. Johnson · CC BY-SA 3.0",
    "https://www.britannica.com/animal/electric-eel",
  ),
  "assets/quizipedia/media-animals-red_bellied_piranha.jpg": (
    "https://commons.wikimedia.org/wiki/File:Pygocentrus_nattereri_-_Karlsruhe_Zoo_01.jpg",
    "H. Zell · CC BY-SA 3.0",
    "https://www.britannica.com/animal/piranha",
  ),
  "assets/quizipedia/media-animals-arapaima.jpg": (
    "https://commons.wikimedia.org/wiki/File:Arapaima_gigas_at_Beijing_aquarium.JPG",
    "Shizhao · CC BY-SA 3.0",
    "https://www.britannica.com/animal/arapaima",
  ),
  "assets/quizipedia/media-animals-baikal_oilfish.jpg": (
    "https://commons.wikimedia.org/wiki/File:Comephorus_baikalensis.jpg",
    "Unknown authorUnknown author · Public domain",
    "https://www.britannica.com/animal/golomyanka",
  ),
  "assets/quizipedia/rare-animal-devils_hole_pupfish.webp": (
    "https://commons.wikimedia.org/wiki/File:Cyprinodon_diabolis,_males.jpg",
    "Olin Feuerbacher / USFWS · Wikimedia Commons, уменьшено · Public domain",
    "https://en.wikipedia.org/wiki/Devils_Hole_pupfish",
  ),
  "assets/quizipedia/rare-animal-giant_freshwater_stingray.webp": (
    "https://commons.wikimedia.org/wiki/File:Himantura_polylepis.jpg",
    "Barry Rogge · Wikimedia Commons, уменьшено · CC BY 2.0",
    "https://en.wikipedia.org/wiki/Giant_freshwater_stingray",
  ),
  "assets/quizipedia/rare-animal-lake_sturgeon.webp": (
    "https://commons.wikimedia.org/wiki/File:Juvenile_Lake_Sturgeon_(Acipenser_fulvescens).jpg",
    "Sam Stukel / USFWS · Wikimedia Commons, уменьшено · Public domain",
    "https://en.wikipedia.org/wiki/Lake_sturgeon",
  ),
  "assets/quizipedia/rare-animal-american_paddlefish.webp": (
    "https://commons.wikimedia.org/wiki/File:Paddlefish-USFWS-Fish-and-Aquatic-Conservation-2160x1440.jpg",
    "U.S. Fish and Wildlife Service · Wikimedia Commons, уменьшено · Public domain",
    "https://en.wikipedia.org/wiki/American_paddlefish",
  ),
  "assets/quizipedia/rare-animal-mekong_giant_catfish.webp": (
    "https://commons.wikimedia.org/wiki/File:Pangasianodon_gigas_in_Gifu_World_Fresh_Water_Aquarium_-_2.jpg",
    "KKPCW · Wikimedia Commons, уменьшено · CC BY-SA 4.0",
    "https://en.wikipedia.org/wiki/Mekong_giant_catfish",
  ),
  "assets/quizipedia/rare-animal-butterfly_splitfin.webp": (
    "https://commons.wikimedia.org/wiki/File:Ameca_splendens_male.JPG",
    "Marie France Janelle · Wikimedia Commons, уменьшено · CC BY-SA 2.5",
    "https://en.wikipedia.org/wiki/Butterfly_splitfin",
  ),
  "assets/quizipedia/rare-animal-tequila_splitfin.webp": (
    "https://commons.wikimedia.org/wiki/File:Z._tequila_fish.jpg",
    "Aprileng14 · Wikimedia Commons, уменьшено · CC0 1.0",
    "https://en.wikipedia.org/wiki/Zoogoneticus_tequila",
  ),
  "assets/quizipedia/rare-plant-wollemia.webp": (
    "https://commons.wikimedia.org/wiki/File:Wollemia_nobilis_(1).jpg",
    "Amanda Slater from Coventry, England · Wikimedia Commons, уменьшено · CC BY-SA 2.0 · CC BY-SA 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-metasequoia.webp": (
    "https://commons.wikimedia.org/wiki/File:Metasequoia_glyptostroboides_in_Forest_park_of_Aichi_Prefecture.jpg",
    "Alpsdake · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-giant-sequoia.webp": (
    "https://commons.wikimedia.org/wiki/File:Grizzly_Giant_Mariposa_Grove.jpg",
    "Mike Murphy ( talk · contribs ) · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-kauri.webp": (
    "https://commons.wikimedia.org/wiki/File:00_29_0496_Waipoua_Forest_NZ_-_Kauri_Baum_Tane_Mahuta.jpg",
    "W. Bulach · Wikimedia Commons, уменьшено · CC BY-SA 4.0 · CC BY-SA 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-jail-island-pine.webp": (
    "https://commons.wikimedia.org/wiki/File:Araucaria_luxurians_leaves_02_by_Line1.JPG",
    "Liné1 · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-firs-of-sicily.webp": (
    "https://commons.wikimedia.org/wiki/File:Abies_nebrodensis_Castellana_Sicula1.jpg",
    "lorca56 on Flickr · Wikimedia Commons, уменьшено · CC BY-SA 2.0 · CC BY-SA 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-abies-numidica.webp": (
    "https://commons.wikimedia.org/wiki/File:Abies_numidica,_Jebel_Babor,_S%C3%A9tif,_Algeria_4.jpg",
    "mehdichetibi · Wikimedia Commons, уменьшено · CC BY 4.0 · CC BY 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-taiwania.webp": (
    "https://commons.wikimedia.org/wiki/File:Taiwania_cryptomerioides_-_Mendocino_Coast_Botanical_Gardens_-_DSC02059.JPG",
    "Daderot · Wikimedia Commons, уменьшено · CC0 1.0 · CC0 1.0",
    "",
  ),
  "assets/quizipedia/rare-plant-aucuba.webp": (
    "https://commons.wikimedia.org/wiki/File:Acmopyle_pancheri_-_unripe_cones.jpg",
    "S. Rae from Scotland, UK · Wikimedia Commons, уменьшено · CC BY 2.0 · CC BY 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-prumnopitys.webp": (
    "https://commons.wikimedia.org/wiki/File:PrumnopitysAndinaMod.jpg",
    "User:Daga modified by User:Kahuroa · Wikimedia Commons, уменьшено · Public domain · Public domain",
    "",
  ),
  "assets/quizipedia/rare-plant-glyptostrobus.webp": (
    "https://commons.wikimedia.org/wiki/File:Glyptostrobus_pensilis_-_UC_Davis_Arboretum_-_DSC03384.JPG",
    "Daderot · Wikimedia Commons, уменьшено · CC0 1.0 · CC0 1.0",
    "",
  ),
  "assets/quizipedia/rare-plant-austrocedrus.webp": (
    "https://commons.wikimedia.org/wiki/File:Austrocedrus_chilensis_1.jpg",
    "User:Daga · Wikimedia Commons, уменьшено · CC BY 2.5 · CC BY 2.5",
    "",
  ),
  "assets/quizipedia/rare-plant-monkey-puzzle.webp": (
    "https://commons.wikimedia.org/wiki/File:Araucaria_en_Parque_Nacional_Conguillio.jpg",
    "Vicente Fernández Rioja · Wikimedia Commons, уменьшено · CC BY-SA 4.0 · CC BY-SA 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-cunninghamia-konishii.webp": (
    "https://commons.wikimedia.org/wiki/File:972,_Taiwan,_%E8%8A%B1%E8%93%AE%E7%B8%A3%E7%A7%80%E6%9E%97%E9%84%89%E5%AF%8C%E4%B8%96%E6%9D%91_-_panoramio_(25).jpg",
    "牛糞 · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-mexican-yellow-cypress.webp": (
    "https://commons.wikimedia.org/wiki/File:Cupressus_guadalupensis.JPG",
    "Cs california · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-pinus-torreyana.webp": (
    "https://commons.wikimedia.org/wiki/File:Torrey_Pine_at_Santa_Rosa_Island.jpg",
    "en:User:Geographer · Wikimedia Commons, уменьшено · CC BY 2.5 · CC BY 2.5",
    "",
  ),
  "assets/quizipedia/rare-plant-pinus-maximartinezii.webp": (
    "https://commons.wikimedia.org/wiki/File:Pinus_maximartinezii,_Sierra_de_Morones,_Juchipila,_Zacatecas_1.jpg",
    "pinidae · Wikimedia Commons, уменьшено · CC BY-SA 4.0 · CC BY-SA 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-abies-fraseri.webp": (
    "https://commons.wikimedia.org/wiki/File:Abies_fraseri_(Fraser_fir)_(Clingmans_Dome,_Great_Smoky_Mountains,_North_Carolina,_USA)_11_(36843487182).jpg",
    "James St. John · Wikimedia Commons, уменьшено · CC BY 2.0 · CC BY 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-abies-guatemalensis.webp": (
    "https://commons.wikimedia.org/wiki/File:Pinabete.jpg",
    "en:User:Authenticmaya · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-araucaria-bidwillii.webp": (
    "https://commons.wikimedia.org/wiki/File:Palacio-Monserrate_Araucaria_SET-07.jpg",
    "Lusitana · Wikimedia Commons, уменьшено · CC BY 2.5 · CC BY 2.5",
    "",
  ),
  "assets/quizipedia/rare-plant-araucaria-columnaris.webp": (
    "https://commons.wikimedia.org/wiki/File:0_Araucaria_columnaris_New_Caledonia.jpg",
    "my LifeShow from Paris, France · Wikimedia Commons, уменьшено · CC BY 2.0 · CC BY 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-picea-omorika.webp": (
    "https://commons.wikimedia.org/wiki/File:Picea_omorika,_Zaovine,_Serbia_1.jpg",
    "mikepirie · Wikimedia Commons, уменьшено · CC BY 4.0 · CC BY 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-picea-breweriana.webp": (
    "https://commons.wikimedia.org/wiki/File:Picea_breweriana,_Paynes_Lake,_Klamath_NF,_Siskiyou,_California_1.jpg",
    "sheriff_woody_pct · Wikimedia Commons, уменьшено · CC BY 4.0 · CC BY 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-picea-morrisonicola.webp": (
    "https://commons.wikimedia.org/wiki/File:Picea_morrisonicola_Alishan.jpg",
    "柏翰 / ポーハン / POHAN on Flickr · Wikimedia Commons, уменьшено · CC BY 2.0 · CC BY 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-microbiota.webp": (
    "https://commons.wikimedia.org/wiki/File:Microbiota_decussata,_Lavochka,_Shkotovsky_District,_Primorsky_Krai,_Russia_02.jpg",
    "epopov · Wikimedia Commons, уменьшено · CC BY 4.0 · CC BY 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-fitzroya.webp": (
    "https://commons.wikimedia.org/wiki/File:Fitzroya_cupressoides_-_Haplochromis_-_8768341.jpeg",
    "Haplochromis · Wikimedia Commons, уменьшено · CC BY-SA 4.0 · CC BY-SA 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-tetraclinis.webp": (
    "https://commons.wikimedia.org/wiki/File:Tetraclinis_articulata.JPG",
    "Cs california · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-cupressus-dupreziana.webp": (
    "https://commons.wikimedia.org/wiki/File:Cupressus_dupreziana1.jpg",
    "Gruban at Flickr · Wikimedia Commons, уменьшено · CC BY-SA 2.0 · CC BY-SA 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-sabina-cedrus.webp": (
    "https://commons.wikimedia.org/wiki/File:Juniperus_cedrus_-_Jard%C3%ADn_Bot%C3%A1nico_del_Centro_de_Visitantes_-_El_Paso_-_La_Palma.jpg",
    "H. Zell · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-titan-arum.webp": (
    "https://commons.wikimedia.org/wiki/File:Amorphophallus_titanum_(corpse_flower)_-_2.jpg",
    "Sailing moose · Wikimedia Commons, уменьшено · CC BY-SA 4.0 · CC BY-SA 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-nepenthes-rajah.webp": (
    "https://commons.wikimedia.org/wiki/File:Nepenthes_rajah_ASR_062007_tambu_borneo.jpg",
    "Attenboroughii at English Wikipedia · Wikimedia Commons, уменьшено · CC BY 3.0 · CC BY 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-franklinia.webp": (
    "https://commons.wikimedia.org/wiki/File:Franklinia_alatamaha.jpg",
    "Francine Riez · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-amborella.webp": (
    "https://commons.wikimedia.org/wiki/File:Amborella_trichopoda.jpg",
    "Scott Zona from Miami, Florida, USA · Wikimedia Commons, уменьшено · CC BY 2.0 · CC BY 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-jellyfish-tree.webp": (
    "https://commons.wikimedia.org/wiki/File:Jellyfish_tree_flowers.jpg",
    "Christopher Kaiser-Bunbury · Wikimedia Commons, уменьшено · CC BY 4.0 · CC BY 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-stenophylla.webp": (
    "https://commons.wikimedia.org/wiki/File:Coffea_stenophylla-Jardin_botanique_de_Berlin_(1).jpg",
    "Ji-Elle · Wikimedia Commons, уменьшено · CC BY-SA 4.0 · CC BY-SA 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-kokia.webp": (
    "https://commons.wikimedia.org/wiki/File:Kokia_cookei_(4743890657).jpg",
    "David Eickhoff from Pearl City, Hawaii, USA · Wikimedia Commons, уменьшено · CC BY 2.0 · CC BY 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-hibiscus-clayi.webp": (
    "https://commons.wikimedia.org/wiki/File:Malvaceae_-_Hibiscus_clayi.JPG",
    "Hectonichus · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-hibiscus-insularis.webp": (
    "https://commons.wikimedia.org/wiki/File:Hibiscus_insularis.jpg",
    "Melburnian · Wikimedia Commons, уменьшено · CC BY 2.5 · CC BY 2.5",
    "",
  ),
  "assets/quizipedia/rare-plant-ghost-orchid.webp": (
    "https://commons.wikimedia.org/wiki/File:Ghost_Orchid.jpg",
    "Mick Fournier / HBI Producers of Fine Orchids [1] · Wikimedia Commons, уменьшено · CC BY 2.5 · CC BY 2.5",
    "",
  ),
  "assets/quizipedia/rare-plant-rothschild-slipper.webp": (
    "https://commons.wikimedia.org/wiki/File:Paphiopedilum_rothschildianum_(25834537567).jpg",
    "Naoki Takebayashi from Fairbanks, AK, USA · Wikimedia Commons, уменьшено · CC BY-SA 2.0 · CC BY-SA 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-dracula-simia.webp": (
    "https://commons.wikimedia.org/wiki/File:15.Dracula_simia,_the_Monkey_Face_Orchid_(10957423336).jpg",
    "Dick Culbert from Gibsons, B.C., Canada · Wikimedia Commons, уменьшено · CC BY 2.0 · CC BY 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-blue-vanda.webp": (
    "https://commons.wikimedia.org/wiki/File:Vanda_coerulea_orchid_blooms_from_manipur.jpg",
    "Chinmayisk · Wikimedia Commons, уменьшено · CC BY-SA 4.0 · CC BY-SA 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-lady-slipper-kentucky.webp": (
    "https://commons.wikimedia.org/wiki/File:Cypripedium_kentuckiense.jpg",
    "Eric Hunt · Wikimedia Commons, уменьшено · CC BY-SA 4.0 · CC BY-SA 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-st-helena-redwood.webp": (
    "https://commons.wikimedia.org/wiki/File:Saint_Helena_redwood_(Trochetiopsis_erythroxylon).jpg",
    "JSutton93 · Wikimedia Commons, уменьшено · CC BY-SA 4.0 · CC BY-SA 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-magnolia-zenii.webp": (
    "https://commons.wikimedia.org/wiki/File:Magnolia_zenii_flower.jpg",
    "William (Ned) Friedman · Wikimedia Commons, уменьшено · CC BY-SA 4.0 · CC BY-SA 4.0",
    "",
  ),
  "assets/quizipedia/rare-plant-magnolia-wilsonii.webp": (
    "https://commons.wikimedia.org/wiki/File:Magnolia_wilsonii1UME.jpg",
    "Ulf Eliasson · Wikimedia Commons, уменьшено · CC BY 2.5 · CC BY 2.5",
    "",
  ),
  "assets/quizipedia/rare-plant-saraca-asoca.webp": (
    "https://commons.wikimedia.org/wiki/File:Sita-Ashok_(Saraca_asoca)_flowers_in_Kolkata_W_IMG_4146.jpg",
    "J.M.Garg · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-lotus-berthelotii.webp": (
    "https://commons.wikimedia.org/wiki/File:Lotus_berthelotii_IMGP5869.jpg",
    "No machine-readable author provided. Juanillo1976 assumed (based on copyright claims). · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-isoplexis.webp": (
    "https://commons.wikimedia.org/wiki/File:Cresta_de_Gallo_(Isoplexis_canariensis)_-_panoramio.jpg",
    "javiersanp · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-cypripedium-calceolus.webp": (
    "https://commons.wikimedia.org/wiki/File:Cypripedium_calceolus_wiki_mg-k01.jpg",
    "Mg-K ((GFDL)) · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-cypripedium-macranthos.webp": (
    "https://commons.wikimedia.org/wiki/File:Cypripedium_macranthos_%E2%80%99-1905_Kawai%E2%80%99_Sw.,_Kongl._Vetensk._Acad._Nya_Handl._21_251_(1800)_(49944351718).jpg",
    "sunoochi from Sapporo, Hokkaido, Japan · Wikimedia Commons, уменьшено · CC BY 2.0 · CC BY 2.0",
    "",
  ),
  "assets/quizipedia/rare-plant-cattleya-trianae.webp": (
    "https://commons.wikimedia.org/wiki/File:Cattleya_trianae.jpg",
    "Arne Larsen (?) · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-eucalyptus-morrisbyi.webp": (
    "https://commons.wikimedia.org/wiki/File:Eucalyptus_morrisbyi_at_Calverts_Hill_Nature_Reserve.JPG",
    "Shaun Brooks · Wikimedia Commons, уменьшено · CC BY-SA 3.0 · CC BY-SA 3.0",
    "",
  ),
  "assets/quizipedia/rare-plant-eucalyptus-caesia.webp": (
    "https://commons.wikimedia.org/wiki/File:Caesia_pink_flowers.jpg",
    "User:JarrahTree · Wikimedia Commons, уменьшено · CC BY 2.5 au · CC BY 2.5 au",
    "",
  ),
  "assets/quizipedia/rare-plant-banksia-brownii.webp": (
    "https://commons.wikimedia.org/wiki/File:Banksia_brownii_shrubby_cropped.jpg",
    "Cas Liber · Wikimedia Commons, уменьшено · Public domain · Public domain",
    "",
  ),
};
