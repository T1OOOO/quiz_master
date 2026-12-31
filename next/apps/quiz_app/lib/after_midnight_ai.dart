part of 'after_midnight.dart';

const weirdRound = MidnightRound(
  "Это точно традиция?",
  "Is that really a tradition?",
  "Самые странные новогодние обычаи, и все настоящие",
  "The oddest New Year customs, all of them real",
  [
    MidnightPair(
      MidnightQuestion(
        "В шведском Евле каждый год ставят гигантского соломенного козла. Чем это обычно кончается?",
        [
          "Его сжигают хулиганы",
          "Его съедают лоси",
          "Он уплывает в море",
          "Его выбирают мэром",
        ],
        "За козлом следят камеры, охрана и весь интернет. Козёл всё равно в группе риска.",
      ),
      MidnightQuestion(
        "The Swedish town of Gävle builds a giant straw goat every year. How does it often end?",
        [
          "Vandals burn it down",
          "Moose eat it",
          "It floats out to sea",
          "It is elected mayor",
        ],
        "Cameras, guards and the whole internet watch the goat. The goat is still a high-risk client.",
      ),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что японцы заказывают на Рождество за несколько недель вперёд?",
        ["Жареную курицу KFC", "Пельмени", "Пиццу с ананасом", "Шаурму"],
        "Рекламная кампания семидесятых удалась настолько, что полковник Сандерс теперь почти Дед Мороз.",
      ),
      MidnightQuestion(
        "What do people in Japan order weeks ahead for Christmas?",
        ["KFC fried chicken", "Dumplings", "Pineapple pizza", "Kebabs"],
        "A 1970s ad campaign worked so well that Colonel Sanders is practically Santa.",
      ),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что испанцы пытаются успеть съесть под двенадцать ударов часов?",
        ["12 виноградин", "12 оливок", "12 креветок", "Целый хамон"],
        "Первое желание года: прожевать.",
      ),
      MidnightQuestion(
        "What do Spaniards try to finish during the twelve midnight chimes?",
        ["12 grapes", "12 olives", "12 prawns", "A whole ham"],
        "The first wish of the year is to be able to swallow.",
      ),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "Датчанин нашёл утром у двери гору битой посуды. Что это значит?",
        [
          "Его любят друзья",
          "Пора платить налог",
          "Соседи переезжают",
          "Кот научился открывать шкаф",
        ],
        "Чем больше осколков, тем больше друзей. И тем нужнее тапочки.",
      ),
      MidnightQuestion(
        "A Dane finds a heap of smashed plates at the front door. What does it mean?",
        [
          "Friends care about them",
          "Taxes are due",
          "The neighbours are moving",
          "The cat can open cupboards",
        ],
        "More shards mean more friends. Also, wear slippers.",
      ),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "Сколько раз бьют в колокол японские храмы в новогоднюю ночь?",
        ["108", "12", "24", "2027"],
        "По удару на каждую земную страсть. На «доесть салат в три ночи» приходится отдельный.",
      ),
      MidnightQuestion(
        "How many times do Japanese temples ring the bell on New Year’s Eve?",
        ["108", "12", "24", "2027"],
        "One for each worldly desire. Leftovers at 3 a.m. surely get their own.",
      ),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion(
        "Немцы каждый Новый год пересматривают скетч «Ужин на одного». Обо что там всё время спотыкается дворецкий?",
        ["О голову тигра", "О порог", "О таксу", "О собственные шнурки"],
        "Тигр уже много лет самый стабильный участник новогоднего эфира.",
      ),
      MidnightQuestion(
        "Every New Year’s Eve Germans rewatch the sketch Dinner for One. What does the butler keep tripping over?",
        ["A tiger’s head", "The doorstep", "A dachshund", "His own shoelaces"],
        "The tiger has been the most reliable face on holiday television for decades.",
      ),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что итальянцы надевают под праздничный наряд на удачу?",
        ["Красное бельё", "Полосатые носки", "Купальник", "Бабушкин свитер"],
        "Удача, может, и не придёт, зато стирать отдельно от белого придётся точно.",
      ),
      MidnightQuestion(
        "What do Italians wear under their party clothes for luck?",
        ["Red underwear", "Striped socks", "A swimsuit", "Grandma’s jumper"],
        "Luck may not show up, but a separate wash certainly will.",
      ),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion(
        "Зачем колумбийцы в полночь бегают вокруг квартала с пустым чемоданом?",
        [
          "Чтобы весь год путешествовать",
          "Чтобы найти такси",
          "Чтобы сбросить салат",
          "Чтобы запутать гостей",
        ],
        "Самый дешёвый перелёт года: без досмотра и доплаты за багаж.",
      ),
      MidnightQuestion(
        "Why do some Colombians run round the block at midnight with an empty suitcase?",
        [
          "To travel all year",
          "To find a taxi",
          "To burn off dinner",
          "To confuse the guests",
        ],
        "The cheapest trip of the year: no security queue and no baggage fee.",
      ),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion("Кого в Эквадоре сжигают в новогоднюю ночь?", [
        "Чучело старого года",
        "Ёлку соседа",
        "Квитанции",
        "Снеговика",
      ], "Часто чучело похоже на политика. Чистое совпадение, конечно."),
      MidnightQuestion("What do Ecuadorians burn on New Year’s Eve?", [
        "An effigy of the old year",
        "The neighbour’s tree",
        "Utility bills",
        "A snowman",
      ], "It often resembles a politician. Pure coincidence, naturally."),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion("Как финны узнают, что их ждёт в новом году?", [
        "Льют расплавленное олово в воду",
        "Спрашивают лося",
        "Считают комаров",
        "Гадают на сауне",
      ], "Получилась клякса. К деньгам, любви или к новому ведру."),
      MidnightQuestion("How do Finns find out what the new year will bring?", [
        "They pour molten tin into water",
        "They ask a moose",
        "They count mosquitoes",
        "They read sauna steam",
      ], "It came out as a blob. That means money, love or a new bucket."),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "Сколько раз за сутки космонавты на МКС могут увидеть рассвет, в том числе первого января?",
        ["Около 16", "Один", "Около 100", "Ни одного"],
        "Утро первого января шестнадцать раз подряд. Держитесь, ребята.",
      ),
      MidnightQuestion(
        "How many sunrises a day can the ISS crew see, even on 1 January?",
        ["About 16", "One", "About 100", "None"],
        "Sixteen New Year’s mornings in a row. Stay strong, everyone.",
      ),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "Пётр I перевёл страну на новый счёт лет. После какого года на Руси наступил 1700-й?",
        ["7208-го", "1699-го", "999-го", "3024-го"],
        "Скинули пять с половиной тысяч лет за ночь. Ни один крем так не может.",
      ),
      MidnightQuestion(
        "Peter the Great changed how Russia counted years. Which year came just before 1700 there?",
        ["7208", "1699", "999", "3024"],
        "Five and a half thousand years younger overnight. No face cream can compete.",
      ),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion(
        "Почему ключ героя «Иронии судьбы» подошёл к чужой двери?",
        [
          "Дома и замки были типовые",
          "Он был слесарем",
          "Дверь была нарисована",
          "Помог Дед Мороз",
        ],
        "Сегодня он бы не вспомнил код домофона, и фильм кончился бы у подъезда.",
      ),
      MidnightQuestion(
        "In the Soviet classic The Irony of Fate, why does the hero’s key open a stranger’s flat?",
        [
          "Buildings and locks are identical",
          "He is a locksmith",
          "The door is painted on",
          "Santa helps him",
        ],
        "Today he would forget the entry code and the film would end outside.",
      ),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion(
        "С каким подарком шотландцы ждут первого гостя в новом году?",
        [
          "С куском угля",
          "С мешком картошки",
          "С волынкой напрокат",
          "С живой овцой",
        ],
        "Обычно нам говорят, что уголь дарят плохим детям. Шотландцы просто экономят на отоплении.",
      ),
      MidnightQuestion(
        "What gift does the first Scottish visitor of the year traditionally bring?",
        [
          "A lump of coal",
          "A sack of potatoes",
          "A rented bagpipe",
          "A live sheep",
        ],
        "Elsewhere coal is for naughty children. Scots see free heating.",
      ),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "Чем некоторые запасаются, чтобы часами ждать полуночи на Таймс-сквер без туалетов?",
        [
          "Подгузниками для взрослых",
          "Складной лодкой",
          "Валенками",
          "Кактусом",
        ],
        "С Новым годом, с новым опытом.",
      ),
      MidnightQuestion(
        "Times Square has no public toilets for the crowd. What do some people bring for the long wait?",
        ["Adult nappies", "A folding boat", "Felt boots", "A cactus"],
        "New year, new experiences.",
      ),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion("Какой фрукт греки разбивают о порог на счастье?", [
        "Гранат",
        "Арбуз",
        "Банан",
        "Кокос",
      ], "Чем дальше разлетелись зёрна, тем больше удачи. И уборки."),
      MidnightQuestion(
        "Which fruit do Greeks smash on the doorstep for luck?",
        ["A pomegranate", "A watermelon", "A banana", "A coconut"],
        "The further the seeds fly, the more luck you get. And mopping.",
      ),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какой узор на Филиппинах надевают в Новый год, чтобы водились деньги?",
        ["Горошек", "Клетку", "Зебру", "Камуфляж"],
        "Круглое похоже на монеты. Осталось убедить в этом банк.",
      ),
      MidnightQuestion(
        "Which pattern do Filipinos wear on New Year’s Eve to attract money?",
        ["Polka dots", "Tartan", "Zebra stripes", "Camouflage"],
        "Round things look like coins. Now convince the bank.",
      ),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion(
        "Чем прославилась новогодняя ночь в районе Хиллброу в Йоханнесбурге?",
        [
          "Из окон летели холодильники",
          "По улицам бегали страусы",
          "Все молчали до утра",
          "Там запретили салаты",
        ],
        "Полиция советовала смотреть вверх. Старая техника тоже хотела на улицу.",
      ),
      MidnightQuestion(
        "What made New Year’s Eve in Johannesburg’s Hillbrow district notorious?",
        [
          "Fridges flew out of windows",
          "Ostriches ran the streets",
          "Everyone stayed silent",
          "Salads were banned",
        ],
        "Police advised looking up. The old appliances wanted to go out too.",
      ),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion(
        "В чьих шкурах румыны танцуют, чтобы прогнать злых духов старого года?",
        ["В медвежьих", "В заячьих", "В ежовых", "В крокодильих"],
        "Духи посмотрели на толпу медведей с барабанами и сами вызвали такси.",
      ),
      MidnightQuestion(
        "Which animal do Romanians dress as to dance away the old year’s evil spirits?",
        ["A bear", "A hare", "A hedgehog", "A crocodile"],
        "The spirits saw a crowd of drumming bears and called a cab.",
      ),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что лежало в ресторанном салате Оливье до того, как туда пришла колбаса?",
        ["Рябчик", "Селёдка", "Пельмени", "Ананас"],
        "Рябчика сократили. Горошек остался и сделал карьеру.",
      ),
      MidnightQuestion(
        "What was in the original restaurant Olivier salad before sausage took over?",
        ["Hazel grouse", "Herring", "Dumplings", "Pineapple"],
        "The grouse was made redundant. The peas stayed and built a career.",
      ),
      tile: 19,
    ),
  ],
  album: 54,
  reveal: true,
);

