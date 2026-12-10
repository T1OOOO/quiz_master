"""Build delta.json: second wave of well-known cities for country_links.json (ids wc2-*, kind fact).

Run: python build.py -> delta.json; then validate.py; then merge.py.
Every claim was checked against the cited Britannica page opened in a browser on 2026-12-10 (notes.md).
"""
import json
from collections import defaultdict
from pathlib import Path

S, C = [], defaultdict(list)
B = "https://www.britannica.com/place/"


def city(cc, iid, slug, en, ru, rel_en, rel_ru):
    sid = "wc2-brit-" + iid
    S.append({"id": sid, "title": "Britannica: " + en.split(",")[0].split(" on ")[0], "url": B + slug})
    C[cc].append({"id": "wc2-" + iid, "kind": "fact", "name_en": en, "name_ru": ru,
                  "relation_en": rel_en, "relation_ru": rel_ru, "source_id": sid})


# ---------------------------------------------------------------- Italy, Spain, Germany
city("IT", "turin", "Turin-Italy", "Turin, the first capital of Italy", "Турин — первая столица Италии",
     "Capital of Piedmont on the Po, seat of the House of Savoy and the first capital of united Italy in 1861–1865; the home of Fiat and of the Shroud of Turin.",
     "Столица Пьемонта на реке По, резиденция Савойского дома и первая столица объединённой Италии в 1861–1865 годах; родина Fiat и место хранения Туринской плащаницы.")
city("IT", "genoa", "Genoa-Italy", "Genoa, the maritime republic", "Генуя — морская республика",
     "Italy's chief seaport on the Ligurian coast and a powerful maritime republic in the Middle Ages; Christopher Columbus was born here.",
     "Главный морской порт Италии на лигурийском побережье и могущественная морская республика Средневековья; здесь родился Христофор Колумб.")
city("IT", "bologna", "Bologna-Italy", "Bologna, the city of the oldest university", "Болонья — город старейшего университета",
     "Capital of Emilia-Romagna, home to the University of Bologna, one of the oldest and most famous in Europe, dating from the 11th century; its two leaning towers, Asinelli and Garisenda, were built in 1109–1119.",
     "Столица Эмилии-Романьи, где находится Болонский университет — один из старейших и знаменитейших в Европе, ведущий историю с XI века; две наклонные башни, Азинелли и Гаризенда, построены в 1109–1119 годах.")
city("IT", "palermo", "Palermo", "Palermo, the capital of Sicily", "Палермо — столица Сицилии",
     "Capital of Sicily on the island's north coast; under the Arabs and then the Normans in the 9th–12th centuries it became one of the great cities of the Mediterranean, with Arab-Norman monuments.",
     "Столица Сицилии на северном берегу острова; при арабах, а затем норманнах в IX–XII веках стала одним из великих городов Средиземноморья с арабо-норманнскими памятниками.")
city("IT", "verona", "Verona-Italy", "Verona, the city of Romeo and Juliet", "Верона — город Ромео и Джульетты",
     "City on the Adige in the Veneto with a Roman arena of the 1st century CE still used for opera; the setting of Shakespeare's Romeo and Juliet.",
     "Город на Адидже в области Венето с римской ареной I века н. э., где до сих пор ставят оперы; место действия шекспировских «Ромео и Джульетты».")
city("ES", "bilbao", "Bilbao", "Bilbao, the Basque industrial city", "Бильбао — баскский индустриальный город",
     "Largest city of the Basque Country on the Nervión estuary, a former iron and shipbuilding centre; the Guggenheim Museum opened in 1997 and transformed the city's image.",
     "Крупнейший город Страны Басков в устье Нервьона, бывший центр металлургии и судостроения; музей Гуггенхайма, открытый в 1997 году, преобразил образ города.")
city("ES", "granada", "Granada-Spain", "Granada, the last Moorish kingdom", "Гранада — последнее мавританское королевство",
     "City in Andalusia at the foot of the Sierra Nevada, capital of the last Muslim kingdom in Spain until its surrender to Ferdinand and Isabella in 1492; the Alhambra palace stands above it.",
     "Город в Андалусии у подножия Сьерра-Невады, столица последнего мусульманского королевства Испании до сдачи Фердинанду и Изабелле в 1492 году; над ним высится дворец Альгамбра.")
city("ES", "toledo", "Toledo-Spain", "Toledo, the city of three cultures", "Толедо — город трёх культур",
     "Hilltop city in a bend of the Tagus, seat of the Visigothic court in the 6th century and capital of Castile until Philip II chose Madrid in 1560; a city of three faiths where El Greco worked.",
     "Город на холме в излучине Тахо, резиденция вестготского двора в VI веке и столица Кастилии, пока Филипп II в 1560 году не сделал столицей Мадрид; здесь жили бок о бок христиане, мусульмане и евреи, работал Эль Греко.")
city("ES", "malaga", "Malaga-Spain", "Málaga, the capital of the Costa del Sol", "Малага — столица Коста-дель-Соль",
     "Mediterranean port in Andalusia founded by the Phoenicians in the 12th century BCE, the centre of the Costa del Sol resorts; Pablo Picasso was born here, at No. 16 Plaza de la Merced.",
     "Средиземноморский порт в Андалусии, основанный финикийцами в XII веке до н. э., центр курортов Коста-дель-Соль; здесь, в доме 16 на площади Мерсед, родился Пабло Пикассо.")
city("DE", "dresden", "Dresden-Germany", "Dresden, the Florence on the Elbe", "Дрезден — Флоренция на Эльбе",
     "Capital of Saxony on the Elbe, the Baroque residence of the Saxon electors known as the Florence on the Elbe; devastated by Allied bombing on 13–14 February 1945, its Frauenkirche was rebuilt by 2005.",
     "Столица Саксонии на Эльбе, барочная резиденция саксонских курфюрстов, прозванная Флоренцией на Эльбе; разрушенная бомбардировками союзников 13–14 февраля 1945 года, её Фрауэнкирхе была восстановлена к 2005 году.")
city("DE", "leipzig", "Leipzig-Germany", "Leipzig, the city of Bach and trade fairs", "Лейпциг — город Баха и ярмарок",
     "Saxon city whose imperial trade fairs date from 1497; the city of Johann Sebastian Bach's musical flowering and the 13th-century Thomaskirche, where massive peaceful demonstrations in late 1989 helped end the GDR.",
     "Саксонский город, чьи имперские ярмарки ведут историю с 1497 года; город музыкального расцвета Иоганна Себастьяна Баха и церкви Святого Фомы XIII века, где массовые мирные демонстрации конца 1989 года приблизили конец ГДР.")
city("DE", "stuttgart", "Stuttgart-Germany", "Stuttgart, the cradle of the automobile", "Штутгарт — колыбель автомобиля",
     "Capital of Baden-Württemberg astride the Neckar River, the home of Daimler and its Mercedes-Benz Museum and of Porsche.",
     "Столица Баден-Вюртемберга по обоим берегам Неккара, родина концерна Daimler с его музеем Mercedes-Benz и компании Porsche.")
city("DE", "nuremberg", "Nurnberg", "Nuremberg, the imperial city", "Нюрнберг — имперский город",
     "Bavarian city that was a free imperial city of the Holy Roman Empire and the birthplace of Albrecht Dürer in 1471; the centre of the Nazi Party rallies and later the scene of the Nuremberg trials.",
     "Баварский город, вольный имперский город Священной Римской империи и родина Альбрехта Дюрера (1471); центр нацистских партийных съездов, а затем место Нюрнбергского процесса.")
city("DE", "dusseldorf", "Dusseldorf", "Düsseldorf on the Rhine", "Дюссельдорф на Рейне",
     "Capital of North Rhine-Westphalia on the Rhine, a banking and wholesale centre; the Königsallee is its well-known shopping street, and the poet Heinrich Heine was its native son.",
     "Столица Северного Рейна-Вестфалии на Рейне, банковский и оптово-торговый центр; Кёнигсаллее — его знаменитая торговая улица, а поэт Генрих Гейне — уроженец города.")

# ---------------------------------------------------------------- United Kingdom
city("GB", "glasgow", "Glasgow-Scotland", "Glasgow, the shipbuilding city on the Clyde", "Глазго — судостроительный город на Клайде",
     "Scotland's largest city on the River Clyde, a great shipbuilding and industrial centre of the 19th century.",
     "Крупнейший город Шотландии на реке Клайд, крупный судостроительный и промышленный центр XIX века.")
