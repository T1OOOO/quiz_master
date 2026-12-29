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
          "Dad walked away. Back to blackout mode.",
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
          "You sit on me to tie your shoes. Why are two uncles sitting on me, a fur coat is lying there, and someone is slicing bread?",
          ["Hallway pouf", "Ironing board", "Radiator", "Windowsill"],
          "In a flat full of guests, every horizontal surface eventually becomes a chair.",
        ),
      ),
    ],
  ),
  MidnightRound(
    "Кино глазами кота",
    "Cat film club",
    "Узнай фильм по кошачьей рецензии",
    "Identify a film from a cat’s review",
    [
      MidnightPair(
        MidnightQuestion(
          "Люди уехали, детёныша оставили. Он расставил по дому ловушки. Наконец-то кто-то понял, для чего нужны ёлочные шарики на полу.",
          [
            "Один дома",
            "Деннис-мучитель",
            "Трудный ребёнок",
            "Малыш на драйве",
          ],
          "Лучший момент — когда два взрослых человека проигрывают ковру и утюгу.",
        ),
        MidnightQuestion(
          "People left, but they left a child behind. He set traps all over the house. At last someone understood what Christmas baubles on the floor are for.",
          ["Home Alone", "Dennis the Menace", "Problem Child", "Baby Driver"],
          "The best part is when two grown men lose to a carpet and an iron.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Хозяйка убегает с бала, теряет туфлю. Я бы в первую очередь выяснил, куда в полночь делись лошади и откуда взялись мыши.",
          ["Золушка", "Рапунцель", "Красавица и Чудовище", "Спящая красавица"],
          "У каждой сказки есть сюжет, который по-настоящему интересует кота.",
        ),
        MidnightQuestion(
          "The hostess runs away from a ball and loses a shoe. I would first ask where the horses went at midnight and where the mice came from.",
          ["Cinderella", "Tangled", "Beauty and the Beast", "Sleeping Beauty"],
          "Every fairy tale has a plot point that really interests a cat.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Корабль огромный, а в конце для двоих остался один плавающий кусок дерева. Я бы всё равно занял его целиком.",
          ["Титаник", "Жизнь Пи", "Водный мир", "Пираты Карибского моря"],
          "Если на доске лежит кот, вопрос свободного места закрыт.",
        ),
        MidnightQuestion(
          "The ship is enormous, but at the end only one floating piece of wood is left for two people. I would still occupy it all by myself.",
          ["Titanic", "Life of Pi", "Waterworld", "Pirates of the Caribbean"],
          "If a cat is lying on the board, the question of free space is closed.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "У человека день повторяется снова и снова. Так он и не догадался провести его правильно. Поел, поспал, поел.",
          ["День сурка", "Назад в будущее", "Начало", "Интерстеллар"],
          "Будильник каждый раз звонит в шесть. Очень удобно для первого завтрака.",
        ),
        MidnightQuestion(
          "A man's day repeats again and again. He never figures out how to spend it properly. Eat, sleep, eat.",
          ["Groundhog Day", "Back to the Future", "Inception", "Interstellar"],
          "The alarm rings at six every time. Very convenient for a first breakfast.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Девушка нашла чудовищно большую квартиру с заколдованной розой. Хозяин лохматый, мебель разговаривает. Представляете, что скажет диван, когда я начну точить когти?",
          ["Красавица и Чудовище", "Сумерки", "Шрек", "Дом с привидениями"],
          "Подозреваю, что канделябр выступит на стороне дивана.",
        ),
        MidnightQuestion(
          "A girl discovers an absurdly large house. The owner is hairy and the furniture talks. Imagine what the sofa will say when I start sharpening my claws.",
          ["Beauty and the Beast", "Twilight", "Shrek", "The Haunted House"],
          "I suspect the candelabra will take the sofa's side.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Один невысокий тип идёт через полмира, чтобы сбросить блестящую штуку в огонь. Я бы скинул её со стола за секунду.",
          [
            "Властелин колец",
            "Хоббит",
            "Гарри Поттер и Кубок огня",
            "Алиса в Стране чудес",
          ],
          "Всю дорогу ждал, когда же герой просто подвинет кольцо лапкой.",
        ),
        MidnightQuestion(
          "A short fellow walks halfway across the world to throw a shiny thing into a fire. I would have pushed it off the table in one second.",
          [
            "The Lord of the Rings",
            "The Hobbit",
            "Harry Potter and the Goblet of Fire",
            "Alice in Wonderland",
          ],
          "All that time I waited for the hero to move the ring with one paw.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Крыса готовит в ресторане и командует поваром, дёргая его за волосы. Прошу сообщить адрес заведения. У меня пара вопросов к шефу.",
          ["Рататуй", "Мышиная охота", "Стюарт Литтл", "Побег из курятника"],
          "Желательно записать меня на то время, когда шеф один.",
        ),
        MidnightQuestion(
          "A rat cooks in a restaurant and commands the chef by pulling his hair. Please give me the restaurant's address. I have questions for the chef.",
          ["Ratatouille", "Mouse Hunt", "Stuart Little", "Chicken Run"],
          "Please book me for the time when the chef is alone.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Сначала в доме появляется щенок, потом хозяин снова берётся за старую работу. За карандаш я бы с ним точно не боролся.",
          ["Джон Уик", "Бетховен", "Маска", "Люди в чёрном"],
          "А ведь всё могло закончиться долгой прогулкой с собакой.",
        ),
        MidnightQuestion(
          "First a puppy appears in the house, then the owner returns to his old job. I definitely would not fight him for the pencil.",
          ["John Wick", "Beethoven", "The Mask", "Men in Black"],
          "It all could have ended with a long walk with the dog.",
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
    "Меню без названий",
    "Mystery menu",
    "Официант забыл названия, но помнит сюжет",
    "The waiter remembers the plot, not the name",
    [
      MidnightPair(
        MidnightQuestion(
          "Рыба переоделась в несколько слоёв зимней одежды. Сверху всё ярко-розовое. Что заказали?",
          ["Селёдку под шубой", "Мимозу", "Уху", "Форшмак"],
          "Шуба из овощей. В химчистку не принимают.",
        ),
        MidnightQuestion(
          "A fish put on several layers of winter clothes. Everything on top is bright pink. What did they order?",
          [
            "Herring under a fur coat",
            "Mimosa salad",
            "Ukha fish soup",
            "Forshmak",
          ],
          "A fur coat made of vegetables. The dry cleaner refuses it.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На вид — каток, внутри — мясо. Подаём с горчицей. Когда несли от кухни до стола, всё блюдо нервно дрожало.",
          ["Холодец", "Пельмени", "Бефстроганов", "Зразы"],
          "Проверка на готовность прошла успешно. От волнения дрожит даже тарелка.",
        ),
        MidnightQuestion(
          "It looks like a skating rink, but there is meat inside. Serve with mustard. On the way from the kitchen to the table, the whole dish was nervously trembling.",
          ["Aspic", "Pelmeni", "Beef Stroganoff", "Zrazy"],
          "The readiness test was successful. The plate is trembling with nerves too.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Два круглых загорелых соседа зажали между собой котлету. Салат пытается сбежать через боковую дверь.",
          ["Бургер", "Шаурма", "Хот-дог", "Чебурек"],
          "Огурец уже совершил побег и лежит на рубашке.",
        ),
        MidnightQuestion(
          "Two round, tanned neighbours squeeze a patty between them. The salad is trying to escape through the side door.",
          ["Burger", "Shawarma", "Hot dog", "Cheburek"],
          "The pickle has already escaped and is lying on someone's shirt.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Крошечный плот с пассажирами в три этажа. Единственная мачта проходит прямо сквозь сыр и оливку.",
          ["Канапе", "Брускетта", "Пицца", "Ролл"],
          "Мачта по совместительству работает зубочисткой.",
        ),
        MidnightQuestion(
          "A tiny raft with passengers on three levels. Its only mast goes straight through the cheese and the olive.",
          ["Canapé", "Bruschetta", "Pizza", "Roll"],
          "The mast moonlights as a toothpick.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Мы приготовили вам полено, которое пилили ложкой. Внутри спираль из крема, сверху кора из шоколада.",
          ["Рождественское полено", "Наполеон", "Муравейник", "Панеттоне"],
          "Топить им камин категорически жалко.",
        ),
        MidnightQuestion(
          "We prepared a log that was sawn with a spoon. Inside is a spiral of cream, and on top is a chocolate-bark crust.",
          ["Yule log", "Napoleon cake", "Anthill cake", "Panettone"],
          "Using it as firewood would be a terrible waste.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Это блюдо сначала крутилось на вертикальном вертеле. Потом его побрили и укутали в тонкое одеяло с чесночным соусом.",
          ["Шаурма", "Хинкали", "Лазанья", "Шашлык"],
          "У мастера два главных инструмента — длинный нож и уверенность, что лаваш выдержит.",
        ),
        MidnightQuestion(
          "This dish first spun on a vertical spit. Then someone shaved it and wrapped it in a thin blanket with garlic sauce.",
          ["Shawarma", "Khinkali", "Lasagna", "Shashlik"],
          "The chef's two main tools are a long knife and confidence that the flatbread will hold.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Подали ведёрко с горячим сыром и длинные вилки. Хлеб ныряет, а купальщику приходится его вылавливать.",
          ["Фондю", "Раклет", "Жюльен", "Хачапури"],
          "Если кусочек потерялся, можно организовать спасательную экспедицию с ещё одним кусочком.",
        ),
        MidnightQuestion(
          "They served a bucket of hot cheese with long forks. Bread dives in, and the swimmer has to be fished out.",
          ["Fondue", "Raclette", "Jullien", "Khachapuri"],
          "If a piece gets lost, launch a rescue expedition with another piece.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Этот итальянец круглый, но живёт в квадратной коробке. К компании обычно выходит треугольниками.",
          ["Пицца", "Равиоли", "Ризотто", "Тирамису"],
          "Вот и пригодилась геометрия. Последний треугольник делим на всех.",
        ),
        MidnightQuestion(
          "This Italian is round but lives in a square box. It usually joins the group as triangles.",
          ["Pizza", "Ravioli", "Risotto", "Tiramisu"],
          "Geometry finally comes in handy. Divide the last triangle among everyone.",
        ),
      ),
    ],
  ),
];