const literalRound = MidnightRound(
  "ИИ рисует крылатые фразы",
  "AI draws idioms",
  "Он всё понял буквально. Угадай исходный запрос",
  "It took every word literally. Guess the request",
  [
    MidnightPair(
      MidnightQuestion(
        "«Она пищит и требует сыр. Точно подключать через USB?» Что просили нарисовать?",
        ["Компьютерную мышь", "Клавиатуру", "Принтер", "Веб-камеру"],
        "Беспроводная модель сбежала под холодильник.",
      ),
      MidnightQuestion(
        "“It squeaks and wants cheese. Should I still plug it in?” What was the request?",
        ["A computer mouse", "A keyboard", "A printer", "A webcam"],
        "The wireless model has run off behind the fridge.",
      ),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Горчицу нанёс. Клиент виляет хвостом». Что было в запросе?",
        ["Хот-дог", "Гамбургер", "Шаурма", "Корн-дог для мопса"],
        "Просим не волноваться: такса просто арендовала булочку.",
      ),
      MidnightQuestion(
        "“Mustard applied. The customer is wagging its tail.” What was the prompt?",
        ["A hot dog", "A burger", "A kebab", "A bagel"],
        "No need to worry. The dachshund is only renting the bun.",
      ),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Серверы подняты на высоту три тысячи метров. Если пойдёт дождь, данные промокнут». Что заказывали?",
        ["Облачное хранилище", "Авиабилеты", "Прогноз погоды", "Горный курорт"],
        "Резервная копия будет в тумане.",
      ),
      MidnightQuestion(
        "“Servers raised to 3,000 metres. Data may get wet if it rains.” What was ordered?",
        [
          "Cloud storage",
          "Plane tickets",
          "A weather forecast",
          "A ski resort",
        ],
        "The backup is kept in fog.",
      ),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Извилины построены, лестницы приставлены, ров взят». Что просили изобразить?",
        ["Мозговой штурм", "Урок истории", "Экзамен", "Головную боль"],
        "Обычно всё кончается стикерами на доске. А тут хотя бы крепость взяли.",
      ),
      MidnightQuestion(
        "“Grey matter in position, ladders up, moat crossed.” What should it have drawn?",
        ["A brainstorm", "A history lesson", "An exam", "A headache"],
        "It usually ends with sticky notes. This time they took a castle.",
      ),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Ноутбук принял все. Просит молока». На что согласился пользователь?",
        [
          "На файлы cookie",
          "На обновление",
          "На рассылку",
          "На пробный период",
        ],
        "Кнопку «Отклонить все» спрятали на верхней полке.",
      ),
      MidnightQuestion(
        "“The laptop accepted them all and now wants milk.” What did the user agree to?",
        ["Cookies", "An update", "A newsletter", "A free trial"],
        "The “Reject all” jar is on the top shelf.",
      ),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Поселил насекомых согласно описанию чувств». Что испытывал заказчик?",
        [
          "Бабочек в животе",
          "Мурашки по коже",
          "Тараканов в голове",
          "Комариный укус",
        ],
        "Романтика закончилась у гастроэнтеролога.",
      ),
      MidnightQuestion(
        "“Insects installed, as your feelings described.” What did the customer have?",
        [
          "Butterflies in the stomach",
          "Ants in the pants",
          "A bee in the bonnet",
          "A flea in the ear",
        ],
        "The romance ended at the doctor’s.",
      ),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Жильцы шкафа просят не хлопать дверцей». Что просили показать?",
        [
          "Скелеты в шкафу",
          "Гардеробную",
          "Урок анатомии",
          "Распродажу пальто",
        ],
        "Зато все тайны висят на плечиках, аккуратно и по сезону.",
      ),
      MidnightQuestion(
        "“The wardrobe’s residents ask you not to slam the door.” What was the request?",
        [
          "Skeletons in the closet",
          "A walk-in wardrobe",
          "An anatomy class",
          "A coat sale",
        ],
        "At least the secrets are on hangers and sorted by season.",
      ),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Рыдает уже второй час, а обедать не перестал». Что это?",
        [
          "Крокодиловы слёзы",
          "Дождь в зоопарке",
          "Резка лука",
          "Болотный насморк",
        ],
        "Платок он тоже съел.",
      ),
      MidnightQuestion(
        "“He has cried for two hours without pausing lunch.” What was requested?",
        [
          "Crocodile tears",
          "Rain at the zoo",
          "Chopping onions",
          "A swamp cold",
        ],
        "He ate the handkerchief too.",
      ),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Стая ушла на юг. Кажется, вы опоздали». Что имели в виду?",
        [
          "Время летит",
          "Перелёт птиц",
          "Смену часовых поясов",
          "Сломанный будильник",
        ],
        "До весны не вернётся. Можно не заводить.",
      ),
      MidnightQuestion(
        "“The flock has gone south. I think you are late.” What was meant?",
        ["Time flies", "Bird migration", "Jet lag", "A broken alarm"],
        "It will be back in spring. Snooze until then.",
      ),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion("«Прочёл всю полку. Потом съел». Кого заказывали?", [
        "Книжного червя",
        "Библиотекаря",
        "Школьника",
        "Критика",
      ], "Говорит, что классика сытнее."),
      MidnightQuestion(
        "“He read the whole shelf, then ate it.” Who was requested?",
        ["A bookworm", "A librarian", "A schoolboy", "A critic"],
        "He says the classics are more filling.",
      ),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Перья в пижаме, кофе в крыле, дедлайн утром». Кого просили нарисовать?",
        ["Человека-сову", "Ночного сторожа", "Пилота", "Официанта"],
        "На слова «ложись пораньше» отвечает «угу».",
      ),
      MidnightQuestion(
        "“Feathers in pyjamas, coffee in wing, deadline at dawn.” Who was requested?",
        ["A night owl", "A night guard", "A pilot", "A waiter"],
        "Tell it to go to bed early and it just says “who?”.",
      ),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Поёт в последний раз. Уже третий прощальный тур». Что просили?",
        ["Лебединую песню", "Утиную охоту", "Караоке", "Гимн пруда"],
        "На бис выйдет обязательно.",
      ),
      MidnightQuestion(
        "“This is the final performance. Third farewell tour so far.” What was requested?",
        ["A swan song", "A duck hunt", "Karaoke", "A pond anthem"],
        "There will, of course, be an encore.",
      ),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Молния на спине не застёгивается, но овцы пока верят». Кто это?",
        ["Волк в овечьей шкуре", "Пастух", "Модельер", "Пудель"],
        "Пришёл на новогодний корпоратив и попросил показать, где тут закуски.",
      ),
      MidnightQuestion(
        "“The zip is stuck, but the flock still believes it.” Who is this?",
        [
          "A wolf in sheep’s clothing",
          "A shepherd",
          "A fashion designer",
          "A poodle",
        ],
        "He came to the office party and asked where the starters were sitting.",
      ),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Шторм девять баллов. Просьба не размешивать ложкой». Что заказали?",
        [
          "Бурю в стакане",
          "Чай с лимоном",
          "Морской круиз",
          "Стиральную машину",
        ],
        "Капитан требует сахар и спасательный пакетик.",
      ),
      MidnightQuestion(
        "“Force nine gale. Please do not stir.” What was ordered?",
        [
          "A storm in a teacup",
          "Lemon tea",
          "A sea cruise",
          "A washing machine",
        ],
        "The captain requests sugar and a life-bag.",
      ),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Торт разделён честно: ему и немного крошек остальным». Что просили изобразить?",
        ["Львиную долю", "День рождения в зоопарке", "Диету", "Урок дробей"],
        "Спорить с методикой никто не решился.",
      ),
      MidnightQuestion(
        "“The cake was divided fairly: his part, and some crumbs.” What was the request?",
        ["The lion’s share", "A zoo birthday", "A diet", "A fractions lesson"],
        "Nobody dared question the method.",
      ),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion("«Сено проверено на 4 процента. Уже чихаю». Что ищем?", [
        "Иголку в стоге сена",
        "Завтрак для коня",
        "Ключи от дачи",
        "Сеновал на карте",
      ], "Нашёл бы быстрее, если бы сел."),
      MidnightQuestion(
        "“Four per cent of the hay checked. Already sneezing.” What is it searching for?",
        [
          "A needle in a haystack",
          "Breakfast for a horse",
          "The barn keys",
          "A lost farmer",
        ],
        "Sitting down would have found it faster.",
      ),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Штукатурка всё слышит. Просит говорить погромче». Что было в запросе?",
        [
          "У стен есть уши",
          "Ремонт в ванной",
          "Умная колонка",
          "Концертный зал",
        ],
        "Соседям теперь даже стакан прикладывать не нужно.",
      ),
      MidnightQuestion(
        "“The plaster heard everything and asks you to speak up.” What was the prompt?",
        [
          "The walls have ears",
          "A bathroom refit",
          "A smart speaker",
          "A concert hall",
        ],
        "The neighbours no longer need a glass.",
      ),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Постирал при сорока градусах. Мелочь села». Что просили показать?",
        [
          "Отмывание денег",
          "Банковский сейф",
          "Осенний листопад",
          "Выгодный кешбэк",
        ],
        "Сушить на верёвке, гладить через бухгалтера.",
      ),
      MidnightQuestion(
        "“Washed at forty degrees. The small change shrank.” What was requested?",
        [
          "Money laundering",
          "A bank vault",
          "Falling leaves",
          "Great cashback",
        ],
        "Line dry. Iron through an accountant.",
      ),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Небоскрёбы держатся крепко, но снизу кто-то уже откусил». Какой город заказали?",
        ["Нью-Йорк", "Париж", "Яблоневый Сад", "Рим"],
        "Большое Яблоко. Мэрия просит туристов есть не здесь.",
      ),
      MidnightQuestion(
        "“The skyscrapers are stable, but someone has taken a bite.” Which city was ordered?",
        ["New York", "Paris", "Orlando", "Rome"],
        "The Big Apple. The city asks tourists to snack elsewhere.",
      ),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Пульса нет. Зато можно мостить дорожки». Что поручили нарисовать?",
        ["Каменное сердце", "Почку", "Музей минералов", "Памятник врачу"],
        "Кардиолог развёл руками и позвал геолога.",
      ),
      MidnightQuestion(
        "“No pulse, but excellent for paving.” What was it told to draw?",
        [
          "A heart of stone",
          "A kidney",
          "A mineral museum",
          "A statue of a doctor",
        ],
        "The cardiologist gave up and called a geologist.",
      ),
      tile: 19,
    ),
  ],
  album: 55,
);