city("GB", "cambridge", "Cambridge-England", "Cambridge, the university on the Cam", "Кембридж — университет на реке Кем",
     "City on the River Cam, the home of the University of Cambridge; punting on the river along the Backs behind the colleges is a tradition.",
     "Город на реке Кем, дом Кембриджского университета; катание на плоскодонках по реке вдоль задних дворов колледжей — традиция.")
city("GB", "bath", "Bath-England", "Bath, the Georgian spa city", "Бат — георгианский курортный город",
     "City in Somerset built around hot springs used by the Romans, who called it Aquae Sulis; its Georgian crescents of golden stone made it a UNESCO site.",
     "Город в Сомерсете, выросший вокруг горячих источников, которыми пользовались римляне, называвшие его Аква-Сулис; георгианские полумесяцы из золотистого камня сделали его объектом ЮНЕСКО.")
city("GB", "belfast", "Belfast", "Belfast, the capital of Northern Ireland", "Белфаст — столица Северной Ирландии",
     "Capital of Northern Ireland on the River Lagan, a 19th-century linen and shipbuilding centre; the Titanic was built in its Harland and Wolff shipyard.",
     "Столица Северной Ирландии на реке Лаган, центр льняной промышленности и судостроения XIX века; «Титаник» построили на её верфи Harland and Wolff.")
city("GB", "cardiff", "Cardiff-Wales", "Cardiff, the capital of Wales", "Кардифф — столица Уэльса",
     "Capital of Wales on the Bristol Channel, by 1913 the largest coal-exporting port in the world; declared the capital in 1955, it is the home of the devolved National Assembly for Wales.",
     "Столица Уэльса на Бристольском заливе, к 1913 году крупнейший в мире порт по вывозу угля; провозглашена столицей в 1955 году, здесь заседает Национальная ассамблея Уэльса.")
city("GB", "york", "York-England", "York, the Roman and Viking city", "Йорк — римский и викингский город",
     "Walled city in northern England founded by the Romans as Eboracum and later the capital of Danish Northumbria; York Minster is the largest Gothic church in England.",
     "Обнесённый стенами город на севере Англии, основанный римлянами как Эборакум и позднее столица датской Нортумбрии; Йоркский собор — крупнейший готический храм Англии.")

# ---------------------------------------------------------------- China, Japan, India
city("CN", "nanjing", "Nanjing-China", "Nanjing, the southern capital", "Нанкин — южная столица",
     "City on the Yangtze that served as the capital of several dynasties and of the Republic of China; the mausoleum of Sun Yat-sen stands on the Purple Mountain nearby.",
     "Город на Янцзы, служивший столицей нескольких династий и Китайской Республики; на Пурпурной горе рядом стоит мавзолей Сунь Ятсена.")
city("CN", "chengdu", "Chengdu", "Chengdu, the home of the giant panda", "Чэнду — дом большой панды",
     "Capital of Sichuan province, an ancient city on the fertile Chengdu Plain; it has a famous giant panda breeding facility.",
     "Столица провинции Сычуань, древний город на плодородной Чэндуской равнине; здесь находится знаменитый центр разведения больших панд.")
city("CN", "hangzhou", "Hangzhou", "Hangzhou and the West Lake", "Ханчжоу и озеро Сиху",
     "Capital of Zhejiang province at the southern terminus of the Grand Canal and the capital of the Southern Song dynasty; Marco Polo called it Kinsai, and its West Lake is famous.",
     "Столица провинции Чжэцзян у южного конца Великого канала и столица династии Южная Сун; Марко Поло называл её Кинсай, знаменито её озеро Сиху.")
city("CN", "shenzhen", "Shenzhen", "Shenzhen, the special economic zone", "Шэньчжэнь — особая экономическая зона",
     "Border city next to Hong Kong that had some 30,000 inhabitants in 1979, when it was declared one of China's special economic zones; by 2007 its urban agglomeration had grown to about 7.6 million people.",
     "Город на границе с Гонконгом, насчитывавший около 30 тысяч жителей в 1979 году, когда его объявили одной из особых экономических зон Китая; к 2007 году его агломерация выросла до примерно 7,6 миллиона человек.")
city("CN", "harbin", "Harbin", "Harbin, the ice city", "Харбин — ледяной город",
     "Capital of Heilongjiang in the far north-east, a fishing village before 1896 that grew with the Russian-built railway around 1900; it keeps Russian architecture and holds a winter festival with ice carving.",
     "Столица провинции Хэйлунцзян на крайнем северо-востоке, до 1896 года рыбацкая деревня, выросшая с построенной русскими железной дорогой на рубеже XX века; сохранила русскую архитектуру и проводит зимний фестиваль с резьбой по льду.")
city("CN", "lhasa", "Lhasa-China", "Lhasa, the roof of the world", "Лхаса — крыша мира",
     "Capital of the Tibet Autonomous Region at an elevation of 3,650 m; the Potala Palace, once the winter residence of the Dalai Lama, towers over it.",
     "Столица Тибетского автономного района на высоте 3650 м; над ним возвышается дворец Потала, некогда зимняя резиденция далай-ламы.")
city("JP", "sapporo", "Sapporo", "Sapporo, the capital of Hokkaido", "Саппоро — столица Хоккайдо",
     "Capital of Hokkaido, laid out on a grid plan in 1871; it hosted the 1972 Winter Olympics and holds an annual Snow Festival.",
     "Столица Хоккайдо, распланированная по сетке в 1871 году; принимала зимнюю Олимпиаду 1972 года и ежегодно проводит Снежный фестиваль.")
city("JP", "nagasaki", "Nagasaki-Japan", "Nagasaki, the window to the West", "Нагасаки — окно на Запад",
     "Port on Kyushu that was Japan's only window to foreign trade during the two centuries of isolation; the second atomic bomb was dropped on it on 9 August 1945.",
     "Порт на Кюсю, бывший единственным окном Японии во внешнюю торговлю за два века изоляции; 9 августа 1945 года на него сбросили вторую атомную бомбу.")
city("JP", "yokohama", "Yokohama", "Yokohama, the port that opened Japan", "Иокогама — порт, открывший Японию",
     "Japan's second most populous city, on Tokyo Bay; a fishing village until the treaty of 1854, it was opened to foreign trade five years later, in 1859.",
     "Второй по населению город Японии на Токийском заливе; рыбацкая деревня до договора 1854 года, через пять лет, в 1859 году, открытая для внешней торговли.")
city("JP", "kobe", "Kobe", "Kobe, the port on Osaka Bay", "Кобе — порт на Осакском заливе",
     "Port city on Osaka Bay devastated by the great earthquake of 17 January 1995.",
     "Портовый город на Осакском заливе, разрушенный сильным землетрясением 17 января 1995 года.")
city("JP", "nagoya", "Nagoya", "Nagoya and its Tokugawa castle", "Нагоя и её замок Токугава",
     "City in central Japan whose great castle was built in 1610–1612 by the Owari branch of the Tokugawa shogunate; one of the country's main industrial centres.",
     "Город в центральной Японии, чей большой замок построила в 1610–1612 годах ветвь Овари сёгуната Токугава; один из главных промышленных центров страны.")
city("IN", "chennai", "Chennai", "Chennai, the gateway to South India", "Ченнаи — ворота Южной Индии",
     "Capital of Tamil Nadu on the Coromandel Coast, founded by the British East India Company in 1639 as Madras; renamed in 1996, it is the centre of the Tamil film industry.",
     "Столица Тамилнада на Коромандельском берегу, основанная британской Ост-Индской компанией в 1639 году как Мадрас; переименована в 1996 году, центр тамильской киноиндустрии.")
city("IN", "bengaluru", "Bangalore-India", "Bengaluru, the Silicon Valley of India", "Бангалор — Кремниевая долина Индии",
     "Capital of Karnataka on the Karnataka Plateau, known as Bangalore until the city officially changed its name in 2006; its pleasant climate is famous, and it is called the Silicon Valley of India.",
     "Столица Карнатаки на плато Карнатака, до официального переименования в 2006 году называвшаяся Бангалором; славится приятным климатом, её называют Кремниевой долиной Индии.")
city("IN", "hyderabad", "Hyderabad-India", "Hyderabad, the city of the Charminar", "Хайдарабад — город Чарминара",
     "Capital of Telangana founded about 1591 by the Qutb Shahi dynasty, with the Charminar monument as its centrepiece; later the seat of the Nizams.",
     "Столица Теланганы, основанная около 1591 года династией Кутб-шахов, с монументом Чарминар в центре; позднее резиденция низамов.")
