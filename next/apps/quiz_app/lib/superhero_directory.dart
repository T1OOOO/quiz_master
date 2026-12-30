part of 'main.dart';

enum _Universe {
  marvel('Marvel', 'Marvel'),
  dc('DC', 'DC'),
  academy('Моя геройская академия', 'My Hero Academia'),
  punch('Ванпанчмен', 'One-Punch Man'),
  pixar('Суперсемейка', 'The Incredibles'),
  turtles('Черепашки-ниндзя · 1987', 'Ninja Turtles · 1987');

  const _Universe(this.ru, this.en);
  final String ru, en;
  String label(bool russian) => russian ? ru : en;
}

String _heroKey(String s) => _fold(s).replaceAll(RegExp(r"[\s’'·–—-]"), '');

class _Profile {
  const _Profile(this.world, this.name, this.alias, this.talent, this.article);
  final _Universe world;
  final (String, String) name, alias, talent, article;
  bool matches(String q) => [name, alias, talent, (world.ru, world.en)].any(
    (pair) => _heroKey(pair.$1).contains(q) || _heroKey(pair.$2).contains(q),
  );
}

String _heroQuery(String s) {
  final q = _heroKey(s);
  if ('супергерои'.startsWith(q) || 'superheroes'.startsWith(q) || q == 'герои')
    return '';
  return const {
        'марвел': 'marvel',
        'дс': 'dc',
        'вселеннаяdc': 'dc',
        'ванпанчмэн': 'ванпанчмен',
      }[q] ??
      q;
}