const proverbsRound = MidnightRound(
  "ИИ рисует пословицы",
  "AI draws proverbs",
  "Нейросеть старалась. Угадай, что это за мудрость",
  "The robot did its best. Name the old saying",
  [
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Осмотр закончен, кариеса нет, бантик мешал». Какая это пословица?",
        [
          "Дарёному коню в зубы не смотрят",
          "Конь о четырёх ногах, и тот спотыкается",
          "Старый конь борозды не портит",
          "Не в коня корм",
        ],
        "Конь попросил чек и гарантию на два года.",
      ),
      MidnightQuestion(
        "“Check-up complete. No cavities. The bow was in the way.” Which proverb is it?",
        [
          "Don’t look a gift horse in the mouth",
          "Hold your horses",
          "You can lead a horse to water",
          "Straight from the horse’s mouth",
        ],
        "The horse would like a receipt and a two-year warranty.",
      ),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Птица прибыла. Сезон не включился». Что я рисовал?",
        [
          "Одна ласточка весны не делает",
          "Ранняя пташка носок чистит",
          "Синица в руках",
          "Всяк кулик своё болото хвалит",
        ],
        "Ласточка требует вернуть деньги за тур.",
      ),
      MidnightQuestion(
        "“The bird has arrived. The season failed to load.” What was I drawing?",
        [
          "One swallow doesn’t make a summer",
          "The early bird catches the worm",
          "A bird in the hand",
          "Birds of a feather",
        ],
        "The swallow wants a refund on the package holiday.",
      ),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Развернул обёртку. Сорока плачет, стоматолог доволен». Угадаете?",
        [
          "Не всё то золото, что блестит",
          "Слово — серебро",
          "Мал золотник, да дорог",
          "Копейка рубль бережёт",
        ],
        "Зато шоколад можно съесть, а слиток попробуйте разжевать.",
      ),
      MidnightQuestion(
        "“Wrapper removed. The magpie is in tears, the dentist is thrilled.” Any guesses?",
        [
          "All that glitters is not gold",
          "Every cloud has a silver lining",
          "Good things come in small packages",
          "A penny saved is a penny earned",
        ],
        "At least you can eat chocolate. Try chewing a gold bar.",
      ),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Усы совпали на сто процентов. Тест на отцовство не нужен». Что это?",
        [
          "Яблоко от яблони недалеко падает",
          "Запретный плод сладок",
          "Яблоку негде упасть",
          "Одно гнилое яблоко портит бочку",
        ],
        "Обоих не устраивает погода, власть и новые сорта.",
      ),
      MidnightQuestion(
        "“Moustache match: one hundred per cent. No paternity test needed.” What is it?",
        [
          "The apple doesn’t fall far from the tree",
          "Forbidden fruit is sweetest",
          "An apple a day keeps the doctor away",
          "One bad apple spoils the barrel",
        ],
        "They both dislike the weather and modern varieties.",
      ),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Хозяин с чемоданом вышел. Диджей зашёл через норку». Какая мудрость?",
        [
          "Кот из дома — мыши в пляс",
          "Не всё коту масленица",
          "Доброе слово и кошке приятно",
          "Повадился кот за салом",
        ],
        "Соседи снизу жаловались на топот двадцати восьми лапок.",
      ),
      MidnightQuestion(
        "“The landlord left with a suitcase. The DJ came in through the skirting board.” Which saying?",
        [
          "When the cat’s away, the mice will play",
          "Curiosity killed the cat",
          "Let sleeping dogs lie",
          "Quiet as a mouse",
        ],
        "The downstairs neighbours complained about 28 tiny feet.",
      ),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Прибор раскалён. Кузнец очень торопится, рубашки боятся». Что в запросе?",
        [
          "Куй железо, пока горячо",
          "Всяк кузнец своего счастья",
          "Не в свои сани не садись",
          "Клин клином вышибают",
        ],
        "Теперь это самый плоский утюг в мире.",
      ),
      MidnightQuestion(
        "“The appliance is glowing. The blacksmith is in a hurry, the shirts are scared.” What was the prompt?",
        [
          "Strike while the iron is hot",
          "Many irons in the fire",
          "Haste makes waste",
          "Practice makes perfect",
        ],
        "It is now the flattest iron in the world.",
      ),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Громкость сто процентов, транспорт не реагирует». Назовите пословицу",
        [
          "Собака лает — караван идёт",
          "Не буди спящую собаку",
          "Как собака на сене",
          "С волками жить — по-волчьи выть",
        ],
        "Верблюд потом признался: он просто был в наушниках.",
      ),
      MidnightQuestion(
        "“Volume at maximum. Traffic is not responding.” Name the proverb",
        [
          "The dogs bark, but the caravan moves on",
          "Let sleeping dogs lie",
          "Every dog has its day",
          "You can’t teach an old dog new tricks",
        ],
        "A camel later admitted it was wearing headphones.",
      ),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Две цели, один бегун, ноль результатов». Что изображено?",
        [
          "За двумя зайцами погонишься — ни одного не поймаешь",
          "Волка ноги кормят",
          "Тише едешь — дальше будешь",
          "Сколько волка ни корми",
        ],
        "Зайцы встретились за холмом и обменялись медалями.",
      ),
      MidnightQuestion(
        "“Two targets, one runner, zero results.” What is shown here?",
        [
          "If you chase two hares, you catch neither",
          "Slow and steady wins the race",
          "The hare and the tortoise",
          "Mad as a March hare",
        ],
        "The hares met behind the hill and exchanged medals.",
      ),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Бухгалтерия открыта, а сотрудники ещё в скорлупе». Узнаёте?",
        [
          "Цыплят по осени считают",
          "Яйца курицу не учат",
          "Курочка по зёрнышку клюёт",
          "Деньги любят счёт",
        ],
        "Одного сотрудника записали дважды. Он оказался двойным желтком.",
      ),
      MidnightQuestion(
        "“Accounting is open, but the staff are still in their shells.” Recognise it?",
        [
          "Don’t count your chickens before they hatch",
          "Which came first, the chicken or the egg",
          "Walking on eggshells",
          "Chickens come home to roost",
        ],
        "One employee was counted twice. It was a double yolk.",
      ),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Источник найден. Размер источника нас разочаровал». Что загадано?",
        [
          "Нет дыма без огня",
          "Из искры возгорится пламя",
          "Не шути с огнём",
          "Дым коромыслом",
        ],
        "Кто-то просто жарил одну сосиску.",
      ),
      MidnightQuestion(
        "“Source located. The size of the source is disappointing.” What is the saying?",
        [
          "There’s no smoke without fire",
          "Fight fire with fire",
          "Don’t play with fire",
          "Up in smoke",
        ],
        "Somebody was grilling a single sausage.",
      ),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Плавсредство выдано. Подходит также для коктейля». Какую фразу я понял буквально?",
        [
          "Утопающий хватается за соломинку",
          "Не зная броду, не суйся в воду",
          "Как с гуся вода",
          "Тише воды, ниже травы",
        ],
        "Спасатель уточнил: вам с зонтиком или без?",
      ),
      MidnightQuestion(
        "“Flotation device issued. Also suitable for cocktails.” Which phrase did I take literally?",
        [
          "A drowning man will clutch at a straw",
          "Still waters run deep",
          "The last straw",
          "Out of your depth",
        ],
        "The lifeguard asked: with or without the little umbrella?",
      ),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Навигатор предлагает 14 маршрутов и одну пиццу». Что это значит?",
        [
          "Все дороги ведут в Рим",
          "Язык до Киева доведёт",
          "Дорогу осилит идущий",
          "Семь вёрст не крюк",
        ],
        "Кто-то ехал за хлебом. Теперь у него тога.",
      ),
      MidnightQuestion(
        "“Your navigator found 14 routes and one pizza.” What does it mean?",
        [
          "All roads lead to Rome",
          "When in Rome, do as the Romans do",
          "Rome wasn’t built in a day",
          "The road less travelled",
        ],
        "Someone went out for bread. Now they own a toga.",
      ),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Работа идёт быстро. Через минуту исполнитель спустится сам». Что он делает?",
        [
          "Рубит сук, на котором сидит",
          "Ломает дрова",
          "Растекается мыслью по древу",
          "Наводит тень на плетень",
        ],
        "Техника безопасности упала раньше него.",
      ),
      MidnightQuestion(
        "“Work is going fast. The worker will be down in a minute.” What is he doing?",
        [
          "Sawing off the branch he’s sitting on",
          "Barking up the wrong tree",
          "Turning over a new leaf",
          "Beating around the bush",
        ],
        "The safety manual hit the ground first.",
      ),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Совещание прошло в одной рубашке. Мнений два». Что нужно было нарисовать?",
        [
          "Одна голова хорошо, а две лучше",
          "В ногах правды нет",
          "Дурная голова ногам покоя не даёт",
          "Сколько людей, столько и мнений",
        ],
        "Спорят только об одном: кому чистить зубы первым.",
      ),
      MidnightQuestion(
        "“The meeting took place in one shirt. Two opinions were recorded.” What did they ask for?",
        [
          "Two heads are better than one",
          "Head over heels",
          "Keep your head down",
          "Heads or tails",
        ],
        "They only argue about who gets the toothbrush first.",
      ),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Клиент не сказал ни слова и сильно подорожал». Какая пословица?",
        [
          "Молчание — золото",
          "Слово не воробей",
          "Язык мой — враг мой",
          "Краткость — сестра таланта",
        ],
        "Болтливый вариант есть в серебре, со скидкой.",
      ),
      MidnightQuestion(
        "“The client said nothing and went up in value.” Which proverb?",
        [
          "Silence is golden",
          "Speak of the devil",
          "Actions speak louder than words",
          "Worth its weight in gold",
        ],
        "The talkative model comes in silver, at a discount.",
      ),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Логистика надёжная: всё в одном месте. Уже почти на полу». Что советует мудрость?",
        [
          "Не класть все яйца в одну корзину",
          "Не разбив яиц, не сделать омлет",
          "Не нести курицу на базар",
          "Беречь яйца смолоду",
        ],
        "Меню на вечер решилось само собой.",
      ),
      MidnightQuestion(
        "“Reliable logistics: everything in one place, soon to be on the floor.” What is the advice?",
        [
          "Don’t put all your eggs in one basket",
          "You can’t make an omelette without breaking eggs",
          "Don’t teach your grandmother to suck eggs",
          "Don’t be a bad egg",
        ],
        "Tonight’s menu has just decided itself.",
      ),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Урожай отличный, но всё левые». Угадайте поговорку",
        [
          "Что посеешь, то и пожнёшь",
          "Без труда не вытащишь рыбку из пруда",
          "Готовь сани летом",
          "Одного поля ягоды",
        ],
        "Правые носки, как обычно, исчезли при загрузке.",
      ),
      MidnightQuestion(
        "“A great harvest, but they are all left feet.” Guess the saying",
        [
          "You reap what you sow",
          "Money doesn’t grow on trees",
          "The grass is always greener",
          "Hard work pays off",
        ],
        "The right socks vanished in the wash, as usual.",
      ),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Часы спешат. Мастер нашёл причину, у неё рожки». О чём речь?",
        [
          "Дьявол кроется в деталях",
          "Не так страшен чёрт, как его малюют",
          "В тихом омуте черти водятся",
          "Седина в бороду — бес в ребро",
        ],
        "Гарантия на нечистую силу не распространяется.",
      ),
      MidnightQuestion(
        "“The watch runs fast. The repairer found the cause, and it has horns.” What is it?",
        [
          "The devil is in the details",
          "Better the devil you know",
          "Speak of the devil",
          "Idle hands are the devil’s workshop",
        ],
        "The warranty does not cover demons.",
      ),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Нюхал пять минут. Ничего. Прошу вторую купюру для сравнения». Что проверяем?",
        [
          "Деньги не пахнут",
          "Не в деньгах счастье",
          "Денег куры не клюют",
          "Время — деньги",
        ],
        "Для чистоты эксперимента лучше взять крупные.",
      ),
      MidnightQuestion(
        "“Sniffed for five minutes. Nothing. Please send a second note to compare.” What are we testing?",
        [
          "Money doesn’t stink",
          "Money can’t buy happiness",
          "Time is money",
          "Money makes the world go round",
        ],
        "For scientific accuracy, large notes work best.",
      ),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Украшения вручены. Получатели просят картошку». Что делает дама?",
        [
          "Мечет бисер перед свиньями",
          "Подкладывает свинью",
          "Покупает кота в мешке",
          "Делит шкуру неубитого медведя",
        ],
        "Одна всё-таки примерила и попросила зеркало.",
      ),
      MidnightQuestion(
        "“Jewellery delivered. The recipients asked for potatoes.” What is the lady doing?",
        [
          "Casting pearls before swine",
          "Buying a pig in a poke",
          "Making a pig’s ear of it",
          "Waiting for pigs to fly",
        ],
        "One of them did try it on and asked for a mirror.",
      ),
      tile: 19,
    ),
  ],
  album: 56,
);