city("IN", "agra", "Agra", "Agra, the city of the Taj Mahal", "Агра — город Тадж-Махала",
     "City on the Yamuna that was the capital of the Mughal Empire in the 16th–17th centuries; Shah Jahan built the Taj Mahal here as a mausoleum for his wife, and Agra Fort is a UNESCO site.",
     "Город на Джамне, столица империи Великих Моголов в XVI–XVII веках; Шах-Джахан построил здесь Тадж-Махал как мавзолей жены, а форт Агры — объект ЮНЕСКО.")
city("IN", "amritsar", "Amritsar", "Amritsar, the holy city of the Sikhs", "Амритсар — священный город сикхов",
     "City in Punjab founded in 1577 by the fourth Sikh Guru, Ram Das, around a sacred pool; the Golden Temple (Harmandir Sahib) is the holiest shrine of Sikhism.",
     "Город в Пенджабе, основанный в 1577 году четвёртым гуру сикхов Рам Дасом вокруг священного пруда; Золотой храм (Хармандир-Сахиб) — главная святыня сикхизма.")

# ---------------------------------------------------------------- Brazil, Egypt, Australia, Canada, Mexico
city("BR", "manaus", "Manaus", "Manaus, the capital of the Amazon", "Манаус — столица Амазонии",
     "Capital of Amazonas state deep in the rainforest on the Rio Negro near its meeting with the Amazon; the rubber boom of the late 19th century paid for its opera house, the Teatro Amazonas.",
     "Столица штата Амазонас в глубине сельвы на Риу-Негру близ слияния с Амазонкой; каучуковый бум конца XIX века оплатил её оперный театр Амазонас.")
city("BR", "recife", "Recife", "Recife, the Venice of Brazil", "Ресифи — бразильская Венеция",
     "Capital of Pernambuco on the north-east coast, built on islands and waterways crossed by many bridges; captured by the Dutch in 1630, it prospered for 24 years under Count John Maurice of Nassau.",
     "Столица Пернамбуку на северо-восточном побережье, построенная на островах и протоках со множеством мостов; захваченная голландцами в 1630 году, 24 года процветала при графе Иоганне Морице Нассауском.")
city("BR", "belo-horizonte", "Belo-Horizonte", "Belo Horizonte, the first planned city of Brazil", "Белу-Оризонти — первый спланированный город Бразилии",
     "Capital of Minas Gerais, the first planned city of Brazil, built on a grid and inaugurated in 1897 to replace Ouro Preto; the Pampulha chapel of São Francisco was designed by Oscar Niemeyer.",
     "Столица Минас-Жерайс, первый спланированный город Бразилии, построенный по сетке и открытый в 1897 году взамен Ору-Прету; часовню Святого Франциска в Пампулье спроектировал Оскар Нимейер.")
city("EG", "giza", "Giza-Egypt", "Giza, the city of the pyramids", "Гиза — город пирамид",
     "City on the west bank of the Nile opposite Cairo; south-west of the city stand the three great pyramids, among them the Great Pyramid of Khufu, and the Sphinx.",
     "Город на западном берегу Нила напротив Каира; к юго-западу от него стоят три великие пирамиды, в том числе пирамида Хуфу, и Сфинкс.")
city("EG", "port-said", "Port-Said", "Port Said at the mouth of the Suez Canal", "Порт-Саид у входа в Суэцкий канал",
     "Port founded in 1859 at the Mediterranean entrance of the Suez Canal and named after the khedive Said; it grew with the canal opened in 1869.",
     "Порт, основанный в 1859 году у средиземноморского входа в Суэцкий канал и названный в честь хедива Саида; вырос вместе с каналом, открытым в 1869 году.")
city("AU", "brisbane", "Brisbane", "Brisbane, the capital of Queensland", "Брисбен — столица Квинсленда",
     "Capital of Queensland on the Brisbane River, founded as a penal colony in 1824; Australia's third largest city.",
     "Столица Квинсленда на реке Брисбен, основанная как каторжная колония в 1824 году; третий по величине город Австралии.")
city("AU", "adelaide", "Adelaide", "Adelaide, the city of churches", "Аделаида — город церквей",
     "Capital of South Australia on the Gulf St. Vincent, on a site chosen in 1836 by the surveyor William Light; known for the parklands that surround its centre.",
     "Столица Южной Австралии на заливе Сент-Винсент на месте, выбранном в 1836 году землемером Уильямом Лайтом; известна парками, окружающими центр.")
city("AU", "hobart", "Hobart-Tasmania-Australia", "Hobart, the capital of Tasmania", "Хобарт — столица Тасмании",
     "Capital of Tasmania on the Derwent estuary beneath Mount Wellington; the settlement was moved to the city's present site in 1804.",
     "Столица Тасмании в устье Деруэнта под горой Веллингтон; поселение перенесли на нынешнее место в 1804 году.")
city("AU", "darwin", "Darwin-Northern-Territory", "Darwin, the capital of the north", "Дарвин — столица севера",
     "Capital of the Northern Territory on the Timor Sea, named after Charles Darwin; bombed by Japanese aircraft in 1942 and largely destroyed by Cyclone Tracy in 1974.",
     "Столица Северной территории на Тиморском море, названная в честь Чарльза Дарвина; бомбилась японской авиацией в 1942 году и была почти разрушена циклоном Трейси в 1974-м.")
city("CA", "ottawa", "Ottawa", "Ottawa, the capital of Canada", "Оттава — столица Канады",
     "Capital of Canada on the Ottawa River, selected by Queen Victoria in late 1857 as the capital of the Province of Canada.",
     "Столица Канады на реке Оттава, выбранная королевой Викторией в конце 1857 года столицей Провинции Канада.")
city("CA", "calgary", "Calgary", "Calgary, the city of the Stampede", "Калгари — город Стампида",
     "City of Alberta at the foot of the Rockies and the headquarters of Canada's petroleum industry; it holds the Calgary Stampede rodeo in July and hosted the 1988 Winter Olympics.",
     "Город Альберты у подножия Скалистых гор и штаб-квартира нефтяной промышленности Канады; в июле проводит родео Калгари Стампид, принимал зимнюю Олимпиаду 1988 года.")
city("CA", "halifax", "Halifax-Nova-Scotia", "Halifax, the Atlantic gateway", "Галифакс — атлантические ворота",
     "Capital of Nova Scotia with one of the world's largest natural harbours, founded by the British in 1749; a ship explosion in the harbour in 1917 devastated the city.",
     "Столица Новой Шотландии с одной из крупнейших естественных гаваней мира, основанная британцами в 1749 году; взрыв корабля в гавани в 1917 году опустошил город.")
city("MX", "monterrey", "Monterrey-Mexico", "Monterrey, the industrial capital of Mexico", "Монтеррей — промышленная столица Мексики",
     "Capital of Nuevo León in the north-east, founded in 1596 at the foot of the Sierra Madre Oriental; an industrial city dominated by Mount Silla (Cerro de la Silla).",
     "Столица Нуэво-Леона на северо-востоке, основанная в 1596 году у подножия Восточной Сьерра-Мадре; промышленный город, над которым возвышается гора Силья.")
city("MX", "puebla", "Puebla-Mexico", "Puebla, the city of talavera tiles", "Пуэбла — город изразцов талавера",
     "City founded by the Spanish in 1532 on the road from Veracruz to Mexico City; famous for its colonial centre, a UNESCO site since 1987, Talavera pottery and distinctive regional cuisine.",
     "Город, основанный испанцами в 1532 году на дороге из Веракруса в Мехико; знаменит колониальным центром — объектом ЮНЕСКО с 1987 года, керамикой талавера и самобытной региональной кухней.")
city("MX", "merida", "Merida-Mexico", "Mérida, the capital of Yucatán", "Мерида — столица Юкатана",
     "Capital of Yucatán state, founded in 1542 by the Spanish on the Maya city of T'ho; a centre of the 19th-century henequen (sisal fibre) boom.",
     "Столица штата Юкатан, основанная в 1542 году испанцами на месте города майя Тхо; центр бума хенекена (сизалевого волокна) XIX века.")
city("MX", "acapulco", "Acapulco", "Acapulco, the Pacific resort", "Акапулько — тихоокеанский курорт",
     "Port and resort on a deep bay of the Pacific coast; in colonial times the terminus of the Manila galleons, it became a famous beach resort in the 20th century.",
     "Порт и курорт на глубокой бухте тихоокеанского побережья; в колониальные времена конечный пункт манильских галеонов, в XX веке стал знаменитым пляжным курортом.")

