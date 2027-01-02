import 'dart:async';

import 'album_frame.dart';
import 'glass.dart';
import 'quiz_theme.dart';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
part 'after_midnight_ai.dart';
part 'after_midnight_rounds.dart';

class MidnightQuestion {
  const MidnightQuestion(this.prompt, this.options, this.joke);
  final String prompt, joke;
  final List<String> options;
}

class MidnightPair {
  const MidnightPair(this.ru, this.en, {this.tile});
  final int? tile;
  final MidnightQuestion ru, en;
}

class MidnightRound {
  const MidnightRound(
    this.ru,
    this.en,
    this.hintRu,
    this.hintEn,
    this.cards, {
    this.album,
    this.albumEn,
    this.reveal = false,
    this.contest = false,
  });

  /// Contact sheet in frame.bin that the cards' tiles point to.
  final int? album;

  /// Separate sheet for English, when the two languages need other pictures.
  final int? albumEn;

  /// Show the picture only after the answer, when it would give it away.
  final bool reveal;

  /// A live contest: the players, not the app, decide who gets the point.
  final bool contest;
  final String ru, en, hintRu, hintEn;
  final List<MidnightPair> cards;
}

const _gold = Color(0xffffd486);
const _panel = Color(0xff1c3553);
const _cat = 'assets/quizipedia/nye.webp';
bool _ru(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ru';

class MidnightBanner extends StatelessWidget {
  const MidnightBanner({super.key, this.intro = false});
  final bool intro;
  @override
  Widget build(BuildContext context) {
    final ru = _ru(context);
    final label = ru ? 'После курантов' : 'After midnight';
    final contests = midnightRounds.where((r) => r.contest).length;
    final quizzes = midnightRounds.length - contests;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: Material(
        color: _panel,
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          color: Color(0xfff3f8ff),
        ),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _gold, width: 1.5),
        ),
        child: InkWell(
          onTap: intro ? null : () => context.push('/after-midnight'),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  _cat,
                  width: intro ? 110 : 86,
                  height: intro ? 110 : 86,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ru ? 'НОВОГОДНЯЯ ИГРА' : 'NEW YEAR’S PARTY',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                          color: _gold,
                        ),
                      ),
                      Text(
                        label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 19,
                        ),
                      ),
                      Text(
                        ru
                            ? '$quizzes квизов и $contests конкурса'
                            : '$quizzes quizzes · $contests contests',
                        style: const TextStyle(
                          color: Color(0xffc1daef),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!intro)
                const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(Icons.arrow_forward_rounded, color: _gold),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class MidnightParty extends StatefulWidget {
  const MidnightParty({super.key});
  @override
  State<MidnightParty> createState() => _PartyState();
}

class _PartyState extends State<MidnightParty> {
  bool teams = false;
  final score = [0, 0];
  final scroll = ScrollController();
  final played = <int>{};
  int? selected, choice;
  bool hidden = false;
  int turn = 0;
  Timer? clock;
  int? left;
  List<MidnightPair> deck = [];
  List<int> order = [];
  String t(String ru, String en) => _ru(context) ? ru : en;
  @override
  void dispose() {
    clock?.cancel();
    scroll.dispose();
    super.dispose();
  }

  void top() {
    clock?.cancel();
    left = null;
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  bool get contest => selected != null && midnightRounds[selected!].contest;
  bool get versus => teams || contest;

  void countdown() {
    clock?.cancel();
    setState(() => left = 60);
    clock = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => left = left! - 1);
      if (left == 0) timer.cancel();
    });
  }

  void start(int index) {
    top();
    setState(() {
      selected = index;
      turn = 0;
      choice = null;
      hidden = false;
      score[0] = score[1] = 0;
      deck = [...midnightRounds[index].cards]..shuffle();
      if (contest) deck = deck.take(10).toList();
      order = [0, 1, 2, 3]..shuffle();
    });
  }

  void menu() {
    top();
    setState(() => selected = null);
  }

  void answer(int value) {
    if (choice != null) return;
    clock?.cancel();
    setState(() {
      choice = value;
      if (contest) {
        if (value < 2) score[value]++;
      } else if (value == 0) {
        score[teams ? turn % 2 : 0]++;
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && scroll.hasClients)
        scroll.animateTo(
          scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
    });
  }

  void next() {
    top();
    setState(() {
      turn++;
      choice = null;
      hidden = false;
      order.shuffle();
      if (turn == deck.length) played.add(selected!);
    });
  }

  String team(int i) =>
      i == 0 ? t('Мандарины', 'Tangerines') : t('Хлопушки', 'Poppers');
  Widget title(String s) => Text(
    s,
    style: const TextStyle(
      fontSize: 22,
      height: 1.25,
      fontWeight: FontWeight.w800,
    ),
  );
  Widget action(String label, VoidCallback fn) => FilledButton(
    onPressed: fn,
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
    child: Text(label, textAlign: TextAlign.center),
  );
  @override
  Widget build(BuildContext context) {
    final round = selected == null ? null : midnightRounds[selected!];
    final ru = _ru(context);
    return PopScope(
      canPop: round == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && selected != null) menu();
      },
      // A night party keeps the night palette in the light theme too.
      child: Theme(
        data: quizTheme(Brightness.dark),
        child: Scaffold(
          appBar: AppBar(
            leading: BackButton(
              onPressed: () {
                if (round != null) {
                  menu();
                  return;
                }
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/quizipedia');
                }
              },
            ),
            title: Text(
              round == null
                  ? t('Новогодние квизы', 'New Year quizzes')
                  : ru
                  ? round.ru
                  : round.en,
            ),
          ),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: SingleChildScrollView(
                  controller: scroll,
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 32),
                  child: GlassPanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: round == null
                          ? [
                              const MidnightBanner(intro: true),
                              const SizedBox(height: 12),
                              SegmentedButton<bool>(
                                showSelectedIcon: false,
                                segments: [
                                  ButtonSegment(
                                    value: false,
                                    icon: const Icon(Icons.person_outline),
                                    label: Text(t('В одиночку', 'Solo')),
                                  ),
                                  ButtonSegment(
                                    value: true,
                                    icon: const Icon(Icons.groups_outlined),
                                    label: Text(t('Две команды', 'Two teams')),
                                  ),
                                ],
                                selected: {teams},
                                onSelectionChanged: (s) =>
                                    setState(() => teams = s.single),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                child: Text(
                                  teams
                                      ? t(
                                          'Читайте вслух и передавайте телефон после каждого ответа. По 10 ходов на команду.',
                                          'Read aloud and pass the phone after each answer. Ten turns per team.',
                                        )
                                      : t(
                                          'По 20 вопросов без таймера. После каждого ответа — шутка от кота.',
                                          'Twenty questions each. No timer. The cat gets the last word.',
                                        ),
                                ),
                              ),
                              for (final (i, r) in midnightRounds.indexed) ...[
                                if (i == 0 ||
                                    r.contest != midnightRounds[i - 1].contest)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: 6,
                                      bottom: 10,
                                    ),
                                    child: title(
                                      r.contest
                                          ? t(
                                              'Конкурсы для компании',
                                              'Party contests',
                                            )
                                          : t('Квизы', 'Quizzes'),
                                    ),
                                  ),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Material(
                                    borderRadius: BorderRadius.circular(18),
                                    color: _panel,
                                    clipBehavior: Clip.antiAlias,
                                    child: ListTile(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 6,
                                          ),
                                      leading: Icon(
                                        [
                                          Icons.accessibility_new_rounded,
                                          Icons.edit_note_rounded,
                                          Icons.sign_language_outlined,
                                          Icons.movie_outlined,
                                          Icons.bug_report_outlined,
                                          Icons.celebration_outlined,
                                          Icons.smart_toy_outlined,
                                          Icons.menu_book_outlined,
                                          Icons.music_note_outlined,
                                          Icons.face_outlined,
                                          Icons.photo_camera_outlined,
                                          Icons.theater_comedy_outlined,
                                          Icons.forum_outlined,
                                          Icons.sports_score_rounded,
                                          Icons.translate_rounded,
                                          Icons.graphic_eq_rounded,
                                          Icons.search,
                                          Icons.public,
                                          Icons.record_voice_over_outlined,
                                          Icons.work_outline,
                                          Icons.headset_mic_outlined,
                                          Icons.edit_outlined,
                                        ][i],
                                        color: _gold,
                                      ),
                                      title: Text(
                                        ru ? r.ru : r.en,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      subtitle: Text(ru ? r.hintRu : r.hintEn),
                                      trailing: Icon(
                                        played.contains(i)
                                            ? Icons.check_circle_outline
                                            : Icons.chevron_right,
                                      ),
                                      onTap: () => start(i),
                                    ),
                                  ),
                                ),
                              ],
                            ]
                          : turn == deck.length
                          ? results()
                          : question(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> question() {
    final q = _ru(context) ? deck[turn].ru : deck[turn].en;
    final done = choice != null;
    final round = midnightRounds[selected!];
    final memory = round == memoryRound;
    final tile = deck[turn].tile;
    final preview = memory && !hidden;
    final secret = round == mimeRound && !hidden;
    final photo = tile == null
        ? null
        : Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox.square(
                dimension: round.contest
                    ? 300
                    : preview
                    ? 260
                    : 190,
                child: AlbumFrame(
                  _ru(context) ? round.album! : round.albumEn ?? round.album!,
                  tile: tile,
                ),
              ),
            ),
          );
    return [
      const SizedBox(height: 14),
      LinearProgressIndicator(
        value: (turn + (done ? 1 : 0)) / deck.length,
        color: _gold,
        borderRadius: BorderRadius.circular(8),
        minHeight: 6,
      ),
      const SizedBox(height: 14),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 10,
        children: [
          Text('${turn + 1} / ${deck.length}'),
          Text(
            versus
                ? '${team(0)} ${score[0]}  ·  ${team(1)} ${score[1]}'
                : t('Очки · ${score[0]}', 'Score · ${score[0]}'),
            style: const TextStyle(color: _gold, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      if (teams && !contest)
        Padding(
          padding: const EdgeInsets.only(top: 15),
          child: Text(
            t('Отвечают «${team(turn % 2)}»', '${team(turn % 2)} to play'),
            style: const TextStyle(color: _gold, fontSize: 17),
          ),
        ),
      const SizedBox(height: 16),
      if (contest) ...[
        Text(_ru(context) ? round.hintRu : round.hintEn),
        const SizedBox(height: 14),
      ],
      if (secret) ...[
        title(
          t(
            'Ведущего выбирают «${team(turn % 2)}»',
            '${team(turn % 2)} choose an actor',
          ),
        ),
        const SizedBox(height: 20),
        action(t('Я ведущий, показать', 'I am the actor, show me'), () {
          setState(() => hidden = true);
        }),
      ] else if (preview) ...[
        title(t('Запомните детали снимка', 'Remember the details')),
        const SizedBox(height: 12),
        photo!,
        const SizedBox(height: 14),
        action(t('Спрятать и узнать вопрос', 'Hide and reveal question'), () {
          top();
          setState(() => hidden = true);
        }),
      ] else ...[
        if (!memory && !round.reveal && photo != null) ...[
          photo,
          const SizedBox(height: 12),
        ],
        title(q.prompt),
        const SizedBox(height: 20),
        if (contest && !done) ...[
          if (left == null)
            action(t('Запустить минуту', 'Start the minute'), countdown)
          else
            Center(
              child: title(
                left == 0 ? t('Время!', 'Time!') : t('$left с', '$left s'),
              ),
            ),
          const SizedBox(height: 18),
          Text(t('Кому очко?', 'Who gets the point?')),
          const SizedBox(height: 8),
          for (final i in [0, 1, 2])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                key: ValueKey('point-$i'),
                onPressed: () => answer(i),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(i < 2 ? team(i) : t('Никому', 'Nobody')),
              ),
            ),
        ],
        for (final i in contest ? const <int>[] : order)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: done && i == 0
                  ? const Color(0xff135441)
                  : choice == i
                  ? const Color(0xff713543)
                  : _panel,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                key: ValueKey('answer-$i'),
                onTap: done ? null : () => answer(i),
                title: Text(
                  q.options[i],
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: done && i == 0
                    ? const Icon(Icons.check_circle_outline)
                    : choice == i
                    ? const Icon(Icons.cancel_outlined)
                    : null,
              ),
            ),
          ),
        if (done) ...[
          if (memory || round.reveal) ...[const SizedBox(height: 10), photo!],
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(radius: 25, backgroundImage: AssetImage(_cat)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contest
                          ? choice == 2
                                ? t('Очко забирает кот', 'The cat takes it')
                                : t(
                                    'Очко: «${team(choice!)}»',
                                    'Point to ${team(choice!)}',
                                  )
                          : choice == 0
                          ? t('В точку!', 'Spot on!')
                          : t(
                              'Ответ — ${q.options.first}',
                              'Answer — ${q.options.first}',
                            ),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _gold,
                      ),
                    ),
                    Text(q.joke),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          action(
            turn + 1 == deck.length
                ? t('Итоги', 'Results')
                : teams && !contest
                ? t(
                    'Передать ход · ${team((turn + 1) % 2)}',
                    'Pass to ${team((turn + 1) % 2)}',
                  )
                : t('Дальше', 'Next'),
            next,
          ),
        ],
      ],
    ];
  }

  List<Widget> results() {
    final n = score.first;
    final remaining = List.generate(midnightRounds.length, (i) => i)
        .where(
          (i) => !played.contains(i) && midnightRounds[i].contest == contest,
        )
        .firstOrNull;
    return [
      const SizedBox(height: 24),
      const Center(
        child: CircleAvatar(radius: 68, backgroundImage: AssetImage(_cat)),
      ),
      const SizedBox(height: 24),
      Center(
        child: title(
          versus
              ? n == score.last
                    ? t('Ничья!', 'Draw!')
                    : t(
                        'Победили «${team(n > score.last ? 0 : 1)}»!',
                        '${team(n > score.last ? 0 : 1)} win!',
                      )
              : n == deck.length
              ? t('Кот снимает корону!', 'The cat bows to you!')
              : n * 2 >= deck.length
              ? t('Можно вести корпоратив!', 'You can host the party!')
              : t(
                  'Зато салат под присмотром!',
                  'At least the snacks are safe!',
                ),
        ),
      ),
      const SizedBox(height: 12),
      Center(
        child: Text(
          versus
              ? '${team(0)}  $n  :  ${score.last}  ${team(1)}'
              : '$n / ${deck.length}',
          style: const TextStyle(
            fontSize: 20,
            color: _gold,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const SizedBox(height: 28),
      if (remaining != null)
        action(
          t(
            'Дальше · ${midnightRounds[remaining].ru}',
            'Next · ${midnightRounds[remaining].en}',
          ),
          () => start(remaining),
        ),
      OutlinedButton(
        onPressed: () => start(selected!),
        child: Text(t('Сыграть ещё раз', 'Play again')),
      ),
      TextButton(onPressed: menu, child: Text(t('Все раунды', 'All rounds'))),
    ];
  }
}