const songsRound = MidnightRound(
  "ИИ рисует песни",
  "AI draws songs",
  "Узнай хит, который нейросеть поняла по-своему",
  "Name the hit the robot heard in its own way",
  [
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Роды в лесу прошли успешно. Рост маленький, пациент зелёный». Что за песня?",
        [
          "«В лесу родилась ёлочка»",
          "«Маленькой ёлочке холодно зимой»",
          "«Ой, цветёт калина»",
          "«Во поле берёза стояла»",
        ],
        "Няня-волк бежит рысцой за подгузниками.",
      ),
      MidnightQuestion(
        "“One horsepower, open roof, very loud collar.” Which song is it?",
        ["Jingle Bells", "Silver Bells", "Let It Snow", "Winter Wonderland"],
        "The horse would like to discuss working on holidays.",
      ),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Продал дом, купил цветы. Полить забыл». Что я слушал?",
        ["«Миллион алых роз»", "«Белые розы»", "«Букет»", "«Жёлтые тюльпаны»"],
        "Флорист в тот день закрыл ипотеку.",
      ),
      MidnightQuestion(
        "“Submersible painted. Visibility: excellent. Subtlety: none.” What was I listening to?",
        ["Yellow Submarine", "Under the Sea", "Sailing", "Orinoco Flow"],
        "Everyone has moved in and nobody pays the rent.",
      ),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Поезд ушёл, скатерть осталась, крошки не убирал». Угадали?",
        [
          "«Голубой вагон»",
          "«Поезд на Чаттанугу»",
          "«Последняя электричка»",
          "«Мой адрес — Советский Союз»",
        ],
        "Проводник просит не ставить локти на путь.",
      ),
      MidnightQuestion(
        "“Umbrella present but not in use. Client very happy, slightly soaked.” Which hit is this?",
        [
          "Singin’ in the Rain",
          "Umbrella",
          "Here Comes the Rain Again",
          "Set Fire to the Rain",
        ],
        "The lamp post has asked for some personal space.",
      ),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Пешеходы падают, а именинник почему-то рад». Какая это песня?",
        [
          "«Песенка крокодила Гены»",
          "«Пусть всегда будет солнце»",
          "«Улыбка»",
          "«Кабы не было зимы»",
        ],
        "Подарок вручат, а гипс наложат бесплатно.",
      ),
      MidnightQuestion(
        "“Subject refuses to blink. Fight scheduled for tonight.” Name the song",
        ["Eye of the Tiger", "Roar", "Wild Thing", "The Lion Sleeps Tonight"],
        "The tiger is on his third raw egg.",
      ),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «В космосе есть всё, кроме газонокосилки». О чём поёт этот человек?",
        [
          "«Трава у дома»",
          "«Заправлены в планшеты»",
          "«Звезда по имени Солнце»",
          "«Знаете, каким он парнем был»",
        ],
        "Баклажаны на орбите не растут, а шесть соток сами себя не польют.",
      ),
      MidnightQuestion(
        "“Lake on fire? No, just the fog machine again.” What is playing?",
        [
          "Smoke on the Water",
          "Fire and Rain",
          "Light My Fire",
          "Bridge over Troubled Water",
        ],
        "The duck knows only those four notes.",
      ),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Автомобиль на бахче. Двери открываются, рагу не гарантирую». Что в плейлисте?",
        [
          "«Баклажан (Лада седан)»",
          "«Чёрный бумер»",
          "«Зелёный свет»",
          "«Мерседес»",
        ],
        "Техосмотр проходит на рынке, у тёти Зины.",
      ),
      MidnightQuestion(
        "“The lift is out of order. The view is fantastic.” Which classic is it?",
        [
          "Stairway to Heaven",
          "Heaven Is a Place on Earth",
          "Highway to Hell",
          "Tears in Heaven",
        ],
        "Floor nine million. The shopping bags were a mistake.",
      ),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Дама собирается на выставку третий час. Каблуки уже там». Чей хит?",
        [
          "«Экспонат» группы «Ленинград»",
          "«Невеста» Глюкозы",
          "«Королева красоты» Магомаева",
          "«Вернисаж» Леонтьева и Вайкуле",
        ],
        "Ван Гог за это время успел бы написать ещё одни подсолнухи.",
      ),
      MidnightQuestion(
        "“Weather forecast: grape. The cat has stopped asking questions.” Which song?",
        ["Purple Rain", "Purple Haze", "Violet Hill", "Blue Monday"],
        "It does not wash out of white shirts. Or cats.",
      ),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Смеётся, а глаза грустные. Проверил дважды». Что поёт Алла Пугачёва?",
        ["«Арлекино»", "«Паромщик»", "«Айсберг»", "«Мадам Брошкина»"],
        "Бубенчики есть, отпуска нет.",
      ),
      MidnightQuestion(
        "“Guitar fine. Cowboy slightly toasted.” What was the request?",
        [
          "Ring of Fire",
          "Great Balls of Fire",
          "Burning Love",
          "We Didn’t Start the Fire",
        ],
        "The cowboy is fine. His insurance premium is not.",
      ),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Детская площадка получила разрешение на взлёт». Какая песня?",
        [
          "«Крылатые качели»",
          "«Прекрасное далёко»",
          "«Маленькая страна»",
          "«До чего дошёл прогресс»",
        ],
        "Просьба не раскачиваться над аэропортом.",
      ),
      MidnightQuestion(
        "“The teacher has been added to the masonry.” Which song is that?",
        [
          "Another Brick in the Wall",
          "School’s Out",
          "Wonderwall",
          "We Will Rock You",
        ],
        "The wall got a B minus for effort.",
      ),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Планету крутят лапами. Спина довольна». Что это?",
        [
          "«Песенка о медведях»",
          "«Ложкой снег мешая»",
          "«Умка»",
          "«Потолок ледяной»",
        ],
        "Теперь ясно, почему понедельник наступает раньше времени.",
      ),
      MidnightQuestion(
        "“He left the planet, but took a packed lunch.” What hit is it?",
        [
          "Rocket Man",
          "Space Oddity",
          "Fly Me to the Moon",
          "Walking on the Moon",
        ],
        "Zero gravity is no excuse for losing the mustard.",
      ),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Цветы на морозе. Выдал каждому шарф». Помните хит?",
        [
          "«Белые розы»",
          "«Чайная роза»",
          "«Ромашки спрятались»",
          "«Последняя осень»",
        ],
        "Цветы согрелись, а шарфы просили вернуть до весны.",
      ),
      MidnightQuestion(
        "“Her Majesty requested a disco ball. Request approved.” Remember the hit?",
        [
          "Dancing Queen",
          "Killer Queen",
          "Dancing in the Street",
          "God Save the Queen",
        ],
        "The corgis are on backing vocals.",
      ),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Вышли вдвоём. Седло не взяли, поговорили по душам». Как называется песня?",
        [
          "«Конь»",
          "«Три белых коня»",
          "«Мой конь вороной»",
          "«Ой, мороз, мороз»",
        ],
        "Конь вернулся под утро и сказал, что всё понял.",
      ),
      MidnightQuestion(
        "“Gate open. Situation: loud.” What is everyone asking?",
        ["Who Let the Dogs Out", "Hound Dog", "Black Dog", "Atomic Dog"],
        "Twenty-five years on, the investigation continues.",
      ),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Климат отличный, меню однообразное». Куда мы попали?",
        ["«Чунга-Чанга»", "«Остров невезения»", "«Бали»", "«Малиновка»"],
        "Третий день одни фрукты. К пятнице хочется котлету.",
      ),
      MidnightQuestion(
        "“Check-in was easy. Check-out is not in the menu.” Where are we?",
        [
          "Hotel California",
          "Heartbreak Hotel",
          "Our House",
          "House of the Rising Sun",
        ],
        "One star. Lovely place, but the exit is purely decorative.",
      ),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Все копают. Один ждёт обеда с профессиональным инвентарём». Кого зовут?",
        [
          "«Антошка»",
          "«Чунга-Чанга»",
          "«Два весёлых гуся»",
          "«Вместе весело шагать»",
        ],
        "Ложка у него больше лопаты. Приоритеты расставлены верно.",
      ),
      MidnightQuestion(
        "“The demolition team had a very emotional day.” Which song did I draw?",
        [
          "Wrecking Ball",
          "…Baby One More Time",
          "Swing Low",
          "Another One Bites the Dust",
        ],
        "The wall just wanted to be friends.",
      ),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Дерево стучит в окно. Дверным звонком не пользуется». Какая это мелодия?",
        [
          "«Старый клён»",
          "«Клён ты мой опавший»",
          "«Отговорила роща золотая»",
          "«Тополиный пух»",
        ],
        "Зовёт на свидание, а сам с места не сдвинется.",
      ),
      MidnightQuestion(
        "“He could just ring the bell. It is solid gold.” Name this one",
        [
          "Knockin’ on Heaven’s Door",
          "Stairway to Heaven",
          "Open Arms",
          "Close the Door",
        ],
        "Someone inside is pretending not to be home.",
      ),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Небо переработано в табун. Грива пушистая, дождь отдельно». Что поём?",
        [
          "«Облака — белогривые лошадки»",
          "«Песня про зайцев»",
          "«Тучи, как люди»",
          "«Косил Ясь конюшину»",
        ],
        "Мимо пролетел ёжик и передал привет медвежонку.",
      ),
      MidnightQuestion(
        "“The flower beds are underwater. Watering them anyway.” What shall we sing?",
        [
          "Octopus’s Garden",
          "Under the Sea",
          "Beyond the Sea",
          "Yellow Submarine",
        ],
        "Eight arms, and he still cannot find the scissors.",
      ),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «До полуночи осталось мало, а муфта ещё поёт». Что исполняют в «Карнавальной ночи»?",
        [
          "«Пять минут»",
          "«Последний час декабря»",
          "«Три белых коня»",
          "«Звенит январская вьюга»",
        ],
        "Успеть можно всё. Например, доесть холодец.",
      ),
      MidnightQuestion(
        "“Great road, terrible destination, friendly toll booth.” What’s on the radio?",
        ["Highway to Hell", "Route 66", "Life Is a Highway", "Born to Be Wild"],
        "The devil accepts contactless.",
      ),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Лодки перегружены рыбой. Моряк перегружен чувствами». Угадайте песню",
        [
          "«Шаланды, полные кефали»",
          "«Прощай, любимый город»",
          "«Мурка»",
          "«Ты морячка, я моряк»",
        ],
        "Одесса, море, любовь и запах, который не выветрится до мая.",
      ),
      MidnightQuestion(
        "“Security is tight. The footwear is not to be touched.” Guess the song",
        [
          "Blue Suede Shoes",
          "These Boots Are Made for Walkin’",
          "Footloose",
          "Red Shoes",
        ],
        "One scuff and the whole museum goes into lockdown.",
      ),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Цветы играют в прятки. Лютики проиграли». Узнаёте?",
        [
          "«Ромашки спрятались»",
          "«Поле, русское поле»",
          "«Лаванда»",
          "«Васильки»",
        ],
        "Гадать на них теперь не выйдет: первая же ответила «ищи».",
      ),
      MidnightQuestion(
        "“Umbrellas recommended. Business class expected.” Which party anthem is it?",
        [
          "It’s Raining Men",
          "Here Comes the Rain Again",
          "Purple Rain",
          "Man! I Feel Like a Woman!",
        ],
        "Expect scattered ties and light briefcases.",
      ),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion(
        "ИИ: «Пять пассажиров, одно место, ремни не застегнулись». Кто едет?",
        [
          "«Песенка друзей»",
          "«Мы едем, едем в соседнее село»",
          "«Автомобили»",
          "«В Подмосковье водятся лещи»",
        ],
        "Кот требует пустить его вперёд. ГАИ до сих пор пишет протокол.",
      ),
      MidnightQuestion(
        "“Teeth: coming in. Parents: exhausted. Chorus: endless.” What is it?",
        ["Baby Shark", "Jaws", "Under the Sea", "Crocodile Rock"],
        "You are humming it now. We are sorry.",
      ),
      tile: 19,
    ),
  ],
  album: 57,
  albumEn: 58,
);