# ---------------------------------------------------------------- Eastern Europe and the Caucasus
city("UA", "kyiv", "Kyiv", "Kyiv, the mother of Rus cities", "Киев — мать городов русских",
     "Capital of Ukraine on the Dnieper, the centre of Kyivan Rus a thousand years ago; St. Sophia Cathedral and the Kyiv-Pechersk Lavra are its great monuments.",
     "Столица Украины на Днепре, центр Киевской Руси тысячу лет назад; её великие памятники — Софийский собор и Киево-Печерская лавра.")
city("UA", "lviv", "Lviv-Ukraine", "Lviv, the capital of western Ukraine", "Львов — столица западной Украины",
     "Chief centre of Galicia in western Ukraine, founded in the mid-13th century; under Poland from 1349 and Austria from 1772, it keeps a historic centre of many styles.",
     "Главный центр Галиции на западе Украины, основанный в середине XIII века; под властью Польши с 1349 года и Австрии с 1772-го, сохранил исторический центр разных стилей.")
city("UA", "odesa", "Odessa-Ukraine", "Odesa, the pearl of the Black Sea", "Одесса — жемчужина Чёрного моря",
     "Black Sea city where a naval base and commercial quay were added in 1794, now a major port of Ukraine; the 1905 mutiny on the battleship Potemkin here was made famous by Eisenstein's film.",
     "Черноморский город, где в 1794 году появились военно-морская база и торговая пристань, ныне крупный порт Украины; мятеж 1905 года на броненосце «Потёмкин» прославил фильм Эйзенштейна.")
city("BY", "minsk", "Minsk", "Minsk, the capital of Belarus", "Минск — столица Беларуси",
     "Capital of Belarus on the Svisloch River, first mentioned in 1067; almost destroyed in the Second World War, it was rebuilt in monumental Soviet style.",
     "Столица Беларуси на реке Свислочь, впервые упомянутая в 1067 году; почти разрушенная во Второй мировой войне, отстроена в монументальном советском стиле.")
city("KZ", "astana", "Astana-Kazakhstan", "Astana, the new capital of Kazakhstan", "Астана — новая столица Казахстана",
     "Capital of Kazakhstan on the Ishim River in the northern steppe, which replaced Almaty as capital in 1997; it was called Nur-Sultan from 2019 to 2022.",
     "Столица Казахстана на реке Ишим в северной степи, сменившая Алматы в качестве столицы в 1997 году; с 2019 по 2022 год называлась Нур-Султан.")
city("KZ", "almaty", "Almaty-Kazakhstan", "Almaty, the city of apples", "Алматы — город яблок",
     "Largest city of Kazakhstan in the northern foothills of the Trans-Ili Alatau and the capital until 1997; its name means father of apples.",
     "Крупнейший город Казахстана в северных предгорьях Заилийского Алатау и столица до 1997 года; его имя означает «отец яблок».")
city("UZ", "tashkent", "Tashkent", "Tashkent, the largest city of Central Asia", "Ташкент — крупнейший город Средней Азии",
     "Capital of Uzbekistan and the largest city of Central Asia, an ancient oasis on the Silk Road; rebuilt after a severe earthquake in 1966.",
     "Столица Узбекистана и крупнейший город Средней Азии, древний оазис на Шёлковом пути; отстроен после сильного землетрясения 1966 года.")
city("UZ", "samarkand", "Samarkand-Uzbekistan", "Samarkand, the capital of Timur", "Самарканд — столица Тимура",
     "One of the oldest cities of Central Asia on the Silk Road, the capital of Timur (Tamerlane) in the 14th century; the Registan square and his mausoleum Gur-e Amir are its landmarks.",
     "Один из древнейших городов Средней Азии на Шёлковом пути, столица Тимура (Тамерлана) в XIV веке; достопримечательности — площадь Регистан и его мавзолей Гур-Эмир.")
city("UZ", "bukhara", "Bukhara", "Bukhara, the holy city of Central Asia", "Бухара — священный город Средней Азии",
     "Ancient Silk Road city with many madrasas; its historic centre, with the Kalyan minaret of 1127 and the Ark fortress, is a UNESCO site since 1993.",
     "Древний город Шёлкового пути со множеством медресе; исторический центр с минаретом Калян 1127 года и крепостью Арк — объект ЮНЕСКО с 1993 года.")
city("GE", "tbilisi", "Tbilisi", "Tbilisi, the capital of Georgia", "Тбилиси — столица Грузии",
     "Capital of Georgia on the Kura River, founded in 458; the ruins of the old fortress stand above the old town.",
     "Столица Грузии на Куре, основанная в 458 году; над старым городом стоят руины древней крепости.")
city("AM", "yerevan", "Yerevan", "Yerevan, the pink city", "Ереван — розовый город",
     "Capital of Armenia on the Hrazdan River, dating from the fortress of Erebuni founded in 783 BCE; Mount Ararat rises beyond the border.",
     "Столица Армении на реке Раздан, ведущая историю от крепости Эребуни, основанной в 783 году до н. э.; за границей виден Арарат.")
city("AZ", "baku", "Baku", "Baku, the city of winds and oil", "Баку — город ветров и нефти",
     "Capital of Azerbaijan on the Caspian Sea, the site of one of the world's first oil booms in the late 19th century; its walled Old City with the Maiden Tower is a UNESCO site.",
     "Столица Азербайджана на Каспийском море, место одного из первых нефтяных бумов мира в конце XIX века; Старый город в стенах с Девичьей башней — объект ЮНЕСКО.")

# ---------------------------------------------------------------- Middle East
city("IR", "tehran", "Tehran", "Tehran, the capital at the foot of the Alborz", "Тегеран — столица у подножия Эльбурса",
     "Capital of Iran at the foot of the Alborz mountains, made the capital by the Qajar dynasty in the late 18th century; the largest city of the country.",
     "Столица Ирана у подножия гор Эльбурс, ставшая столицей при династии Каджаров в конце XVIII века; крупнейший город страны.")
city("IR", "isfahan", "Isfahan", "Isfahan, the Safavid capital", "Исфахан — столица Сефевидов",
     "City that Shah Abbas I made the capital of Safavid Persia in 1598; its Naqsh-e Jahan square is a UNESCO site since 1979.",
     "Город, который шах Аббас I сделал столицей сефевидской Персии в 1598 году; площадь Накш-е Джахан — объект ЮНЕСКО с 1979 года.")
city("IR", "shiraz", "Shiraz", "Shiraz, the city of poets and gardens", "Шираз — город поэтов и садов",
     "City in southern Iran famous for its gardens and as the home of the poets Hafez and Saadi, whose garden tombs it holds.",
     "Город на юге Ирана, знаменитый садами и как родина поэтов Хафиза и Саади, чьи гробницы в садах здесь находятся.")
city("IQ", "baghdad", "Baghdad", "Baghdad, the capital of the Abbasids", "Багдад — столица Аббасидов",
     "Capital of Iraq on the Tigris, founded in 762 by the Abbasid caliph al-Mansur as the Round City; at its zenith in the 8th and early 9th centuries it was one of the greatest cities of the world.",
     "Столица Ирака на Тигре, основанная в 762 году аббасидским халифом аль-Мансуром как Круглый город; на пике в VIII — начале IX века была одним из величайших городов мира.")
city("SA", "riyadh", "Riyadh", "Riyadh, the capital of Saudi Arabia", "Эр-Рияд — столица Саудовской Аравии",
     "Capital of Saudi Arabia in the centre of the Arabian Peninsula, a fortified desert village that Ibn Saud regained in 1902 and used as the centre for his conquest of Arabia; now a metropolis of several million.",
     "Столица Саудовской Аравии в центре Аравийского полуострова, укреплённое селение в пустыне, которое Ибн Сауд вернул в 1902 году и сделал центром завоевания Аравии; ныне многомиллионный мегаполис.")
city("SA", "mecca", "Mecca", "Mecca, the holiest city of Islam", "Мекка — священнейший город ислама",
     "Birthplace of the Prophet Muhammad and the holiest city of Islam, towards which Muslims pray; the Kaaba in the Great Mosque is the goal of the annual hajj pilgrimage.",
     "Место рождения пророка Мухаммеда и священнейший город ислама, в сторону которого молятся мусульмане; Кааба в Заповедной мечети — цель ежегодного паломничества хадж.")
city("SA", "medina", "Medina-Saudi-Arabia", "Medina, the city of the Prophet", "Медина — город Пророка",
     "Second holiest city of Islam, to which Muhammad migrated from Mecca in 622, the year from which the Islamic calendar counts; the Prophet's Mosque contains his tomb.",
     "Второй по святости город ислама, куда Мухаммед переселился из Мекки в 622 году, с которого ведёт отсчёт исламский календарь; в Мечети Пророка находится его гробница.")
