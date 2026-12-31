part of 'after_midnight.dart';

const midnightRounds = [
  poseRound,
  captionRound,
  mimeRound,
  filmsRound,
  goofsRound,
  weirdRound,
  literalRound,
  proverbsRound,
  songsRound,
  heroesRound,
  memoryRound,
  costumeRound,
  MidnightRound(
    "Чат подъезда",
    "Block chat",
    "Угадай, кто пишет соседям",
    "Guess who’s texting the neighbours",
    [
      MidnightPair(
        MidnightQuestion(
          "Меня уже три раза просили моргнуть, пока папа держит провод под странным углом.",
          ["Гирлянда", "Домофон", "Холодильник", "Телевизор"],
          "Пап, мы тут посовещались. В таком положении ты до января простоишь?",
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
          "Папа: «Никто без меня мандарины не ел?» Весь диван в один голос перестал жевать.",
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
          "Сказали «в доме с тобой никто топор в руки не возьмёт». А про то, что тут живёт бобр с усами, промолчали.",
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
          "Соседи пишут: «Забирайте. Только пусть к нам ещё салат так же прилетит».",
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
          "Мама нашла за секунду. И опять начала с обидного «А если я найду?».",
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
          "Папа третий час ищет меня, чтобы выключить телевизор. Я под ним. Кто-нибудь, выключите сначала папу.",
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
          "Папа открыл с первой попытки. Четверо до него просто ослабили резьбу.",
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
          "— Может, в комнату пройдёте? — А там тоже всё так удобно?",
        ),
        MidnightQuestion(
          "I am meant for shoes. Why are two uncles sitting on me, a fur coat is lying there, and someone is slicing bread?",
          ["Hallway pouf", "Ironing board", "Radiator", "Windowsill"],
          "In a flat full of guests, every horizontal surface eventually becomes a chair.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто в чате подъезда первым поздравил всех, а потом три часа печатал «сейчас»?",
          [
            "Сосед с кнопочным телефоном",
            "Домофон",
            "Бабушка с шестого",
            "Кот из окна",
          ],
          "Теперь пишет «спасибо». Сразу договорились, что отвечать ему больше не будем.",
        ),
        MidnightQuestion(
          "Who in the building chat congratulated everyone first, then typed now for three hours?",
          [
            "Neighbour with a keypad phone",
            "Intercom",
            "Grandma from the sixth floor",
            "Cat from the window",
          ],
          "He sends messages one finger at a time and calls it live communication.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Лифт застрял. Внуки, несите вилки, я с целым тазом оливье!» Кто пишет?",
          ["Дедушка с тазом оливье", "Курьер", "Пылесос", "Сосед с дрелью"],
          "Диспетчер спросила, сколько вас в лифте. Дед прикинул на глаз и сказал «порций на сорок».",
        ),
        MidnightQuestion(
          "“Lift’s stuck! Grandkids, bring forks, I’ve got a whole tub of potato salad!” Who’s texting?",
          [
            "Grandpa with a bowl of Olivier salad",
            "Courier",
            "Vacuum cleaner",
            "Neighbour with a drill",
          ],
          "His only route without stops runs from the kitchen to the sofa.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Сверху у меня абажур, снизу одна нога. Кто повесил на меня звезду?» Кто жалуется?",
          ["Торшер", "Ёлочный шар", "Чайник", "Снежинка"],
          "Василий из 42-й пишет «Мужики, а ёлку-то мы в такси оставили!»",
        ),
        MidnightQuestion(
          "“A shade on top, one leg below. Who put a star on me?” Who’s complaining?",
          ["Floor lamp", "Bauble", "Kettle", "Snowflake"],
          "At last a piece of furniture admitted this was festive forced labour.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Кто поставил меня на батарею? Я ещё утром был брикетом, а теперь ванильная лужа!» Кто пишет?",
          ["Пломбир", "Пельмень", "Хлеб", "Салатник"],
          "Мама просила заранее достать, чтобы чуть-чуть отошёл. Он уже у соседей снизу.",
        ),
        MidnightQuestion(
          "“Who put me on the radiator? This morning I was a frozen block, now I’m a vanilla puddle!” Who’s texting?",
          ["Ice cream", "Dumpling", "Bread", "Salad bowl"],
          "Dessert is now served with a straw.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Выстрелила пробкой, облила всех пеной. Кому достался мой последний бокал?» Кто пишет?",
          [
            "Бутылка шампанского",
            "Консервная банка",
            "Подарочная коробка",
            "Окно",
          ],
          "Первые два бокала достались люстре. Теперь понятно, чего её так качает.",
        ),
        MidnightQuestion(
          "“I fired a cork and sprayed everyone with foam. Who got my last glass?” Who’s texting?",
          ["Champagne bottle", "Tin can", "Gift box", "Window"],
          "Stardom quickly turned into warehouse duty.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто в чате утверждает, что умеет считать до двенадцати, но каждый раз сбивается на мандаринах?",
          ["Куранты", "Детский калькулятор", "Дед Мороз", "Телевизор"],
          "— Девять, десять… — Ты косточки не считай, ты дольки считай!",
        ),
        MidnightQuestion(
          "Who claims to count to twelve but keeps losing track among the tangerines?",
          ["Clock chimes", "Toy calculator", "Santa Claus", "Television"],
          "After the third tangerine, even an accurate clock switches to guesswork.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто просит не садиться на него, потому что он вообще-то сервирует праздник?",
          ["Поднос", "Пуф", "Скатерть", "Подоконник"],
          "Прежде чем сесть, всё-таки уточните, кому несли чай.",
        ),
        MidnightQuestion(
          "Who asks people not to sit on them because they are actually serving the party?",
          ["Tray", "Pouf", "Tablecloth", "Windowsill"],
          "At a party every flat surface is first treated as a chair, then a table.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто жалуется, что его весь вечер включают, но никто не слушает?",
          ["Новогодний плейлист", "Телефон", "Микрофон", "Радиатор"],
          "Поставили музыку для фона. Через минуту перекрикивали. Ещё через две попросили сделать погромче.",
        ),
        MidnightQuestion(
          "Who complains that everyone switches them on but nobody listens?",
          ["Holiday playlist", "Phone", "Microphone", "Radiator"],
          "At least they know who sings the chorus loudest.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«За ручки весь день таскали, из меня достали подарок, а теперь складывают в меня таких же, как я». Кто пишет?",
          ["Подарочный пакет", "Плюшевый мишка", "Пальто", "Подушка"],
          "Через год вернулся в ту же семью. Всё ещё с надписью «Любимой Валечке» и уже с дрелью.",
        ),
        MidnightQuestion(
          "“Carried by my handles all day. They took out a present and stuffed me with more of my kind.” Who’s texting?",
          ["Gift bag", "Teddy bear", "Coat", "Pillow"],
          "They suspect the family has confused a present with furniture.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Ещё вчера на моих перилах сушили носки. Сегодня мигаю на весь двор». Кто пишет?",
          ["Соседский балкон", "Ёлка", "Телевизор", "Лампочка в холодильнике"],
          "Если кто знает азбуку Морзе, скажите, у них всё хорошо?",
        ),
        MidnightQuestion(
          "“Yesterday I had socks drying on my railing. Now I light up the courtyard.” Who’s texting?",
          ["Neighbour balcony", "Christmas tree", "Television", "Fridge light"],
          "The neighbour only wanted to dry socks and got a light show.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто отправил голосовое длиной в сорок минут и в конце сказал, что это «коротко»?",
          ["Тётя из родительского чата", "Диктофон", "Кот", "Кухонный таймер"],
          "На скорости ×2 успел вырасти ребёнок, про которого спрашивали, почему его сегодня нет.",
        ),
        MidnightQuestion(
          "Who sent a forty-minute voice message and ended by saying it was brief?",
          ["Aunt from the parents chat", "Dictaphone", "Cat", "Kitchen timer"],
          "The recording has an opening, a climax and a recipe for salad as an encore.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто ищет пропавшую крышку, хотя весь вечер сидит прямо на ней?",
          ["Контейнер", "Унитаз", "Кастрюля", "Почтовый ящик"],
          "— Встань, пожалуйста. — Зачем? — У меня есть версия, которая тебе не понравится.",
        ),
        MidnightQuestion(
          "Who is looking for a missing lid while sitting on it all evening?",
          ["Food container", "Toilet", "Saucepan", "Letterbox"],
          "The investigation ended when someone asked the container to stand up.",
        ),
      ),
    ],
  ),
  MidnightRound(
    "Диванная олимпиада",
    "Sofa Olympics",
    "Узнай спорт в домашних состязаниях",
    "Guess the sport in a living room showdown",
    [
      MidnightPair(
        MidnightQuestion(
          "Четыре человека орут на камень. Двое ещё и трут перед ним пол. Я с дивана впервые вижу, чтобы уборку так хорошо показывали по телевизору.",
          ["Кёрлинг", "Хоккей", "Боулинг", "Бобслей"],
          "Мама посмотрела финал и на следующей уборке выдала папе щётку, а себе взяла свисток.",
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
          "Вазу я задел на два сантиметра. Папа с кухни объявил, на сколько рублей.",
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
          "На финише выдали медаль. Пока вешали, всё-таки вытерли.",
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
          "Дайте и мне шпагу. Посмотрим, кто из нас двоих первым получит прививку.",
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
          "У Барсика своя тактика. Он ждёт, пока противник ляжет на пол и начнёт шарить рукой.",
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
          "Счёт 11:0. Соперник до сих пор думает, что я должен отдавать шарик.",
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
          "А если лодку перевернуть, я ещё и сверху посплю.",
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
          "Судья поставил шесть. Ветеринар — два укола и неделю без прыжков.",
        ),
        MidnightQuestion(
          "On the ice I spun twice, landed on one paw and pretended it was intentional. Which sport gave me marks for presentation?",
          ["Figure skating", "Short track", "Skeleton", "Bandy"],
          "Low marks for technique, but the tail was a solid ten.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто выиграл забег от холодильника до ёлки, оставив на финише следы четырёх лап и громкое «мяу»?",
          ["Кот", "Дед Мороз", "Пылесос", "Сосед"],
          "Я бы и обратно выиграл, если бы кто-нибудь догадался снова открыть холодильник.",
        ),
        MidnightQuestion(
          "Who won the fridge-to-tree sprint with four paw prints and a loud meow?",
          ["Cat", "Santa Claus", "Vacuum cleaner", "Neighbour"],
          "The cat finished without a uniform but with a prize sausage.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Какая дисциплина начинается с прыжка на диван и заканчивается точным приземлением в коробку?",
          ["Прыжки в длину", "Прыжки в воду", "Метание диска", "Гребля"],
          "Тренер обещал мне новую коробку за рекорд. А в ней зачем-то ещё телевизор.",
        ),
        MidnightQuestion(
          "Which event begins with a jump onto the sofa and ends with a precise landing in a box?",
          ["Long jump", "Diving", "Discus throw", "Rowing"],
          "The judge counted it, but the box requested a review.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "С тарелками в руках гость зигзагом огибает ряд табуреток, как лыжник на трассе. Что за спорт?",
          ["Слалом", "Фехтование", "Гандбол", "Плавание"],
          "Трассу усложнили на ходу. Бабушка вдруг решила, что вот этот табурет ей как раз и нужен.",
        ),
        MidnightQuestion(
          "A guest with five plates zigzags between stools like a skier weaving past gates. What sport?",
          ["Slalom", "Fencing", "Handball", "Swimming"],
          "The main opponent appears from the corner and recognises no rules.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Какая эстафета проходит, когда гости передают друг другу последний кусок пирога?",
          ["Эстафета десерта", "Марафон", "Кёрлинг", "Прыжки с шестом"],
          "Кусок вернулся к хозяйке. Пока шёл по кругу, его восемь раз «просто подровняли».",
        ),
        MidnightQuestion(
          "What relay happens when guests pass the last slice of pie to one another?",
          ["Dessert relay", "Marathon", "Curling", "Pole vault"],
          "No baton needed: everyone passes the plate and pretends they did not want it.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Как называется соревнование, в котором нужно дольше всех не открыть подарок?",
          ["Выдержка", "Спринт", "Биатлон", "Бокс"],
          "Три часа держался, потом сдался. А ребёнок, которому я это купил, до сих пор спит.",
        ),
        MidnightQuestion(
          "What contest requires staying the longest without opening a present?",
          ["Endurance", "Sprint", "Biathlon", "Boxing"],
          "The winner is whoever cannot hear the box rustling by itself.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На паркете два гостя со швабрами гоняют крышку от банки в ворота. Во что играют?",
          ["Хоккей", "Горные лыжи", "Регби", "Стрельба"],
          "Вратарь пропустил две шайбы и одну фразу, когда думал, что дети уже ушли.",
        ),
        MidnightQuestion(
          "Two guests with mops knock a jar lid into a goal on the floor. Which sport?",
          ["Hockey", "Alpine skiing", "Rugby", "Shooting"],
          "Artistic marks are high. Braking is still in development.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Что за дисциплина, если участник метает снежок, а попадает неизменно в собственную шапку?",
          ["Метание снежка", "Гольф", "Боулинг", "Парусный спорт"],
          "Тренер просил не показывать сопернику, куда целишься. Перестарался.",
        ),
        MidnightQuestion(
          "What event has a competitor throwing a snowball and always hitting their own hat?",
          ["Snowball throwing", "Golf", "Bowling", "Sailing"],
          "Perfect accuracy: the target is always nearby and warm.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Как называется зимняя гонка, где санки едут быстрее хозяина по лестнице?",
          ["Санный спуск", "Конный спорт", "Волейбол", "Плавание"],
          "Санки внизу. Спортсмен наверху. По сумме двух заездов встретились на третьем этаже.",
        ),
        MidnightQuestion(
          "What winter race has the sled moving faster than its owner down the stairs?",
          ["Sledding", "Equestrian sport", "Volleyball", "Swimming"],
          "The finish protocol was written by the neighbour downstairs while catching a hat.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Двое тянут длинный шарф за разные концы, каждый на свою сторону. Что за соревнование?",
          ["Перетягивание каната", "Шахматы", "Крикет", "Водное поло"],
          "Самое время спросить человека посередине, хочет ли он уже снять шарф.",
        ),
        MidnightQuestion(
          "Two guests pull opposite ends of a scarf towards their own side. Which contest?",
          ["Tug of war", "Chess", "Cricket", "Water polo"],
          "The referee declared a draw and ate the appeal.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто стал вратарём у двери, если мама крикнула «Брат, пропусти детей к столу!»?",
          ["Дядя у двери", "Кот", "Стул", "Снеговик"],
          "Дядя пропустил двоих. Третьего записали на тётю, от неё был рикошет.",
        ),
        MidnightQuestion(
          "Who’s guarding the door if Mum shouts “Brother, let my kids through to the table!”?",
          ["Uncle by the door", "Cat", "Chair", "Snowman"],
          "He saved three attempts to pass and one request for a napkin.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Гость с подносом спешит к столу. Одна нога всегда касается пола, переходить на бег нельзя. Что напоминает эта гонка?",
          ["Спортивная ходьба", "Сёрфинг", "Бейсбол", "Хоккей"],
          "Новый рекорд установили после фразы «Кто последний, тот моет посуду».",
        ),
        MidnightQuestion(
          "A guest rushes along with a tray. One foot must always touch the ground. No running. Which race?",
          ["Race walking", "Surfing", "Baseball", "Ice hockey"],
          "The main rule is not to accelerate at the carpet turn.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Какое качество тренирует гость, бросая бумажные снежки точно в корзину с другого конца комнаты?",
          ["Меткость", "Гибкость", "Выносливость", "Силу"],
          "Из двадцати попал двадцать. А носки в корзину с полуметра — ни разу.",
        ),
        MidnightQuestion(
          "Which skill are we practising by landing paper snowballs in a bin across the room?",
          ["Accuracy", "Flexibility", "Endurance", "Strength"],
          "The Olympic record was spoiled by a cushion, but the replay counted.",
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
          "Обратно от кассы папу повезли на тех же детях, которых он учил тормозить.",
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
          "На седьмой проверке в холодильнике появилась записка «Я тоже смотрела. Нет».",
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
          "Фраза «А теперь давайте попробуем, как стояло» лишила его должности и двух друзей.",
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
          "Дед, а можно ты следующую песню послушаешь носом потише?",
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
          "Эксперт уже лизнул скотч и установил, что вскрыть без следов не получится.",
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
          "На двадцатом снимке все получились с открытыми глазами. И с одинаковой ненавистью в них.",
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
          "— У меня дома есть еда. — Ничего, подвинешь.",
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
          "За пять минут он успел в душ, погладить рубашку и всё ещё быть через пять минут.",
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
      MidnightPair(
        MidnightQuestion(
          "«Прошу временно прекратить подачу напитков: сосуд уже не выполняет функцию вертикального хранения». Что сказал гость, уронив бокал?",
          ["Я пролил", "Пульт", "Я устал", "Я опоздал"],
          "На вопрос «Куда?» следствие просит не вставать с дивана.",
        ),
        MidnightQuestion(
          "“Please suspend beverage service: the vessel no longer performs vertical storage.” What did the guest say after dropping a glass?",
          ["I spilled it", "A remote", "I’m tired", "I’m late"],
          "The glass got an early holiday break.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Объект извлечён из фантика и уничтожен путём жевания». Что сделал дядя?",
          ["Съел конфету", "Завернул её", "Подарил её", "Уронил её"],
          "Фантик нашли в вазочке. Тело обнаружить не удалось. Дядя требует адвоката и ещё одну.",
        ),
        MidnightQuestion(
          "“Object removed from wrapper and destroyed by chewing.” What did Uncle do?",
          ["Ate the candy", "Gifted it", "Dropped it", "Wrapped it"],
          "The candy entered witness protection.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Прошу отметить, что моя тарелка нуждается в повторном наполнении». Как это переводится за новогодним столом?",
          ["Ещё салата", "Я наелся", "Уберите всё", "Где салфетки"],
          "Бабушка впервые за вечер переспросила. Хотела ещё раз это услышать.",
        ),
        MidnightQuestion(
          "“Please note that my plate requires replenishment.” What does that mean at New Year’s dinner?",
          [
            "More salad",
            "Clear everything",
            "Where are the napkins",
            "I’m full",
          ],
          "The plate filed a formal refill request.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Субъект в красной шапке осуществляет ежегодный доступ к жилому помещению». Кто пришёл?",
          ["Дед Мороз", "Курьер", "Сосед", "Сантехник"],
          "Гражданин вошёл с мешком, вышел без мешка. Прошу впредь впускать его почаще.",
        ),
        MidnightQuestion(
          "“A subject in a red hat is making the annual entry to the home.” Who arrived?",
          ["Santa", "The neighbour", "A plumber", "A courier"],
          "Even the door now has a Santa subscription.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Произвожу громкое одобрение после получения носков». Что делает папа?",
          ["Хлопает", "Спит", "Поёт", "Танцует"],
          "До этого он месяц ходил в одном носке и говорил, что ему ничего не надо.",
        ),
        MidnightQuestion(
          "“I am producing loud approval after receiving socks.” What is Dad doing?",
          ["Clapping", "Singing", "Dancing", "Sleeping"],
          "The socks have received a standing ovation without anyone standing.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Прошу зарегистрировать: праздничная одежда стала недоступна вследствие соуса». Что случилось?",
          [
            "Пятно на рубашке",
            "Порвалась пуговица",
            "Пропал галстук",
            "Стало жарко",
          ],
          "Пятно за столом никто не заметил. А вот как он целиком окунул галстук в стакан — все.",
        ),
        MidnightQuestion(
          "“Please record: festive clothing became unavailable because of sauce.” What happened?",
          [
            "A stain on the shirt",
            "The tie vanished",
            "It got hot",
            "A missing tie",
          ],
          "The sauce has entered the fashion department.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Участник мероприятия сообщает о внезапном обнаружении второго оливье». Что он сделал?",
          [
            "Нашёл запасную миску",
            "Разбил салатник",
            "Спрятал вилку",
            "Принёс торт",
          ],
          "Вторая миска была подписана «На завтра». Пришлось дождаться 00:01.",
        ),
        MidnightQuestion(
          "“A participant reports suddenly discovering a second Olivier salad.” What did he do?",
          [
            "Found a spare bowl",
            "Hid a fork",
            "Brought cake",
            "Broke the bowl",
          ],
          "Archaeology has finally paid off: a second layer of mayonnaise.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Наблюдаю снизу за коленками гостей. Над головой свисает скатерть». Где кот?",
          ["Под столом", "На шкафу", "В ванной", "На балконе"],
          "Сектор два, место шесть. Ребёнок, который не любит мясо. Билет достался по знакомству.",
        ),
        MidnightQuestion(
          "“Observing knees from below. Tablecloth overhead.” Where’s the cat?",
          [
            "Under the table",
            "In the bathroom",
            "On the balcony",
            "On the wardrobe",
          ],
          "The experiment measures how many legs can feed one cat.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Собравшиеся временно лишены способности различать купленную и подаренную коробку». Что произошло?",
          [
            "Все перепутали подарки",
            "Все открыли подарки",
            "Коробки намокли",
            "Пропала лента",
          ],
          "Папе досталась удочка, которую он купил себе сам. Папа удивился лучше всех.",
        ),
        MidnightQuestion(
          "“Those gathered have temporarily lost the ability to distinguish bought and gifted boxes.” What happened?",
          [
            "Everyone mixed up the presents",
            "The boxes got wet",
            "The ribbon vanished",
            "Everyone opened their gifts",
          ],
          "The labels went on holiday before the guests did.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Охлаждаю содержимое кружки направленным выдохом». Что делает бабушка?",
          ["Дует на чай", "Мешает салат", "Считает бокалы", "Ищет очки"],
          "До сих пор так делает с моим молоком. Я однажды обжёгся. В мае. Семь лет назад.",
        ),
        MidnightQuestion(
          "“Cooling the contents of my mug with a directed exhalation.” What’s Grandma doing?",
          [
            "Blowing on tea",
            "Counting glasses",
            "Looking for glasses",
            "Stirring salad",
          ],
          "The tea passed its oral temperature audit.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Осуществляю перенос одного мандарина в карман для дальнейшего изучения». Зачем гость взял фрукт?",
          [
            "Припрятал мандарин",
            "Чистит его",
            "Дарит его",
            "Выбрасывает кожуру",
          ],
          "Проверка карманов выявила ещё три объекта на разных стадиях изучения.",
        ),
        MidnightQuestion(
          "“I am transferring one tangerine to my pocket for further study.” Why did the guest take the fruit?",
          [
            "Stashed a tangerine",
            "Gifts it",
            "Throws away the peel",
            "Peeling it",
          ],
          "The research department has very citrusy pockets.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Веду переговоры с дверью о возможности покинуть праздник». Что делает гость?",
          ["Ищет выход", "Звонит соседу", "Моет руки", "Ищет подарок"],
          "Дверь согласна. Хозяйка требует ещё чаю и письменный отказ от торта.",
        ),
        MidnightQuestion(
          "“I am negotiating with the door about leaving the party.” What is the guest doing?",
          [
            "Looking for the exit",
            "Washing hands",
            "Looking for a gift",
            "Calling a neighbour",
          ],
          "The door won the first round by being the wrong one.",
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
          "На отжиме она уже у двери. Если ещё раз нажать «Пуск», сама развесит бельё во дворе.",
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
          "Теперь главное — вспомнить, у какого угла до этого был скотч, а у какого зубы.",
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
          "— Ещё, ещё… Всё! — В смысле хватит? — В смысле выходи, смотри.",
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
          "В 00:03 тётя Галя прислала ёлку без блёсток. Ей сразу позвонили, всё ли в порядке.",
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
          "Полёт длился секунду. За это время я успел и шпагат, и мостик, и передумать идти в магазин.",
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
          "Берёшь за ледяную серединку, дуешь на края. Очень удобно, если знать секрет.",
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
          "Как же обидно, когда из твоей квартиры чужим голосом кричат твоё «Кого там ещё принесло?».",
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
          "Услышав «начну издалека», дедушка осторожно вернул вилку в рабочее положение.",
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
      MidnightPair(
        MidnightQuestion(
          "«Дззз! Алло, мы с третьего, мы ключ забыли! Би-и-ип, клац». Что озвучиваем?",
          ["Домофон", "Микроволновку", "Телевизор", "Лифт"],
          "— Вы из какой квартиры? — Смотря кто спрашивает. Если опять про шум, то мы курьеры.",
        ),
        MidnightQuestion(
          "“Bzzz! It’s us from upstairs, we forgot the key! Beeeep, click.” What is it?",
          ["Intercom", "Microwave", "TV", "Elevator"],
          "Let the whole third floor in. Hope some of them live here.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Ш-ш-ш… ПОК! Буль-буль-буль… полотенце, быстро!» Что открыли?",
          ["Бутылку игристого", "Форточку", "Коробку конфет", "Зонт"],
          "— Бокалы подставляй! — Я не могу, я двумя руками обои держу!",
        ),
        MidnightQuestion(
          "“Hiss… POP! Glug glug… quick, a towel!” What did we open?",
          [
            "A bottle of bubbly",
            "A window",
            "A box of chocolates",
            "An umbrella",
          ],
          "The ceiling got the first sip.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Шур-шур… хрум… шур-шур… Это последняя, честно!» Чем завален диван?",
          ["Фантиками", "Батарейками", "Тапками", "Бокалами"],
          "Конфет было ровно по три на каждого. Судя по дивану, к нам ещё автобус приезжал.",
        ),
        MidnightQuestion(
          "“Rustle… crunch… rustle… last one, I promise!” What’s all over the sofa?",
          ["Candy wrappers", "Batteries", "Slippers", "Glasses"],
          "Last one in this hand. The other hand has no comment.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Вж-ж-ж! Дзынь-дзынь! Бульк! Выключи, пока сливки на стене!» Что в руке?",
          ["Миксер", "Фен", "Дрель", "Вентилятор"],
          "— До каких пор взбивать? — Пока не увидишь пики. — Вижу. На шторах.",
        ),
        MidnightQuestion(
          "“Whirrr! Clink clink! Splut! Turn it off, there’s cream on the wall!” What am I holding?",
          ["Hand mixer", "Hair dryer", "Drill", "Fan"],
          "The ceiling has reached stiff peaks.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Скрёб-скрёб, дзинь… скрёб… А ещё оливье есть?» Что нашли на дне миски?",
          ["Ложку", "Гитару", "Хлопушку", "Фонарик"],
          "По звуку ложки о стекло бабушка с кухни определяет, сколько ещё варить картошки.",
        ),
        MidnightQuestion(
          "“Scrape scrape, clink… any more potato salad?” What turned up at the bottom of the bowl?",
          ["A spoon", "A guitar", "A party popper", "A flashlight"],
          "Archaeologists report traces of peas.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Шлёп-шлёп… ой! Шлёп… шлёп». В чём ребёнок идёт по паркету, если до пятки ещё полметра?",
          [
            "В папиных тапках",
            "В носках",
            "На коньках",
            "В ластах для пальцев",
          ],
          "Один тапок уже в кухне. Второй ждёт, пока из него выйдет кот.",
        ),
        MidnightQuestion(
          "“Flap flop… oops! Flap flop.” What’s the kid wearing with a foot of spare space at the heel?",
          ["Dad’s slippers", "Socks", "Ice skates", "Finger puppets"],
          "Grew into them on the way.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Кхм-кхм… Дорогие… шур-шур… где очки? Дорогие…» Что держит дедушка?",
          ["Открытку с мелким почерком", "Гантель", "Снежок", "Ложку"],
          "Под конец дед расчувствовался и пожелал всем счастья, здоровья и отпечатано в Твери.",
        ),
        MidnightQuestion(
          "“Ahem… Dear… rustle… where are my glasses? Dear…” What’s Grandpa holding?",
          ["A card with tiny writing", "A dumbbell", "A snowball", "A spoon"],
          "He improvised. Saved us forty minutes.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Тррр-тррр! Тррр-тррр! Бух». Что уползло со стола, пока родня слала поздравления?",
          ["Телефон на вибрации", "Сахарница", "Фоторамка", "Холодец"],
          "Мама написала «Ты там не упал?». Спросите, откуда она всегда знает.",
        ),
        MidnightQuestion(
          "“Bzzz bzzz! Bzzz bzzz! Thud.” What crawled off the table as the family sent greetings?",
          ["A phone on vibrate", "Sugar bowl", "Photo frame", "Jelly"],
          "Its very first steps. Straight into the salad.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Пшшш… буль-буль… ик! Ой, пузырьки в носу!» Что налили?",
          ["Газировку", "Молоко", "Кисель", "Бульон"],
          "Самый страшный момент — когда понимаешь, что сейчас чихнёшь, а рот занят.",
        ),
        MidnightQuestion(
          "“Pssst… glug glug… hic! Bubbles up my nose!” What’s in the glass?",
          ["Soda", "Milk", "Custard", "Broth"],
          "Even the nose got a toast.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Бом… бом… бом…» Ещё девять раз, и все обнимаются. Что слышно?",
          ["Бой курантов", "Стук в дверь", "Отжим белья", "Град"],
          "Обнял всех, кого достал. С табуреткой вышло дольше всего, я зацепился свитером.",
        ),
        MidnightQuestion(
          "“Bong… bong… bong…” Nine more and everybody hugs. What do we hear?",
          ["Midnight chimes", "A knock at the door", "Spin cycle", "Hail"],
          "I hugged a floor lamp on number seven.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Мр-р-р… прыг! Дзинь-дзинь… МЯУ!» Кто проверил, крепко ли висит звезда?",
          ["Кот", "Дедушка", "Папа", "Снеговик"],
          "Я проверял крепление. Звезда прошла проверку. Ёлка — нет.",
        ),
        MidnightQuestion(
          "“Purr… boing! Jingle jingle… MEOW!” Who tested the star’s fastening?",
          ["The cat", "Grandpa", "Dad", "Snowman"],
          "The star is secure. The cat is one branch lower.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Скрип-скрип… хрусть! Плюх! Ха-ха-ха!» Что под ногами, если на спине остался отпечаток сугроба?",
          ["Снег с настом", "Паркет", "Ковёр", "Линолеум"],
          "Решил полежать ещё немножко. Очень хочется увидеть, как они добегут меня спасать.",
        ),
        MidnightQuestion(
          "“Squeak squeak… crack! Flump! Ha ha ha!” What gave way underfoot and left snow down my back?",
          ["Crusty snow", "Wood floor", "Carpet", "Linoleum"],
          "I signed my name with my entire body.",
        ),
      ),
    ],
  ),
  MidnightRound(
    "Кто тут наследил?",
    "Party detectives",
    "Восстанови события ночи по утренним уликам",
    "Piece together last night from the clues",
    [
      MidnightPair(
        MidnightQuestion(
          "Утром 1 января на люстре, в тапках и в цветочном горшке лежат блестящие кружочки, а в коридоре валяется пустая картонная трубка с оторванным шнурком. Кто тут наследил?",
          [
            "Хлопушка с конфетти",
            "Новогодняя открытка",
            "Дырокол соседа",
            "Сломанный веер",
          ],
          "На свадьбе дочери папа достанет пиджак, а оттуда ещё немножко с Новым годом.",
        ),
        MidnightQuestion(
          "On January 1st, shiny circles are on the chandelier, in slippers, and in a flowerpot, while an empty cardboard tube with a pulled string lies in the hall. Who left these tracks?",
          [
            "Confetti popper",
            "Holiday greeting card",
            "Neighbor's hole punch",
            "Broken paper fan",
          ],
          "Five seconds of joy, and you'll be finding those circles until next December!",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На ковре, на диване и даже в ванной нашлись зелёные пластиковые иголки, а в углу комнаты лежит ярлычок с надписью «Ветка В4». Кто оставил улики?",
          [
            "Искусственная ёлка",
            "Новогодний венок",
            "Пластиковый кактус",
            "Коврик из прихожей",
          ],
          "В магазине обещали «как настоящая». Не соврали, в носке уже колется.",
        ),
        MidnightQuestion(
          "Green plastic needles turned up on the rug, the couch, and even in the bathroom, plus a tag reading \"Branch B4\" sits in the corner. Who is the culprit?",
          [
            "Artificial Christmas tree",
            "Holiday door wreath",
            "Plastic desk cactus",
            "Front door mat",
          ],
          "The only tree on earth that comes with assembly instructions and still leaves spare parts.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На полу две полоски муки, между ними тонкий след. К ручкам деревянного цилиндра прилипло тесто. Чем ночью прокатились по кухне?",
          ["Скалкой", "Лыжами", "Роликами", "Самокатом"],
          "Наша бабушка так тонко раскатывает тесто, что через пельмень видно, кто сколько фарша пожалел.",
        ),
        MidnightQuestion(
          "Two flour trails and a thin sheet of dough. A wooden cylinder has dough on both handles. What rolled through the kitchen?",
          ["Rolling pin", "Skis", "Roller skates", "Scooter"],
          "The dumplings were flat but happy.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На зеркале в прихожей следы от салфетки для линз, на тумбочке запасная батарейка, а все стулья сдвинуты в один угол ради «правильного света». Кто тут хозяйничал?",
          [
            "Гость с фотоаппаратом",
            "Мастер по шторам",
            "Любитель селфи",
            "Сосед-электрик",
          ],
          "Плохо получился только он. В зеркале, на корточках, в майке и с открытым ртом.",
        ),
        MidnightQuestion(
          "The hallway mirror has lens-wipe smudges, a spare battery sits on the dresser, and every chair is crammed into one corner for \"better lighting.\" Who was in charge?",
          [
            "Guest with a camera",
            "Curtain installer",
            "Selfie enthusiast",
            "Electrician neighbor",
          ],
          "At least you now own forty nearly identical photos where everyone blinked in turns.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Серебристые чешуйки блестят на подлокотнике дивана, на сиденье стула и на плече у хозяина, хотя никаких украшений в комнате не роняли. Кто оставил этот след?",
          [
            "Свитер с пайетками",
            "Фольга для запекания",
            "Карнавальная маска",
            "Блестящий плед",
          ],
          "По блёсткам мама точно установила, кого обняла тётя Лена. И кто потом вытерся об меня.",
        ),
        MidnightQuestion(
          "Tiny silver scales sparkle on the couch armrest, a dining chair, and the host's shoulder, even though no decorations were dropped. Who left this trail?",
          [
            "Sequin sweater",
            "Kitchen foil roll",
            "Masquerade mask",
            "Glittery throw blanket",
          ],
          "One midnight hug and you're officially sparkling for the rest of the week.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На тумбочке появился лёгкий белый налёт, соседнее зеркало покрылось капельками, а рядом с розеткой стоит пустой кувшин с фильтром. Кто устроил этот туман?",
          [
            "Увлажнитель воздуха",
            "Забытый чайник",
            "Отпариватель штор",
            "Комнатный фонтан",
          ],
          "Мама просила поставить на ночь в детскую. Утром папа вышел из тумана с чужим ребёнком.",
        ),
        MidnightQuestion(
          "A faint white film covers the nightstand, the nearby mirror is beaded with droplets, and an empty filtered pitcher sits by the outlet. Who created this mist?",
          [
            "Air humidifier",
            "Forgotten kettle",
            "Garment steamer",
            "Tabletop fountain",
          ],
          "It worked all night to bring the tropics indoors while everyone was wishing for snow.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "К краю стола прилипли три прозрачных хвостика, ножницы открываются с трудом, а на ковре приклеен уголок глянцевой бумаги. Кто оставил эти улики?",
          [
            "Скотч для подарков",
            "Клей-карандаш",
            "Ценник из магазина",
            "Защитная плёнка",
          ],
          "Пока искал край, нащупал у себя на затылке кусочек, который потерял час назад.",
        ),
        MidnightQuestion(
          "Three clear sticky strips dangle off the table edge, the scissors barely open, and a corner of glossy paper is glued to the rug. Who is to blame?",
          [
            "Gift wrapping tape",
            "School glue stick",
            "Store price tag",
            "Screen protector",
          ],
          "December's sneakiest villain: the loose end vanishes the exact second you look away.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Под диваном нашлись два кубика, красная фишка, карточка с надписью «Пропусти ход» и карандаш рядом с исписанным блокнотом. Что тут происходило?",
          [
            "Настольная игра",
            "Новогодняя лотерея",
            "Подсчёт бюджета",
            "Школьная викторина",
          ],
          "— Мы же договорились без обид! — Мы и играем без обид. Валера просто едет домой.",
        ),
        MidnightQuestion(
          "Two dice, a red pawn, a card saying \"Skip a turn,\" and a pencil next to a scribbled notepad were found under the sofa. What happened here?",
          [
            "Board game",
            "Holiday raffle",
            "Budget planning",
            "Trivia notebook",
          ],
          "Judging by how far the dice flew, someone did not take losing very calmly.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На журнальном столике лежат запасные пальчиковые батарейки, на экране телевизора застыл список треков, а диванные подушки сложены в сцену. Кто тут выступал?",
          [
            "Караоке-микрофон",
            "Пульт от телевизора",
            "Умная колонка",
            "Детский синтезатор",
          ],
          "На записи отчётливо слышен второй голос. На слове «навсегда» сосед очень тихо спросил «Правда?»",
        ),
        MidnightQuestion(
          "Spare AA batteries sit on the coffee table, a track list is frozen on the TV screen, and the sofa cushions are stacked like a stage. What was the star here?",
          [
            "Karaoke microphone",
            "TV remote control",
            "Smart speaker",
            "Toy keyboard",
          ],
          "The neighbors didn't complain only because they started singing along by 1 a.m.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На дверной ручке синие отпечатки, на полотенце в ванной зелёная полоса, а возле зеркала лежит мокрая кисточка и блестящий карандаш. Кто тут рисовал?",
          [
            "Набор аквагрима",
            "Коробка фломастеров",
            "Косметичка подруги",
            "Краски для окон",
          ],
          "Ребёнку нарисовали усы, он пошёл спать. Утром усы были и у папы. На спине.",
        ),
        MidnightQuestion(
          "Blue smudges mark the doorknob, a green streak crosses the bath towel, and a wet brush with a glitter pencil sits by the mirror. What caused this?",
          [
            "Face paint kit",
            "Box of markers",
            "Friend's makeup bag",
            "Window paint set",
          ],
          "Someone really wanted to be a snowflake and accidentally decorated half the apartment.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "В прихожей ровно стоят две нарядные пары на каблуке, рядом лежат два отклеившихся пластыря, а в гостиную ведут следы от тёплых носков. Кто сдался первым?",
          [
            "Новые нарядные туфли",
            "Зимние сапоги",
            "Домашние угги",
            "Спортивные кроссовки",
          ],
          "В магазин в них шла как королева. Из гостей папа нёс на руках. Тоже, в общем, как королеву.",
        ),
        MidnightQuestion(
          "Two fancy heeled shoes sit neatly in the entry beside two peeled-off bandages, while warm sock prints lead into the living room. What lost the battle?",
          [
            "Brand-new party shoes",
            "Heavy winter boots",
            "Fuzzy house boots",
            "Running sneakers",
          ],
          "Fashion held strong until midnight, and then common sense won by a landslide.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На шторах остались маленькие пластиковые крючки, на ковре обрывок прозрачной проволоки, а на полке лежит коробочка с кнопкой на восемь режимов. Кто тут мигал?",
          [
            "Гирлянда на батарейках",
            "Ночник-проектор",
            "Умная лампочка",
            "Светящийся ободок",
          ],
          "Кнопка «Выкл» у неё восьмая. Промахнулся — ещё семь раз дискотека.",
        ),
        MidnightQuestion(
          "Tiny plastic hooks cling to the curtains, a bit of clear wire lies on the rug, and a little box with an eight-mode button sits on the shelf. Who was glowing?",
          [
            "Battery fairy lights",
            "Star projector",
            "Smart light bulb",
            "Light-up headband",
          ],
          "Eight blinking modes, yet everyone still argued over which one was the least annoying.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На пледе осталась глубокая вмятина, на столике лежат снятые очки и телефон на зарядке, а рядом на полу аккуратно сложены носки. Кто тут пережидал шум?",
          [
            "Уснувший на диване гость",
            "Уставший хозяин",
            "Дежурный по музыке",
            "Опоздавший сосед",
          ],
          "— Чей это муж? — Подождите, сейчас захрапит, узнаю.",
        ),
        MidnightQuestion(
          "A deep dent marks the throw blanket, glasses and a charging phone rest on the side table, and a pair of socks is folded neatly on the floor. Who hid here?",
          [
            "Guest who napped on the couch",
            "Exhausted host",
            "Party DJ",
            "Late-arriving neighbor",
          ],
          "They promised to \"just rest their eyes for five minutes\" and woke up in a brand-new year.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "От входной двери до спальни тянется тонкая дорожка из фиолетовых ниточек, а за ручку шкафа зацепилась пустая бирка «С Новым годом!». Кто тут прошёл?",
          [
            "Подарочный пакет с мишурой",
            "Праздничный шарф",
            "Карнавальный парик",
            "Упакованный букет",
          ],
          "Бежать с подарком было бессмысленно. След вёл под кровать и ещё немножко в тапок.",
        ),
        MidnightQuestion(
          "A thin trail of purple strands leads from the front door to the bedroom, and a blank \"Happy New Year!\" tag hangs from the closet handle. Who passed by?",
          [
            "Gift bag with tinsel",
            "Festive wool scarf",
            "Costume wig",
            "Wrapped bouquet",
          ],
          "The gifts were handed out hours ago, yet the evidence still points straight to the bedroom stash.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Под потолком в углу висит длинная белая ленточка, её хвостик запутался в люстре, а на верхушке шкафа лежит сдувшийся блестящий круг. Кто тут летал?",
          [
            "Воздушный шарик с гелием",
            "Бумажный фонарик",
            "Лента от подарка",
            "Декоративный флажок",
          ],
          "На потолке он прожил три дня. Я уже начал думать, как туда поставить миску.",
        ),
        MidnightQuestion(
          "A long white ribbon dangles near the ceiling, its tail tangled in the chandelier, while a deflated shiny circle rests atop the wardrobe. Who was flying?",
          ["Helium balloon", "Paper lantern", "Gift ribbon", "Paper bunting"],
          "Gravity finally won by morning, though it put up a heroic fight.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На ковре лежат три крошечных винтика, пустой блистер от батареек ААА и сложенная инструкция на десяти языках с картинкой «не выбрасывать». Что тут чинили?",
          [
            "Сборка детской игрушки",
            "Замена пульта",
            "Починка часов",
            "Настройка колонки",
          ],
          "На коробке написано «от трёх лет». Взрослые пока справились за два с половиной часа.",
        ),
        MidnightQuestion(
          "Three tiny screws, an empty AAA battery pack, and a ten-language manual with a \"do not discard\" icon lie on the rug. What was happening here?",
          [
            "Assembling a kids' toy",
            "Fixing a TV remote",
            "Repairing a clock",
            "Setting up a speaker",
          ],
          "Putting that gift together turned out to be harder than solving an actual mystery.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "В прихожей две небольшие лужицы на коврике, на батарее сохнут мокрые варежки, а на зеркале прилипла одна-единственная хвойная иголка с улицы. Кто забегал с мороза?",
          [
            "Прогулка со снежками",
            "Чистка машины",
            "Поход за ёлкой",
            "Вынос мусора",
          ],
          "— Вы же обещали не целиться в лицо! — А ты чего обернулся, когда мы крикнули «берегись»?",
        ),
        MidnightQuestion(
          "Two small puddles sit on the doormat, wet mittens are drying on the radiator, and a single outdoor pine needle is stuck to the mirror. What just happened?",
          [
            "Quick snowball fight",
            "Brushing off the car",
            "Tree-shopping trip",
            "Taking out the trash",
          ],
          "They stepped out \"just for a minute of fresh air\" and brought back half a snowbank.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На полу под гвоздиком лежит скомканный декабрьский лист, рядом новая скрепка, а на стене остался чуть более светлый прямоугольник обоев. Кто ушёл на пенсию?",
          [
            "Старый настенный календарь",
            "Праздничный плакат",
            "Список дел на год",
            "Рамка с фото",
          ],
          "На обороте декабря обнаружилось «Купить календарь». Почерк прошлогодний.",
        ),
        MidnightQuestion(
          "A crumpled December page lies under a wall nail next to a fresh clip, while a slightly brighter rectangle of wallpaper shows above. Who just retired?",
          [
            "Old wall calendar",
            "Holiday poster",
            "Yearly to-do list",
            "Framed photo",
          ],
          "The only thing in the house that faithfully finished a full twelve-month shift.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На тумбочке перевёрнутый экраном вниз телефон, поверх него сдвинутая подушка, а в истории уведомлений пять отложенных сигналов подряд. Кто тут воевал утром?",
          [
            "Утренний будильник 1 января",
            "Ночной таймер",
            "Напоминание о звонке",
            "Рабочий чат",
          ],
          "Поставил на семь, чтобы не проспать поезд. В семь вспомнил, что никуда не еду. Какое счастье.",
        ),
        MidnightQuestion(
          "A phone lies face-down on the nightstand under a shifted pillow, with five snoozed alerts in a row on the screen. Who lost this morning's battle?",
          [
            "January 1st morning alarm",
            "Midnight countdown timer",
            "Call reminder",
            "Work group chat",
          ],
          "The world's greatest optimist is whoever forgot to turn off their alarm on December 31st.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "У входа не хватает одной пары войлочных тапок, зато левый найден у холодильника, а правый — под ёлкой, носком к выходу. Кто тут разминулся?",
          [
            "Гостевые тапочки",
            "Домашние носки",
            "Зимние стельки",
            "Спортивные шлёпанцы",
          ],
          "В одних ушёл курьер. Очень спешил. Теперь в прихожей стоят чьи-то берцы сорок шестого.",
        ),
        MidnightQuestion(
          "One pair of felt slippers is missing from the door, yet the left one turned up by the fridge and the right one under the tree pointing out. Who got split up?",
          [
            "Guest slippers",
            "Cozy house socks",
            "Winter insoles",
            "Pool slides",
          ],
          "Judging by the route, their owner tried to reach the gifts and the snacks at the same time.",
        ),
      ),
    ],
  ),
  MidnightRound(
    "География с дивана",
    "Postcards from the sofa",
    "Узнай город по открытке из отпуска",
    "Name the city from a holiday postcard",
    [
      MidnightPair(
        MidnightQuestion(
          "Обещал встретить полночь на Красной площади. Пока стою на красном. Где я?",
          ["Москва", "Пекин", "Нью-Йорк", "Лондон"],
          "— Мам, я на Красной площади! — Вижу. Застегнись.",
        ),
        MidnightQuestion(
          "I promised to meet you in Red Square. Still at a red light. Where am I?",
          ["Moscow", "Beijing", "New York", "London"],
          "At least the radio wished me a happy New Year three times.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Купил под ёлку маленькую Эйфелеву башню. Из окна вижу большую. Откуда пишу?",
          ["Париж", "Стамбул", "Пекин", "Венеция"],
          "— Привези мне что-нибудь из Парижа. — Тебе какую башню, чтоб на ключи или чтоб открывала?",
        ),
        MidnightQuestion(
          "Got a tiny Eiffel Tower for the tree. I see the big one out the window. Where am I?",
          ["Paris", "Istanbul", "Beijing", "Venice"],
          "The big one exceeded my carry-on allowance.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Тут вместо курантов слушаю Биг-Бен у Темзы. Куда я улетел?",
          ["Лондон", "Рио-де-Жанейро", "Стамбул", "Барселона"],
          "Биг-Бен пробил двенадцать. В семейном чате из Москвы спросили, где меня три часа носило.",
        ),
        MidnightQuestion(
          "Listening to Big Ben by the Thames at midnight. Where did I fly to?",
          ["London", "Rio de Janeiro", "Istanbul", "Barcelona"],
          "Fine alarm clock. Audible across a river.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Закинул монетку в фонтан Треви. Теперь хочу вернуться за ней. Где искать?",
          ["Рим", "Сан-Франциско", "Пекин", "Барселона"],
          "Бросил монетку, чтобы вернуться. Вернулся через минуту. Кошелёк положил на бортик.",
        ),
        MidnightQuestion(
          "Tossed a coin in the Trevi Fountain. Now I want it back. Which city?",
          ["Rome", "San Francisco", "Beijing", "Barcelona"],
          "That was my entire gelato budget.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На Таймс-сквер все ждут, пока опустится шар. В каком городе встречаем Новый год?",
          ["Нью-Йорк", "Лондон", "Барселона", "Москва"],
          "У них ради этого целую площадь перекрывают. А я с ёлки сразу три скинул — и в коридор.",
        ),
        MidnightQuestion(
          "Everyone in Times Square is waiting for the ball to drop. Which city?",
          ["New York", "London", "Barcelona", "Moscow"],
          "Our cat can drop a bauble in a second.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На фото из Австралии фейерверк над оперным театром с белыми парусами. Где я?",
          ["Сидней", "Париж", "Рио-де-Жанейро", "Афины"],
          "— В Сиднее уже Новый год! — Тихо, не рассказывай, чем кончится.",
        ),
        MidnightQuestion(
          "My Australian fireworks photo shows an opera house with white sails. Where am I?",
          ["Sydney", "Paris", "Rio de Janeiro", "Athens"],
          "Looking for tickets, I nearly boarded a ferry.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На Неве ветер унёс мою шапку к Эрмитажу. В какой город слать новую?",
          ["Санкт-Петербург", "Дубай", "Рио-де-Жанейро", "Пекин"],
          "Шапку прошу слать сразу в Москву. Судя по ветру, я скоро тоже там буду.",
        ),
        MidnightQuestion(
          "The wind off the Neva blew my hat towards the Hermitage. Where should you send a new one?",
          ["St Petersburg", "Dubai", "Rio de Janeiro", "Beijing"],
          "The old one is on display.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Вместо такси взял гондолу, вместо пробки попал в затор на Гранд-канале. Где я?",
          ["Венеция", "Пиза", "Афины", "Пекин"],
          "— У вас тут по каналу что идёт? — Сосед на работу.",
        ),
        MidnightQuestion(
          "Took a gondola instead of a cab. Now stuck in traffic on the Grand Canal. Where am I?",
          ["Venice", "Pisa", "Athens", "Beijing"],
          "Asked for door-to-door service. Got dock-to-dock.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "За спиной храм Святого Семейства, впереди парк Гуэль. Где гуляю перед ужином?",
          ["Барселона", "Дубай", "Санкт-Петербург", "Париж"],
          "В Барселоне просил комнату с видом на собор. Видно отлично, особенно со стремянки хозяина.",
        ),
        MidnightQuestion(
          "The Sagrada Família behind me, Park Güell ahead. Where am I walking before dinner?",
          ["Barcelona", "Dubai", "St Petersburg", "Paris"],
          "My step counter has already met its annual goal.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Жду салют у Бурдж-Халифы. Чтобы снять верхушку, лёг на спину. Где я?",
          ["Дубай", "Сан-Франциско", "Прага", "Пиза"],
          "В кадр влезла вся башня и два моих подбородка. Оставил фото, где видно только вход.",
        ),
        MidnightQuestion(
          "Waiting for fireworks by the Burj Khalifa. Had to lie down to fit the top in my photo. Where am I?",
          ["Dubai", "San Francisco", "Prague", "Pisa"],
          "Got the tower. Lost the relatives.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "В полночь на Копакабане песок в сандалиях и салют над океаном. Что за город?",
          ["Рио-де-Жанейро", "Рим", "Лас-Вегас", "Венеция"],
          "Прислал маме фото с Копакабаны. Ответила «С песка встань, хоть газету подстели».",
        ),
        MidnightQuestion(
          "Sand in my sandals at midnight on Copacabana Beach. Fireworks over the ocean. Which city?",
          ["Rio de Janeiro", "Rome", "Las Vegas", "Venice"],
          "Local snowballs are pretty gritty.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Ужинал на европейском берегу Босфора, за десертом плыву на азиатский. В каком я городе?",
          ["Стамбул", "Санкт-Петербург", "Нью-Йорк", "Сан-Франциско"],
          "Переплыл на другой континент за пахлавой. А дома мне лень встать за ложкой.",
        ),
        MidnightQuestion(
          "Dinner on the European bank of the Bosphorus, dessert on the Asian side. Which city?",
          ["Istanbul", "St Petersburg", "New York", "San Francisco"],
          "Intercontinental baklava delivery.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На селфи за салатницей торчит Парфенон на Акрополе. Где накрыли стол?",
          ["Афины", "Нью-Йорк", "Париж", "Венеция"],
          "— Как вам вид на Парфенон? — Отлично. С нашего балкона как раз видно, где мы оставили машину.",
        ),
        MidnightQuestion(
          "A selfie with the Parthenon on the Acropolis peeking over my salad bowl. Which city?",
          ["Athens", "New York", "Paris", "Venice"],
          "The columns and I have both seen better days.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На каждом втором снимке я ладонью подпираю знаменитую падающую башню Италии. Где я?",
          ["Пиза", "Рим", "Берлин", "Афины"],
          "Три часа подпирал башню. Фотограф наконец сказал, что меня надо было чуть правее.",
        ),
        MidnightQuestion(
          "In half my photos I’m holding up Italy’s famous leaning tower. Which city?",
          ["Pisa", "Rome", "Berlin", "Athens"],
          "Stepped away for a minute. Still standing.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На Стрипе в Неваде вижу и пирамиду, и копию Эйфелевой башни. Где отмечаем?",
          ["Лас-Вегас", "Лондон", "Барселона", "Рио-де-Жанейро"],
          "В Вегасе за вечер увидел Париж, Египет и куда делась тринадцатая зарплата.",
        ),
        MidnightQuestion(
          "On the Strip in Nevada I can see a pyramid and a replica Eiffel Tower. Where are we?",
          ["Las Vegas", "London", "Barcelona", "Rio de Janeiro"],
          "Halfway round the world before dinner.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Мост Золотые Ворота вынырнул из тумана ровно на одно фото. Какой город в Калифорнии?",
          ["Сан-Франциско", "Афины", "Пиза", "Барселона"],
          "На фото мост в тумане. Раз в год меняю подпись на «Лондон» и выкладываю ещё раз.",
        ),
        MidnightQuestion(
          "The Golden Gate Bridge came out of the fog for one photo. Which California city?",
          ["San Francisco", "Athens", "Pisa", "Barcelona"],
          "The photographer blinked.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Назначили встречу у Бранденбургских ворот. В каком городе Германии искать друзей?",
          ["Берлин", "Рио-де-Жанейро", "Барселона", "Сидней"],
          "— Я у ворот, в чёрной куртке, машу рукой! — Отлично. Вас осталось человек сорок.",
        ),
        MidnightQuestion(
          "Meeting friends at the Brandenburg Gate. Which German city?",
          ["Berlin", "Rio de Janeiro", "Barcelona", "Sydney"],
          "Found the gate. My friends are still looking for me.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Из столицы Армении шлю открытку с Каскадом и видом на Арарат. Откуда она?",
          ["Ереван", "Сидней", "Париж", "Пиза"],
          "По дороге наверх я успел трижды познакомиться с одним дедушкой. Он спускался за забытыми вещами.",
        ),
        MidnightQuestion(
          "A card from Armenia’s capital with the Cascade and Mount Ararat. Which city?",
          ["Yerevan", "Sydney", "Paris", "Pisa"],
          "Climbed the stairs. Earned seconds.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Ищу друзей на Карловом мосту через Влтаву. Куда я приехал?",
          ["Прага", "Дубай", "Афины", "Берлин"],
          "«Встань у статуи и жди». На третий час мне начали кидать мелочь.",
        ),
        MidnightQuestion(
          "Looking for my friends on Charles Bridge over the Vltava. Where am I?",
          ["Prague", "Dubai", "Athens", "Berlin"],
          "They said to wait by the statue. Very funny.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Потерял варежку у Запретного города в столице Китая. Где расклеивать объявления?",
          ["Пекин", "Нью-Йорк", "Сан-Франциско", "Стамбул"],
          "— Мам, я варежку в Пекине забыл. — Ну так вернись. Мы с отцом пока постоим.",
        ),
        MidnightQuestion(
          "Lost a mitten by the Forbidden City in China’s capital. Where should I put up posters?",
          ["Beijing", "New York", "San Francisco", "Istanbul"],
          "The other mitten’s identity is classified.",
        ),
      ),
    ],
  ),
  MidnightRound(
    "Язык без костей",
    "Party idioms",
    "Вспомни выражение, которое подходит к ситуации",
    "Find the missing part of a familiar phrase",
    [
      MidnightPair(
        MidnightQuestion(
          "Костя обещал никому не рассказывать, где спрятаны подарки. Через пять минут об этом знал даже лифтёр. Что у Кости без костей?",
          ["Язык", "Нос", "Хвост", "Ухо"],
          "Костя никому и не рассказал. Он просто спросил у всех, кто ещё знает про шкаф.",
        ),
        MidnightQuestion(
          "Ben promised to keep the gifts a secret. Now even the lift attendant knows. What did Ben spill?",
          ["The beans", "The tea tray", "The kettle", "The coffee"],
          "The news travelled up eleven floors in seconds.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Все чистили овощи, а Юра наблюдал с дивана, сложив кое-что. Что именно?",
          ["Руки", "Полномочия", "Салфетки", "Пазл"],
          "Юра устал первым. Ему с дивана было видно, что все режут неправильно.",
        ),
        MidnightQuestion(
          "Everyone peeled vegetables. Joe sat on the sofa without lifting a single what?",
          ["Finger", "Eyebrow", "Fork", "Cushion"],
          "To be fair, he did lift the entire lid off the dessert.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Маша пришла в платье с пайетками, а на ёлке всего два шарика. Кого Маша заткнула за пояс?",
          ["Ёлку", "Собственный шарф", "Рукав пальто", "Сумочку"],
          "Машу попросили постоять у окна. Минут через пять к ней из комнаты принесли подарки и положили под ноги.",
        ),
        MidnightQuestion(
          "Mia came in sequins. The tree had two baubles. What did Mia steal from the tree?",
          ["The show", "Its roots", "The carpet", "A pension"],
          "They’ve asked Mia to stand in the corner and sparkle.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Пока гости пели, я делал вид, что знаю слова. Чем я водил в такт, как настоящая рыба?",
          ["Губами", "Бровями", "Плечами", "Ушами"],
          "Сложнее всего было, когда музыка закончилась, а я ещё допевал.",
        ),
        MidnightQuestion(
          "I pretended to know the words. Which part of my face was doing all the syncing?",
          ["Lips", "Eyebrows", "Ears", "Nose"],
          "The only singer nobody asked to pipe down.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Вместо «С Новым годом!» Игорь сказал начальнику «Целую, мам». Сквозь что он хотел провалиться?",
          [
            "Сквозь землю",
            "Сквозь расписание",
            "Сквозь пробки",
            "Сквозь январь",
          ],
          "Начальник ответил «И я тебя, сынок». Теперь весь отдел ждёт, кому достанется фирма.",
        ),
        MidnightQuestion(
          "Ian ended a call with his boss with “Love you, Mum.” What did he want the ground to do?",
          ["Swallow him up", "Give him a lift", "Turn to ice", "Call his mum"],
          "His boss still told him to wear a hat.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Я собирался поиграть один раунд и вдруг услышал утреннюю сводку погоды. Что пролетело незаметно?",
          ["Время", "Такси", "Пальто", "Терпение соседей"],
          "Утренний ведущий сказал «Для тех, кто только к нам присоединился». Даже обидно стало.",
        ),
        MidnightQuestion(
          "I sat down for one round and heard the morning weather report. What flew by?",
          ["Time", "My coat", "A taxi", "The neighbours’ patience"],
          "Tomorrow’s forecast was already today’s.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "В коробке с ёлочными игрушками всё перепутано. На какой части тела, по известному выражению, там стоит всё содержимое?",
          ["На ушах", "На локтях", "На пятках", "На коленках"],
          "Особенно интересно, как за год перепутались два шарика, которые лежали в разных коробках.",
        ),
        MidnightQuestion(
          "The decorations box is chaos. Everything in it is upside… what?",
          ["Down", "Out", "Over", "In"],
          "Only the storage instructions are sitting neatly.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Громче всех в караоке пел Федя. Кто, по мнению соседей, в детстве наступил Феде на ухо?",
          ["Медведь", "Почтальон", "Конферансье", "Снегурочка"],
          "Медведь пришёл лично извиниться. Позвонил в дверь и попал в ноту. В отличие от Феди.",
        ),
        MidnightQuestion(
          "Fred hit every note except the right one. He can’t carry a tune in a… what?",
          ["Bucket", "Pocket", "Sleigh", "Backpack"],
          "The neighbours have offered to buy a bigger bucket.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Вера уговорила всех выйти на улицу в три ночи и слепить снежную крепость. На что она оказалась лёгкой?",
          ["На подъём", "На сдачу", "На весах", "На поворотах"],
          "Вера так же легко уговорила всех идти домой, когда сказала, что сейчас начнём строить второй этаж.",
        ),
        MidnightQuestion(
          "Vera got everyone building a snow fort at 3 am. She was game for… what?",
          ["Anything", "Nothing", "Bedtime", "Silence"],
          "Only the wet coats resisted going home.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "После шестой попытки сделать общее фото все наконец смотрят в камеру. Кто-то из гостей снова строит… что?",
          ["Рожи", "Планы на лето", "Дачу", "Снежную стену"],
          "Семья проголосовала за пятый снимок. Там он только издалека похож на себя.",
        ),
        MidnightQuestion(
          "Everyone finally looked at the camera. One guest was still pulling… what?",
          ["Faces", "Strings", "Sledges", "Rank"],
          "Perfectly serious in his passport photo, though.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Тётя Лида рассказала за столом такую историю, что мы все под него сползли. От чего мы покатывались?",
          ["От смеха", "От ветра", "От холода", "От голода"],
          "Под столом тётя Лида договорила то, что при детях пришлось пропустить.",
        ),
        MidnightQuestion(
          "Auntie told a story so funny we were rolling in the… what?",
          ["Aisles", "Flour", "Snowdrifts", "Blankets"],
          "We also found a missing sock down there.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Андрей заметил большую коробку со своим именем. Что у него разгорелось, хотя спичек рядом не было?",
          ["Любопытство", "Насморк", "Освещение", "Расписание"],
          "Андрей приложил ухо к коробке. Изнутри спросили, долго ли ещё до полуночи.",
        ),
        MidnightQuestion(
          "Andrew spotted a big box with his name on it. What got the better of him?",
          ["Curiosity", "The wrapping paper", "The doorbell", "His slippers"],
          "He brought a ruler to measure the suspense.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Гости бросились разглядывать стол с двадцатью десертами. Что у всех разбежалось, хотя ноги остались на месте?",
          ["Глаза", "Локти", "Плечи", "Щёки"],
          "Левый уже у эклеров, правый у торта. Руки решили никого не обижать.",
        ),
        MidnightQuestion(
          "Twenty desserts arrived. Everyone’s eyes were bigger than their… what?",
          ["Stomachs", "Shoes", "Plates", "Hats"],
          "Luckily a round plate has room on every side.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Дедушка заснул за минуту до полуночи. Куда он отправился по выражению «отправиться в объятия…»?",
          ["Морфея", "Дирижёра", "Курьера", "Соседа"],
          "Морфей, забери его с кресла целиком. Переложишь — проснётся.",
        ),
        MidnightQuestion(
          "Grandad fell asleep just before midnight. Which land did he drift off to?",
          ["The land of Nod", "Wonderland", "Lapland", "The North Pole"],
          "It was the only flight that left on time.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Когда ведущий объявил танцевальный конкурс, самые застенчивые гости тут же прикинулись частью интерьера. С чем они слились?",
          [
            "С обстановкой",
            "С прогнозом погоды",
            "С доставкой",
            "С графиком уборки",
          ],
          "Одного раскрыли, когда попросили торшер подвинуться и он подвинулся.",
        ),
        MidnightQuestion(
          "When the dancing started, the shy guests tried to blend into the… what?",
          ["Background", "Punch bowl", "Weather forecast", "Group chat"],
          "Someone left a remote on one of them.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Петя обещал уйти ровно в час. Уже полпятого, а он всё рассказывает, как уходил в прошлом году. Что он тянет за хвост?",
          ["Кота", "Дракона", "Павлина", "Белку"],
          "Петя, я уже два раза сходил в лоток, перекусил и вернулся. Ты всё ещё завязываешь первый ботинок.",
        ),
        MidnightQuestion(
          "Pete has been saying goodbye for three hours. He’s really dragging his…",
          ["Feet", "Ears", "Elbows", "Eyebrows"],
          "His coat has already gone home.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Вася сам предложил всем спеть по очереди. Ему первому дали микрофон. Во что он сам себя загнал?",
          ["В угол", "В автобус", "В подъезд", "В сугроб"],
          "— А можно я без музыки? — Василий, давай уж тогда и без слов.",
        ),
        MidnightQuestion(
          "Vince suggested everyone sing a solo. He got the mic first. He’d painted himself into a… what?",
          ["Corner", "Portrait", "Window", "Sleigh"],
          "At least the echo agreed to sing backup.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Музыка выключена, ведущий уже в пижаме. Гости пропустили намёк мимо чего?",
          ["Ушей", "Коленей", "Пяток", "Локтей"],
          "Один только понял намёк. Съездил домой за своей пижамой.",
        ),
        MidnightQuestion(
          "The host is in pyjamas. The hint went in one ear and out the…",
          ["Other", "Under the table", "Into a hat", "Down the chimney"],
          "Everyone thought it was a costume contest.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Младший брат уже неделю знает, что в коробке, но не выдаёт секрет. За чем он держит язык?",
          ["За зубами", "За воротником", "За спиной", "За пазухой"],
          "Правда, из-за выпавшего переднего зуба пару раз чуть не проскочило «велосипед».",
        ),
        MidnightQuestion(
          "My brother knows what’s in the box but won’t say. His lips are… what?",
          ["Sealed", "Gift-wrapped", "Frozen", "Numbered"],
          "He reinforced the seal with gingerbread.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "До полуночи десять минут. Все одновременно ищут бокалы, бенгальские огни и хорошее освещение. Что у всех идёт кругом?",
          ["Голова", "Воротник", "Чемодан", "Январь"],
          "А я просто сел у дверей. Через меня за минуту три раза перешагнули с одним и тем же штопором.",
        ),
        MidnightQuestion(
          "Ten minutes to midnight. Everyone’s looking for glasses and sparklers. What’s spinning?",
          ["Our heads", "Our collars", "Our luggage", "January"],
          "The snack tray has already done three laps.",
        ),
      ),
    ],
  ),
  MidnightRound(
    "Кто на смене?",
    "Who’s on duty?",
    "Угадай профессию по одной реплике",
    "Guess the job from a single line",
    [
      MidnightPair(
        MidnightQuestion(
          "«Уберите столики, пристегнитесь. За бортом минус пятьдесят, справа по курсу сани». Кто у микрофона?",
          ["Пилот", "Метеоролог", "Пожарный", "Стоматолог"],
          "Просьба не махать дедушке из иллюминатора. Он уже второй круг делает, думает, что вы его вызываете.",
        ),
        MidnightQuestion(
          "“Tray tables up, seat belts on. Sleigh approaching on the right.” Who’s speaking?",
          ["Pilot", "Weather forecaster", "Firefighter", "Dentist"],
          "First time giving way to a deer at cruising altitude.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Виски покороче? Чёлку оставляем? Мишуру вычесать или заплести?» Кто это?",
          ["Парикмахер", "Таксист", "Метеоролог", "Фотограф"],
          "— Сзади покажете? — Конечно. Только вы сначала пообещайте, что без слёз.",
        ),
        MidnightQuestion(
          "“Short sides? Keep the bangs? Comb the tinsel out or braid it in?” Who’s asking?",
          ["Hairdresser", "Taxi driver", "Weather forecaster", "Photographer"],
          "Asked for an inch off. Lost all my tinsel.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Откройте рот. Шире. Давайте посмотрим, куда делась пломба после ирисок». Кто это?",
          ["Стоматолог", "Библиотекарь", "Таксист", "Электрик"],
          "— Где болит? — Вот тут. — Это мой палец. — А вы уберите, я покажу.",
        ),
        MidnightQuestion(
          "“Open wide. Let’s see where that filling went after the toffee.” Who’s looking?",
          ["Dentist", "Librarian", "Taxi driver", "Electrician"],
          "The filling was in the wrapper.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Пациент мурчит, вес шесть кило. Кто записал его на приём как снежного барса?» Кто ведёт приём?",
          ["Ветеринар", "Бариста", "Метеоролог", "Электрик"],
          "В карточке написали «домашний». Доктор попросил дописать, что у себя дома.",
        ),
        MidnightQuestion(
          "“Patient purrs, weighs six kilos. Who booked him in as a snow leopard?” Who’s examining him?",
          ["Vet", "Barista", "Weather forecaster", "Electrician"],
          "His owner hoped to skip the line.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Машина красная, лестница до девятого этажа. Кто заказывал спасение кота с ёлки?» Кто приехал?",
          ["Пожарный", "Стоматолог", "Электрик", "Пилот"],
          "На вопрос «Как он туда залез?» пришлось показать ещё раз. Ждём вторую машину.",
        ),
        MidnightQuestion(
          "“Red truck, nine-storey ladder. Who called about a cat up a tree?” Who arrived?",
          ["Firefighter", "Dentist", "Electrician", "Pilot"],
          "It’s a tabletop tree. The cat likes attention.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«В сумке сто открыток, на каждой марка. Только у вас вместо ящика сугроб». Кто пришёл?",
          ["Почтальон", "Парикмахер", "Библиотекарь", "Кассир"],
          "В новогоднюю ночь даже сугроб в состоянии получить посылку, а мне без паспорта нельзя.",
        ),
        MidnightQuestion(
          "“A hundred stamped cards in my bag. Your mailbox is a snowdrift.” Who’s here?",
          ["Mail carrier", "Hairdresser", "Librarian", "Cashier"],
          "The snowdrift signed for the whole building.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«На горячее отдаём утку! Две порции на пятый стол, шефа с кухни не дёргать!» Чья смена?",
          ["Повар", "Сантехник", "Библиотекарь", "Метеоролог"],
          "Пятый стол просил передать, что утка им понравилась. Особенно как она уходила от погони.",
        ),
        MidnightQuestion(
          "“Duck’s up! Two portions for table five. Stay out of my kitchen!” Who’s working?",
          ["Chef", "Plumber", "Librarian", "Weather forecaster"],
          "Table five wants the recipe too.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Смотрите в объектив. Выдержка длинная, кто моргнёт, тот призрак!» Кто командует?",
          ["Фотограф", "Флорист", "Кассир", "Метеоролог"],
          "— Сделайте лицо попроще. — Это и есть попроще. — Тогда давайте всех издалека.",
        ),
        MidnightQuestion(
          "“Look into the lens. Long exposure. Blink and you’re a ghost!” Who’s directing us?",
          ["Photographer", "Florist", "Cashier", "Weather forecaster"],
          "The cat is in four places at once.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Это кто подключил триста метров гирлянды к одной розетке? Где щиток?» Кого вызвали?",
          ["Электрик", "Сантехник", "Повар", "Парикмахер"],
          "Когда он выключил рубильник, в соседнем доме закричали «Верните нам оленя!».",
        ),
        MidnightQuestion(
          "“Who plugged a thousand feet of fairy lights into one outlet? Where’s the fuse box?” Who came over?",
          ["Electrician", "Plumber", "Chef", "Hairdresser"],
          "The next town can see us now.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Кран капает в такт курантам. Где перекрыть воду? У меня новый смеситель». Кто у раковины?",
          ["Сантехник", "Бариста", "Режиссёр", "Флорист"],
          "— Как давно капает? — Сейчас скажу. Когда у нас последний раз был год Дракона?",
        ),
        MidnightQuestion(
          "“The tap drips in time with the chimes. Where’s the water shutoff? I’ve got a new faucet.” Who’s at the sink?",
          ["Plumber", "Barista", "Film director", "Florist"],
          "The sink’s solo recital has been cancelled.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Читательский билет покажите. Сборник сказок продлим до конца каникул». Кто это?",
          ["Библиотекарь", "Ветеринар", "Кондитер", "Фотограф"],
          "— Книжку продлить? — Да, пожалуйста. Ребёнок уснул, а я хочу узнать, чем там всё кончилось.",
        ),
        MidnightQuestion(
          "“Library card, please. We can renew the fairy tales until January.” Who’s speaking?",
          ["Librarian", "Vet", "Pastry chef", "Photographer"],
          "A bookmark saved the cliffhanger.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Ваш заказ, белый седан. Жду у подъезда. В приложении почему-то точка на ёлке». Кто звонит?",
          ["Таксист", "Повар", "Пожарный", "Бариста"],
          "— Я вас не вижу. — Я вам аварийкой мигаю. — У нас тут весь двор аварийкой мигает!",
        ),
        MidnightQuestion(
          "“Your ride is here. White sedan. The pin in the app is on top of a tree.” Who’s calling?",
          ["Taxi driver", "Chef", "Firefighter", "Barista"],
          "Five free minutes to climb down.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Пакет нужен? Карту магазина приложите. У вас тут один горошек без штрихкода». Кто это?",
          ["Кассир", "Пожарный", "Парикмахер", "Фотограф"],
          "— Пакет брать будете? — Нет, спасибо. — А горошек как? — Да я его здесь съем.",
        ),
        MidnightQuestion(
          "“Need a bag? Scan your loyalty card. This single pea has no barcode.” Who’s asking?",
          ["Cashier", "Firefighter", "Hairdresser", "Photographer"],
          "The other peas went through in bulk.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Розы подрежу, еловую ветку добавлю, букет перевяжу лентой». Кто собирает подарок?",
          ["Флорист", "Ветеринар", "Учитель", "Кассир"],
          "— Вам для жены или для мамы? — А разница? — Маме я ценник вдвое меньше напишу.",
        ),
        MidnightQuestion(
          "“I’ll trim the roses, add a fir sprig and tie the bouquet.” Who’s making the gift?",
          ["Florist", "Vet", "Teacher", "Cashier"],
          "A Christmas tree that fits in a vase.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Коржи пропитались. Сейчас выдавлю кремом на торте ваше поздравление. А можно короче?» Кто пишет?",
          ["Кондитер", "Стоматолог", "Электрик", "Библиотекарь"],
          "Вывел кремом «С днём рождения, Констан…» и тихонько спросил, не зовут ли его дома Костя.",
        ),
        MidnightQuestion(
          "“The cake is ready for icing. Could you shorten that message?” Who’s writing?",
          ["Pastry chef", "Dentist", "Electrician", "Librarian"],
          "The top tier ran out after “Dear”.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Двойной эспрессо с собой? На пенке могу нарисовать оленя». Кто за стойкой?",
          ["Бариста", "Кассир", "Флорист", "Электрик"],
          "— Какой красивый олень! А где второй рог? — Вы его только что отпили.",
        ),
        MidnightQuestion(
          "“Double espresso to go? I can draw a reindeer in milk foam.” Who’s behind the counter?",
          ["Barista", "Cashier", "Florist", "Electrician"],
          "Ordered a latte. The reindeer looked like a potato.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Открыли тетради. Тема урока — почему каникулы короче домашнего задания». Кто у доски?",
          ["Учитель", "Библиотекарь", "Электрик", "Почтальон"],
          "— Запишите задание на каникулы. — А можно вы просто скажете, в какой день они будут?",
        ),
        MidnightQuestion(
          "“Open your notebooks. Today’s lesson is why homework lasts longer than the holidays.” Who’s at the board?",
          ["Teacher", "Librarian", "Electrician", "Mail carrier"],
          "Extra credit for drawing a snowflake.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Загоняйте на подъёмник, посмотрим подвеску. У вас в глушителе бубенцы». Кого позвали?",
          ["Автомеханик", "Почтальон", "Парикмахер", "Флорист"],
          "— И давно у вас так звенит? — С тех пор как я перестал делать радио погромче.",
        ),
        MidnightQuestion(
          "“Drive onto the lift. I’ll check the suspension. Your exhaust is full of sleigh bells.” Who’s on the job?",
          ["Mechanic", "Mail carrier", "Hairdresser", "Florist"],
          "The owner wants to keep the signature sound.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«Камера! Мотор! Дубль семнадцать. А теперь сыграй, что носки тебе правда понравились». Кто командует?",
          ["Режиссёр", "Сантехник", "Кассир", "Учитель"],
          "На восемнадцатом дубле ему принесли носки с деньгами внутри. Сцену сняли с первого раза.",
        ),
        MidnightQuestion(
          "“Action! Take seventeen. This time pretend you actually like the socks.” Who’s calling the shots?",
          ["Film director", "Plumber", "Cashier", "Teacher"],
          "On take eighteen they switched to cash.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "«По данным со спутника к ночи подойдёт циклон. Вероятность снега девяносто процентов». Кто в эфире?",
          ["Метеоролог", "Пожарный", "Бариста", "Таксист"],
          "— А остальные десять процентов? — Это папа уже вышел с лопатой. При нём обычно перестаёт.",
        ),
        MidnightQuestion(
          "“Satellite images show a cyclone approaching. Ninety percent chance of snow.” Who’s on air?",
          ["Weather forecaster", "Firefighter", "Barista", "Taxi driver"],
          "The other ten percent blew away with the umbrella.",
        ),
      ),
    ],
  ),
  MidnightRound(
    "Алло, техподдержка?",
    "Holiday help desk",
    "Спаси семейный видеозвонок и другие чудеса техники",
    "Rescue the family call and other gadgets",
    [
      MidnightPair(
        MidnightQuestion(
          "Дедушка позвонил по видео поздравить с Новым годом, но вместо его лица на экране говорящий кот в очках. Что случилось?",
          [
            "Случайно включил маску в приложении",
            "Телефон замёрз на балконе",
            "Камера перепутала его с домашним котом",
            "Так работает праздничная тема экрана",
          ],
          "Маску сняли. Очки, как выяснилось, тоже были дедушкины.",
        ),
        MidnightQuestion(
          "Grandpa called on video to say Happy New Year, but everyone sees a talking cat in sunglasses instead of his face. What happened?",
          [
            "He accidentally turned on a filter",
            "His phone froze on the balcony",
            "The camera mistook him for the cat",
            "It is the default holiday theme",
          ],
          "Grandpa still wonders why the grandkids kept asking him to meow.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Гости собрались у телевизора, ведущий активно жестикулирует и открывает рот, но в комнате стоит полная тишина. В чём дело?",
          [
            "Кто-то сел на кнопку без звука",
            "Динамики перегрелись от хлопушек",
            "Начался выпуск для чтения по губам",
            "Соседи перерезали кабель к празднику",
          ],
          "Бабушка встала, телевизор заговорил. Села — замолчал. Теперь у неё лучшее место в доме.",
        ),
        MidnightQuestion(
          "Guests gathered around the TV, the host is waving and mouthing words, yet the room is completely silent. What is wrong?",
          [
            "Someone sat on the mute button",
            "The speakers overheated from party poppers",
            "It is a lip-reading holiday special",
            "The neighbors cut the cable early",
          ],
          "The funniest part is everyone nodded along for ten minutes anyway.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Тётя Лена хочет показать по видеосвязи свой праздничный стол, но родня пять минут любуется её потолком и подбородком. Почему?",
          [
            "Не переключила камеру на основную",
            "Потолок оказался интереснее салатов",
            "Телефон снимает только вверх ногами",
            "Сломался датчик наклона экрана",
          ],
          "— Лен, а это что за салат? — Где? — У тебя, между вторым и третьим плафоном.",
        ),
        MidnightQuestion(
          "Aunt Lena tries to show her festive table on a video call, but relatives stare at her ceiling and chin for five minutes. Why?",
          [
            "She forgot to flip to the rear camera",
            "The ceiling looked better than the salad",
            "The phone only records upside down",
            "The screen tilt sensor broke",
          ],
          "At least the whole family finally saw her new chandelier.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Дядя Петя в панике: новый смартфон якобы погас прямо перед боем курантов, хотя продолжает весело вибрировать от поздравлений. Что произошло?",
          [
            "Выкрутил яркость экрана в ноль",
            "Экран ушёл в новогодний отпуск",
            "Телефон экономит свет для гирлянды",
            "Батарея разрядилась только для картинки",
          ],
          "Всем подъездом накрылись пледом, чтобы разглядеть, куда нажать. Отличное семейное фото.",
        ),
        MidnightQuestion(
          "Uncle Pete panics because his new phone went pitch black right before midnight, even though it still buzzes with texts. What happened?",
          [
            "He turned the brightness all the way down",
            "The screen took a holiday break",
            "The phone is saving power for lights",
            "The battery died only for visuals",
          ],
          "Uncle Pete had already started giving his phone a farewell toast.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Все расселись с бокалами перед телевизором, приставка мигает зелёным, но на чёрном экране гордо горит надпись «Нет сигнала». В чём причина?",
          [
            "На телевизоре выбран не тот вход",
            "Приставка обиделась на тишину",
            "Телевизор ждёт ровно полуночи",
            "Пульт размагнитился от мандаринов",
          ],
          "За три секунды племянник вернул всем картинку и лишился права уезжать на каникулы.",
        ),
        MidnightQuestion(
          "Everyone sits with champagne facing the TV, the cable box is glowing green, yet the screen proudly says \"No Signal.\" Why?",
          [
            "The TV is on the wrong input",
            "The cable box is shy around guests",
            "The TV waits until exact midnight",
            "Mandarin peels jammed the remote",
          ],
          "Holiday rule number one: press five random buttons, then call the nephew.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Никто не может дозвониться до Саши с поздравлениями, а он сидит рядом и удивляется, почему его телефон сегодня такой тихий. Что не так?",
          [
            "Оставил включённым режим «Не беспокоить»",
            "Телефон сам отсеял скучных гостей",
            "Динамик забился серпантином",
            "Смартфон перешёл в спячку до весны",
          ],
          "Когда Саша наконец отключил этот режим, оказалось, что его уже едут проверять.",
        ),
        MidnightQuestion(
          "Nobody can reach Sam with holiday wishes, while he sits right there wondering why his phone is so peaceful tonight. What is wrong?",
          [
            "He left Do Not Disturb mode on",
            "The phone filtered out boring relatives",
            "Confetti clogged the main speaker",
            "The phone hibernated until spring",
          ],
          "Honestly, Sam just had the most relaxing New Year's Eve ever.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Все фотографии с новогоднего застолья выглядят так, будто их снимали в густом тумане, хотя в комнате совершенно ясно. В чём дело?",
          [
            "Заляпал объектив жирными пальцами",
            "Камера переключилась на стиль ретро",
            "Вспышка растопила линзу от жары",
            "Телефон стесняется снимать гостей",
          ],
          "У фотографа фильтр «Нежность» стоит денег. У нас получился с одного бутерброда.",
        ),
        MidnightQuestion(
          "Every photo from the holiday dinner looks like it was shot in thick fog, even though the living room is crystal clear. Why?",
          [
            "Greasy fingers smudged the camera lens",
            "The camera switched to vintage mode",
            "The flash melted the glass lens",
            "The phone is shy around guests",
          ],
          "Potato salad mayo is the world's cheapest soft-focus filter.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Папа торжественно вставил свежие батарейки в пульт перед приходом гостей, но телевизор вообще перестал на него реагировать. Почему?",
          [
            "Вставил батарейки не той стороной",
            "Купил батарейки без заряда внутри",
            "Пульт забыл марку телевизора",
            "Сенсор ослеп от ёлочной гирлянды",
          ],
          "Сначала папа стукнул по пульту. Потом увидел плюс и минус и тихонько погладил.",
        ),
        MidnightQuestion(
          "Dad proudly put fresh batteries in the TV remote before guests arrived, and now the TV ignores every button press. Why?",
          [
            "He put the batteries in backwards",
            "He bought empty display batteries",
            "The remote forgot the TV brand",
            "Tree lights blinded the sensor",
          ],
          "Dad still shook the remote for five minutes to wake them up.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Мама отправила в семейный чат тёплое новогоднее поздравление, но оно выглядит так, будто она в ярости орёт на всех. Что случилось?",
          [
            "Забыла выключить клавишу Caps Lock",
            "Клавиатура перешла в праздничный шрифт",
            "Телефон сам усилил эмоции текста",
            "Кнопки залипли от сладкого шампанского",
          ],
          "«Я НЕ КРИЧУ. Я ВАМ ШЁПОТОМ ПИШУ, ПАПА УЖЕ СПИТ».",
        ),
        MidnightQuestion(
          "Mom sent a sweet New Year greeting in the family chat, but it looks like she is furiously screaming at everyone. What happened?",
          [
            "She left the Caps Lock key on",
            "The keyboard used a festive font",
            "The phone boosted her emotional tone",
            "Champagne made the letters grow",
          ],
          "Just in case, everyone immediately promised to behave better.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Во время главного тоста гости заметили загадочный прожектор, который светил прямо из кармана брюк соседа. Откуда свет?",
          [
            "Случайно включил фонарик на телефоне",
            "В кармане спрятана мини-гирлянда",
            "Экран светится сквозь плотную ткань",
            "Зарядка перегрелась до свечения",
          ],
          "Выключить попросили, когда на стене появился заяц. А бабушка уже показывала волка.",
        ),
        MidnightQuestion(
          "During the big toast, guests noticed a mysterious spotlight shining straight out of a friend's trouser pocket. What caused it?",
          [
            "He accidentally turned on his flashlight",
            "He hid mini fairy lights inside",
            "His screen is glowing through denim",
            "His power bank started to glow",
          ],
          "Well, at least we know who the brightest guest at the party is.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Стоило хозяину дома произнести красивую речь, как умная колонка нагло перебила его и зачитала прогноз погоды в Магадане. Почему?",
          [
            "Колонка расслышала своё имя",
            "У неё сработал будильник на полночь",
            "Она решила сменить тему разговора",
            "Внутри застряла кнопка вызова",
          ],
          "Хозяин обиделся. Особенно на то, что во время прогноза все наконец замолчали.",
        ),
        MidnightQuestion(
          "Right as the host started a heartfelt speech, the smart speaker rudely interrupted with the weather forecast for Alaska. Why?",
          [
            "The speaker heard a similar wake word",
            "Its midnight alarm went off early",
            "It wanted to change the subject",
            "The main button got stuck down",
          ],
          "The speaker was just suggesting a quiet getaway from the party.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Бабушка повернула планшет боком, чтобы в кадр влезла вся ёлка, и теперь вся родня смотрит на неё, вывернув шеи. В чём причина?",
          [
            "На планшете заблокирован автоповорот",
            "Камера умеет снимать только стоя",
            "Ёлка слишком высокая для экрана",
            "Планшет не любит горизонтальный вид",
          ],
          "Через минуту вся семья лежала на боку. Бабушка обрадовалась, что хоть раз все вовремя легли.",
        ),
        MidnightQuestion(
          "Grandma turned her tablet sideways to fit the whole tree, and now the entire family is tilting their heads ninety degrees. Why?",
          [
            "Screen rotation lock is turned on",
            "The camera only shoots vertically",
            "The tree is too tall for landscape",
            "The tablet dislikes sideways views",
          ],
          "Nothing says holiday spirit like a synchronized group neck stretch.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "В самый момент, когда пробка от шампанского полетела в потолок, телефон отказался снимать видео и выдал тревожное окно. Почему?",
          [
            "На телефоне закончилась свободная память",
            "Камера испугалась громкого хлопка",
            "Батарея запретила съёмку на холоде",
            "Экран перегрелся от вспышки",
          ],
          "Пришлось удалить одно из 86 видео, где я сплю. Мама до сих пор решает какое.",
        ),
        MidnightQuestion(
          "Right as the champagne cork flew toward the ceiling, the phone refused to record a single second and popped up an alert. Why?",
          [
            "The phone ran out of storage space",
            "The camera flinched at the loud pop",
            "The battery blocked holiday videos",
            "The screen overheated from the flash",
          ],
          "At least those three hundred identical photos of the tree are safe.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Гости настроили умные часы, чтобы они прозвенели ровно в полночь, но в двенадцать ночи стояла тишина, а звонок грянул в полдень. Почему?",
          [
            "Перепутали AM и PM",
            "Не завели пружину",
            "Будильник не работает по праздникам",
            "Звук задержался из-за тихого режима",
          ],
          "В полдень сигнал сработал. Отдельное спасибо тем, кто спросонья второй раз загадал ипотеку закрыть.",
        ),
        MidnightQuestion(
          "Guests set the smart clock to chime at midnight, yet it stayed silent at twelve and blasted an alarm at noon next day. Why?",
          [
            "They mixed up AM and PM",
            "Forgot to wind the spring",
            "Alarms pause on major holidays",
            "Silent mode delayed the chime",
          ],
          "At least nobody slept through the leftover brunch.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Телефон пролежал на зарядке три часа перед вечеринкой, но когда его взяли для фото, там по-прежнему горели два процента. В чём подвох?",
          [
            "Забыли нажать кнопку на удлинителе",
            "Кабель заряжает только в темноте",
            "Телефон отказался есть чужой ток",
            "Батарея уснула на время праздника",
          ],
          "Зато за три часа на двух процентах он успел пять раз напомнить, что жить ему осталось минуту.",
        ),
        MidnightQuestion(
          "The phone sat on the charger for three hours before the party, yet it still showed two percent battery for group photos. Why?",
          [
            "The power strip switch was turned off",
            "The cable only charges in the dark",
            "The phone rejected a spare charger",
            "The battery took a holiday nap",
          ],
          "The easiest digital detox is simply forgetting the red switch.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Ровно за минуту до полуночи телевизор вежливо показал обратный отсчёт в десять секунд и сам выключился. Что сработало?",
          [
            "Включился таймер сна на телевизоре",
            "Телевизор перегрелся от ярких огней",
            "Сработала защита от громких тостов",
            "Закончился пробный режим экрана",
          ],
          "Досчитали вместе с ним, чокнулись, обнялись. А до Нового года ещё пятьдесят секунд.",
        ),
        MidnightQuestion(
          "One minute before midnight, the TV politely counted down ten seconds on screen and shut itself off completely. What happened?",
          [
            "The TV sleep timer kicked in",
            "The TV overheated from bright lights",
            "A loud-toast sensor tripped inside",
            "The screen demo period expired",
          ],
          "The TV decided it was bedtime and refused to negotiate.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Двоюродные братья по видеосвязи бурно машут руками и эмоционально шевелят губами, но из динамиков не доносится ни звука. В чём дело?",
          [
            "Они забыли включить свой микрофон",
            "У них в комнате слишком тихо",
            "Ноутбук перевёл их в режим мимов",
            "Камера съела всю громкость звонка",
          ],
          "Хуже, когда все машут, прощаются и уже обсуждают гостей. А микрофон как раз включён.",
        ),
        MidnightQuestion(
          "Cousins on the video call are waving wildly and mouthing passionate greetings, yet not a single sound comes through. What is wrong?",
          [
            "They forgot to unmute their microphone",
            "Their living room is too quiet",
            "The laptop switched to mime mode",
            "The camera used up all the volume",
          ],
          "Everyone spent five minutes playing holiday charades by accident.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Короткий десятисекундный ролик с распаковкой подарков превратился в двухминутный драматичный блокбастер с басовитыми голосами. Как так вышло?",
          [
            "Случайно сняли в режиме замедления",
            "Телефон добавил эффект страшной сказки",
            "Камера устала к концу вечера",
            "Микрофон охрип от холодного воздуха",
          ],
          "На обычной скорости никто не заметил. А тут видно, как целых восемь секунд он придумывает, куда это носить.",
        ),
        MidnightQuestion(
          "A ten-second clip of unwrapping gifts turned into a dramatic two-minute epic with deep, booming voices. How did that happen?",
          [
            "It was filmed in slow-motion mode",
            "The phone added a spooky filter",
            "The camera got tired by midnight",
            "The microphone caught a cold",
          ],
          "A knitted sweater has never been unboxed with such cinema drama.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "На экране смартфона у дедушки внезапно помещаются всего три гигантские иконки, и он уверен, что экран внутри увеличился. Что случилось?",
          [
            "Включился режим экранной лупы",
            "Иконки поправились за праздничным столом",
            "Телефон перешёл в режим для гигантов",
            "Стекло экрана выгнулось от тепла",
          ],
          "Дед попросил оставить как есть. На четвёртой иконке у него как раз был рабочий чат.",
        ),
        MidnightQuestion(
          "Grandpa's phone suddenly fits only three giant icons on the whole screen, and he thinks the display grew overnight. What happened?",
          [
            "Screen magnification mode got turned on",
            "The icons gained holiday weight",
            "The phone switched to giant mode",
            "The glass warped from room heat",
          ],
          "On the bright side, Grandpa will never miss the call button again.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "После вечеринки на групповом фото целых четыре папы. Пока камера плавно поворачивалась, он перебегал с места на место. Какой режим включили?",
          ["Панораму", "Портрет", "Ночной", "Макросъёмку"],
          "Мама выбрала того папу, который ближе к раковине, и отправила мыть посуду.",
        ),
        MidnightQuestion(
          "Dad appears four times in one long group photo. He kept moving as the camera swept across the room. Which mode was on?",
          ["Panorama", "Portrait", "Night", "Macro"],
          "For once Dad managed to be everywhere.",
        ),
      ),
    ],
  ),
  MidnightRound(
    "Сбежавшая рифма",
    "Runaway rhymes",
    "Прочти вслух и подбери рифму к первой строчке",
    "Read out loud and find the rhyme",
    [
      MidnightPair(
        MidnightQuestion("За окном грохочет гром! Это слон зашёл в наш…", [
          "Дом",
          "Шкаф",
          "Стол",
          "Диван",
        ], "В дверь просунул хобот он. Остальное — на балкон."),
        MidnightQuestion(
          "There’s a rumble in the street. Here comes Dad on dancing…",
          ["Feet", "Skates", "Boots", "Stilts"],
          "The neighbours gave him a standing ovation. Nobody could sleep.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто шуршит у нас в пакете? Кот сидит там на…",
          ["Диете", "Диване", "Работе", "Чеку"],
          "В пакете надпись «Корм для похудения». Я уже третий доедаю, пока без толку.",
        ),
        MidnightQuestion(
          "Who’s that rustling in the sack? Just the cat in search of a…",
          ["Snack", "Nap", "Toy", "Friend"],
          "He found the snacks. Now we need another sack.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Дед Мороз привёз сюрприз. Открываем — там…",
          ["Сервиз", "Лифте", "Мешке", "Санях"],
          "— Мам, давай из новых чашек! — Ты что! Они для гостей. — Мам, они уже здесь.",
        ),
        MidnightQuestion(
          "Santa’s stuck up on the roof. Down the chimney comes a…",
          ["Hoof", "Hat", "Gift", "Bell"],
          "The reindeer took a shortcut.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Что у нас внутри хлопушки? Разноцветные…", [
          "Завитушки",
          "Конверты",
          "Фонарики",
          "Носки",
        ], "В марте вынул из подушки. В мае вычесал из ушка."),
        MidnightQuestion("Uncle Pete arrived at three with a sack of…", [
          "Confetti",
          "Potatoes",
          "Presents",
          "Biscuits",
        ], "One second to unpack, three months to sweep up."),
      ),
      MidnightPair(
        MidnightQuestion("На тарелке винегрет, а моей котлеты…", [
          "Нет",
          "Половина",
          "Две",
          "Хватило",
        ], "Я пришёл сюда не есть. Я пришёл следы подъесть."),
        MidnightQuestion(
          "There’s a note beside the cake. “Just a slice for me to…”",
          ["Take", "Eat", "Keep", "Enjoy"],
          "The slice was the size of the cake.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Дед купил нам серпантин, в нём запутал…", [
          "Мандарин",
          "Банан",
          "Грушу",
          "Яблоко",
        ], "Дед, пока его крутил, восемь штук освободил."),
        MidnightQuestion(
          "We wrapped a pear with extra care and tied a ribbon in its…",
          ["Hair", "Stalk", "Peel", "Box"],
          "The pear has a better stylist than I do.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("В гости к нам пришёл енот и потребовал…", [
          "Компот",
          "Печенье",
          "Пирожки",
          "Какао",
        ], "Дали гостю две кружки. Он в одной помыл другую."),
        MidnightQuestion(
          "Our guest tonight’s a big raccoon. He wants his soup with a silver…",
          ["Spoon", "Fork", "Straw", "Knife"],
          "He washed it in the soup.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Кто уснул под бой часов, обнимая пять…", [
          "Котов",
          "Собак",
          "Подушек",
          "Одеял",
        ], "Утром он их насчитал шесть. А дверь всю ночь была закрыта."),
        MidnightQuestion(
          "Who fell asleep at the stroke of eight under cats of quite some…",
          ["Weight", "Size", "Fluff", "Age"],
          "The weighted blanket purrs.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Кто ведёт наш хоровод? Полосатый рыжий…",
          ["Кот", "Пёс", "Хомяк", "Индюк"],
          "Вёл по кругу, вёл по кругу. Вывел к холодильнику. Ну а как ещё вам намекнуть?",
        ),
        MidnightQuestion(
          "We meant to dance around the tree but ended up in front of the…",
          ["TV", "Fridge", "Mirror", "Fire"],
          "Still technically moving. My thumb is on the remote.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Я надел нарядный фрак и пошёл искать…", [
          "Башмак",
          "Перчатку",
          "Галстук",
          "Шляпу",
        ], "Левый я нашёл к обеду. В правом кот уехал к деду."),
        MidnightQuestion("I put on my suit of blue. Now to find my other…", [
          "Shoe",
          "Sock",
          "Glove",
          "Boot",
        ], "The puppy has a head start."),
      ),
      MidnightPair(
        MidnightQuestion("Мы катались с горки дружно. Тормозить уже бы…", [
          "Нужно",
          "Поздно",
          "Пора",
          "Хотелось",
        ], "С горки дружно мы скатились. С остальными подружились."),
        MidnightQuestion(
          "We took a sled down Maple Hill and can’t remember how to stand…",
          ["Still", "Up", "Straight", "Tall"],
          "Next stop, somebody else’s garden.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("На столе лежит ириска, под столом дежурит…", [
          "Киска",
          "Щенок",
          "Хомяк",
          "Попугай",
        ], "Интересно, кто кого пересидит? У ириски срок до мая."),
        MidnightQuestion(
          "There’s a sweet upon the mat. Who’s on guard? The family…",
          ["Cat", "Dog", "Bird", "Fish"],
          "On duty until the very last crumb.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Днём мы были шахматистами, ночью стали вдруг…", [
          "Артистами",
          "Соседями",
          "Родителями",
          "Курьерами",
        ], "Шёл спектакль четвёртый час. Думал конь, ходить сейчас?"),
        MidnightQuestion(
          "We asked for someone who could sing. The doorbell gave a mighty…",
          ["Ring", "Buzz", "Beep", "Click"],
          "The doorbell got the job.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Кот заснул на раскладушке, лапы сложены на…", [
          "Подушке",
          "Одеяле",
          "Пледе",
          "Простыне",
        ], "Папа спит, обняв сапог. Тоже, в общем, кто как смог."),
        MidnightQuestion(
          "There’s glitter on the kitchen floor. Now it’s coming through the…",
          ["Door", "Window", "Sink", "Wall"],
          "It has its own key.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Я нашёл в снегу диван, а под ним лежал…", [
          "Банан",
          "Снеговик",
          "Компот",
          "Десерт",
        ], "Меня в этой истории больше интересует, кто из нас вынес диван."),
        MidnightQuestion(
          "We played outside in falling snow. Where did my other mitten…",
          ["Go", "Vanish", "Hide", "Run"],
          "I found it on the snowman. He won’t give it back.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Мчит сосед через снега, на ушах торчат…", [
          "Рога",
          "Банты",
          "Сосульки",
          "Шишки",
        ], "— Дядь Коль, а сани где? — Вон они! ЛОВИ!"),
        MidnightQuestion(
          "Who’s skiing down the icy ridge? A witch who lives behind the…",
          ["Bridge", "Castle", "Forest", "Barn"],
          "Her broom failed its winter inspection.",
        ),
      ),
      MidnightPair(
        MidnightQuestion(
          "Дед Мороз забыл пароль. Ввёл четыре раза…",
          ["Ноль", "Три", "Пять", "Семь"],
          "Дед, давай договоримся. Ты мне велик, я маме не скажу, что у вас с ней один пароль.",
        ),
        MidnightQuestion(
          "Santa tried his code once more. Four times he pressed the number…",
          ["Four", "One", "Six", "Nine"],
          "The safe opened out of pity.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Вместо ёлки наш сосед нарядил…", [
          "Велосипед",
          "Самокат",
          "Пылесос",
          "Кактус",
        ], "До весны бы простоял, если б сын не укатал."),
        MidnightQuestion(
          "What did Mike put lights on? Mike put lights upon his…",
          ["Bike", "Scooter", "Vacuum", "Cactus"],
          "A Christmas tree with a perfectly good bell.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Кто в прихожей съел зефир и оставил нам…", [
          "Кефир",
          "Молоко",
          "Ряженку",
          "Сметану",
        ], "Я бы выдал вам злодея, но с набитым ртом не смею."),
        MidnightQuestion(
          "Someone came and ate the cake. All they left was half a…",
          ["Shake", "Yogurt", "Cookie", "Pie"],
          "Even the straw looks guilty.",
        ),
      ),
      MidnightPair(
        MidnightQuestion("Мы встречали Новый год, а проснулись — снег…", [
          "Идёт",
          "Растаял",
          "Лежит",
          "Скрипит",
        ], "Мы решили, пусть идёт. Кто вставал, тот и метёт."),
        MidnightQuestion(
          "We stayed awake to watch the show and woke to find a foot of…",
          ["Snow", "Ice", "Slush", "Rain"],
          "Apparently we missed the last act.",
        ),
      ),
    ],
  ),
];

const memoryRound = MidnightRound(
  "Кто стёр фотки?",
  "Who deleted the photos?",
  "Запомни снимок и спрячь его, чтобы узнать вопрос",
  "Memorise the photo, then hide it to see the question",
  [
    MidnightPair(
      MidnightQuestion(
        "Что нарисовано на кружке его величества?",
        ["Снежинка", "Рыбка", "Корона", "Ёлка"],
        "— Ваше величество, молоко остыло. — Подогреть. — А потом? — Я понюхаю и уйду.",
      ),
      MidnightQuestion("What was on His Majesty’s mug?", [
        "Snowflake",
        "Fish",
        "Crown",
        "Fir tree",
      ], "Winter mug. Room-temperature milk."),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion("Чем пингвин собирался отбивать куранты?", [
        "Боксёрскими перчатками",
        "Варежками",
        "Ластами",
        "Ложками",
      ], "Куранты упали на восьмом ударе. Дальше судья досчитал сам."),
      MidnightQuestion("What did the penguin wear to box the clock?", [
        "Boxing gloves",
        "Mittens",
        "Flippers",
        "Spoons",
      ], "The clock called time after twelve hits."),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion("Что горело на голове у медведя?", [
        "Свечи на торте",
        "Бенгальские огни",
        "Фонарь",
        "Гирлянда",
      ], "— Миш, загадывай желание! — Я уже. Теперь снимите с меня торт."),
      MidnightQuestion("What was lit on the bear’s head?", [
        "Cake candles",
        "Sparklers",
        "Lantern",
        "Fairy lights",
      ], "One sneeze. The whole front row made a wish."),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какого цвета был аккордеон енота?",
        ["Красного", "Синего", "Зелёного", "Белого"],
        "Сосед за стеной тоже подбирает на слух. Уже второй раз попал тапком в розетку.",
      ),
      MidnightQuestion("What colour was the raccoon’s accordion?", [
        "Red",
        "Blue",
        "Green",
        "White",
      ], "The raccoon struck a chord. The neighbours called a cab."),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какого цвета оправа у корги?",
        ["Жёлтая", "Фиолетовая", "Чёрная", "Красная"],
        "В бассейне просили плавать по-собачьи. А у него, между прочим, второй взрослый кролем.",
      ),
      MidnightQuestion("What colour was the frame of the corgi’s goggles?", [
        "Yellow",
        "Purple",
        "Black",
        "Red",
      ], "One hundred bubbles freestyle."),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion("Что свисало с морковного телефона?", [
        "Витой провод",
        "Кисточка",
        "Колокольчик",
        "Лента с бантом",
      ], "— Алло, заяц у телефона? — Пока у телефона. Уже до кнопок доел."),
      MidnightQuestion("What hung from the carrot phone?", [
        "Coiled cord",
        "Tassel",
        "Bell",
        "Ribbon bow",
      ], "Call disconnected. The caller got hungry."),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "В каком пиджаке лис играл на саксофоне?",
        ["Зелёном", "Бордовом", "Синем", "Белом"],
        "— Сыграйте что-нибудь для души. — А конкретнее? — Чтобы она обратно в тело вернулась.",
      ),
      MidnightQuestion("What colour was the sax player’s jacket?", [
        "Green",
        "Burgundy",
        "Blue",
        "White",
      ], "That high note is still on the wardrobe."),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что панда прижимала к животу?",
        ["Будильник", "Барабан", "Глобус", "Чайник"],
        "Если очень крепко обнять будильник, можно почувствовать, как он хрипнет и сдаётся.",
      ),
      MidnightQuestion("What did the panda hold against its tummy?", [
        "Alarm clock",
        "Drum",
        "Globe",
        "Teapot",
      ], "Set it for midnight. Snoozed for five more minutes."),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какого цвета был вязаный шарф совы?",
        ["Розового", "Синего", "Жёлтого", "Зелёного"],
        "Шарф связала бабушка. Сова повернула голову посмотреть, как сзади, и завязала второй узел.",
      ),
      MidnightQuestion("What colour was the owl’s knitted scarf?", [
        "Pink",
        "Blue",
        "Yellow",
        "Green",
      ], "Finished it overnight. She was up anyway."),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion("Кто ехал на голове капибары?", [
        "Жёлтая уточка",
        "Зелёная лягушка",
        "Рыжий котёнок",
        "Синий кит",
      ], "— За проезд передаём! — Кря. — А помельче? — Кря-кря."),
      MidnightQuestion("Who rode on the capybara’s head?", [
        "Yellow duck",
        "Green frog",
        "Ginger kitten",
        "Blue whale",
      ], "Fare paid in cucumbers."),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какой формы были очки ламы?",
        ["Сердечки", "Звёзды", "Круги", "Квадраты"],
        "Лама сказала, что это для дали. А вблизи и так все целоваться лезут.",
      ),
      MidnightQuestion("What shape were the llama’s glasses?", [
        "Hearts",
        "Stars",
        "Circles",
        "Squares",
      ], "Even Monday looks cute through those."),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какого цвета был шар в лапах белки?",
        ["Синего", "Золотого", "Красного", "Серебристого"],
        "Третий час крутит в лапах. Наконец поняла, с какой стороны вешать, но забыла куда.",
      ),
      MidnightQuestion("What colour was the squirrel’s bauble?", [
        "Blue",
        "Gold",
        "Red",
        "Silver",
      ], "Tough nut to crack."),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что торчало из кастрюли волка?",
        ["Деревянная ложка", "Венчик", "Морковка", "Рыбий хвост"],
        "— Бабушка, а почему у тебя такая большая ложка? — Да сколько ж можно по чайной тебе наливать!",
      ),
      MidnightQuestion("What stuck out of the wolf’s pot?", [
        "Wooden spoon",
        "Whisk",
        "Carrot",
        "Fish tail",
      ], "Everyone tried the soup. Only the spoon remembers the recipe."),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какая птица заняла шляпу коровы?",
        ["Попугай", "Голубь", "Сова", "Снегирь"],
        "До его приезда никто не знал, чем корова провожает доярку в пять утра.",
      ),
      MidnightQuestion("Which bird claimed the cow’s hat?", [
        "Parrot",
        "Pigeon",
        "Owl",
        "Bullfinch",
      ], "Every moo gets an encore."),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "Во что угодил ёжик?",
        ["В пончик", "В корзину с яблоками", "В чашку какао", "В торт"],
        "Пончик взяли к чаю. Принесли домой, а он по тарелке бродит, себе тоже выбирает.",
      ),
      MidnightQuestion("What did the hedgehog land in?", [
        "A doughnut",
        "An apple basket",
        "A mug of cocoa",
        "A cake",
      ], "The world’s first bite-proof doughnut."),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion("Что коза держала в зубах?", [
        "Красную розу",
        "Белую ромашку",
        "Еловую ветку",
        "Зелёный лук",
      ], "Свидание шло отлично, пока не спросили, где остальные десять."),
      MidnightQuestion("What did the goat hold in her teeth?", [
        "Red rose",
        "White daisy",
        "Spruce twig",
        "Spring onion",
      ], "Only the prickliest part of the bouquet survived."),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что лежало прямо перед лягушкой на верхнем блинчике?",
        ["Кусочек масла", "Клубника", "Лист мяты", "Половинка лимона"],
        "Царевна пока отложила поцелуй. Сначала надо слизать всё, пока не впиталось.",
      ),
      MidnightQuestion("What sat in front of the frog on the top pancake?", [
        "Pat of butter",
        "Strawberry",
        "Mint leaf",
        "Half a lemon",
      ], "Great warm seat. Slightly slippery."),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какого цвета был зонт слона?",
        ["Синего", "Жёлтого", "Красного", "Зелёного"],
        "— Вам на двоих? — Нет, второй я возьму на случай, если ветер подует с левого уха.",
      ),
      MidnightQuestion("What colour was the elephant’s umbrella?", [
        "Blue",
        "Yellow",
        "Red",
        "Green",
      ], "Seats one. Ears travel outside."),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion("Что было на ушах у лошади?", [
        "Красные наушники",
        "Синие банты",
        "Золотые кольца",
        "Белые помпоны",
      ], "Музыку давно выключила. Просто так никто не просит покатать."),
      MidnightQuestion("What was on the horse’s ears?", [
        "Red headphones",
        "Blue bows",
        "Gold hoops",
        "White pompoms",
      ], "Listening to the greatest hoof hits."),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что надел белый пианист на шею?",
        ["Чёрную бабочку", "Красный шарф", "Золотую цепь", "Синий галстук"],
        "В первом ряду плакали. Пианист всё-таки дотянулся лапой до их тарелок.",
      ),
      MidnightQuestion("What did the white pianist wear around his neck?", [
        "Black bow tie",
        "Red scarf",
        "Gold chain",
        "Blue tie",
      ], "The audience wanted an encore. He lay on the keys."),
      tile: 19,
    ),
  ],
  album: 53,
);