const heroesRound = MidnightRound(
  "ИИ рисует героев",
  "AI draws characters",
  "Нейросеть прочла описание персонажа. Кто получился?",
  "The robot read a character’s description. Who is it?",
  [
    MidnightPair(
      MidnightQuestion(
        "Приметы: дерево, честностью не отличается, нос служит насестом. Кто это?",
        ["Пиноккио", "Щелкунчик", "Чиполлино", "Железный Дровосек"],
        "Скажет «я больше не буду», и птичке станет просторнее.",
      ),
      MidnightQuestion(
        "Description: wooden, not very honest, nose doubles as a perch. Who is it?",
        ["Pinocchio", "The Nutcracker", "Peter Pan", "The Tin Woodman"],
        "One more “I promise” and the bird gets a balcony.",
      ),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: личный транспорт из ступы, дом с куриными ногами, парковка в лесу. Кто?",
        ["Баба-яга", "Снежная королева", "Кикимора", "Старуха Шапокляк"],
        "Дом сам выходит встречать, если её долго нет.",
      ),
      MidnightQuestion(
        "Description: flies in a mortar, lives in a house with chicken legs. Who?",
        ["Baba Yaga", "The Snow Queen", "Mary Poppins", "The Wicked Witch"],
        "If she is late, the house comes out to look for her.",
      ),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: рыжий, вежливый, обувь дороже хозяина. О ком речь?",
        ["Кот в сапогах", "Чеширский кот", "Кот Базилио", "Кот Матроскин"],
        "Шляпу снял, а сапоги никогда: внутри песок и ни одного носка.",
      ),
      MidnightQuestion(
        "Description: ginger, polite, footwear worth more than his owner. Who could it be?",
        ["Puss in Boots", "The Cheshire Cat", "Garfield", "Tom"],
        "The hat comes off. The boots never do.",
      ),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: курит трубку, допрашивает печенье, крошку считает уликой. Узнали?",
        ["Шерлок Холмс", "Эркюль Пуаро", "Доктор Ватсон", "Дядя Стёпа"],
        "Печенье раскололось. На две половинки.",
      ),
      MidnightQuestion(
        "Description: smokes a pipe, interrogates biscuits, treats crumbs as evidence. Recognise him?",
        ["Sherlock Holmes", "Hercule Poirot", "Doctor Watson", "James Bond"],
        "The biscuit cracked under questioning.",
      ),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: бледен, днём не звонить, чесночные гренки не предлагать. Кого я нарисовал?",
        [
          "Графа Дракулу",
          "Графа Монте-Кристо",
          "Кощея Бессмертного",
          "Призрака Оперы",
        ],
        "В анкете «группа крови» написал: «любая, спасибо».",
      ),
      MidnightQuestion(
        "Description: pale, not available in daytime, declines garlic bread. Who did I draw?",
        [
          "Count Dracula",
          "The Count of Monte Cristo",
          "The Phantom of the Opera",
          "Scrooge",
        ],
        "Under “blood type” he wrote “any, thank you”.",
      ),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: собран из запчастей, болты в комплекте, любит ромашки. Как его называют?",
        ["Чудовище Франкенштейна", "Халк", "Леший", "Голем"],
        "Франкенштейн — это доктор. Монстр устал всем объяснять.",
      ),
      MidnightQuestion(
        "Description: assembled from spare parts, bolts included, likes daisies. What do we call him?",
        ["Frankenstein’s monster", "The Hulk", "The Mummy", "The Golem"],
        "Frankenstein is the doctor. The monster is tired of explaining.",
      ),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: улыбка осталась, остальное ушло по делам. Кто так умеет?",
        ["Чеширский Кот", "Кот учёный", "Мартовский Заяц", "Кот Леопольд"],
        "На совещаниях по видеосвязи он всегда такой.",
      ),
      MidnightQuestion(
        "Description: the smile stayed, the rest left on business. Who does that?",
        ["The Cheshire Cat", "The March Hare", "Sylvester", "Puss in Boots"],
        "This is also how he attends video meetings.",
      ),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: капитан, маникюр сделать не может, боится тиканья. Как его зовут?",
        ["Капитан Крюк", "Джон Сильвер", "Капитан Немо", "Капитан Врунгель"],
        "Крокодил проглотил будильник и теперь никогда не опаздывает к обеду.",
      ),
      MidnightQuestion(
        "Description: a captain, hard to manicure, afraid of ticking. What is his name?",
        ["Captain Hook", "Long John Silver", "Captain Nemo", "Captain Ahab"],
        "The crocodile swallowed the clock and is never late for lunch.",
      ),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: голос хороший, размер обуви неизвестен. Для кого подбираем туфли?",
        ["Для Русалочки", "Для Золушки", "Для Снегурочки", "Для Дюймовочки"],
        "Продавец обуви предложил один большой носок.",
      ),
      MidnightQuestion(
        "Description: lovely voice, shoe size unknown. Who are we shopping for?",
        ["The Little Mermaid", "Cinderella", "Thumbelina", "Snow White"],
        "The assistant suggested one very large sock.",
      ),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: блестит, скрипит, под рёбрами пусто. Кто пришёл к волшебнику?",
        [
          "Железный Дровосек",
          "Страшила",
          "Робот Вертер",
          "Стойкий оловянный солдатик",
        ],
        "Просил сердце, а ему сначала предложили антикоррозийное покрытие.",
      ),
      MidnightQuestion(
        "Description: shiny, squeaky, nothing under the ribs. Who went to see the Wizard?",
        ["The Tin Woodman", "The Scarecrow", "The Tin Soldier", "Pinocchio"],
        "He asked for a heart and was offered rust protection first.",
      ),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: рыцарь, худой, воюет с электростанцией. Кто этот смельчак?",
        ["Дон Кихот", "Айвенго", "Ланселот", "Мюнхгаузен"],
        "Счёт два — ноль в пользу мельницы.",
      ),
      MidnightQuestion(
        "Description: skinny knight at war with a wind farm. Who is this hero?",
        ["Don Quixote", "Ivanhoe", "Lancelot", "King Arthur"],
        "Two–nil to the windmill.",
      ),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: живёт у моря, соседей нет, интернет не ловит. Кто снимает остров?",
        ["Робинзон Крузо", "Бен Ганн", "Граф Монте-Кристо", "Гулливер"],
        "Удалёнка мечты: 28 лет без единого созвона.",
      ),
      MidnightQuestion(
        "Description: beachfront home, no neighbours, no Wi-Fi. Who rents the island?",
        [
          "Robinson Crusoe",
          "Ben Gunn",
          "The Count of Monte Cristo",
          "Gulliver",
        ],
        "Dream remote job: 28 years without a single call.",
      ),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: рост обычный, но местные не согласны. Кого привязали к пляжу?",
        ["Гулливера", "Дядю Стёпу", "Гаргантюа", "Синдбада"],
        "Просил укрыть пледом. Шили всем городом.",
      ),
      MidnightQuestion(
        "Description: average height, but the locals disagree. Who is tied to the beach?",
        ["Gulliver", "Gargantua", "The BFG", "Sinbad"],
        "He asked for a blanket. The whole city is still sewing.",
      ),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: волосы шипят, парикмахер окаменел. Кто записан на стрижку?",
        ["Медуза горгона", "Клеопатра", "Сирена", "Баба-яга"],
        "Кончики не секутся. Кончики кусаются.",
      ),
      MidnightQuestion(
        "Description: hair hisses, hairdresser turned to stone. Who had the appointment?",
        ["Medusa", "Cleopatra", "A siren", "Circe"],
        "No split ends. Only forked tongues.",
      ),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: военный, зубастый, под ёлкой с едой. Кто это такой?",
        [
          "Щелкунчик",
          "Стойкий оловянный солдатик",
          "Урфин Джюс",
          "Мышиный король",
        ],
        "Стоматолог предлагал перейти на изюм.",
      ),
      MidnightQuestion(
        "Description: military, toothy, found near the tree with snacks. Who is on duty?",
        [
          "The Nutcracker",
          "The Steadfast Tin Soldier",
          "The Mouse King",
          "Jack Frost",
        ],
        "His dentist suggested switching to raisins.",
      ),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: бабушка подозрительно выросла, уши тоже. Кто под одеялом?",
        [
          "Волк из «Красной Шапочки»",
          "Серенький козлик",
          "Лиса Алиса",
          "Бабушка",
        ],
        "На вопрос про большие зубы обиделся и заказал пирожки сам.",
      ),
      MidnightQuestion(
        "Description: Grandma has grown, and so have her ears. Who is under the blanket?",
        [
          "The wolf from Little Red Riding Hood",
          "The Gruffalo",
          "Mr Fox",
          "Grandma",
        ],
        "Asked about his big teeth, he took offence and ordered in.",
      ),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: летает дёшево, багажа нет, врёт как дышит. Кто пассажир?",
        ["Барон Мюнхгаузен", "Карлсон", "Капитан Врунгель", "Дон Кихот"],
        "Посадка была мягкой. По его словам.",
      ),
      MidnightQuestion(
        "Description: flies cheap, no luggage, stories not to be trusted. Who is on board?",
        ["Baron Munchausen", "Phileas Fogg", "Peter Pan", "Don Quixote"],
        "The landing was soft. According to him.",
      ),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: круглый, нарядный, высоты боится не зря. Кто сидит на стене?",
        ["Шалтай-Болтай", "Колобок", "Винни-Пух", "Труляля"],
        "Вся королевская рать уже везёт сковородку. На всякий случай.",
      ),
      MidnightQuestion(
        "Description: round, well dressed, rightly afraid of heights. Who sits on the wall?",
        [
          "Humpty Dumpty",
          "The Gingerbread Man",
          "Tweedledum",
          "Winnie-the-Pooh",
        ],
        "All the king’s men are on the way. One brought a frying pan.",
      ),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: лифта нет, зато есть причёска. Кто живёт в башне?",
        ["Рапунцель", "Спящая красавица", "Белоснежка", "Царевна Несмеяна"],
        "Шампунь ей привозят цистерной.",
      ),
      MidnightQuestion(
        "Description: no lift, but plenty of hair. Who lives in the tower?",
        ["Rapunzel", "Sleeping Beauty", "Snow White", "Goldilocks"],
        "Her shampoo arrives by tanker.",
      ),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion(
        "Приметы: костюм пришёл, хозяин вроде тоже. Кто пьёт чай?",
        [
          "Человек-невидимка",
          "Безумный Шляпник",
          "Призрак Оперы",
          "Шерлок Холмс",
        ],
        "Идеальный сотрудник: на работе его никто не видел, а чай убывает.",
      ),
      MidnightQuestion(
        "Description: the suit has arrived, and so has its owner, allegedly. Who is having tea?",
        [
          "The Invisible Man",
          "The Mad Hatter",
          "The Phantom of the Opera",
          "Sherlock Holmes",
        ],
        "The perfect employee: never seen at work, but the tea keeps vanishing.",
      ),
      tile: 19,
    ),
  ],
  album: 59,
);