city("SA", "jeddah", "Jeddah-Saudi-Arabia", "Jeddah, the gateway to Mecca", "Джидда — ворота Мекки",
     "One of Saudi Arabia's largest cities and busiest seaports, on the Red Sea; the port of Mecca and the gateway for pilgrims.",
     "Один из крупнейших городов и самых загруженных морских портов Саудовской Аравии на Красном море; порт Мекки и ворота для паломников.")
city("JO", "amman", "Amman", "Amman, the city on the hills", "Амман — город на холмах",
     "Capital of Jordan built on rolling hills, the ancient Rabbath Ammon and the Philadelphia of Ptolemy II; a Roman amphitheatre and the Citadel overlook the modern city.",
     "Столица Иордании на пологих холмах, древний Раббат-Аммон и Филадельфия Птолемея II; над современным городом возвышаются римский амфитеатр и Цитадель.")
city("LB", "beirut", "Beirut", "Beirut, the capital of Lebanon", "Бейрут — столица Ливана",
     "Capital of Lebanon on the Mediterranean, the Roman colony Berytus famous between the 3rd and 6th centuries for its school of law; a banking centre rebuilt after the civil war of 1975–1990.",
     "Столица Ливана на Средиземном море, римская колония Берит, между III и VI веками славившаяся школой права; банковский центр, восстановленный после гражданской войны 1975–1990 годов.")
city("SY", "aleppo", "Aleppo", "Aleppo, the ancient trading city", "Алеппо — древний торговый город",
     "City in northern Syria among the oldest continuously inhabited in the world, a crossroads of trade between Europe and Asia; its citadel and covered bazaar, a UNESCO site since 1986, were damaged in the civil war.",
     "Город на севере Сирии, один из старейших непрерывно населённых в мире, перекрёсток торговых путей между Европой и Азией; цитадель и крытый базар, объект ЮНЕСКО с 1986 года, пострадали в гражданской войне.")

# ---------------------------------------------------------------- South and South-East Asia
city("PK", "karachi", "Karachi", "Karachi, the largest city of Pakistan", "Карачи — крупнейший город Пакистана",
     "Pakistan's largest city and principal seaport on the Arabian Sea, the capital of the country from 1947 until Rawalpindi became the interim capital in 1959.",
     "Крупнейший город и главный морской порт Пакистана на Аравийском море, столица страны с 1947 года, пока в 1959 году временной столицей не стал Равалпинди.")
city("PK", "lahore", "Lahore", "Lahore, the Mughal capital of Punjab", "Лахор — могольская столица Пенджаба",
     "Capital of Punjab province and an educational and commercial centre of Pakistan; it had its golden age under the Mughals as a royal residence, and its fort and Shalimar Garden are a UNESCO site since 1981.",
     "Столица провинции Пенджаб, образовательный и торговый центр Пакистана; золотой век пережил при Моголах как царская резиденция, форт и сад Шалимар — объект ЮНЕСКО с 1981 года.")
city("PK", "islamabad", "Islamabad", "Islamabad, the planned capital", "Исламабад — спроектированная столица",
     "Capital of Pakistan, built from 1961 at the foot of the Margala Hills to replace Karachi, with Constantinos Doxiadis among its planners; the Grand National Mosque is its landmark.",
     "Столица Пакистана, строившаяся с 1961 года у подножия холмов Маргала взамен Карачи при участии планировщика Константиноса Доксиадиса; достопримечательность — Большая национальная мечеть.")
city("BD", "dhaka", "Dhaka", "Dhaka, the city of mosques", "Дакка — город мечетей",
     "Capital and most populous city of Bangladesh on the Buriganga River, the Mughal capital of Bengal in 1608–1639 and 1660–1704 famed for its muslin; one of the largest metropolises in South Asia.",
     "Столица и самый населённый город Бангладеш на реке Буриганга, могольская столица Бенгалии в 1608–1639 и 1660–1704 годах, славившаяся муслином; один из крупнейших мегаполисов Южной Азии.")
city("LK", "colombo", "Colombo", "Colombo, the executive capital of Sri Lanka", "Коломбо — исполнительная столица Шри-Ланки",
     "Executive and judicial capital and principal port of Sri Lanka on the west coast, developed by the Portuguese, Dutch and British; the legislature sits in its suburb Sri Jayewardenepura Kotte.",
     "Исполнительная и судебная столица и главный порт Шри-Ланки на западном побережье, развитый португальцами, голландцами и британцами; парламент заседает в пригороде Шри-Джаяварденепура-Котте.")
city("NP", "kathmandu", "Kathmandu", "Kathmandu, the capital in the Himalayan valley", "Катманду — столица в гималайской долине",
     "Capital of Nepal in a valley of the Himalayas, with medieval palace squares and temples that form a UNESCO site; many were damaged by the earthquake of 2015.",
     "Столица Непала в гималайской долине с средневековыми дворцовыми площадями и храмами — объектом ЮНЕСКО; многие пострадали от землетрясения 2015 года.")
city("ID", "jakarta", "Jakarta", "Jakarta, the capital on Java", "Джакарта — столица на Яве",
     "Capital of Indonesia on the north-west coast of Java, the Dutch colonial capital Batavia; built on a low flat plain that is easily flooded in the rainy season.",
     "Столица Индонезии на северо-западном побережье Явы, голландская колониальная столица Батавия; стоит на низкой плоской равнине, которую легко затапливает в сезон дождей.")
city("ID", "yogyakarta", "Yogyakarta-Indonesia", "Yogyakarta, the cultural heart of Java", "Джокьякарта — культурное сердце Явы",
     "City in central Java whose sultan is the only traditional ruler in Indonesia retaining temporal power, a cultural centre famous for batik; the temples of Borobudur and Prambanan lie nearby.",
     "Город в центре Явы, чей султан — единственный традиционный правитель Индонезии, сохранивший светскую власть; культурный центр, знаменитый батиком; неподалёку храмы Боробудур и Прамбанан.")
city("MY", "kuala-lumpur", "Kuala-Lumpur", "Kuala Lumpur, the capital of Malaysia", "Куала-Лумпур — столица Малайзии",
     "Capital of Malaysia, founded in 1857 by tin miners at the muddy confluence of two rivers, which its name describes; the Petronas Twin Towers dominate its skyline.",
     "Столица Малайзии, основанная в 1857 году оловодобытчиками у илистого слияния двух рек, что и означает её имя; над городом доминируют башни Петронас.")
city("SG", "singapore-city", "Singapore", "Singapore, the Lion City", "Сингапур — город льва",
     "City-state at the tip of the Malay Peninsula founded as a British trading post by Stamford Raffles in 1819; independent since 1965, it is one of the world's busiest ports.",
     "Город-государство на оконечности Малаккского полуострова, основанное как британская фактория Стэмфордом Раффлзом в 1819 году; независим с 1965 года, один из самых загруженных портов мира.")
city("PH", "manila", "Manila", "Manila, the capital of the Philippines", "Манила — столица Филиппин",
     "Capital of the Philippines on Manila Bay, founded by the Spanish in 1571; the walled city of Intramuros survives from the colonial era, and the city was heavily destroyed in 1945.",
     "Столица Филиппин на Манильском заливе, основанная испанцами в 1571 году; от колониальной эпохи сохранился обнесённый стенами город Интрамурос, в 1945 году город был сильно разрушен.")
city("PH", "cebu", "Cebu-City", "Cebu, the oldest Spanish city in the Philippines", "Себу — старейший испанский город Филиппин",
     "City on Cebu island where Magellan landed on 7 April 1521 and made a blood compact with Chief Humabon; the first Spanish settlement in the Philippines, founded in 1565 by Legazpi and Urdaneta.",
     "Город на острове Себу, где 7 апреля 1521 года высадился Магеллан и заключил кровный союз с вождём Хумабоном; первое испанское поселение на Филиппинах, основанное в 1565 году Легаспи и Урданетой.")
city("KH", "phnom-penh", "Phnom-Penh", "Phnom Penh, the capital on the Mekong", "Пномпень — столица на Меконге",
     "Capital of Cambodia at the confluence of the Mekong and Tonle Sap rivers; emptied by the Khmer Rouge in 1975, it was repopulated after 1979 and holds the Royal Palace.",
     "Столица Камбоджи при слиянии Меконга и Тонлесапа; опустошённая красными кхмерами в 1975 году, вновь заселена после 1979-го, здесь находится Королевский дворец.")