Widget _heroLink(
  BuildContext context,
  bool ru,
  String search, {
  VoidCallback? close,
}) {
  final filter = _heroQuery(search);
  final n = _profiles.where((p) => p.matches(filter)).length;
  if (n == 0) return const SizedBox.shrink();
  return ListTile(
    leading: const Icon(Icons.auto_stories_outlined),
    title: Text(
      ru ? 'Супергерои' : 'Superheroes',
      style: const TextStyle(fontWeight: FontWeight.w700),
    ),
    subtitle: Text(
      filter.isEmpty
          ? (ru ? '$n героя · 6 вселенных' : '$n heroes · 6 universes')
          : (ru ? 'Найдено в справочнике: $n' : 'Profiles found: $n'),
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: () {
      final router = GoRouter.of(context);
      close?.call();
      router.push(
        Uri(
          path: '/varieties/superheroes',
          queryParameters: filter.isEmpty ? null : {'find': search},
        ).toString(),
      );
    },
  );
}

class SuperheroDirectory extends StatefulWidget {
  const SuperheroDirectory({super.key, this.initialQuery = ''});
  final String initialQuery;
  @override
  State<SuperheroDirectory> createState() => _SuperheroDirectoryState();
}

class _SuperheroDirectoryState extends State<SuperheroDirectory> {
  late final query = TextEditingController(text: widget.initialQuery);
  final scroll = ScrollController();
  _Universe? world;
  void refresh(_Universe? next) {
    setState(() => world = next);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  void dispose() {
    query.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    String local((String, String) pair) => ru ? pair.$1 : pair.$2;
    final key = _heroQuery(query.text);
    final found = _profiles
        .where((p) => (world == null || p.world == world) && p.matches(key))
        .toList();
    final theme = Theme.of(context);
    final all = ru ? 'Все вселенные' : 'All universes';
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/varieties');
            }
          },
        ),
        title: Text(ru ? 'Супергерои' : 'Superheroes'),
        actions: const [_VarietyFeedback()],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: TextField(
                    controller: query,
                    onChanged: (_) => refresh(world),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: ru ? 'Имя или способность' : 'Name or ability',
                      suffixIcon: query.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: ru ? 'Очистить' : 'Clear',
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                query.clear();
                                refresh(world);
                              },
                            ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<int>(
                            isExpanded: true,
                            value: world?.index ?? -1,
                            items: [
                              DropdownMenuItem(value: -1, child: Text(all)),
                              for (final w in _Universe.values)
                                DropdownMenuItem(
                                  value: w.index,
                                  child: Text(
                                    w.label(ru),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (i) {
                              if (i != null)
                                refresh(i < 0 ? null : _Universe.values[i]);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('${found.length} / ${_profiles.length}'),
                    ],
                  ),
                ),
                Expanded(
                  child: found.isEmpty
                      ? Center(
                          child: TextButton(
                            onPressed: () {
                              query.clear();
                              refresh(null);
                            },
                            child: Text(
                              ru
                                  ? 'Ничего не найдено · Сбросить'
                                  : 'Nothing found · Reset',
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: scroll,
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 72),
                          itemCount: found.length,
                          itemBuilder: (context, i) {
                            final p = found[i];
                            final number = _profiles.indexOf(p);
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.world.label(ru),
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                          ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      local(p.name),
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      local(p.alias),
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    _HeroPhoto(number, ru),
                                    const SizedBox(height: 12),
                                    Text(
                                      local(p.talent),
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      local(p.article),
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(height: 1.45),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _profiles = <_Profile>[
  _Profile(
    _Universe.marvel,
    ("Человек-паук", "Spider-Man"),
    ("Питер Паркер", "Peter Parker"),
    ("Паучье чутьё", "Spider-sense"),
    (
      "Укус необычного паука дал Питеру способность держаться на стенах и заранее чувствовать опасность. А приборы, которые выстреливают паутиной, в классических комиксах он придумал сам. Поэтому даже посреди погони приходится помнить, сколько смеси осталось в картридже.",
      "A spider bite gave Peter his grip on walls and a warning sense for danger. In the original comics he designed the web-shooters himself. Even in a chase across the rooftops he has to keep track of the fluid in each cartridge.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Железный человек", "Iron Man"),
    ("Тони Старк", "Tony Stark"),
    ("Броня и инженерия", "Powered armour"),
    (
      "Первую броню Старк собрал в плену, чтобы выбраться на свободу. Позже у него появилась целая мастерская костюмов. Для полётов в космос и погружений под воду нужны разные системы, поэтому силуэт героя меняется вместе с задачей.",
      "Stark built his first suit in captivity to escape. Later his workshop filled with specialised models. Space flight and deep-sea dives call for different systems, so even the outline of the armour changes with the mission.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Капитан Америка", "Captain America"),
    ("Стив Роджерс", "Steve Rogers"),
    ("Щит и тактика", "Shield tactics"),
    (
      "До эксперимента с сывороткой суперсолдата Стиву отказывали в приёме в армию из-за слабого здоровья. Знаменитый круглый щит появился у него позже. Роджерс умеет просчитать отскок так, чтобы одним броском обезоружить нескольких противников.",
      "Poor health kept Steve out of the army until the super-soldier experiment. The familiar round shield came later. He can calculate a ricochet well enough to disarm several opponents with one throw.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Тор", "Thor"),
    ("Тор Одинсон", "Thor Odinson"),
    ("Гром и молния", "Thunder and lightning"),
    (
      "В комиксах асгардский бог грома сражается и рядом с Мстителями, и за пределами Земли. На его молот Мьёльнир наложены чары. Чтобы поднять его, одной силы мало. В историях о Джейн Фостер можно увидеть, как молот признаёт другого владельца.",
      "The Asgardian thunder god fights alongside the Avengers and far beyond Earth. An enchantment on Mjolnir makes worthiness matter more than strength. Jane Foster’s adventures show what happens when the hammer accepts another bearer.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Халк", "Hulk"),
    ("Брюс Бэннер", "Bruce Banner"),
    ("Сила и превращение", "Strength and transformation"),
    (
      "В первой истории физик Бэннер спас подростка на полигоне и попал под гамма-излучение. Поначалу превращение происходило с наступлением ночи. Привычная связь между яростью Брюса и появлением Халка закрепилась позднее.",
      "In his first story Banner saved a teenager at a test site and was exposed to gamma radiation. The early transformations came at night. The familiar link between Bruce’s anger and the Hulk’s arrival took shape later.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Чёрная Пантера", "Black Panther"),
    ("Т’Чалла", "T’Challa"),
    ("Обострённые чувства", "Enhanced senses"),
    (
      "В Ваканде титул Чёрной Пантеры переходит от одного защитника страны к другому. Т’Чалла получил обострённые чувства благодаря сердцевидной траве. Для костюма он использует вибраниум, способный поглощать колебания.",
      "Black Panther is a mantle passed between protectors of Wakanda. The heart-shaped herb sharpened T’Challa’s senses. His suit uses vibranium, a metal that absorbs vibrations.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Доктор Стрэндж", "Doctor Strange"),
    ("Стивен Стрэндж", "Stephen Strange"),
    ("Магия и астральная проекция", "Magic and astral projection"),
    (
      "После аварии руки нейрохирурга Стрэнджа утратили прежнюю точность. В поисках лечения он встретил Древнего и стал его учеником. Одно из освоенных искусств позволяет Стивену покидать тело в астральной форме.",
      "An accident cost neurosurgeon Stephen Strange the steady hands his work required. His search for a cure led him to study under the Ancient One. Astral projection lets him leave his physical body behind.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Сорвиголова", "Daredevil"),
    ("Мэтт Мёрдок", "Matt Murdock"),
    ("Радарное чувство", "Radar sense"),
    (
      "Мэтт потерял зрение в детстве, когда спасал человека от грузовика. Обострённый слух и особое радарное чувство помогают ему ориентироваться среди крыш Адской кухни. Днём Мёрдок защищает жителей того же района в суде.",
      "Matt lost his sight as a boy while saving a man from a truck. Acute hearing and a radar sense guide him over the rooftops of Hell’s Kitchen. By day he defends people from the same neighbourhood in court.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Шторм", "Storm"),
    ("Ороро Монро", "Ororo Munroe"),
    ("Управление погодой", "Weather control"),
    (
      "Ороро управляет ветром, осадками и молниями. Для полёта она создаёт воздушные потоки и направляет их под себя. В Людях Икс ей доводилось руководить отрядом даже в период, когда она лишилась способностей.",
      "Ororo controls wind, rain and lightning. To fly she directs air currents beneath her. She has led the X-Men even during a period when she had lost her mutant powers.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Росомаха", "Wolverine"),
    ("Логан", "Logan"),
    ("Регенерация", "Healing factor"),
    (
      "Когти Логана изначально были костяными. Во время эксперимента «Оружие Икс» его скелет покрыли адамантием. Пережить процедуру помогла способность быстро восстанавливать повреждённые ткани.",
      "Logan’s claws began as bone. The Weapon X programme bonded adamantium to his skeleton. His ability to repair damaged tissue helped him survive the procedure.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Циклоп", "Cyclops"),
    ("Скотт Саммерс", "Scott Summers"),
    ("Силовые лучи", "Optic blasts"),
    (
      "Из глаз Скотта вырываются лучи, которые сбивают цель с ног подобно мощному удару. Визор из рубинового кварца помогает дозировать этот поток. В обычной жизни ту же защитную задачу выполняют красные очки.",
      "Scott’s eye beams strike like a physical blow. A ruby-quartz visor lets him control their release. Away from the field he wears red glasses to keep the beams contained.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Мистер Фантастик", "Mister Fantastic"),
    ("Рид Ричардс", "Reed Richards"),
    ("Изменение формы тела", "Elasticity"),
    (
      "Во время космического полёта экипаж Рида подвергся облучению. Каждый из четверых изменился по-своему. Сам Ричардс научился растягивать и уплощать тело, а в лаборатории продолжил заниматься физикой и исследованием других измерений.",
      "Cosmic rays changed each member of Reed’s crew differently. He gained the ability to stretch and flatten his body. Back in the lab he continued studying physics and exploring other dimensions.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Невидимая леди", "Invisible Woman"),
    ("Сью Шторм", "Sue Storm"),
    ("Невидимость и силовые поля", "Invisibility and force fields"),
    (
      "Сью умеет скрывать от глаз и себя, и тех, кто рядом. Позднее она открыла вторую сторону своего дара. Невидимые силовые поля можно сомкнуть вокруг товарища для защиты или вытянуть в платформу над пропастью.",
      "Sue can hide herself and others from view. She later discovered a second use for her powers. An invisible force field can enclose a teammate in a protective bubble or stretch into a platform over a gap.",
    ),
  ),
  _Profile(
    _Universe.marvel,
    ("Человек-факел", "Human Torch"),
    ("Джонни Шторм", "Johnny Storm"),
    ("Полёт и огонь", "Flight and flame"),
    (
      "Младший брат Сью загорается по собственной воле и взлетает, оставляя огненный след. Этим следом Джонни иногда рисует в небе цифру четыре. Так остальные участники Фантастической четвёрки узнают, что пора собираться.",
      "Sue’s younger brother bursts into flame at will and leaves a fiery trail in flight. Johnny sometimes traces a giant four across the sky, a signal for the rest of the Fantastic Four to assemble.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Супермен", "Superman"),
    ("Кларк Кент · Кал-Эл", "Clark Kent · Kal-El"),
    ("Полёт и сверхсила", "Flight and super strength"),
    (
      "На Земле младенца с Криптона вырастила семья Кентов. Под жёлтым солнцем Кларк обрёл целый набор способностей, от полёта до теплового зрения. Работая репортёром в Метрополисе, он часто первым узнаёт о беде ещё до того, как приходится менять костюм.",
      "The Kents raised a baby from Krypton. Under a yellow sun Clark developed powers ranging from flight to heat vision. As a reporter in Metropolis he often hears about trouble before he has to change clothes.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Бэтмен", "Batman"),
    ("Брюс Уэйн", "Bruce Wayne"),
    ("Детективные навыки", "Detective skills"),
    (
      "Расследования в Готэме Брюс ведёт с помощью криминалистики, наблюдательности и техники. В пещере под родовым поместьем он хранит и транспорт, и улики. Важная часть его работы начинается, когда погоня уже закончилась.",
      "Bruce combines forensic science, observation and technology to investigate crimes in Gotham. The cave below his estate houses both vehicles and evidence. Much of his work begins once the chase is over.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Чудо-женщина", "Wonder Woman"),
    ("Диана из Темискиры", "Diana of Themyscira"),
    ("Лассо истины", "Lasso of Truth"),
    (
      "Диана выросла среди амазонок на острове Темискира. Оттуда она принесла в мир людей боевые навыки и стремление разрешать конфликты миром. Её браслеты отражают удары, а золотое лассо заставляет говорить правду.",
      "Diana grew up among the Amazons of Themyscira. She brought both martial training and a commitment to diplomacy to the outside world. Her bracelets deflect attacks and her golden lasso compels truth.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Флэш", "The Flash"),
    ("Барри Аллен", "Barry Allen"),
    ("Сверхскорость", "Super speed"),
    (
      "Барри работал в криминалистической лаборатории, когда молния ударила в шкаф с реактивами. Получив доступ к Силе скорости, он научился управлять даже вибрацией своего тела. Так он может пройти сквозь запертую дверь.",
      "Barry was working in a crime lab when lightning struck a cabinet of chemicals. His connection to the Speed Force lets him control the vibration of his body and pass right through a locked door.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Зелёный Фонарь", "Green Lantern"),
    ("Хэл Джордан", "Hal Jordan"),
    ("Сила воли и кольцо", "Willpower and a power ring"),
    (
      "Лётчик-испытатель Хэл Джордан получил кольцо от инопланетянина Абин Сура. Так он стал одним из стражей космического сектора 2814. Кольцо превращает воображаемые предметы в конструкции из зелёной энергии, от простого щита до самолёта.",
      "Test pilot Hal Jordan inherited a ring from the alien Abin Sur and became a guardian of space sector 2814. The ring turns imagined objects into green energy constructs, from a simple shield to an aircraft.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Аквамен", "Aquaman"),
    ("Артур Карри", "Arthur Curry"),
    ("Связь с морскими обитателями", "Marine telepathy"),
    (
      "Артур связан и с сушей, и с подводной Атлантидой. Давление океанских глубин для него привычно. Телепатическая связь с морскими животными позволяет призвать на помощь тех, кто ориентируется в тёмной воде лучше любого водолаза.",
      "Arthur belongs to both the surface world and Atlantis. His body handles the pressure of the deep ocean. Marine telepathy lets him call on creatures that navigate dark water better than any diver.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Киборг", "Cyborg"),
    ("Виктор Стоун", "Victor Stone"),
    ("Связь с компьютерами", "Machine interface"),
    (
      "После тяжёлой травмы Виктору спасли жизнь кибернетические импланты. Они дают ему возможность подключаться к компьютерным сетям напрямую. Для бывшего спортсмена одна из самых трудных задач состоит в том, чтобы заново привыкнуть к собственному телу.",
      "Cybernetic implants saved Victor’s life after a devastating injury. They let him connect directly to computer networks. For the former athlete, learning to feel at home in his changed body is a challenge of its own.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Зелёная Стрела", "Green Arrow"),
    ("Оливер Куин", "Oliver Queen"),
    ("Стрельба из лука", "Archery"),
    (
      "После кораблекрушения Оливеру пришлось добывать еду с помощью лука. Вернувшись домой, он превратил навык выживания в способ защищать город. В его колчане встречаются стрелы с тросом, сетью и даже боксёрской перчаткой.",
      "Stranded after a shipwreck, Oliver took up archery to find food. Back home he put that skill to work protecting his city. His trick arrows have carried cables, nets and even a boxing glove.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Чёрная Канарейка", "Black Canary"),
    ("Дина Лэнс", "Dinah Lance"),
    ("Звуковой удар", "Sonic cry"),
    (
      "Дина умеет направить голос так, что звуковая волна выбивает двери. В тесном помещении, где рядом союзники, такой приём опасен. Здесь ей пригодятся годы тренировок по рукопашному бою и опыт работы в команде «Хищные птицы».",
      "Dinah can focus her voice into a sonic wave strong enough to knock down a door. In close quarters with allies nearby she can rely on years of martial arts training and experience with the Birds of Prey.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Затанна", "Zatanna"),
    ("Затанна Затара", "Zatanna Zatara"),
    ("Заклинания наоборот", "Backwards spells"),
    (
      "По примеру отца Затанна выступает на сцене как иллюзионистка. Зрителю трудно угадать, где заканчивается ловкость рук и начинается настоящая магия. Один из её излюбленных способов наложить чары — произнести слова задом наперёд.",
      "Like her father, Zatanna performs stage illusions. The audience has a hard time telling where sleight of hand ends and actual magic begins. She often casts spells by saying words backwards.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Найтвинг", "Nightwing"),
    ("Дик Грейсон", "Dick Grayson"),
    ("Акробатика", "Acrobatics"),
    (
      "Детство Дика прошло под куполом цирка в семье воздушных гимнастов. Он первым помогал Бэтмену под именем Робин, а позже взял собственное имя. В Бладхейвене его легко узнать по паре коротких боевых палочек.",
      "Dick grew up in a family of trapeze artists. He became Batman’s first Robin before adopting an identity of his own. In Blüdhaven his paired escrima sticks are a giveaway.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Супергёрл", "Supergirl"),
    ("Кара Зор-Эл", "Kara Zor-El"),
    ("Криптонские способности", "Kryptonian powers"),
    (
      "Кара приходится Кал-Элу двоюродной сестрой. В отличие от него она успела вырасти на Криптоне и помнит родной мир. На Земле ей приходится одновременно привыкать к новой культуре и осваивать силу, которую даёт жёлтое солнце.",
      "Kara is Kal-El’s cousin. She spent enough of her childhood on Krypton to remember their lost home. On Earth she has to learn a new culture while adapting to the powers granted by a yellow sun.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Марсианский Охотник", "Martian Manhunter"),
    ("Дж’онн Дж’онзз", "J’onn J’onzz"),
    ("Телепатия и смена облика", "Telepathy and shapeshifting"),
    (
      "Дж’онн может принять человеческий облик и долгое время работал детективом под именем Джон Джонс. В Лиге справедливости особенно полезна его телепатия. С её помощью товарищи обмениваются мыслями, даже когда говорить вслух опасно.",
      "J’onn can take human form and worked as a detective under the name John Jones. In the Justice League his telepathy lets teammates exchange thoughts when speaking aloud would give them away.",
    ),
  ),
  _Profile(
    _Universe.dc,
    ("Шазам", "Shazam"),
    ("Билли Бэтсон", "Billy Batson"),
    ("Волшебное превращение", "Magical transformation"),
    (
      "Стоит Билли выкрикнуть волшебное слово, как молния превращает его во взрослого героя. В английском написании этого слова зашифрованы имена шести покровителей. Например, первая буква напоминает о мудрости Соломона, а последняя — о скорости Меркурия.",
      "When Billy calls out a magic word, lightning transforms him into an adult champion. Its six letters stand for six patrons. The first recalls the wisdom of Solomon and the last the speed of Mercury.",
    ),
  ),
  _Profile(
    _Universe.academy,
    ("Деку", "Deku"),
    ("Идзуку Мидория", "Izuku Midoriya"),
    ("Один за всех", "One For All"),
    (
      "Идзуку с детства заполнял тетради наблюдениями за профессиональными героями, хотя сам родился без причуды. Получив силу от Всемогущего, он столкнулся с неожиданной проблемой. Телу пришлось долго учиться выдерживать даже часть этой мощи.",
      "Born without a Quirk, Izuku filled notebooks with observations about professional heroes. When All Might passed on his power, Izuku faced a new challenge. His body needed training to withstand even a fraction of it.",
    ),
  ),
  _Profile(
    _Universe.academy,
    ("Кацуки Бакуго", "Katsuki Bakugo"),
    ("Динамайт", "Dynamight"),
    ("Взрыв", "Explosion"),
    (
      "Ладони Кацуки выделяют пот, который он может взрывать. Направив взрыв назад, Бакуго резко ускоряется в воздухе. Большие наручи на его костюме накапливают пот, чтобы подготовить особенно мощный залп.",
      "Katsuki can ignite the sweat from his palms. A blast behind him propels him through the air. His large gauntlets store sweat for a particularly powerful discharge.",
    ),
  ),
  _Profile(
    _Universe.academy,
    ("Сёто Тодороки", "Shoto Todoroki"),
    ("Сёто", "Shoto"),
    ("Огонь и лёд", "Fire and ice"),
    (
      "Правая половина тела Сёто создаёт лёд, а левая испускает пламя. Если слишком долго пользоваться одной стороной, организм переохладится или перегреется. Чередовать стихии ему приходится даже ради собственного самочувствия.",
      "Shoto produces ice on his right side and flames on his left. Relying on one side for too long can chill or overheat him. Alternating the two helps him regulate his temperature.",
    ),
  ),
  _Profile(
    _Universe.academy,
    ("Уравити", "Uravity"),
    ("Очако Урарака", "Ochaco Uraraka"),
    ("Невесомость", "Zero Gravity"),
    (
      "Коснувшись предмета подушечками пальцев, Очако делает его невесомым. Чтобы отменить эффект, она соединяет кончики пальцев обеих рук. Способность пригодилась бы и в семейном строительном бизнесе, где приходится поднимать тяжёлые материалы.",
      "Ochaco makes things weightless with her fingertip pads. Touching her fingertips together releases the effect. Her power would also come in handy lifting heavy materials for her family’s construction business.",
    ),
  ),
  _Profile(
    _Universe.academy,
    ("Фроппи", "Froppy"),
    ("Цую Асуи", "Tsuyu Asui"),
    ("Способности лягушки", "Frog abilities"),
    (
      "Цую далеко прыгает, ловко плавает и цепляется за стены. Длинным языком она может подхватить товарища и вытащить его из воды. Сходство с лягушкой приносит и неудобства, ведь на сильном холоде Цую клонит в спячку.",
      "Tsuyu leaps, swims and clings to walls. She can reach a teammate with her long tongue and pull them out of the water. Her resemblance to a frog has a drawback too. Extreme cold can send her into hibernation.",
    ),
  ),
  _Profile(
    _Universe.academy,
    ("Инжениум", "Ingenium"),
    ("Тэнъя Иида", "Tenya Iida"),
    ("Двигатели в ногах", "Engine"),
    (
      "Из икр Тэнъи выступают выхлопные трубы. Спрятанные в ногах двигатели позволяют ему резко ускориться и первым добраться до пострадавшего. Геройское имя он унаследовал от старшего брата Тэнсэя.",
      "Exhaust pipes protrude from Tenya’s calves. The engines in his legs give him the acceleration to reach someone in danger quickly. He inherited his hero name from his older brother Tensei.",
    ),
  ),
  _Profile(
    _Universe.academy,
    ("Креати", "Creati"),
    ("Момо Яоёродзу", "Momo Yaoyorozu"),
    ("Создание предметов", "Creation"),
    (
      "Момо превращает запасы липидов в собственном теле в неживые предметы. Для этого нужно представлять их молекулярное строение. Поэтому учебник химии для неё так же важен, как тренировки на полигоне.",
      "Momo converts lipids in her body into nonliving objects. She has to understand their molecular structure first. A chemistry textbook is as valuable to her as time on the training ground.",
    ),
  ),
  _Profile(
    _Universe.academy,
    ("Цукуёми", "Tsukuyomi"),
    ("Фумикагэ Токоями", "Fumikage Tokoyami"),
    ("Тёмная тень", "Dark Shadow"),
    (
      "Из тела Фумикагэ выходит похожее на птицу существо со своим характером. Оно может тянуться к удалённым целям и прикрывать хозяина. В темноте его сила растёт, но удерживать такого напарника под контролем становится труднее.",
      "A birdlike being with a mind of its own emerges from Fumikage’s body. It reaches distant targets and shields him. Darkness strengthens his partner but makes it harder to keep under control.",
    ),
  ),
  _Profile(
    _Universe.punch,
    ("Сайтама", "Saitama"),
    ("Лысый Плащ", "Caped Baldy"),
    ("Сокрушительный удар", "Overwhelming strength"),
    (
      "Сайтама взялся за геройство ради удовольствия. Теперь большинство боёв заканчивается с первого удара, и ему отчаянно не хватает настоящего соперника. Зато за пределами поля боя даже обычная распродажа в супермаркете способна его взволновать.",
      "Saitama took up hero work for fun. Most fights now end in a single punch and he misses the thrill of a real challenge. Away from battle even a supermarket sale can get him genuinely excited.",
    ),
  ),
  _Profile(
    _Universe.punch,
    ("Генос", "Genos"),
    ("Демон-киборг", "Demon Cyborg"),
    ("Кибернетические орудия", "Cybernetic weapons"),
    (
      "Генос стал учеником Сайтамы после встречи с Девушкой-комаром. В руках киборга скрыты мощные пушки. Когда очередное сражение оставляет от него лишь часть корпуса, доктор Кусэно возвращает его в строй с новыми деталями.",
      "Genos became Saitama’s student after the encounter with Mosquito Girl. Powerful cannons are built into his arms. When a battle leaves his body in pieces, Dr Kuseno repairs and upgrades him.",
    ),
  ),
  _Profile(
    _Universe.punch,
    ("Тацумаки", "Tatsumaki"),
    ("Ужасный Торнадо", "Terrible Tornado"),
    ("Телекинез", "Telekinesis"),
    (
      "Тацумаки способна поднять в воздух обломки зданий и направить их на противника. С помощью той же психической силы она летает и создаёт барьеры. Несмотря на миниатюрный рост, в семье сестёр-экстрасенсов она старшая.",
      "Tatsumaki can lift the rubble of entire buildings and hurl it at an enemy. The same psychic ability lets her fly and raise barriers. Despite her small stature she is the older of the two psychic sisters.",
    ),
  ),
  _Profile(
    _Universe.punch,
    ("Фубуки", "Fubuki"),
    ("Адская Метель", "Hellish Blizzard"),
    ("Психические вихри", "Psychic whirlwinds"),
    (
      "Младшая сестра Тацумаки поднимает потоки воздуха и закручивает в них обломки. В Ассоциации героев она собрала вокруг себя группу «Метель». Фубуки делает ставку на связи и численность команды, пока её сестра предпочитает действовать одна.",
      "Tatsumaki’s younger sister whips up gusts and spins debris inside them. She formed the Blizzard Group within the Hero Association. Fubuki cultivates allies while her sister usually works alone.",
    ),
  ),
  _Profile(
    _Universe.punch,
    ("Бэнг", "Bang"),
    ("Серебряный Клык", "Silver Fang"),
    ("Боевые искусства", "Martial arts"),
    (
      "Бэнг руководит школой боевых искусств. Плавные движения его стиля позволяют отвести удар и обратить силу соперника против него самого. Один из самых талантливых учеников мастера, Гароу, впоследствии объявил охоту на героев.",
      "Bang runs a martial arts dojo. His flowing movements redirect a blow and turn an opponent’s strength against them. One of his most gifted students, Garou, later began hunting heroes.",
    ),
  ),
  _Profile(
    _Universe.punch,
    ("Бесправный Ездок", "Mumen Rider"),
    ("Велосипедист справедливости", "Cyclist for Justice"),
    ("Выносливость и отвага", "Endurance and courage"),
    (
      "Этот герой добирается на вызовы на велосипеде. У него нет ни бронированного корпуса Геноса, ни силы Сайтамы. Когда Глубоководный король добирается до убежища гражданских, Ездок всё равно выходит против него, выигрывая время для спасения людей.",
      "He pedals to emergencies on a bicycle, without Genos’s armour or Saitama’s strength. When the Deep Sea King reaches a civilian shelter, the cyclist faces him anyway and buys time for help to arrive.",
    ),
  ),
  _Profile(
    _Universe.pixar,
    ("Мистер Исключительный", "Mr. Incredible"),
    ("Боб Парр", "Bob Parr"),
    ("Сверхсила", "Super strength"),
    (
      "Боб способен остановить поезд и в одиночку поднять машину. После запрета на деятельность супергероев ему приходится устроиться в страховую компанию. Привычка помогать людям остаётся и там, к большому раздражению начальника.",
      "Bob can stop a train and lift a car on his own. A ban on hero work lands him at an insurance company. His habit of helping people follows him there, much to his manager’s annoyance.",
    ),
  ),
  _Profile(
    _Universe.pixar,
    ("Эластика", "Elastigirl"),
    ("Хелен Парр", "Helen Parr"),
    ("Растяжение тела", "Elasticity"),
    (
      "Хелен меняет форму тела под задачу. Спасая детей над океаном, она сначала превращается в парашют, а уже на воде служит лодкой. Во втором фильме именно ей предлагают вернуть супергероям доверие публики.",
      "Helen adapts her shape to each emergency. Rescuing her children over the ocean, she becomes a parachute and then a boat. In the sequel she is chosen to restore public confidence in superheroes.",
    ),
  ),
  _Profile(
    _Universe.pixar,
    ("Фиалка Парр", "Violet Parr"),
    ("Старшая дочь Парров", "Eldest Parr child"),
    ("Невидимость и защитные поля", "Invisibility and force fields"),
    (
      "Поначалу Фиалка прячется за длинной чёлкой и буквально исчезает от смущения. Но силовые поля дают ей возможность прикрывать и других. Вместе с братом она превращает защитный пузырь в катящийся шар.",
      "At first Violet hides behind her hair and literally disappears when embarrassed. Her force fields let her protect others. With her brother running inside, a protective bubble becomes a rolling vehicle.",
    ),
  ),
  _Profile(
    _Universe.pixar,
    ("Шастик Парр", "Dash Parr"),
    ("Дэшилл Парр", "Dashiell Parr"),
    ("Сверхскорость", "Super speed"),
    (
      "Шастик мечтает участвовать в школьных соревнованиях, но обычный забег может выдать секрет семьи. На острове он наконец получает простор для разгона. Убегая от преследователей, мальчик обнаруживает, что может бежать прямо по воде.",
      "Dash wants to compete at school, but a race could expose the family secret. On the island he finally has room to run. Fleeing his pursuers, he discovers he can race across the surface of water.",
    ),
  ),
  _Profile(
    _Universe.pixar,
    ("Джек-Джек", "Jack-Jack"),
    ("Джек-Джек Парр", "Jack-Jack Parr"),
    ("Множество превращений", "Multiple transformations"),
    (
      "Родители долго считают младшего сына единственным обычным ребёнком в семье. Оказывается, малыш умеет вспыхивать, проходить сквозь стены и создавать собственные копии. Во втором фильме почти весь этот арсенал достаётся одному еноту.",
      "His parents initially think their youngest is the family’s only ordinary child. He can catch fire, pass through walls and make copies of himself. In the sequel a single raccoon encounters much of that arsenal.",
    ),
  ),
  _Profile(
    _Universe.pixar,
    ("Фреон", "Frozone"),
    ("Люциус Бест", "Lucius Best"),
    ("Создание льда", "Ice creation"),
    (
      "Друг Боба замораживает влагу из окружающего воздуха. Он прокладывает дорожку прямо перед собой и скользит по ней высоко над улицей. В горящем здании жара и сухой воздух лишают Люциуса привычного запаса воды.",
      "Bob’s friend freezes moisture in the air, laying a track ahead of himself to skate high above the street. In a burning building heat and dry air cut him off from his usual water supply.",
    ),
  ),
  _Profile(
    _Universe.turtles,
    ("Леонардо", "Leonardo"),
    ("Лео", "Leo"),
    ("Парные катаны", "Twin katanas"),
    (
      "В мультсериале 1987 года Леонардо носит синюю повязку и сражается двумя мечами. Обычно именно он пытается организовать братьев, когда у каждого уже есть собственный план. Своё имя Лео получил в честь Леонардо да Винчи.",
      "In the 1987 cartoon Leonardo wears blue and carries two swords. He usually has to organise his brothers when each already has a plan of his own. His namesake is Leonardo da Vinci.",
    ),
  ),
  _Profile(
    _Universe.turtles,
    ("Рафаэль", "Raphael"),
    ("Раф", "Raph"),
    ("Парные сай", "Twin sai"),
    (
      "У Рафа красная повязка и два сай. У каждого из этих коротких орудий есть центральный стержень и два боковых зубца, между которыми можно поймать чужой клинок. В мультсериале 1987 года Раф особенно любит подшучивать над происходящим.",
      "Raph wears red and carries two sai. Each has a central shaft and two side prongs that can catch a blade. In the 1987 cartoon Raph is particularly fond of sarcastic asides.",
    ),
  ),
  _Profile(
    _Universe.turtles,
    ("Донателло", "Donatello"),
    ("Донни", "Donnie"),
    ("Шест бо и изобретения", "Bo staff and inventions"),
    (
      "Брат в фиолетовой повязке отвечает за технику. Пока остальные тренируются, Донни может собирать очередное устройство для связи или чинить транспорт команды. В бою изобретатель предпочитает один из самых простых инструментов — длинный деревянный шест.",
      "The brother in purple is the team’s engineer. While the others train, Donnie might build a communicator or repair a vehicle. In combat the inventor favours a much simpler tool, a long wooden staff.",
    ),
  ),
  _Profile(
    _Universe.turtles,
    ("Микеланджело", "Michelangelo"),
    ("Майки", "Mikey"),
    ("Нунчаки", "Nunchucks"),
    (
      "Оранжевая повязка и нунчаки помогают узнать Майки в классическом мультсериале. Он подхватил словечки сёрферов и любит придумывать необычные начинки для пиццы. Его имя напоминает об итальянском скульпторе, создавшем «Давида».",
      "The orange mask and nunchucks identify Mikey in the classic cartoon. He borrows surfer slang and loves unusual pizza toppings. His name recalls the Italian sculptor who carved David.",
    ),
  ),
];

class _HeroPhoto extends StatelessWidget {
  const _HeroPhoto(this.number, this.ru);
  final int number;
  final bool ru;
  @override
  Widget build(BuildContext context) {
    final credit = photoCredits[number];
    final generated = credit[2].isEmpty;
    final (align, zoom) = switch (number) {
      39 => (const Alignment(.85, -.32), 1.5),
      44 => (const Alignment(.41, -.26), 1.9),
      45 => (const Alignment(.04, .64), 2.25),
      46 => (const Alignment(-.47, -.1), 1.45),
      48 => (const Alignment(.52, -.16), 1.35),
      50 => (const Alignment(-.8, -.16), 1.75),
      51 => (const Alignment(.96, -.53), 2.3),
      27 => (const Alignment(-.6, -.54), 1.15),
      _ => (const Alignment(0, -.57), 1.0),
    };
    final caption = generated
        ? (number == 40
              ? (ru
                    ? 'ИИ-иллюстрация · Зал Бэнга'
                    : 'AI illustration · Bang’s dojo')
              : (ru
                    ? 'ИИ-иллюстрация · Велосипед Ездока'
                    : 'AI illustration · Rider’s bicycle'))
        : '${ru ? "Косплей" : "Cosplay"} · ${credit[0]} · ${credit[1]}';
    final name = ru ? _profiles[number].name.$1 : _profiles[number].name.$2;
    void showFull() => showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(title: Text(name), leading: const CloseButton()),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: InteractiveViewer(
                    maxScale: 5,
                    child: Center(
                      child: FutureBuilder(
                        future: AlbumFrame.source(number),
                        builder: (context, s) => s.hasData
                            ? Image(image: s.requireData, fit: BoxFit.contain)
                            : const CircularProgressIndicator(),
                      ),
                    ),
                  ),
                ),
                Text(caption, textAlign: TextAlign.center),
                if (!generated) ...[
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => launchUrl(Uri.parse(credit[2])),
                        child: const Text('Wikimedia Commons'),
                      ),
                      TextButton(
                        onPressed: credit[3].isEmpty
                            ? null
                            : () => launchUrl(Uri.parse(credit[3])),
                        child: Text(credit[1]),
                      ),
                    ],
                  ),
                  Text(
                    ru
                        ? 'На карточке показан фрагмент. Здесь фото целиком.'
                        : 'Card preview cropped. Full photo shown here.',
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
    return Column(
      children: [
        Center(
          child: Semantics(
            label: name,
            button: true,
            child: InkWell(
              onTap: showFull,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox.square(
                  dimension: 280,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      AlbumFrame(number, focus: align, zoom: zoom),
                      Positioned(
                        right: 6,
                        bottom: 6,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: .7),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(Icons.zoom_in, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          caption,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