const poseRound = MidnightRound(
  "Повтори за ИИ",
  "Copy the AI",
  "Обе команды разом строят живую картину из того, что под рукой. Очко за самую похожую",
  "Both teams build the scene at once from whatever is at hand. The closest copy scores",
  [
    MidnightPair(
      MidnightQuestion(
        "Оленья упряжка: два рогатых и один важный",
        [],
        "Кот проверил тягу. До Лапландии не доедут, до кухни запросто.",
      ),
      MidnightQuestion(
        "A reindeer team: two with antlers and one VIP",
        [],
        "The cat checked the engine. Lapland is out, the kitchen is within reach.",
      ),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion(
        "Снеговик и его гордый скульптор",
        [],
        "Морковку после конкурса верните в салат.",
      ),
      MidnightQuestion(
        "A snowman and the proud sculptor",
        [],
        "Please return the carrot to the salad afterwards.",
      ),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion(
        "Живая ёлка, которую как раз наряжают",
        [],
        "Лучшая ёлка в доме: сама себя вынесет.",
      ),
      MidnightQuestion(
        "A living Christmas tree being decorated",
        [],
        "The best tree in the house: it takes itself out in January.",
      ),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "Античная скульптура «Битва с мишурой»",
        [],
        "Мишура ведёт в счёте с первого дня праздников.",
      ),
      MidnightQuestion(
        "An ancient sculpture: The Battle with Tinsel",
        [],
        "Tinsel has been winning since the holidays began.",
      ),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "Старинное полотно «Последний мандарин»",
        [],
        "Художник плакал. Мандарин тоже.",
      ),
      MidnightQuestion(
        "An old master painting: The Last Tangerine",
        [],
        "The painter wept. So did the tangerine.",
      ),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion(
        "Рыцарь со шваброй против пледа-дракона",
        [],
        "Дракон сдался, потому что под пледом жарко.",
      ),
      MidnightQuestion(
        "A mop knight against the blanket dragon",
        [],
        "The dragon gave up. It gets hot under that blanket.",
      ),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "Ракета на старте. Дым обязателен",
        [],
        "Топлива хватило до холодильника.",
      ),
      MidnightQuestion(
        "A rocket at lift-off. Smoke is compulsory",
        [],
        "It had enough fuel to reach the fridge.",
      ),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion(
        "Романтика на носу корабля. Корабль — диван",
        [],
        "Айсберг в этот раз был в ведёрке.",
      ),
      MidnightQuestion(
        "Romance at the bow of a ship. The ship is a sofa",
        [],
        "This time the iceberg stayed in the bucket.",
      ),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion(
        "Синхронное плавание на ковре",
        [],
        "Судьи сняли полбалла за храп.",
      ),
      MidnightQuestion(
        "Synchronised swimming on a carpet",
        [],
        "Half a point off for snoring.",
      ),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion(
        "Показ мод «Всё из кухни»",
        [],
        "Дуршлаг в этом сезоне носят набок.",
      ),
      MidnightQuestion(
        "A fashion show: Straight from the Kitchen",
        [],
        "This season the colander is worn at an angle.",
      ),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "Музейная статуя «Мыслитель с колбасой»",
        [],
        "О чём думает? О горчице.",
      ),
      MidnightQuestion(
        "A museum statue: The Thinker with a Sausage",
        [],
        "What is on his mind? Mustard.",
      ),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "Гигантская гусеница под одним одеялом",
        [],
        "Бабочка из неё выйдет к Старому Новому году.",
      ),
      MidnightQuestion(
        "A giant caterpillar under one blanket",
        [],
        "The butterfly is expected by mid-January.",
      ),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion(
        "Оркестр кухонной утвари",
        [],
        "Соседи просили на бис. Точнее, просто просили.",
      ),
      MidnightQuestion(
        "The kitchenware orchestra",
        [],
        "The neighbours asked for an encore. Well, they asked.",
      ),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion(
        "Гребля ложками на первенство ковра",
        [],
        "До финиша оставалась одна тапка.",
      ),
      MidnightQuestion(
        "Spoon rowing: the carpet championship",
        [],
        "The finish line was one slipper away.",
      ),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "Детективы на месте пропажи салата",
        [],
        "Главный подозреваемый облизывается и ведёт этот конкурс.",
      ),
      MidnightQuestion(
        "Detectives at the scene of the missing salad",
        [],
        "The main suspect is licking his whiskers and hosting this contest.",
      ),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion(
        "Парадный портрет короля и придворных",
        [],
        "Корона из фольги, зато власть настоящая: он держит пульт.",
      ),
      MidnightQuestion(
        "A royal portrait with courtiers",
        [],
        "The crown is foil, but the power is real: he holds the remote.",
      ),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "Дискотека, которую поставили на паузу",
        [],
        "Спина разблокируется второго января.",
      ),
      MidnightQuestion(
        "A disco someone has paused",
        [],
        "Backs will unlock on the second of January.",
      ),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion(
        "Кошачья семья у блюдца",
        [],
        "Непрофессионально. Но блюдце я зачту.",
      ),
      MidnightQuestion(
        "A cat family around the saucer",
        [],
        "Amateurs. I will accept the saucer, though.",
      ),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion(
        "Высадка на Луну в костюмах из фольги",
        [],
        "Маленький шаг для человека, большой расход фольги.",
      ),
      MidnightQuestion(
        "A Moon landing in kitchen foil",
        [],
        "One small step for man, one giant roll of foil.",
      ),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion(
        "Опера: дива с половником и рыдающий зал",
        [],
        "Зал рыдал бы и без оперы: кончился холодец.",
      ),
      MidnightQuestion(
        "An opera: a diva with a ladle and a sobbing crowd",
        [],
        "The crowd would be crying anyway. We ran out of cake.",
      ),
      tile: 19,
    ),
  ],
  album: 63,
  contest: true,
);

const captionRound = MidnightRound(
  "Подпиши картинку",
  "Caption this",
  "Минута на смешную подпись. Очко тем, над чьей громче смеялись",
  "One minute for a funny caption. The louder laugh takes the point",
  [
    MidnightPair(
      MidnightQuestion(
        "Что кот скажет хозяевам?",
        [],
        "Кот подписал бы так: «Она первая начала».",
      ),
      MidnightQuestion(
        "What will the cat tell its owners?",
        [],
        "The cat’s version: “It started it.”",
      ),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion(
        "О чём гусь спорит с контролёром?",
        [],
        "Кот подписал бы так: «Мне до яблок, одну остановку».",
      ),
      MidnightQuestion(
        "What is the goose arguing about?",
        [],
        "The cat’s version: “I am hand luggage.”",
      ),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что Дед Мороз ответил на собеседовании?",
        [],
        "Кот подписал бы так: «График? Одна ночь в году».",
      ),
      MidnightQuestion(
        "What did Santa say at the interview?",
        [],
        "The cat’s version: “Availability? One night a year.”",
      ),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что таксист рассказывает хомяку?",
        [],
        "Кот подписал бы так: «А раньше я за этими машинами бегал».",
      ),
      MidnightQuestion(
        "What is the taxi driver telling the hamster?",
        [],
        "The cat’s version: “I used to chase these for free.”",
      ),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "На что жалуется снеговик?",
        [],
        "Кот подписал бы так: «Как только ко мне теплеют, я таю».",
      ),
      MidnightQuestion(
        "What is the snowman’s problem?",
        [],
        "The cat’s version: “People warm to me and I fall apart.”",
      ),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что бабушка говорит роботу?",
        [],
        "Кот подписал бы так: «Кашу надо было есть, а не батарейки».",
      ),
      MidnightQuestion(
        "What is Grandma telling the robot?",
        [],
        "The cat’s version: “Should have eaten your porridge, not batteries.”",
      ),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что в лифте говорит лось?",
        [],
        "Кот подписал бы так: «Нажмите седьмой. Мне рога мешают».",
      ),
      MidnightQuestion(
        "What does the moose say in the lift?",
        [],
        "The cat’s version: “Top floor, please. Mind the antlers.”",
      ),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion(
        "Чем оправдается ночной гость холодильника?",
        [],
        "Кот подписал бы так: «Я проверял, выключается ли лампочка».",
      ),
      MidnightQuestion(
        "What is the midnight snacker’s excuse?",
        [],
        "The cat’s version: “I was checking whether the light goes off.”",
      ),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что пингвин спросил у продавца?",
        [],
        "Кот подписал бы так: «А минус тридцать у вас бывает? Нет, не скидка».",
      ),
      MidnightQuestion(
        "What did the penguin ask the shopkeeper?",
        [],
        "The cat’s version: “Do you have this in factor minus thirty?”",
      ),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что конь говорит по телефону?",
        [],
        "Кот подписал бы так: «Я не ржу, я согласовываю».",
      ),
      MidnightQuestion(
        "What is the horse saying on the phone?",
        [],
        "The cat’s version: “I am not laughing, I am in a meeting.”",
      ),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какой вопрос на повестке у совета директоров?",
        [],
        "Кот подписал бы так: «Кто за тихий час? Единогласно».",
      ),
      MidnightQuestion(
        "What is on the board’s agenda?",
        [],
        "The cat’s version: “All in favour of nap time? Carried.”",
      ),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "Как енот представит это блюдо?",
        [],
        "Кот подписал бы так: «Носок томлёный, выдержка три зимы».",
      ),
      MidnightQuestion(
        "How does the raccoon present the dish?",
        [],
        "The cat’s version: “Slow-aged sock, three winters old.”",
      ),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что один снеговик шепчет другому?",
        [],
        "Кот подписал бы так: «Не смотри, это фильм ужасов».",
      ),
      MidnightQuestion(
        "What is one snowman whispering to the other?",
        [],
        "The cat’s version: “Don’t look. It’s a horror film.”",
      ),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что осьминог скажет очереди?",
        [],
        "Кот подписал бы так: «У меня всего восемь рук!»",
      ),
      MidnightQuestion(
        "What does the octopus tell the queue?",
        [],
        "The cat’s version: “I only have eight hands!”",
      ),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что медведь ответил певцам?",
        [],
        "Кот подписал бы так: «Концерт понравился. Весной повторите».",
      ),
      MidnightQuestion(
        "What did the bear say to the carol singers?",
        [],
        "The cat’s version: “Lovely. Come back in April.”",
      ),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion(
        "О чём ворона разговаривает с хозяином пробки?",
        [],
        "Кот подписал бы так: «Поймала! Теперь ты водишь».",
      ),
      MidnightQuestion(
        "What is the crow telling the man with the bottle?",
        [],
        "The cat’s version: “Caught it! Your turn.”",
      ),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что дворник сказал пришельцу?",
        [],
        "Кот подписал бы так: «Контакт потом. Сначала до подъезда».",
      ),
      MidnightQuestion(
        "What did the street cleaner say to the alien?",
        [],
        "The cat’s version: “First contact later. Driveway first.”",
      ),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion(
        "За что пьёт золотая рыбка?",
        [],
        "Кот подписал бы так: «За память! О чём это я?»",
      ),
      MidnightQuestion(
        "What is the goldfish toasting?",
        [],
        "The cat’s version: “To memory! What was I saying?”",
      ),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что преподаватель сказал корове?",
        [],
        "Кот подписал бы так: «Прекрасно! Только пуанты не жуйте».",
      ),
      MidnightQuestion(
        "What did the ballet teacher tell the cow?",
        [],
        "The cat’s version: “Beautiful! Now stop chewing the shoes.”",
      ),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion(
        "Конь сдаёт дела козе. Что он ей сказал?",
        [],
        "Кот подписал бы так: «Ключи тут, календарь не ешь».",
      ),
      MidnightQuestion(
        "The Horse hands the year to the Goat. What does he say?",
        [],
        "The cat’s version: “Keys, coffee, good luck. Don’t eat the calendar.”",
      ),
      tile: 19,
    ),
  ],
  album: 64,
  contest: true,
);