city("KH", "siem-reap", "Siem-Reap", "Siem Reap, the gateway to Angkor", "Сиемреап — ворота Ангкора",
     "Cambodia's second largest city, in the north-west above the Tonle Sap lake, the base for visiting Angkor, the Khmer capital from the early 9th century until Ayutthaya sacked it in 1431.",
     "Второй по величине город Камбоджи на северо-западе над озером Тонлесап, база для посещения Ангкора — столицы кхмеров с начала IX века до разграбления Аюттхаей в 1431 году.")
city("MM", "yangon", "Yangon", "Yangon, the former capital of Myanmar", "Янгон — бывшая столица Мьянмы",
     "Largest city of Myanmar and its capital until 2005, known as Rangoon under British rule; the gilded Shwedagon Pagoda is its chief landmark.",
     "Крупнейший город Мьянмы и её столица до 2005 года, при британцах называвшийся Рангуном; главная достопримечательность — позолоченная пагода Шведагон.")
city("MN", "ulaanbaatar", "Ulaanbaatar", "Ulaanbaatar, the capital of Mongolia", "Улан-Батор — столица Монголии",
     "Capital of Mongolia on the Tuul River, which grew from the nomadic Da Khure monastery founded in 1639.",
     "Столица Монголии на реке Туул, выросшая из кочевого монастыря Да-Хурэ, основанного в 1639 году.")

# ---------------------------------------------------------------- Africa
city("NG", "lagos", "Lagos-Nigeria", "Lagos, the largest city of Nigeria", "Лагос — крупнейший город Нигерии",
     "Nigeria's largest city and chief port and one of the largest cities in sub-Saharan Africa, built on islands and the mainland around a lagoon; the federal capital until December 1991.",
     "Крупнейший город и главный порт Нигерии, один из крупнейших городов Африки южнее Сахары, построенный на островах и материке вокруг лагуны; федеральная столица до декабря 1991 года.")
city("NG", "abuja", "Abuja-national-capital-Nigeria", "Abuja, the planned capital of Nigeria", "Абуджа — спроектированная столица Нигерии",
     "Capital of Nigeria since 1991, built during the 1980s on the Chukuku Hills in the centre of the country to replace Lagos; the Federal Capital Territory was created in 1976.",
     "Столица Нигерии с 1991 года, построенная в 1980-х годах на холмах Чукуку в центре страны взамен Лагоса; Федеральная столичная территория создана в 1976 году.")
city("KE", "nairobi", "Nairobi", "Nairobi, the capital of Kenya", "Найроби — столица Кении",
     "Capital of Kenya at about 1,680 m, which originated in the late 1890s as a colonial railway settlement when the railhead arrived in 1899; Nairobi National Park lies at its edge.",
     "Столица Кении на высоте около 1680 м, возникшая в конце 1890-х как колониальный железнодорожный посёлок, когда в 1899 году сюда дошла дорога; на её краю — национальный парк Найроби.")
city("KE", "mombasa", "Mombasa", "Mombasa, the port of Kenya", "Момбаса — порт Кении",
     "Kenya's chief port on a coralline island off the Indian Ocean coast, an old trading city visited by Vasco da Gama in 1498; the Portuguese built Fort Jesus here in 1593–1595.",
     "Главный порт Кении на коралловом острове у побережья Индийского океана, старый торговый город, который в 1498 году посетил Васко да Гама; в 1593–1595 годах португальцы построили здесь форт Иисуса.")
city("ET", "addis-ababa", "Addis-Ababa", "Addis Ababa, the diplomatic capital of Africa", "Аддис-Абеба — дипломатическая столица Африки",
     "Capital of Ethiopia founded in 1887 and named New Flower by Empress Taitu, wife of Emperor Menelik II; it hosts the headquarters of the African Union.",
     "Столица Эфиопии, основанная в 1887 году и названная «Новым цветком» императрицей Таиту, женой императора Менелика II; здесь находится штаб-квартира Африканского союза.")
city("TZ", "dar-es-salaam", "Dar-es-Salaam", "Dar es Salaam, the haven of peace", "Дар-эс-Салам — гавань мира",
     "Largest city and chief port of Tanzania on the Indian Ocean, founded in 1862 by the sultan of Zanzibar; the capital until Dodoma was designated in 1973.",
     "Крупнейший город и главный порт Танзании на Индийском океане, основанный в 1862 году султаном Занзибара; столица до назначения Додомы в 1973 году.")
city("SN", "dakar", "Dakar", "Dakar, the westernmost city of Africa", "Дакар — самый западный город Африки",
     "Capital of Senegal on the Cape Verde peninsula close to Africa's most westerly point; in 1902 it replaced Saint-Louis as the federal capital of French West Africa.",
     "Столица Сенегала на полуострове Зелёный Мыс у самой западной точки Африки; в 1902 году сменила Сен-Луи в роли федеральной столицы Французской Западной Африки.")
city("GH", "accra", "Accra", "Accra, the capital of Ghana", "Аккра — столица Ганы",
     "Capital of Ghana on the Gulf of Guinea, grown around European trading forts; it became the capital of the Gold Coast in 1877 and of independent Ghana in 1957.",
     "Столица Ганы на Гвинейском заливе, выросшая вокруг европейских торговых фортов; стала столицей Золотого Берега в 1877 году и независимой Ганы в 1957-м.")
city("TN", "tunis", "Tunis", "Tunis, the heir of Carthage", "Тунис — наследник Карфагена",
     "Capital of Tunisia on the Lake of Tunis, an inlet of the Gulf of Tunis, beside the site of ancient Carthage.",
     "Столица Туниса на Тунисском озере, заливе Тунисского залива, рядом с местом древнего Карфагена.")
city("DZ", "algiers", "Algiers", "Algiers, the capital of Algeria", "Алжир — столица Алжира",
     "Capital of Algeria whose dazzling white buildings rise in an amphitheatre from the bay; its Kasbah, the old Turkish quarter, is a UNESCO site since 1992.",
     "Столица Алжира, чьи ослепительно белые здания амфитеатром поднимаются от залива; Касба, старый турецкий квартал, — объект ЮНЕСКО с 1992 года.")

# ---------------------------------------------------------------- Latin America and the Caribbean
city("CU", "havana", "Havana", "Havana, the capital of Cuba", "Гавана — столица Кубы",
     "Capital of Cuba, moved to its present site in 1519, where Spain's treasure fleets gathered; Old Havana and its fortifications are a UNESCO site since 1982.",
     "Столица Кубы, перенесённая на нынешнее место в 1519 году, где собирались испанские флоты с сокровищами; Старая Гавана с укреплениями — объект ЮНЕСКО с 1982 года.")
city("CL", "santiago", "Santiago-Chile", "Santiago, the capital of Chile", "Сантьяго — столица Чили",
     "Capital of Chile beneath the peaks of the Andes, founded by Pedro de Valdivia in 1541.",
     "Столица Чили под вершинами Анд, основанная Педро де Вальдивией в 1541 году.")
city("CL", "valparaiso", "Valparaiso-Chile", "Valparaíso, the port on the hills", "Вальпараисо — порт на холмах",
     "Chile's chief port on the Pacific, built on steep hills climbed by funiculars; its historic quarter is a UNESCO site, and the national congress sits here.",
     "Главный порт Чили на Тихом океане, построенный на крутых холмах, куда поднимают фуникулёры; исторический квартал — объект ЮНЕСКО, здесь заседает национальный конгресс.")
city("CO", "bogota", "Bogota", "Bogotá, the capital in the Andes", "Богота — столица в Андах",
     "Capital of Colombia in a fertile upland basin of the Andes at 2,640 m, founded by Gonzalo Jiménez de Quesada in 1538; the Gold Museum holds pre-Columbian treasures.",
     "Столица Колумбии в плодородной высокогорной котловине Анд на высоте 2640 м, основанная Гонсало Хименесом де Кесадой в 1538 году; Музей золота хранит доколумбовы сокровища.")
city("CO", "medellin", "Medellin-Colombia", "Medellín, Colombia's Manchester", "Медельин — колумбийский Манчестер",
     "One of Colombia's largest cities, in the steep, temperate Aburrá Valley of the Cordillera Central; a textile centre once called Colombia's Manchester.",
     "Один из крупнейших городов Колумбии в крутой долине Абурра с умеренным климатом в Центральной Кордильере; текстильный центр, который называли колумбийским Манчестером.")