const costumeRound = MidnightRound(
  "Лига из подручных средств",
  "The DIY League",
  "Узнай супергероя по нелепому костюму",
  "Guess the hero from their homemade costume",
  [
    MidnightPair(
      MidnightQuestion(
        "Кто одним взмахом плеча осыплет весь ковёр?",
        ["Леди Хвоя", "Князь Сугроб", "Агент Пух", "Доктор Соль"],
        "У неё на платье написано «Только сухая чистка». На пылесосе — «Только не она».",
      ),
      MidnightQuestion("Who can cover the carpet with one shrug?", [
        "Lady Pine",
        "Prince Snowdrift",
        "Agent Fluff",
        "Doctor Salt",
      ], "You might find the last needle by June."),
      tile: 0,
    ),
    MidnightPair(
      MidnightQuestion(
        "На какой рейс продаёт билеты этот герой?",
        ["К Луне", "В соседний подъезд", "Под воду", "В Средневековье"],
        "— Взлетаем через десять, девять… — Подождите, у вас из коробки кота забрали?",
      ),
      MidnightQuestion("Where does this hero sell tickets to?", [
        "The Moon",
        "Next door",
        "Under the sea",
        "The Middle Ages",
      ], "There was no room in the box for return tickets."),
      tile: 1,
    ),
    MidnightPair(
      MidnightQuestion("Какой подвиг ему доверят на кухне?", [
        "Вытащить горячий противень",
        "Нарезать укроп",
        "Вдеть нитку в иголку",
        "Разделить две салфетки",
      ], "Главное сейчас не поправлять очки. Особенно пока в руках гусь."),
      MidnightQuestion("Which kitchen job suits this hero?", [
        "Grab a hot baking tray",
        "Chop dill",
        "Thread a needle",
        "Separate two napkins",
      ], "Built-in oven mitts. Fingers sold separately."),
      tile: 2,
    ),
    MidnightPair(
      MidnightQuestion(
        "Чьё супероружие оставляет на полу скользкую ловушку?",
        ["Капитан Банан", "Барон Апельсин", "Мистер Ананас", "Доктор Лайм"],
        "Первый злодей поскользнулся. Остальные попадали, пока показывали, как именно.",
      ),
      MidnightQuestion("Who leaves a slippery trap on the floor?", [
        "Captain Banana",
        "Baron Orange",
        "Mr Pineapple",
        "Doctor Lime",
      ], "Slipped on it himself. Test passed."),
      tile: 3,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какое заклинание знает этот герой?",
        [
          "Отжим на тысяче оборотов",
          "Разморозка за минуту",
          "Гриль с конвекцией",
          "Чистка ковров",
        ],
        "Из шляпы у него вышел кролик. На три размера меньше и в одном носке.",
      ),
      MidnightQuestion("What spell does this hero cast?", [
        "Spin at a thousand RPM",
        "Defrost in a minute",
        "Fan grill",
        "Carpet cleaning",
      ], "One sock vanished during rehearsal."),
      tile: 4,
    ),
    MidnightPair(
      MidnightQuestion(
        "Кого срочно зовут к тосту с авокадо?",
        ["Мадам Глазунью", "Графиню Кашу", "Леди Вафлю", "Мисс Сосиску"],
        "— Вы к кому? — К авокадо. Мы вчера на сайте завтраков познакомились.",
      ),
      MidnightQuestion("Who’s needed on avocado toast?", [
        "Lady Fried Egg",
        "Countess Porridge",
        "Captain Waffle",
        "Miss Sausage",
      ], "Finally, a toast we can eat."),
      tile: 5,
    ),
    MidnightPair(
      MidnightQuestion(
        "Кто спасёт танцпол, если направить на него фонарик?",
        ["Человек-дискошар", "Человек-бархат", "Человек-дым", "Человек-бас"],
        "В школе его вызывали к доске, когда надо было сорвать последний урок.",
      ),
      MidnightQuestion(
        "Shine a light on him and he saves the dance floor. Who is he?",
        ["Disco Ball Man", "Velvet Man", "Smoke Man", "Bass Man"],
        "Can’t dance. Shines for the whole room.",
      ),
      tile: 6,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какой пункт точно вычеркнут из программы этого героя?",
        [
          "Бесплатные объятия",
          "Конкурс тишины",
          "Караоке",
          "Гадание на печенье",
        ],
        "У него на футболке «Обними меня». Мелким шрифтом — адрес травмпункта.",
      ),
      MidnightQuestion("Which activity is off this hero’s schedule?", [
        "Free hugs",
        "Silent contest",
        "Karaoke",
        "Fortune cookies",
      ], "One guest tried. Now looking for tweezers."),
      tile: 7,
    ),
    MidnightPair(
      MidnightQuestion(
        "Какой позывной у спасателя из коробки с доставкой?",
        ["Агент Пепперони", "Капитан Ролл", "Майор Бургер", "Доктор Тако"],
        "— Агент, за вами хвост! — Знаю. Он со мной в лифте ехал и всё нюхал коробку.",
      ),
      MidnightQuestion("What’s this delivery hero’s call sign?", [
        "Agent Pepperoni",
        "Captain Sushi Roll",
        "Major Burger",
        "Doctor Taco",
      ], "Thirty minutes on the road. Only one slice made it."),
      tile: 8,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что открывают при появлении этой гостьи?",
        ["Зонт", "Сейф", "Консервы", "Шахматную партию"],
        "За весь вечер только один мужчина предложил проводить её до дома. В резиновых сапогах.",
      ),
      MidnightQuestion("What should you open when she arrives?", [
        "An umbrella",
        "A safe",
        "A tin of beans",
        "A chess match",
      ], "The forecast said showers over the sofa."),
      tile: 9,
    ),
    MidnightPair(
      MidnightQuestion(
        "Кого не хватало оливье до прихода этой команды?",
        ["Зелёного горошка", "Картошки", "Морковки", "Огурцов"],
        "Теперь попробуйте их пересчитать. Двое уже укатились под холодильник начинать новую жизнь.",
      ),
      MidnightQuestion(
        "What was missing from the potato salad before this team arrived?",
        ["Green peas", "Potatoes", "Carrots", "Pickles"],
        "Three peas for a whole bowl. Budget cuts.",
      ),
      tile: 10,
    ),
    MidnightPair(
      MidnightQuestion(
        "Что герой возьмёт с собой на штурм собственного дома?",
        ["Осадную лестницу", "Сачок", "Удочку", "Самокат"],
        "— Открывай, это я! — Скажи пароль! — Я забыл! — Голос верный, пароль тоже.",
      ),
      MidnightQuestion("What would he use to storm his own home?", [
        "Siege ladder",
        "Butterfly net",
        "Fishing rod",
        "Scooter",
      ], "Left his keys in the other tower."),
      tile: 11,
    ),
    MidnightPair(
      MidnightQuestion(
        "У какого героя причёска исчезает за первые десять минут фильма?",
        ["Леди Попкорн", "Мисс Лимонад", "Мадам Начос", "Баронесса Ириска"],
        "В тишине зала раздалось детское «Мам, а можно ещё у той тёти с затылка?».",
      ),
      MidnightQuestion("Whose hairdo disappears ten minutes into a film?", [
        "Lady Popcorn",
        "Miss Lemonade",
        "Madame Nachos",
        "Baroness Toffee",
      ], "The parting was visible by the trailers."),
      tile: 12,
    ),
    MidnightPair(
      MidnightQuestion("Какую должность ему предложит снеговик?", [
        "Запасной нос",
        "Правое ведро",
        "Левая рука",
        "Верхняя пуговица",
      ], "— Сколько платят? — Два уголька. — Не вижу. — И я теперь тоже."),
      MidnightQuestion("What job would a snowman offer him?", [
        "Spare nose",
        "Spare bucket",
        "Left arm",
        "Top button",
      ], "Contract ends at the first thaw."),
      tile: 13,
    ),
    MidnightPair(
      MidnightQuestion(
        "У кого суперсила — всегда быть дома, даже в гостях?",
        ["Леди Улитка", "Мисс Бабочка", "Мадам Пчела", "Графиня Стрекоза"],
        "— Ты доехала? — Да, я дома. — А почему ты всё ещё у меня в прихожей?",
      ),
      MidnightQuestion("Who can stay home even while visiting friends?", [
        "Lady Snail",
        "Miss Butterfly",
        "Madame Bee",
        "Countess Dragonfly",
      ], "Moving house took exactly one step."),
      tile: 14,
    ),
    MidnightPair(
      MidnightQuestion(
        "За что потянуть, чтобы рассекретить этого агента?",
        ["За золотой бант", "За молнию", "За шнурок ботинка", "За галстук"],
        "— Стойте! Сначала меня в банте сфотографируйте. Я три часа с видеоуроком сидел.",
      ),
      MidnightQuestion("What do you pull to unmask this agent?", [
        "Gold bow",
        "Zipper",
        "Shoelace",
        "Necktie",
      ], "Receipt inside. Exchanges welcome."),
      tile: 15,
    ),
    MidnightPair(
      MidnightQuestion(
        "Чего эта героиня боится больше всего, если верить её панели управления?",
        ["Короткого замыкания", "Сквозняка", "Щекотки", "Плохого гороскопа"],
        "Как только она вошла на кухню, чайник сам выключился и уступил ей розетку.",
      ),
      MidnightQuestion(
        "Judging by the control panel, what does she fear most?",
        ["Short circuit", "A draught", "Tickling", "A bad horoscope"],
        "Reboot requires a new colander.",
      ),
      tile: 16,
    ),
    MidnightPair(
      MidnightQuestion("Что похитили из середины этого костюма?", [
        "Кружок теста",
        "Молнию",
        "Горсть изюма",
        "Свечу",
      ], "Попросил у бублика кусочек. Тот сказал, что середину можно всю."),
      MidnightQuestion("What was stolen from the middle of this costume?", [
        "A circle of dough",
        "A zipper",
        "Some raisins",
        "A candle",
      ], "Case closed. The baker ate the evidence."),
      tile: 17,
    ),
    MidnightPair(
      MidnightQuestion(
        "Кто пришёл в красной шляпе в белый горошек?",
        ["Мисс Мухомор", "Леди Лисичка", "Мадам Вешенка", "Графиня Сыроежка"],
        "На конкурс шляпок её отправили от всей поляны. Остальные грибы к тому времени уже собрали.",
      ),
      MidnightQuestion("Who arrived in a red cap with white spots?", [
        "Miss Fly Agaric",
        "Lady Chanterelle",
        "Madame Oyster Mushroom",
        "Countess Morel",
      ], "Three more guests slipped in under the hat."),
      tile: 18,
    ),
    MidnightPair(
      MidnightQuestion(
        "Куда делись все носки из стиральной машины?",
        [
          "На щупальца осьминога",
          "На крылья чайки",
          "На плавники акулы",
          "На хвост кита",
        ],
        "— Вы же говорили, что у вас нет второй пары! — Это я вам про руки говорил.",
      ),
      MidnightQuestion("Where did all the missing socks go?", [
        "Onto octopus arms",
        "Onto gull wings",
        "Onto shark fins",
        "Onto a whale’s tail",
      ], "At last someone found a use for every odd sock."),
      tile: 19,
    ),
  ],
  album: 52,
);