const mimeRound = MidnightRound(
  "Крокодил от ИИ",
  "AI charades",
  "Картинку видит только ведущий и показывает без слов. Очко команде, что угадала первой",
  "Only the actor sees the picture and mimes it. The first team to guess scores",
  [
    MidnightPair(
      MidnightQuestion(
        "Пингвин гладит галстук",
        [],
        "Опаздывать на льдину без галстука неприлично.",
      ),
      MidnightQuestion(
        "A penguin ironing a tie",
        [],
        "One does not turn up to an ice floe without a tie.",
      ),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion(
        "Дед Мороз застрял в трубе",
        [],
        "Салат был лишним. Все три таза.",
      ),
      MidnightQuestion(
        "Santa stuck in a chimney",
        [],
        "The mince pies were a mistake. All forty.",
      ),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion(
        "Кот пылесосит и сам боится пылесоса",
        [],
        "Это не страх. Это уважение.",
      ),
      MidnightQuestion(
        "A cat vacuuming, scared of the vacuum",
        [],
        "That is not fear. It is respect.",
      ),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "Снеговик загорает в шезлонге",
        [],
        "Вошёл сам, вынесли в ведёрке.",
      ),
      MidnightQuestion(
        "A snowman sunbathing",
        [],
        "He walked in. He left in a bucket.",
      ),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "Робот ест салат и теряет винтик",
        [],
        "Обновление «Майонез 2.0» установлено.",
      ),
      MidnightQuestion(
        "A robot eats salad and loses a screw",
        [],
        "Mayonnaise 2.0 has been installed.",
      ),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion(
        "Медведь-фигурист крутит пируэт",
        [],
        "За артистизм десять, за лёд выставят счёт.",
      ),
      MidnightQuestion(
        "A figure-skating bear doing a pirouette",
        [],
        "Ten for artistry. The ice rink will send a bill.",
      ),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "Бабушка с сумками на скейте",
        [],
        "Успела на скидки раньше автобуса.",
      ),
      MidnightQuestion(
        "Grandma on a skateboard with shopping",
        [],
        "She beat the bus to the sale.",
      ),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion("Курица прыгает с парашютом", [], "Всё-таки птица."),
      MidnightQuestion(
        "A hen making a parachute jump",
        [],
        "A bird after all.",
      ),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion(
        "Лошадь в парикмахерской на бигудях",
        [],
        "Просила просто подровнять чёлку.",
      ),
      MidnightQuestion(
        "A horse at the hairdresser in curlers",
        [],
        "She only asked for a fringe trim.",
      ),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion(
        "Осьминог играет на барабанах",
        [],
        "Соседи снизу — крабы. Уже стучат клешнёй.",
      ),
      MidnightQuestion(
        "An octopus on the drums",
        [],
        "The crabs downstairs are banging on the ceiling.",
      ),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "Космонавт поливает кактус на Луне",
        [],
        "Кактус просил не беспокоиться.",
      ),
      MidnightQuestion(
        "An astronaut watering a cactus on the Moon",
        [],
        "The cactus said not to bother.",
      ),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "Волк вяжет шарф",
        [],
        "Из собственной шерсти, бюджетно.",
      ),
      MidnightQuestion(
        "A wolf knitting a scarf",
        [],
        "His own wool. Very economical.",
      ),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion(
        "Коза занимается йогой",
        [],
        "Сначала освоила коврик, потом съела.",
      ),
      MidnightQuestion(
        "A goat doing yoga",
        [],
        "She finished the class, then she finished the mat.",
      ),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion(
        "Слон прячется за тоненьким деревом",
        [],
        "Тише. Он верит, что его не видно.",
      ),
      MidnightQuestion(
        "An elephant hiding behind a thin tree",
        [],
        "Quiet. He thinks it is working.",
      ),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "Пират ищет очки, а они на лбу",
        [],
        "Клад он тоже так искал.",
      ),
      MidnightQuestion(
        "A pirate looking for the glasses on his forehead",
        [],
        "He looked for the treasure the same way.",
      ),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion(
        "Вампир на приёме у стоматолога",
        [],
        "Кариеса нет. Есть вопросы.",
      ),
      MidnightQuestion(
        "A vampire at the dentist",
        [],
        "No cavities. Several questions.",
      ),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "Ёжик лопает шарики на вечеринке",
        [],
        "Обнимашки перенесли на улицу.",
      ),
      MidnightQuestion(
        "A hedgehog popping balloons at a party",
        [],
        "Group hugs have been cancelled.",
      ),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion(
        "Паук запутался в гирлянде",
        [],
        "Профессионал, а перед праздниками как все.",
      ),
      MidnightQuestion(
        "A spider tangled in fairy lights",
        [],
        "A professional, and still no match for December.",
      ),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion(
        "Лягушка дирижирует оркестром",
        [],
        "Сегодня в программе «Ква-ртет».",
      ),
      MidnightQuestion(
        "A frog conducting an orchestra",
        [],
        "Tonight: the Croak Quartet.",
      ),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion(
        "Динозавр пытается сделать селфи",
        [],
        "Вымерли, так и не дотянувшись до кнопки.",
      ),
      MidnightQuestion(
        "A dinosaur trying to take a selfie",
        [],
        "They died out still reaching for the button.",
      ),
      tile: 19,
    ),
  ],
  album: 65,
  contest: true,
);

const filmsRound = MidnightRound(
  "ИИ снял новогоднее кино",
  "AI remakes holiday films",
  "Нейросеть переснимает классику. Угадай, что это было",
  "The robot reshot the classics. Name the film",
  [
    MidnightPair(
      MidnightQuestion(
        "«Герой едет на багажной ленте в обнимку с веником». Что за фильм?",
        [
          "Ирония судьбы, или С лёгким паром!",
          "Экипаж",
          "Мимино",
          "Служебный роман",
        ],
        "Веник прошёл досмотр, Женя нет.",
      ),
      MidnightQuestion(
        "“Child handles security himself. Paint included.” Which film?",
        ["Home Alone", "Matilda", "Richie Rich", "The Parent Trap"],
        "Two guests, zero stars, would not burgle again.",
      ),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Ребёнок затеял ремонт. Гости падают от восторга». Что за фильм?",
        ["Один дома", "Ёлки", "Приключения Электроника", "Трудный ребёнок"],
        "Отзыв посетителей: одна звезда, вторая из глаз.",
      ),
      MidnightQuestion(
        "“He came to the office party and used the air vents.” Which film?",
        ["Die Hard", "Speed", "Mission: Impossible", "Lethal Weapon"],
        "Dress code: shoes optional.",
      ),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Гость корпоратива пришёл босиком и ушёл в вентиляцию». Что за фильм?",
        ["Крепкий орешек", "Терминатор", "Скала", "Смертельное оружие"],
        "А ведь просили просто прийти нарядным.",
      ),
      MidnightQuestion(
        "“Neighbour collects unwanted decorations. They were wanted.” Which film?",
        [
          "How the Grinch Stole Christmas",
          "Shrek",
          "Monsters, Inc.",
          "The Croods",
        ],
        "His heart grew. The sack had to be returned.",
      ),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Начальник проверяет, достаточно ли серьёзны клоуны». Что за фильм?",
        ["Карнавальная ночь", "Волга-Волга", "Цирк", "Весёлые ребята"],
        "Клоунов утвердили при условии, что шутить они не будут.",
      ),
      MidnightQuestion(
        "“Night train stops in the street. No ticket machine.” Which film?",
        [
          "The Polar Express",
          "Murder on the Orient Express",
          "Snowpiercer",
          "The Railway Children",
        ],
        "Next stop: past bedtime.",
      ),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Сотрудник не вписался в стену. Коллеги колдуют». Что за фильм?",
        ["Чародеи", "Ночной дозор", "Обыкновенное чудо", "Старик Хоттабыч"],
        "Надо видеть цель и не замечать обеденный перерыв.",
      ),
      MidnightQuestion("“Halloween manager tries a new holiday.” Which film?", [
        "The Nightmare Before Christmas",
        "Coco",
        "Corpse Bride",
        "Beetlejuice",
      ], "Great suit. The presents bite."),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Трое взрослых впервые едят кашу вовремя». Что за фильм?",
        [
          "Джентльмены удачи",
          "Кавказская пленница",
          "Операция «Ы»",
          "Берегись автомобиля",
        ],
        "После каши и космос не страшен.",
      ),
      MidnightQuestion(
        "“Pet instructions: ignored. Guests: multiplied.” Which film?",
        ["Gremlins", "Critters", "Ghostbusters", "Jumanji"],
        "Read the label before midnight. Especially before midnight.",
      ),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Невеста прибыла на свиньях. Дедушка с посохом не оценил». Что за фильм?",
        ["Морозко", "Садко", "Варвара-краса, длинная коса", "Илья Муромец"],
        "Зато с парковкой никаких проблем.",
      ),
      MidnightQuestion(
        "“Worst employee of December. Came with a beard.” Which film?",
        ["Bad Santa", "The Santa Clause", "Fred Claus", "Arthur Christmas"],
        "He knows when you are sleeping. He is, too.",
      ),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Девочка пришла за цветами, а тут совещание на весь год». Что за фильм?",
        [
          "Двенадцать месяцев",
          "Снегурочка",
          "Аленький цветочек",
          "Тайна третьей планеты",
        ],
        "Февраль, как всегда, ушёл пораньше.",
      ),
      MidnightQuestion(
        "“Gardener with sharp hands takes festive orders.” Which film?",
        [
          "Edward Scissorhands",
          "Sweeney Todd",
          "The Secret Garden",
          "Frankenstein",
        ],
        "High fives were discontinued.",
      ),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Мальчик собирает пазл изо льда. Отопление не включают». Что за фильм?",
        ["Снежная королева", "Холодное сердце", "Морозко", "Хроники Нарнии"],
        "Не хватало одной детали: Герды.",
      ),
      MidnightQuestion(
        "“Man at the door has slides, but no projector.” Which film?",
        [
          "Love Actually",
          "Notting Hill",
          "Sleepless in Seattle",
          "Serendipity",
        ],
        "Silent, romantic and slightly awkward for the husband.",
      ),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Деревянный военный против грызуна в короне». Что за фильм?",
        ["Щелкунчик", "Приключения Буратино", "Рататуй", "История игрушек"],
        "Орехи не пострадали. Почти.",
      ),
      MidnightQuestion(
        "“New classmate is very tall and very festive.” Which film?",
        ["Elf", "Big", "Hook", "School of Rock"],
        "Breakfast is syrup. Lunch is also syrup.",
      ),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Кузнец оформил ночной рейс. Пилот с рогами и недоволен». Что за фильм?",
        [
          "Вечера на хуторе близ Диканьки",
          "Вий",
          "Свадьба в Малиновке",
          "Сорочинская ярмарка",
        ],
        "За черевичками в столицу и обратно без пересадок.",
      ),
      MidnightQuestion("“Angel trainee arrives by river.” Which film?", [
        "It’s a Wonderful Life",
        "City of Angels",
        "Ghost",
        "Heaven Can Wait",
      ], "A bell rang. Probably the insurance company."),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Сосед собрал все ёлки в мешок. Собаку назначил оленем». Что за фильм?",
        [
          "Гринч — похититель Рождества",
          "Шрек",
          "Монстры на каникулах",
          "Корпорация монстров",
        ],
        "Сердце выросло, пришлось всё нести обратно.",
      ),
      MidnightQuestion("“The post office saves the accused.” Which film?", [
        "Miracle on 34th Street",
        "12 Angry Men",
        "Legally Blonde",
        "The Terminal",
      ], "Objection! He knows if you have been naughty."),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion("«Поезд подали прямо к кровати». Что за фильм?", [
        "Полярный экспресс",
        "Убийство в «Восточном экспрессе»",
        "Сквозь снег",
        "Поезд на Юму",
      ], "Какао разносят, а тапки берите свои."),
      MidnightQuestion(
        "“Boss visited at night by an unpaid adviser.” Which film?",
        [
          "A Christmas Carol",
          "Casper",
          "The Sixth Sense",
          "The Canterville Ghost",
        ],
        "Three more consultants follow. Full rebrand by morning.",
      ),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Скелет украшает ёлку. Тыквы вместо шаров». Что за фильм?",
        [
          "Кошмар перед Рождеством",
          "Труп невесты",
          "Тайна Коко",
          "Семейка Аддамс",
        ],
        "Худший Дед Мороз, зато самый стройный.",
      ),
      MidnightQuestion("“Kitchen tool goes to war with a mouse.” Which film?", [
        "The Nutcracker",
        "Ratatouille",
        "Stuart Little",
        "Pinocchio",
      ], "The nuts declined to comment."),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Питомца просили не мочить. Его намочили». Что за фильм?",
        ["Гремлины", "Зубастики", "Бетховен", "Джуманджи"],
        "Инструкцию прочли утром. Поздно.",
      ),
      MidnightQuestion("“Two travellers swap weather.” Which film?", [
        "The Holiday",
        "Eat Pray Love",
        "Mamma Mia!",
        "Under the Tuscan Sun",
      ], "One got palm trees. The other got one tiny radiator."),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion("«Дед Мороз устал, а сейф рядом». Что за фильм?", [
        "Плохой Санта",
        "Санта-Клаус",
        "Дед Мороз. Битва Магов",
        "Фред Клаус, брат Санты",
      ], "Борода отклеилась, совесть пока держится."),
      MidnightQuestion(
        "“Shopping list: one robot. Opponents: every dad in town.” Which film?",
        ["Jingle All the Way", "Transformers", "Toy Story", "Small Soldiers"],
        "Should have ordered in October.",
      ),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Садовник вырезал ангела. Инструмент всегда при нём». Что за фильм?",
        [
          "Эдвард Руки-ножницы",
          "Суини Тодд",
          "Франкенштейн",
          "Бэтмен возвращается",
        ],
        "Обнимался осторожно, стриг бесплатно.",
      ),
      MidnightQuestion("“Boy takes flight with frozen friend.” Which film?", [
        "The Snowman",
        "Frozen",
        "Jack Frost",
        "Peter Pan",
      ], "No tickets, no luggage, carrot only."),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Кот и пёс не разговаривают. Почтальон в шоке». Что за мультфильм?",
        [
          "Зима в Простоквашино",
          "Котёнок по имени Гав",
          "Бременские музыканты",
          "Жил-был пёс",
        ],
        "Помирились, как только пришлось толкать машину.",
      ),
      MidnightQuestion("“Postman meets very quiet toymaker.” Which film?", [
        "Klaus",
        "Rise of the Guardians",
        "Kiki’s Delivery Service",
        "The Postman",
      ], "Six thousand letters. No signal."),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion(
        "«Мужчина принёс к двери презентацию без проектора». Что за фильм?",
        [
          "Реальная любовь",
          "Дневник Бриджит Джонс",
          "Ноттинг-Хилл",
          "Интуиция",
        ],
        "Слайдов много, вопросов у мужа ещё больше.",
      ),
      MidnightQuestion(
        "“He tried on the jacket. The jacket kept him.” Which film?",
        ["The Santa Clause", "Elf", "The Mask", "Freaky Friday"],
        "Always read the fine print on a coat.",
      ),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion("«Царь жарит котлеты в чужой квартире». Что за фильм?", [
        "Иван Васильевич меняет профессию",
        "Гостья из будущего",
        "Кин-дза-дза!",
        "Назад в будущее",
      ], "Котлеты одобрены. Царю добавки."),
      MidnightQuestion(
        "“He crosses the city at midnight and forgets taxis exist.” Which film?",
        [
          "When Harry Met Sally…",
          "Sleepless in Seattle",
          "Notting Hill",
          "Forrest Gump",
        ],
        "Twelve years of friendship and one very good sprint.",
      ),
      tile: 19,
    ),
  ],
  album: 60,
  albumEn: 61,
);

