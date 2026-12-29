part of 'after_midnight.dart';

const midnightRounds = [
  MidnightRound(
    "Чат подъезда",
    "Block chat",
    "Угадай, кто из вещей пишет соседям",
    "Guess which household object is texting",
    [
      MidnightPair(
        MidnightQuestion(
          "Меня уже три раза просили моргнуть, пока папа держит провод под странным углом.",
          ["Гирлянда", "Домофон", "Холодильник", "Телевизор"],
          "Папа отошёл. Я снова в режиме полной темноты.",
        ),
        MidnightQuestion(
          "I have been asked three times to blink while Dad holds the wire at a strange angle.",
          ["String lights", "Intercom", "Fridge", "Television"],
          "Dad walked away. I am back in total darkness.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Меня раздели, пока шли от кухни до дивана. А теперь весь вечер находят мои вещи в карманах халата.",
          ["Мандарин", "Подарок", "Бутылка", "Конфета"],
          "Опознать меня можно по запаху на пальцах.",
        ),
        MidnightQuestion(
          "They undressed me on the way from the kitchen to the sofa. Now all evening people keep finding my things in their robe pockets.",
          ["Tangerine", "Gift", "Bottle", "Candy"],
          "You can identify me by the smell on your fingers.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Утром я был в лесу. Вечером стою в ведре, на голове звезда, а снизу меня пробует на вкус кот.",
          ["Ёлка", "Снеговик", "Дед Мороз", "Омела"],
          "Кот просил передать, что нижние ветки он уже нарядил по-своему.",
        ),
        MidnightQuestion(
          "I was in the forest this morning. By evening I am standing in a bucket with a star on my head, while a cat tastes me from below.",
          ["Christmas tree", "Snowman", "Santa Claus", "Mistletoe"],
          "The cat asked me to say that he has already decorated the lower branches his own way.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Люди с соседнего балкона, верните меня, пожалуйста. Я просто очень обрадовалась полуночи. Я ещё пахну виноградом.",
          ["Пробка", "Хлопушка", "Ракета", "Снежинка"],
          "Остальная часть бутылки всё ещё на вашем столе.",
        ),
        MidnightQuestion(
          "People on the next balcony, please return me. I was simply very excited that midnight had arrived. I still smell of grapes.",
          ["Cork", "Party popper", "Rocket", "Snowflake"],
          "The rest of the bottle is still on your table.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто взял мою левую половину? У подъезда уже двадцать минут мёрзнет одна рука.",
          ["Варежки", "Наушники", "Санки", "Коньки"],
          "Половинка нашлась в рукаве. Там, где смотрели три раза.",
        ),
        MidnightQuestion(
          "Who took my left half? One hand has been freezing outside the entrance for twenty minutes.",
          ["Mittens", "Earphones", "Sled", "Skates"],
          "The missing half was found in a sleeve. The place everyone checked three times.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Всем спасибо за компанию. Из-за вас я теперь знаю наизусть весь праздничный выпуск. Особенно ту часть, на которой уснули и сели на паузу.",
          ["Пульт", "Диван", "Сосед", "Микрофон"],
          "Пожалуйста, проверьте между подушками. Там ещё батарейка от меня.",
        ),
        MidnightQuestion(
          "Thanks for the company, everyone. Because of you I now know the entire holiday special by heart. Especially the part where you fell asleep and pressed pause.",
          ["Remote control", "Sofa", "Neighbour", "Microphone"],
          "Please check between the cushions. One of my batteries is still there.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Срочно ищу человека с крепкой рукой. Кто-то снова закрутил мне крышку так, словно внутри секрет государства.",
          ["Банка горошка", "Кастрюля", "Чайник", "Салатник"],
          "Это последний рубеж между вами и оливье.",
        ),
        MidnightQuestion(
          "I urgently need someone with a strong hand. Someone has tightened my lid again as if I contained a state secret.",
          ["Jar of peas", "Saucepan", "Kettle", "Salad bowl"],
          "This is the final barrier between you and Olivier salad.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Я здесь вообще-то, чтобы вы присели и зашнуровали ботинки. Почему на мне уже сидят два дяди, лежит шуба и кто-то режет хлеб?",
          ["Пуф в прихожей", "Гладильная доска", "Батарея", "Подоконник"],
          "В квартире с гостями любой горизонтальный предмет рано или поздно становится стулом.",
        ),
        MidnightQuestion(
          "I am meant for shoes. Why are two uncles sitting on me, a fur coat is lying there, and someone is slicing bread?",
          ["Hallway pouf", "Ironing board", "Radiator", "Windowsill"],
          "In a flat full of guests, every horizontal surface eventually becomes a chair.",
        ),
      ),
    ],
  ),
  MidnightRound(
    "Диванная олимпиада",
    "Sofa Olympics",
    "Узнай спорт в кошачьем исполнении",
    "Name the sport from a cat’s commentary",
    [
      MidnightPair(
        MidnightQuestion(
          "Четыре человека орут на камень. Двое ещё и трут перед ним пол. Я с дивана впервые вижу, чтобы уборку так хорошо показывали по телевизору.",
          ["Кёрлинг", "Хоккей", "Боулинг", "Бобслей"],
          "Показал хозяевам, как надо. Веник теперь стоит у телевизора.",
        ),
        MidnightQuestion(
          "Four people yell at a stone. Two even scrub the floor in front of it. I’ve never seen housework get such good TV coverage.",
          ["Curling", "Ice hockey", "Bowling", "Bobsleigh"],
          "I showed my humans how it’s done. The broom now lives by the TV.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Подбегаю к полке. Прыгаю спиной вперёд, огибаю планку, падаю на подушки. Судья говорит, что вазу всё-таки задел.",
          [
            "Прыжки в высоту",
            "Прыжки в длину",
            "Прыжки в воду",
            "Прыжки на батуте",
          ],
          "Рекорд квартиры устоял. Ваза — нет.",
        ),
        MidnightQuestion(
          "I run at the shelf, arch backwards over the bar and land on cushions. The judge says I clipped the vase.",
          ["High jump", "Long jump", "Diving", "Trampolining"],
          "The apartment record still stands. The vase doesn’t.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Сначала я плыву в ванне. Потом пытаюсь удержаться на велосипеде. Последнюю часть дистанции бегу от человека с полотенцем. Что за старт?",
          ["Триатлон", "Биатлон", "Пятиборье", "Марафон"],
          "Три этапа, четыре лапы, ни одной сухой.",
        ),
        MidnightQuestion(
          "First a swim in the bath, then a bike ride. I run the last leg pursued by a human with a towel. What did I enter?",
          ["Triathlon", "Biathlon", "Pentathlon", "Marathon"],
          "Three stages. Four paws. Zero dry ones.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Два человека в белом колют друг друга тонкими штуками. После укола загорается лампочка. Лица закрыты сеткой. Мне бы такую маску на приём к ветеринару.",
          ["Фехтование", "Карате", "Бокс", "Дзюдо"],
          "Если оружие с перьями на конце, выпускайте меня.",
        ),
        MidnightQuestion(
          "Two humans in white poke each other with thin metal blades. Their faces are behind mesh. I could use that mask at the vet’s.",
          ["Fencing", "Judo", "Boxing", "Karate"],
          "Put feathers on the end of the blade and count me in.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Бегу с палочкой в зубах. На повороте отдаю Мурзику. Мурзик отдаёт Барсику. Барсик прячет её под диван. Какая дисциплина сорвана?",
          ["Эстафета", "Прыжки с шестом", "Метание копья", "Спортивная ходьба"],
          "Палочка найдена. Под диваном уже лежат две сборные и запасной состав.",
        ),
        MidnightQuestion(
          "I run with a stick in my teeth and pass it to Mittens. Mittens passes it to Socks. Socks hides it under the sofa. Which race did we ruin?",
          ["Relay", "Pole vault", "Javelin", "Race walking"],
          "We found the stick. Two teams and their substitutes are already under there.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Гоняю по столу маленький белый шарик. Он ударяется о мою половину, перепрыгивает сетку и стукается о чужую. Лапа считается ракеткой?",
          ["Настольный теннис", "Бильярд", "Бадминтон", "Сквош"],
          "Судья долго искал шарик. Я на нём сидел.",
        ),
        MidnightQuestion(
          "I chase a tiny white ball across a table. It bounces on my side, hops the net and lands on theirs. Does a paw count as a paddle?",
          ["Table tennis", "Pool", "Badminton", "Squash"],
          "The referee spent ages looking for the ball. I was sitting on it.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Пять человек в лодке. Четверо сидят спиной вперёд и гребут, пятый командует и почти ничего не делает. Я нашёл свою должность. Какую?",
          ["Рулевой", "Вратарь", "Либеро", "Запасной"],
          "Мой первый приказ — развернуть лодку к рыбному рынку.",
        ),
        MidnightQuestion(
          "Five in a boat. Four sit facing backwards and row. One calls the shots and gets a free ride. I’ve found my job. What is it?",
          ["Coxswain", "Goalkeeper", "Libero", "Substitute"],
          "First order of business — steer towards the fish market.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На льду я дважды обернулся вокруг себя, приземлился на одну лапу и сделал вид, что так и задумано. Откуда оценки за артистизм?",
          ["Фигурное катание", "Шорт-трек", "Скелетон", "Хоккей с мячом"],
          "Техническая оценка невысокая. Зато хвост работал на все десять.",
        ),
        MidnightQuestion(
          "On the ice I spun twice, landed on one paw and pretended it was intentional. Which sport gave me marks for presentation?",
          ["Figure skating", "Short track", "Skeleton", "Bandy"],
          "Low marks for technique, but the tail was a solid ten.",
        ),
      ),
    ],
  ),
  MidnightRound(
    "Бюро переводов",
    "Lost in translation",
    "Угадай, что имел в виду слишком серьёзный переводчик",
    "Decode an absurdly formal translation",
    [
      MidnightPair(
        MidnightQuestion(
          "«Прошу прекратить финансирование мероприятия. Участники уже не способны покинуть территорию». Что сказал папа у кассы катка?",
          [
            "Всё, ноги не держат",
            "Лёд тронулся",
            "Шайбу!",
            "Прокатимся ещё разок?",
          ],
          "Одна нога всё ещё едет, другая уже дома.",
        ),
        MidnightQuestion(
          "“My transport budget is exhausted. Both supporting columns have failed.” What did Dad say at the rink?",
          [
            "My legs are jelly",
            "Break the ice",
            "Pass the puck!",
            "One more lap?",
          ],
          "One leg is still skating. The other has gone home.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Провожу визуальный осмотр холодильной установки. С момента предыдущей проверки ассортимент не изменился». Зачем человек встал с дивана?",
          [
            "Вдруг там появилось что-нибудь вкусное?",
            "Вынести мусор",
            "Открыть окно",
            "Завести будильник",
          ],
          "Через семь минут будет плановая повторная проверка.",
        ),
        MidnightQuestion(
          "“Visual inspection of the cooling unit complete. Inventory unchanged.” Why get off the sofa?",
          [
            "Maybe a snack appeared",
            "Take out the trash",
            "Open a window",
            "Set the alarm",
          ],
          "The next scheduled inspection is in seven minutes.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Готов принять участие в перемещении мебели исключительно в должности консультанта». Что сказал гость?",
          [
            "Чуть левее!",
            "Беру тяжёлый край!",
            "Где мои перчатки?",
            "Раз, два, взяли!",
          ],
          "Специалист также умеет подержать дверь, когда всё уже пронесли.",
        ),
        MidnightQuestion(
          "“I can assist with moving furniture in an advisory capacity only.” What did the guest say?",
          [
            "A bit to the left!",
            "I’ll take the heavy end!",
            "Where are my gloves?",
            "Lift on three!",
          ],
          "Also available to hold the door once everything is inside.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Принято решение временно перевести веки в горизонтальное положение без прекращения культурной программы». Что сказал дедушка?",
          [
            "Я не сплю, я слушаю",
            "Переключите канал",
            "Где мои очки?",
            "Потанцуем?",
          ],
          "Через минуту культурная программа обрела мощную басовую партию.",
        ),
        MidnightQuestion(
          "“I shall temporarily lower my eyelids without leaving the audience.” What did Grandpa say?",
          [
            "I’m awake, I’m listening",
            "Change the channel",
            "Where are my glasses?",
            "Shall we dance?",
          ],
          "A minute later the show gained a very loud bass section.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Объект в красной упаковке требует экспертизы до наступления установленного срока выдачи». Что хочет сделать ребёнок?",
          [
            "Открыть подарок сейчас",
            "Сменить обёртку",
            "Положить под ёлку",
            "Написать получателя",
          ],
          "Независимая экспертиза уже потрясла коробку у каждого уха.",
        ),
        MidnightQuestion(
          "“The red parcel requires inspection before the agreed delivery date.” What does the kid want to do?",
          [
            "Open the gift now",
            "Change the wrapping",
            "Put it under the tree",
            "Write a name tag",
          ],
          "The inspector has already shaken the box next to both ears.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Оставляем за собой право на заключительный фотоснимок в связи с несогласованной работой органов зрения». Что кричит фотограф?",
          [
            "Ещё одну, я моргнул!",
            "Все влезли!",
            "У кого зарядка?",
            "Где штатив?",
          ],
          "На следующем снимке моргнул уже другой человек. Это надолго.",
        ),
        MidnightQuestion(
          "“Uncoordinated eyelid activity warrants a final retake.” What does the photographer shout?",
          [
            "Again, I blinked!",
            "Everyone fits!",
            "Any spare chargers?",
            "Where’s my tripod?",
          ],
          "Someone else blinked in the next shot. We could be here a while.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Служба доставки готова принять груз, если он будет расфасован в оборотную тару». Что сказала бабушка у двери?",
          [
            "Давай контейнер, положу с собой",
            "Открой мне такси",
            "Донеси сумку",
            "Забирай тапочки",
          ],
          "Вернуть контейнер пустым всё равно не получится.",
        ),
        MidnightQuestion(
          "“Our delivery service accepts cargo in reusable packaging.” What did Grandma say at the door?",
          [
            "Get a box for leftovers",
            "Call me a cab",
            "Carry my bag",
            "Take your slippers",
          ],
          "Good luck ever getting that box back empty.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Прогнозируемое время прибытия остаётся неизменным независимо от текущего местоположения». Что пишет друг, который только вышел из душа?",
          [
            "Буду через пять минут",
            "Я остаюсь дома",
            "Встречайте у лифта",
            "Не ждите меня",
          ],
          "А ещё через пять минут он напишет то же самое. Стабильность.",
        ),
        MidnightQuestion(
          "“Estimated arrival time remains constant regardless of current location.” Your friend just got out of the shower. What’s the text?",
          [
            "Five minutes away",
            "I’m staying home",
            "Meet me by the lift",
            "Don’t wait for me",
          ],
          "In five minutes you’ll get the very same text. Consistency!",
        ),
      ),
    ],
  ),
  MidnightRound(
    "Озвучь меня",
    "Make that noise",
    "Один читает звуки вслух, остальные угадывают",
    "One person performs, everyone else guesses",
    [
      MidnightPair(
        MidnightQuestion(
          "«Вж-ж-ж… тук-тук-тук… ВЖЖЖЖ!» Изобразите, как тяжёлая штука в ванной пытается уйти в коридор вместе с мокрым пододеяльником.",
          [
            "Стиральная машина на отжиме",
            "Пылесос на ковре",
            "Фен на максимуме",
            "Дрель у соседей",
          ],
          "В следующем сезоне она собирается выступать в парном разряде с сушилкой.",
        ),
        MidnightQuestion(
          "“Whirr… thud-thud-thud… WHIRRR!” Act out a heavy bathroom appliance trying to escape with a wet duvet cover.",
          [
            "Washer on spin cycle",
            "Vacuum on a rug",
            "Hair dryer on high",
            "Neighbour’s drill",
          ],
          "Next season it’s entering the doubles with the dryer.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Шур-шур-шур… ТРРРАХ!» А теперь шёпотом «Я только уголочек». Что вскрыли ночью, хотя на коробке написано имя другого человека?",
          [
            "Чужой подарок",
            "Счёт за электричество",
            "Посылку с кормом",
            "Письмо из налоговой",
          ],
          "Утром все делали вид, что подарочную бумагу надорвал мороз.",
        ),
        MidnightQuestion(
          "“Rustle rustle… RRRIP!” Now whisper “Just one corner.” What got opened early despite someone else’s name on the festive box?",
          [
            "Someone else’s present",
            "The electricity bill",
            "Cat food delivery",
            "A tax letter",
          ],
          "In the morning everyone blamed the torn wrapping paper on frost.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Пи… пи… пи… пи-пи-пи-ПИИИИ!» Покажите, как папа сдаёт назад, а мама через окно командует «Ещё метр!» Что так паникует?",
          ["Парктроник", "Навигатор", "Кассовый аппарат", "Будильник"],
          "Самый точный датчик всё равно дедушка. Он уже вышел из машины и машет обеими руками.",
        ),
        MidnightQuestion(
          "“Beep… beep… beep-beep-beep-BEEEEEP!” Dad is reversing. Mum shouts “Another metre!” What’s panicking?",
          ["Parking sensor", "Satnav", "Cash register", "Alarm clock"],
          "Grandpa is still the most accurate sensor. He’s outside waving both arms.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Тынь… тынь… тынь-тынь-тынь!» Сымитируйте телефон в полночь. Почему на экране уже 86 одинаковых ёлок с блёстками?",
          [
            "Ожил семейный чат",
            "Пришёл код из банка",
            "Обновился календарь",
            "Сработал таймер",
          ],
          "Осталось выяснить, кто первым отправит эту открытку тому, от кого её получил.",
        ),
        MidnightQuestion(
          "“Ding… ding… ding-ding-ding!” Imitate a phone at midnight. Why are there 86 identical glittery trees on the screen?",
          [
            "The family chat woke up",
            "A bank code arrived",
            "Calendar updated",
            "Timer went off",
          ],
          "Who’ll be first to send the greeting back to the person it came from?",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Хрум… хрум… хрум». Дальше — долгая пауза и громкое «ОЙ!» Какая часть зимней прогулки началась там, где дворник перестал сыпать песок?",
          [
            "Скольжение по льду",
            "Лепка снеговика",
            "Игра в снежки",
            "Кормление уток",
          ],
          "Руки сами исполнили короткий танец. Ноги решили пропустить репетицию.",
        ),
        MidnightQuestion(
          "“Crunch… crunch… crunch.” Long pause, then “WHOA!” What happened just beyond the last patch of grit on the pavement?",
          [
            "Sliding on ice",
            "Building a snowman",
            "Snowball fight",
            "Feeding ducks",
          ],
          "The arms went straight into a dance routine. The legs skipped rehearsal.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«У-у-у-у… ТЫНЬ!» Повторите звук и застывайте на месте. Кто сообщил, что вчерашняя пицца по краям уже лава, а в центре всё ещё декабрь?",
          ["Микроволновка", "Тостер", "Электрочайник", "Морозилка"],
          "Тарелка тем временем нагрелась до температуры поверхности Солнца.",
        ),
        MidnightQuestion(
          "“Hummmmmm… DING!” Freeze on the ding. What heated yesterday’s pizza to lava at the edges while the middle stayed in December?",
          ["Microwave", "Toaster", "Electric kettle", "Freezer"],
          "Meanwhile the plate has reached the temperature of the Sun.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Чик. Чик. Чик-чик-чик!» Сначала щёлкните пальцами, потом скажите «А почему изнутри спрашивают, кто я?». Что случилось с человеком, который пытался открыть дверь ключом?",
          [
            "Перепутал квартиру",
            "Застрял в лифте",
            "Сломал домофон",
            "Потерял перчатки",
          ],
          "Дверь открылась. Чужая бабушка поинтересовалась, надолго ли к ней это дерево.",
        ),
        MidnightQuestion(
          "“Click. Click. Click-click-click!” Jingle an imaginary key. Someone inside asks why you’re trying to open their door. What happened?",
          [
            "Wrong flat",
            "Lift out of order",
            "Intercom is broken",
            "Coat check closed",
          ],
          "The door opened. A complete stranger asked how long the tree would be staying.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Кхм-кхм… Дорогие мои…» Звенит ложка о бокал. Все поставили вилки на стол и приготовились слушать. Что началось?",
          ["Тост", "Проверка микрофона", "Бой курантов", "Урок сольфеджио"],
          "Если читаете вслух, поздравляем. Теперь вам и произносить тост!",
        ),
        MidnightQuestion(
          "“Ahem… Dear friends…” Tap a spoon against a glass. Everyone puts down their forks. What’s starting?",
          [
            "A toast",
            "A microphone check",
            "The midnight chimes",
            "A music lesson",
          ],
          "If you read that aloud, congratulations. The toast is yours to give!",
        ),
      ),
    ],
  ),
];