city("CO", "cartagena", "Cartagena-Colombia", "Cartagena, the walled port of Colombia", "Картахена — порт-крепость Колумбии",
     "Port in northern Colombia at the end of Cartagena Bay, founded in 1533, where Spanish fleets took on gold; defended by massive walls and the 17th-century fortress of San Felipe de Barajas.",
     "Порт на севере Колумбии в глубине Картахенского залива, основанный в 1533 году, где испанские флоты грузили золото; защищён мощными стенами и крепостью Сан-Фелипе-де-Барахас XVII века.")
city("VE", "caracas", "Caracas", "Caracas, the capital of Venezuela", "Каракас — столица Венесуэлы",
     "Capital of Venezuela in a valley of the coastal mountains, founded in 1567; the birthplace of Simón Bolívar, the liberator of South America.",
     "Столица Венесуэлы в долине прибрежных гор, основанная в 1567 году; родина Симона Боливара, освободителя Южной Америки.")
city("EC", "quito", "Quito", "Quito, the capital on the equator", "Кито — столица на экваторе",
     "Capital of Ecuador at about 2,850 m on the slopes of the Pichincha volcano, just south of the equator; its colonial centre was among the first UNESCO World Heritage sites in 1978.",
     "Столица Эквадора на высоте около 2850 м на склонах вулкана Пичинча чуть южнее экватора; колониальный центр вошёл в число первых объектов Всемирного наследия ЮНЕСКО в 1978 году.")
city("BO", "la-paz", "La-Paz-Bolivia", "La Paz, the highest seat of government", "Ла-Пас — самая высокогорная резиденция правительства",
     "Seat of Bolivia's government in a canyon of the Altiplano at about 3,600 m, the highest capital city in the world; Sucre remains the constitutional capital.",
     "Резиденция правительства Боливии в каньоне Альтиплано на высоте около 3600 м, самая высокогорная столица мира; конституционной столицей остаётся Сукре.")
city("UY", "montevideo", "Montevideo", "Montevideo, the capital of Uruguay", "Монтевидео — столица Уругвая",
     "Capital of Uruguay on the Río de la Plata, founded in 1726 by Bruno Mauricio de Zabala; home to about two-fifths of all Uruguayans.",
     "Столица Уругвая на Ла-Плате, основанная в 1726 году Бруно Маурисио де Сабалой; здесь живёт около двух пятых всех уругвайцев.")
city("PA", "panama-city", "Panama-City", "Panama City at the Pacific end of the canal", "Панама у тихоокеанского конца канала",
     "Capital of Panama at the Pacific entrance of the Panama Canal, founded in 1519; the ruins of the old city sacked by Henry Morgan in 1671 lie near the modern skyline.",
     "Столица Панамы у тихоокеанского входа в Панамский канал, основанная в 1519 году; руины старого города, разграбленного Генри Морганом в 1671 году, лежат рядом с современными небоскрёбами.")
city("JM", "kingston", "Kingston-Jamaica", "Kingston, the capital of Jamaica", "Кингстон — столица Ямайки",
     "Capital of Jamaica on a natural harbour, founded in 1692 after an earthquake destroyed Port Royal.",
     "Столица Ямайки на естественной гавани, основанная в 1692 году после того, как землетрясение разрушило Порт-Ройал.")

# ---------------------------------------------------------------- Northern, Western and Central Europe
city("IS", "reykjavik", "Reykjavik", "Reykjavík, the northernmost capital", "Рейкьявик — самая северная столица",
     "Capital of Iceland and the world's northernmost national capital, settled by the Norseman Ingólfur Arnarson about 874; heated by geothermal water.",
     "Столица Исландии и самая северная столица мира, заселённая норвежцем Ингольфом Арнарсоном около 874 года; отапливается геотермальной водой.")
city("IE", "dublin", "Dublin", "Dublin on the Liffey", "Дублин на реке Лиффи",
     "Capital of Ireland at the mouth of the River Liffey, founded by the Vikings in the 9th century; the city of Joyce, Trinity College and the Book of Kells.",
     "Столица Ирландии в устье реки Лиффи, основанная викингами в IX веке; город Джойса, Тринити-колледжа и Келлской книги.")
city("FI", "helsinki", "Helsinki", "Helsinki, the daughter of the Baltic", "Хельсинки — дочь Балтики",
     "Capital of Finland on a peninsula in the Gulf of Finland, founded in 1550 by the Swedish king Gustav Vasa; it became the capital in 1812 under Russian rule and hosted the 1952 Olympics.",
     "Столица Финляндии на полуострове в Финском заливе, основанная в 1550 году шведским королём Густавом Васой; стала столицей в 1812 году под властью России, принимала Олимпиаду 1952 года.")
city("DK", "copenhagen", "Copenhagen", "Copenhagen, the city of the Little Mermaid", "Копенгаген — город Русалочки",
     "Capital of Denmark on the islands of Zealand and Amager; a village stood here by the early 10th century, and Bishop Absalon built a castle in 1167; the Little Mermaid and Tivoli are its symbols.",
     "Столица Дании на островах Зеландия и Амагер; деревня стояла здесь уже к началу X века, а в 1167 году епископ Абсалон построил замок; символы города — Русалочка и Тиволи.")
city("BE", "brussels", "Brussels", "Brussels, the capital of Europe", "Брюссель — столица Европы",
     "Capital of Belgium and the seat of the European Union's main institutions and, since 1967, of NATO headquarters; its Grand-Place is dominated by the Gothic Town Hall.",
     "Столица Бельгии и резиденция главных институтов Европейского союза, а с 1967 года и штаб-квартиры НАТО; над площадью Гран-Плас возвышается готическая ратуша.")
city("BE", "bruges", "Brugge", "Bruges, the Venice of the North", "Брюгге — Северная Венеция",
     "City of Flanders that was a great trading centre of medieval Europe at its zenith, whose canals and Gothic buildings survive; it is called the Venice of the North.",
     "Город Фландрии, в пору расцвета великий торговый центр средневековой Европы, чьи каналы и готические здания сохранились; его называют Северной Венецией.")
city("BE", "antwerp", "Antwerp-Belgium", "Antwerp, the diamond capital", "Антверпен — бриллиантовая столица",
     "Belgium's chief port on the Scheldt, the leading commercial hub of western Europe in the 15th century and the home of Rubens; an international centre of the diamond industry since the 16th century.",
     "Главный порт Бельгии на Шельде, ведущий торговый центр Западной Европы в XV веке и родина Рубенса; международный центр алмазной отрасли с XVI века.")
city("LU", "luxembourg-city", "Luxembourg-capital", "Luxembourg City, the fortress on the Alzette", "Люксембург — крепость на Альзете",
     "Capital of the Grand Duchy, built on the Bock promontory above the ravines of the Alzette around a fortress once called the strongest in Europe after Gibraltar; it hosts the European Court of Justice.",
     "Столица Великого герцогства на мысе Бок над ущельями Альзета вокруг крепости, которую называли сильнейшей в Европе после Гибралтара; здесь заседает Европейский суд.")
city("HU", "budapest", "Budapest", "Budapest, the pearl of the Danube", "Будапешт — жемчужина Дуная",
     "Capital of Hungary formed in 1873 by uniting Buda and Óbuda on the hills with Pest on the plain across the Danube; its thermal baths and the Parliament building are famous.",
     "Столица Венгрии, образованная в 1873 году объединением Буды и Обуды на холмах с Пештом на равнине за Дунаем; знамениты термальные купальни и здание парламента.")
city("RO", "bucharest", "Bucharest", "Bucharest, the capital of Romania", "Бухарест — столица Румынии",
     "Capital of Romania on the Dâmbovița River, the capital since 1862; it holds the enormous House of the People, now the Palace of the Parliament, built under Ceaușescu.",
     "Столица Румынии на реке Дымбовица, столица с 1862 года; здесь стоит огромный Дом народа, ныне Дворец парламента, построенный при Чаушеску.")
city("BG", "sofia", "Sofia", "Sofia, the capital of Bulgaria", "София — столица Болгарии",
     "Capital of Bulgaria at the foot of Mount Vitosha, the Roman Serdica; the capital since 1879, with the Alexander Nevsky Cathedral as its landmark.",
     "Столица Болгарии у подножия горы Витоша, римская Сердика; столица с 1879 года, достопримечательность — собор Александра Невского.")
city("RS", "belgrade", "Belgrade", "Belgrade, the white city on two rivers", "Белград — белый город на двух реках",
     "Capital of Serbia at the confluence of the Sava and the Danube, a fortress city fought over for centuries; the Kalemegdan fortress overlooks the rivers.",
     "Столица Сербии при слиянии Савы и Дуная, город-крепость, за который веками шла борьба; над реками возвышается крепость Калемегдан.")