const goofsRound = MidnightRound(
  "Найди ляп нейросети",
  "Spot the AI blunder",
  "Почти нормальные праздничные фото. Почти",
  "Almost normal holiday snaps. Almost",
  [
    MidnightPair(
      MidnightQuestion("«Дед Мороз машет всем». Чего у него многовато?", [
        "Рук",
        "Носов",
        "Ушей",
        "Шапок",
      ], "Зато одновременно вручает, машет и ест мандарин."),
      MidnightQuestion("“Santa waves hello.” What does he have too many of?", [
        "Arms",
        "Noses",
        "Ears",
        "Hats",
      ], "One to wave, one to give, one for the biscuits."),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion("«Кот отдыхает на диване». Что лишнее?", [
        "Второй хвост",
        "Третье ухо",
        "Пятая лапа",
        "Вторая голова",
      ], "Один для настроения, второй запасной."),
      MidnightQuestion("“A cat relaxing on the sofa.” What is extra?", [
        "A second tail",
        "A third ear",
        "A fifth leg",
        "A second head",
      ], "One for moods, one for backup."),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion("«Обычный снеговик во дворе». Что с ним не так?", [
        "У него человеческие ноги",
        "У него крылья",
        "Он сделан из сыра",
        "У него рыбий хвост",
      ], "Наконец-то дойдёт до магазина сам."),
      MidnightQuestion("“A normal snowman.” What went wrong?", [
        "It has human legs",
        "It has wings",
        "It is made of cheese",
        "It has a fish tail",
      ], "He can finally walk to the shop himself."),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion("«Разливаем шампанское». Что льётся из бутылки?", [
        "Мандарины",
        "Сосиски",
        "Снежки",
        "Пуговицы",
      ], "Самый новогодний напиток: чистится перед употреблением."),
      MidnightQuestion("“Pouring champagne.” What comes out of the bottle?", [
        "Tangerines",
        "Sausages",
        "Snowballs",
        "Buttons",
      ], "The most festive drink of all. Peel before use."),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion("«Северный олень зимой». Что ИИ перепутал?", [
        "Копыта с колёсами",
        "Рога с вилками",
        "Уши с рукавицами",
        "Хвост с веником",
      ], "Зимняя резина, техосмотр до декабря."),
      MidnightQuestion("“A reindeer in winter.” What got mixed up?", [
        "Hooves and wheels",
        "Antlers and forks",
        "Ears and mittens",
        "Tail and broom",
      ], "Winter tyres fitted, road tax paid."),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion("«Нарядили ёлку». Где ляп?", [
        "Ёлка растёт с потолка",
        "Ёлка сделана из рыбы",
        "Ёлка прозрачная",
        "Ёлка за окном",
      ], "Зато кот не достанет. Хотя я подумаю."),
      MidnightQuestion("“We put up the tree.” Where is the blunder?", [
        "It hangs from the ceiling",
        "It is made of fish",
        "It is see-through",
        "It is outside the window",
      ], "The cat cannot reach it. Give me a minute."),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion("«Бабушка вяжет свитер». Из чего?", [
        "Из спагетти",
        "Из сосулек",
        "Из колючей проволоки",
        "Из сена",
      ], "Размер M, соус отдельно."),
      MidnightQuestion("“Grandma is knitting a sweater.” What with?", [
        "Spaghetti",
        "Icicles",
        "Barbed wire",
        "Hay",
      ], "Size medium, sauce on the side."),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion("«До полуночи пара минут». Что не так с часами?", [
        "Слишком много стрелок",
        "Они квадратные",
        "Они растаяли",
        "Они из пиццы",
      ], "Новый год наступит шесть раз. Готовьте тосты."),
      MidnightQuestion("“Almost midnight.” What is wrong with the clock?", [
        "Too many hands",
        "It is square",
        "It has melted",
        "It is a pizza",
      ], "New Year will arrive six times. Pace yourself."),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion("«Лыжник на склоне». Что он перепутал?", [
        "Надел лыжи на руки",
        "Надел ласты",
        "Едет на диване",
        "Едет на рыбе",
      ], "Зато ноги сухие."),
      MidnightQuestion("“A skier on the slope.” What did he get wrong?", [
        "Skis are on his hands",
        "He is wearing flippers",
        "He is riding a sofa",
        "He is riding a fish",
      ], "His feet stayed dry, though."),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion("«Катание на санях». Кто не на своём месте?", [
        "Конь едет, человек везёт",
        "Санями правит кот",
        "Сани везёт медведь",
        "В санях сидит снеговик",
      ], "Конь доволен: овёс включён."),
      MidnightQuestion("“A sleigh ride.” Who is in the wrong place?", [
        "The horse rides, the man pulls",
        "A cat is driving",
        "A bear is pulling",
        "A snowman is the passenger",
      ], "Five stars from the horse."),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion("«Пингвины на льдине». Что ИИ им добавил?", [
        "Заячьи уши",
        "Оленьи рога",
        "Верблюжьи горбы",
        "Слоновьи хоботы",
      ], "Морковку теперь прячут от всех."),
      MidnightQuestion("“Penguins on the ice.” What did the AI add?", [
        "Rabbit ears",
        "Antlers",
        "Camel humps",
        "Elephant trunks",
      ], "Hide the carrots."),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion("«Душевная песня под гитару». Что вместо струн?", [
        "Борода певца",
        "Макароны",
        "Гирлянда",
        "Колбаса",
      ], "Медленные песни больно. Быстрые ещё больнее."),
      MidnightQuestion(
        "“A heartfelt song on the guitar.” What are the strings?",
        ["The singer’s beard", "Noodles", "Fairy lights", "Sausages"],
        "Slow songs hurt. Fast ones hurt more.",
      ),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion("«Селфи с друзьями». Что странного в компании?", [
        "У всех одно лицо",
        "Все без ушей",
        "Все вверх ногами",
        "Все в скафандрах",
      ], "Зато все получились одинаково хорошо."),
      MidnightQuestion("“A selfie with friends.” What is odd about them?", [
        "They share one face",
        "They have no ears",
        "They are upside down",
        "They wear spacesuits",
      ], "At least everyone looks equally good."),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion("«Уютный аквариум». Что физика не одобряет?", [
        "Свечи горят под водой",
        "Рыбы летают над водой",
        "Вода стоит без стекла",
        "Рыбы сидят в кресле",
      ], "Рыбы заказали романтический ужин."),
      MidnightQuestion("“A cosy aquarium.” What would physics object to?", [
        "Candles burn underwater",
        "Fish fly above the water",
        "Water stands with no glass",
        "Fish sit in an armchair",
      ], "The fish booked a romantic dinner."),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion("«Фигуристка на льду». Что у неё вместо лезвий?", [
        "Бананы",
        "Огурцы",
        "Утюги",
        "Книги",
      ], "Скользит отлично. Даже слишком."),
      MidnightQuestion("“A figure skater.” What replaced the blades?", [
        "Bananas",
        "Cucumbers",
        "Irons",
        "Books",
      ], "Glides beautifully. Too beautifully."),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion("«Пёс радуется снегу». Сколько ему нарисовали лап?", [
        "Восемь",
        "Две",
        "Три",
        "Пять",
      ], "Гулять теперь вдвое дольше."),
      MidnightQuestion("“A dog enjoying the snow.” How many legs did it get?", [
        "Eight",
        "Two",
        "Three",
        "Five",
      ], "Walks now take twice as long."),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion("«Девушка у зеркала». Что не так с отражением?", [
        "Там Дед Мороз",
        "Там никого нет",
        "Там кошка",
        "Там снеговик",
      ], "Крем с эффектом «плюс триста лет»."),
      MidnightQuestion(
        "“A woman at the mirror.” What is wrong with the reflection?",
        ["It is Santa", "It is empty", "It is a cat", "It is a snowman"],
        "That cream adds three hundred years.",
      ),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion("«Праздничный салют». Из чего он?", [
        "Из брокколи",
        "Из клубники",
        "Из пельменей",
        "Из кактусов",
      ], "Единственный салют, который одобрил диетолог."),
      MidnightQuestion("“New Year fireworks.” What are they made of?", [
        "Broccoli",
        "Strawberries",
        "Dumplings",
        "Cacti",
      ], "The only fireworks a dietitian approves of."),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion("«Уютная гостиная с видом из окна». Что наоборот?", [
        "Снег в комнате, лето на улице",
        "Мебель на потолке",
        "Деревья в шкафу",
        "Море в комнате, пустыня на улице",
      ], "Кондиционер поняли слишком буквально."),
      MidnightQuestion(
        "“A cosy room with a view.” What is the wrong way round?",
        [
          "Snow inside, summer outside",
          "Furniture on the ceiling",
          "Trees inside the wardrobe",
          "Sea inside, desert outside",
        ],
        "Someone took the air conditioning literally.",
      ),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion("«Подарок под ёлкой». Что нейросеть упаковала?", [
        "Дедушку",
        "Холодильник",
        "Лошадь",
        "Автомобиль",
      ], "Обмену и возврату не подлежит. Да и не хочется."),
      MidnightQuestion("“A present under the tree.” What did the AI wrap?", [
        "Grandpa",
        "A fridge",
        "A horse",
        "A car",
      ], "No returns. Nobody would want to anyway."),
      tile: 19,
    ),
  ],
  album: 62,
);