city("HR", "zagreb", "Zagreb", "Zagreb, the capital of Croatia", "Загреб — столица Хорватии",
     "Capital and chief city of Croatia at the foot of Medvednica Hill, formed from the medieval twin towns of Gradec and Kaptol.",
     "Столица и главный город Хорватии у подножия холма Медведница, образованный из средневековых городов-близнецов Градец и Каптол.")
city("HR", "split", "Split-Croatia", "Split, the city in Diocletian's palace", "Сплит — город во дворце Диоклетиана",
     "Chief city of Dalmatia on the Croatian coast, which grew inside and around the palace built by the Roman emperor Diocletian in 295–305 CE; a UNESCO site since 1979.",
     "Главный город Далмации на хорватском побережье, выросший внутри и вокруг дворца, построенного римским императором Диоклетианом в 295–305 годах н. э.; объект ЮНЕСКО с 1979 года.")
city("SI", "ljubljana", "Ljubljana", "Ljubljana, the capital of Slovenia", "Любляна — столица Словении",
     "Capital of Slovenia on the Ljubljanica River, the Roman Emona; rebuilt after an earthquake in 1895, it is known for the bridges and buildings of the architect Jože Plečnik.",
     "Столица Словении на реке Любляница, римская Эмона; отстроенная после землетрясения 1895 года, известна мостами и зданиями архитектора Йоже Плечника.")
city("SK", "bratislava", "Bratislava", "Bratislava, the capital on the Danube", "Братислава — столица на Дунае",
     "Capital of Slovakia on the Danube near Austria and Hungary; as Pressburg (Pozsony) it was the capital of Hungary from 1536 to 1783, and Habsburg kings of Hungary were crowned in its Cathedral of St. Martin.",
     "Столица Словакии на Дунае у границ с Австрией и Венгрией; как Пресбург (Пожонь) была столицей Венгрии с 1536 по 1783 год, а Габсбургов короновали венгерскими королями в соборе Святого Мартина.")
city("BA", "sarajevo", "Sarajevo", "Sarajevo, the capital of Bosnia and Herzegovina", "Сараево — столица Боснии и Герцеговины",
     "Capital of Bosnia and Herzegovina in the valley of the Miljacka beneath Mount Trebević; the assassination of Archduke Franz Ferdinand here in 1914 sparked the First World War, and it hosted the 1984 Winter Olympics.",
     "Столица Боснии и Герцеговины в узкой долине реки Миляцка под горой Требевич; убийство здесь эрцгерцога Франца Фердинанда в 1914 году развязало Первую мировую войну; принимала зимнюю Олимпиаду 1984 года.")
city("AL", "tirana", "Tirana", "Tirana, the capital of Albania", "Тирана — столица Албании",
     "Capital of Albania founded in the early 17th century by the Turkish general Barkinzade Süleyman Pasha and made the capital in 1920.",
     "Столица Албании, основанная в начале XVII века турецким военачальником Баркинзаде Сулейман-пашой и ставшая столицей в 1920 году.")
city("MK", "skopje", "Skopje", "Skopje, the capital of North Macedonia", "Скопье — столица Северной Македонии",
     "Capital of North Macedonia on the Vardar River, rebuilt after the earthquake of 1963 left some 80 percent of the city in ruins; an old stone bridge spans the river.",
     "Столица Северной Македонии на реке Вардар, отстроенная после землетрясения 1963 года, оставившего в руинах около 80 процентов города; реку пересекает старый каменный мост.")
city("LT", "vilnius", "Vilnius", "Vilnius, the Baroque capital", "Вильнюс — барочная столица",
     "Capital of Lithuania at the confluence of the Neris and Vilnia rivers, the capital of the Grand Duchy of Lithuania from the 14th century; its Baroque old town is a UNESCO site.",
     "Столица Литвы при слиянии Нерис и Вильни, столица Великого княжества Литовского с XIV века; барочный старый город — объект ЮНЕСКО.")
city("LV", "riga", "Riga", "Riga, the Art Nouveau capital", "Рига — столица модерна",
     "Capital of Latvia on the Daugava near the Baltic, founded in 1201 by Bishop Albert of Buxhoevden and a Hanseatic city from 1282; its historic centre with Jugendstil facades is a UNESCO site since 1997.",
     "Столица Латвии на Даугаве близ Балтики, основанная в 1201 году епископом Альбертом фон Буксгевденом и ганзейский город с 1282 года; исторический центр с фасадами югендстиля — объект ЮНЕСКО с 1997 года.")
city("EE", "tallinn", "Tallinn", "Tallinn, the medieval Hanseatic city", "Таллин — средневековый ганзейский город",
     "Capital of Estonia on the Gulf of Finland, known as Reval under Danish, German and Swedish rule since 1219; its walled medieval Lower Town is a UNESCO site since 1997.",
     "Столица Эстонии на Финском заливе, с 1219 года известная как Ревель под властью датчан, немцев и шведов; обнесённый стенами средневековый Нижний город — объект ЮНЕСКО с 1997 года.")
city("MT", "valletta", "Valletta", "Valletta, the fortress capital of Malta", "Валлетта — столица-крепость Мальты",
     "Capital of Malta built by the Knights of St. John after the Great Siege of 1565 and named after their Grand Master Jean de Valette; the whole fortified city is a UNESCO site.",
     "Столица Мальты, построенная рыцарями-иоаннитами после Великой осады 1565 года и названная в честь их великого магистра Жана де Валетта; весь укреплённый город — объект ЮНЕСКО.")
city("CY", "nicosia", "Nicosia", "Nicosia, the divided capital", "Никосия — разделённая столица",
     "Capital of Cyprus in the centre of the island, encircled by Venetian walls of 1489–1571; divided since 1974 between the Republic of Cyprus in the south and the Turkish Cypriot-administered north.",
     "Столица Кипра в центре острова, окружённая венецианскими стенами 1489–1571 годов; с турецкого вторжения 1974 года разделена между Республикой Кипр на юге и управляемым турками-киприотами севером.")

# ---------------------------------------------------------------- New Zealand and Taiwan
city("NZ", "auckland", "Auckland-New-Zealand", "Auckland, the city of sails", "Окленд — город парусов",
     "New Zealand's largest city on an isthmus between two harbours, built among several extinct volcanic cones; established as the capital in 1840 and superseded by Wellington in 1865, famous for America's Cup yachting.",
     "Крупнейший город Новой Зеландии на перешейке между двумя гаванями среди нескольких потухших вулканических конусов; столица с 1840 года, уступившая Веллингтону в 1865-м; знаменит яхтенным Кубком Америки.")
city("NZ", "wellington", "Wellington-New-Zealand", "Wellington, the capital of New Zealand", "Веллингтон — столица Новой Зеландии",
     "Capital of New Zealand at the extreme south of the North Island, where the seat of government was transferred from Auckland in 1865.",
     "Столица Новой Зеландии на крайнем юге Северного острова, куда в 1865 году перенесли резиденцию правительства из Окленда.")
city("NZ", "christchurch", "Christchurch-New-Zealand", "Christchurch, the Garden City of the Plains", "Крайстчерч — город-сад равнин",
     "Most populous city of the South Island, founded in 1850–1851 by the Canterbury Association as a model Church of England settlement; severely damaged by the earthquakes of 2010 and 2011.",
     "Самый населённый город Южного острова, основанный в 1850–1851 годах Кентерберийской ассоциацией как образцовое поселение Англиканской церкви; сильно пострадал от землетрясений 2010 и 2011 годов.")
city("TW", "taipei", "Taipei", "Taipei, the seat of government of Taiwan", "Тайбэй — резиденция правительства Тайваня",
     "Seat of government of Taiwan in a bowl-shaped valley near the island's northern tip, grown greatly since 1949; the National Palace Museum holds the imperial Chinese collection, and Taipei 101 dominates the skyline.",
     "Резиденция правительства Тайваня в чашеобразной долине у северной оконечности острова, сильно разросшаяся после 1949 года; Национальный дворцовый музей хранит императорскую китайскую коллекцию, над городом доминирует Тайбэй 101.")

Path(__file__).with_name("delta.json").write_text(
    json.dumps({"sources": S, "countries": dict(C)}, ensure_ascii=False, indent=2) + "\n",
    encoding="utf-8", newline="\n")
print(sum(len(v) for v in C.values()), "items in", len(C), "countries,", len(S), "sources")
