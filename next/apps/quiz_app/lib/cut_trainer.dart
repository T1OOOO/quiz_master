part of 'main.dart';

/// A small, deliberately conservative anatomical guide.  It teaches the
/// broad commercial regions, not an imaginary exact location for every
/// branded steak name (which varies between butchers and countries).
class _CutTrainer extends StatefulWidget {
  const _CutTrainer({required this.kind, required this.ru});

  final String kind;
  final bool ru;

  @override
  State<_CutTrainer> createState() => _CutTrainerState();
}

/// Kept public solely so the independent widget test can enter this private
/// part-library screen without coupling the test to the reader route.
Widget buildCutTrainerForTest({String kind = 'steaks', bool ru = true}) =>
    _CutTrainer(kind: kind, ru: ru);

class _CutTrainerState extends State<_CutTrainer> {
  String? _selected;
  bool _training = false;

  int _step = 0;
  String? _answer;

  List<_CowRegion> get _regions =>
      widget.kind == 'pork' ? _porkRegions : _cowRegions;
  bool get _isSteaks => widget.kind == 'steaks';
  _CowRegion get _question => _regions[(_step ~/ 2) % _regions.length];

  String _t(String ru, String en) => widget.ru ? ru : en;

  void _next() => setState(() {
    _step++;
    _answer = null;
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _t(
            widget.kind == 'pork' ? 'Карта свинины' : 'Карта говядины',
            widget.kind == 'pork' ? 'Pork cut map' : 'Beef cut map',
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() => _training = !_training),
            icon: Icon(_training ? Icons.map_outlined : Icons.school_outlined),
            label: Text(
              _training ? _t('К карте', 'Map') : _t('Тренировка', 'Train'),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final split =
                box.maxWidth >= 640 &&
                box.maxHeight < 460 &&
                (!_training || _step.isEven);
            final details = SingleChildScrollView(
              key: ValueKey((_training, _step)),
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 32),
              child: _training
                  ? _trainer(scheme, split)
                  : _guide(scheme, split),
            );
            if (!split) return details;
            return Row(
              children: [
                Expanded(
                  flex: 6,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: (box.maxHeight - 8) / .52,
                        ),
                        child: _cowMap(scheme),
                      ),
                    ),
                  ),
                ),
                Expanded(flex: 5, child: details),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _guide(ColorScheme scheme, bool split) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (!split) _cowMap(scheme),
      Text(
        _t(
          'Нажмите на участок силуэта, чтобы узнать название отруба.',
          'Tap the silhouette to identify a cut.',
        ),
      ),
      _regionCard(
        _regions.firstWhere(
          (r) =>
              r.id ==
              (_selected ??
                  (widget.kind == 'pork'
                      ? 'pork_neck'
                      : (_isSteaks ? 'rib' : 'chuck'))),
        ),
        scheme,
      ),
      Card(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _t('Дерево частей', 'Cut tree'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
            for (final region in _regions)
              ExpansionTile(
                key: Key('cut-tree-${region.id}'),
                leading: Icon(
                  (_training ? _answer : _selected) == region.id
                      ? Icons.radio_button_checked
                      : Icons.account_tree_outlined,
                ),
                title: Text(region.title(widget.ru)),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: region.cuts
                          .map(
                            (cut) => ActionChip(
                              label: Text(widget.ru ? cut.$1 : cut.$2),
                              onPressed: () =>
                                  setState(() => _selected = region.id),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
                onExpansionChanged: (open) {
                  if (open) setState(() => _selected = region.id);
                },
              ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const SizedBox(height: 18),
      FilledButton.icon(
        key: const Key('cut-trainer-start'),
        onPressed: () => setState(() {
          _training = true;
          _answer = null;
        }),
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(_t('Потренироваться', 'Start training')),
      ),
    ],
  );

  Widget _cowMap(ColorScheme scheme) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth.clamp(0.0, 680.0).toDouble();
      final height = width * .52;
      return Center(
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            children: [
              CustomPaint(
                size: Size(width, height),
                painter: _CowSilhouettePainter(
                  selectedId: _training ? _answer : _selected,
                  scheme: scheme,
                  pork: widget.kind == 'pork',
                ),
              ),
              ..._regions.map(
                (region) => Positioned(
                  left: region.x * width - 32,
                  top: region.y * height - 18,
                  child: Semantics(
                    key: Key('cut-region-${region.id}'),
                    button: true,
                    label: region.title(widget.ru),
                    child: InkResponse(
                      onTap: _training && _answer != null
                          ? null
                          : () => setState(() {
                              if (_training) {
                                _answer = region.id;
                              } else {
                                _selected = region.id;
                              }
                            }),
                      radius: 38,
                      child: Container(
                        width: 64,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: (_training ? _answer : _selected) == region.id
                              ? scheme.primary
                              : scheme.surface.withValues(alpha: .88),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: scheme.primary,
                            width:
                                (_training ? _answer : _selected) == region.id
                                ? 2
                                : 1,
                          ),
                        ),
                        child: Text(
                          region.short,
                          style: TextStyle(
                            color:
                                (_training ? _answer : _selected) == region.id
                                ? scheme.onPrimary
                                : scheme.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _regionCard(_CowRegion region, ColorScheme scheme) => Card(
    color: scheme.primaryContainer.withValues(alpha: .55),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            region.title(widget.ru),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Text(region.description(widget.ru)),
          const SizedBox(height: 12),
          Text(
            _t('Связанные отрубы и стейки', 'Related cuts and steaks'),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: region.cuts
                .map((cut) => Chip(label: Text(widget.ru ? cut.$1 : cut.$2)))
                .toList(),
          ),
        ],
      ),
    ),
  );

  Widget _trainer(ColorScheme scheme, bool split) {
    final q = _question;
    final locate = _step.isEven;
    final options = locate
        ? (_regions.where((r) => r.id != q.id).take(3).toList()..insert(1, q))
        : q.cuts.take(1).followedBy(_wrongCuts(q)).take(4).toList();
    final correct = locate ? q.id : q.cuts.first.$1;
    options.shuffle(Random(_step + 17));
    final answerCorrect = _answer == correct;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.kind == 'pork'
              ? _t('Отрубы свинины', 'Pork cuts')
              : _t('Тренажёр частей говядины', 'Beef region trainer'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          locate
              ? _t(
                  'Где находится ${q.title(true)}?',
                  'Where is ${q.title(false)}?',
                )
              : _t(
                  'Что получают из области «${q.title(true)}»?',
                  'What is typically cut from ${q.title(false)}?',
                ),
        ),
        const SizedBox(height: 14),
        if (locate && !split) _cowMap(scheme),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((option) {
            final value = locate
                ? (option as _CowRegion).id
                : (option as (String, String)).$1;
            final label = locate
                ? (option as _CowRegion).title(widget.ru)
                : (widget.ru
                      ? (option as (String, String)).$1
                      : (option as (String, String)).$2);
            final answered = _answer != null;
            final isCorrect = value == correct;
            final isPicked = _answer == value;
            return OutlinedButton(
              key: Key('cut-option-$value'),
              onPressed: answered
                  ? null
                  : () => setState(() => _answer = value),
              style: OutlinedButton.styleFrom(
                foregroundColor: answered && isCorrect
                    ? Colors.green.shade700
                    : answered && isPicked
                    ? scheme.error
                    : null,
                side: answered && isCorrect
                    ? BorderSide(color: Colors.green.shade700, width: 2)
                    : null,
              ),
              child: Text(label),
            );
          }).toList(),
        ),
        if (_answer != null) ...[
          const SizedBox(height: 16),
          Card(
            color: answerCorrect
                ? Colors.green.withValues(alpha: .14)
                : scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                answerCorrect
                    ? _t(
                        'Верно. ${q.description(true)}',
                        'Correct. ${q.description(false)}',
                      )
                    : _t(
                        'Правильный ответ: ${locate ? q.title(true) : q.cuts.first.$1}. ${q.description(true)}',
                        'Correct answer: ${locate ? q.title(false) : q.cuts.first.$2}. ${q.description(false)}',
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('cut-trainer-next'),
            onPressed: _next,
            child: Text(_t('Следующий вопрос', 'Next question')),
          ),
        ],
      ],
    );
  }

  Iterable<(String, String)> _wrongCuts(_CowRegion region) sync* {
    for (final other in _regions) {
      if (other.id != region.id) yield other.cuts.first;
    }
  }
}

class _CowRegion {
  const _CowRegion({
    required this.id,
    required this.ru,
    required this.en,
    required this.ruDescription,
    required this.enDescription,
    required this.x,
    required this.y,
    required this.short,
    required this.cuts,
  });
  final String id, ru, en, ruDescription, enDescription, short;
  final double x, y;
  final List<(String, String)> cuts;
  String title(bool russian) => russian ? ru : en;
  String description(bool russian) => russian ? ruDescription : enDescription;
}

const _cowRegions = <_CowRegion>[
  _CowRegion(
    id: 'head',
    ru: 'Голова и щёки',
    en: 'Head and cheeks',
    short: 'Г',
    x: .10,
    y: .34,
    ruDescription: 'Щёки — мышцы головы, а не часть лопатки: они богаты коллагеном и хороши для долгого томления.',
    enDescription: 'Cheeks are working head muscles rather than shoulder meat; their collagen suits long braises.',
    cuts: [('Говяжьи щёки', 'Beef cheek')],
  ),
  _CowRegion(
    id: 'chuck',
    ru: 'Шея и лопатка',
    en: 'Neck and chuck',
    short: 'Л',
    x: .27,
    y: .35,
    ruDescription: 'Передняя верхняя часть туши. Здесь получают лопаточные стейки; границы отдельных мышц зависят от схемы разделки.',
    enDescription: 'The upper front of the carcass. It yields shoulder steaks; exact muscle boundaries depend on the cutting system.',
    cuts: [
      ('Говяжья шея', 'Beef neck'),
      ('Говяжья лопатка', 'Chuck steak'),
      ('Флэт-айрон', 'Flat iron steak'),
      ('Денвер', 'Denver steak'),
      ('Чак-ай', 'Chuck eye steak'),
      ('Терес-майор', 'Shoulder petite tender'),
      ('Ранч-стейк', 'Ranch steak'),
      ('Вегас-стрип', 'Vegas strip steak'),
      ('Дельмонико', 'Delmonico steak'),
    ],
  ),
  _CowRegion(
    id: 'rib',
    ru: 'Рёберная часть',
    en: 'Rib',
    short: 'Р',
    x: .44,
    y: .32,
    ruDescription: 'Спинная зона над рёбрами с выраженной мраморностью. Рибай и томагавк получают отсюда; «кап» — наружная мышца рибая.',
    enDescription: 'The back over the ribs, often richly marbled. Ribeye and tomahawk come from here; the cap is ribeye’s outer muscle.',
    cuts: [
      ('Толстый край', 'Rib primal'),
      ('Рибай', 'Ribeye steak'),
      ('Томагавк', 'Tomahawk steak'),
      ('Рибай-кап', 'Spinalis steak'),
    ],
  ),
  _CowRegion(
    id: 'short_loin',
    ru: 'Короткая поясница',
    en: 'Short loin',
    short: 'П',
    x: .59,
    y: .31,
    ruDescription: 'Участок за рёбрами вдоль позвоночника. Он даёт стрип и вырезку; Ти-бон и портерхаус соединяют их на Т-образной кости.',
    enDescription: 'The section behind the ribs along the spine. It yields strip and tenderloin; T-bone and porterhouse join both around a T-shaped bone.',
    cuts: [
      ('Тонкий край', 'Short loin'),
      ('Говяжья вырезка', 'Beef tenderloin'),
      ('Нью-Йорк стрип', 'New York strip steak'),
      ('Филе-миньон', 'Filet mignon'),
      ('Портерхаус', 'Porterhouse steak'),
      ('Ти-бон', 'T-bone steak'),
    ],
  ),
  _CowRegion(
    id: 'sirloin',
    ru: 'Филейный край',
    en: 'Sirloin',
    short: 'С',
    x: .73,
    y: .34,
    ruDescription: 'Задняя верхняя часть перед ногой. Она включает несколько мышц, поэтому пиканья, три-тип и бавет — близкие, но не один и тот же отруб.',
    enDescription: 'The upper rear section before the leg. It has several muscles, so picanha, tri-tip and bavette are nearby, not identical cuts.',
    cuts: [
      ('Топ-сирлойн', 'Top sirloin steak'),
      ('Пиканья', 'Picanha'),
      ('Три-тип', 'Tri-tip steak'),
      ('Бавет', 'Flap steak'),
      ('Бейсбол-стейк', 'Baseball steak'),
    ],
  ),
  _CowRegion(
    id: 'round',
    ru: 'Огузок и задняя нога',
    en: 'Round and hind leg',
    short: 'О',
    x: .87,
    y: .44,
    ruDescription: 'Постная задняя часть. Мышцы здесь работают больше, поэтому круглые стейки обычно плотнее рибая.',
    enDescription: 'The lean hindquarter. These harder-working muscles are usually firmer than ribeye.',
    cuts: [
      ('Огузок', 'Rump steak'),
      ('Ай-оф-раунд', 'Eye of round steak'),
      ('Сирлойн-тип', 'Sirloin tip center steak'),
      ('Говяжья голяшка', 'Beef shank'),
    ],
  ),
  _CowRegion(
    id: 'brisket',
    ru: 'Грудинка',
    en: 'Brisket',
    short: 'Гр',
    x: .30,
    y: .60,
    ruDescription: 'Нижняя грудная часть перед передними ногами: много соединительной ткани, поэтому её чаще коптят или долго томят.',
    enDescription: 'The lower breast in front of the forelegs: collagen-rich, so it is commonly smoked or slowly braised.',
    cuts: [('Говяжья грудинка', 'Brisket')],
  ),
  _CowRegion(
    id: 'plate',
    ru: 'Покромка и диафрагма',
    en: 'Plate and diaphragm',
    short: 'Д',
    x: .49,
    y: .58,
    ruDescription: 'Нижняя рёберно-диафрагмальная зона. Короткие рёбра, скирт и хэнгер связаны с ней, но разделка и терминология различаются по рынкам.',
    enDescription: 'The lower rib and diaphragm area. Short ribs, skirt and hanger are associated with it, although cutting terms vary by market.',
    cuts: [
      ('Говяжьи короткие рёбра', 'Short ribs'),
      ('Скирт', 'Skirt steak'),
      ('Хэнгер', 'Hanger steak'),
    ],
  ),
  _CowRegion(
    id: 'flank',
    ru: 'Пашина',
    en: 'Flank',
    short: 'Пш',
    x: .66,
    y: .59,
    ruDescription: 'Нижняя брюшная часть позади рёбер. Фланк — длинная плоская мышца с заметным направлением волокон.',
    enDescription: 'The lower abdomen behind the ribs. Flank is a long, flat muscle with very visible grain.',
    cuts: [('Пашина', 'Flank steak'), ('Фланк', 'Flank steak')],
  ),
  _CowRegion(
    id: 'tail',
    ru: 'Хвост',
    en: 'Tail',
    short: 'Х',
    x: .97,
    y: .30,
    ruDescription: 'Хвост — отдельная цепочка позвонков, не «стейковая» мышца; его используют для насыщенных бульонов и тушения.',
    enDescription: 'The tail is a separate chain of vertebrae, not a steak muscle; it is used for rich stocks and braises.',
    cuts: [('Бычий хвост', 'Oxtail')],
  ),
];

const _porkRegions = <_CowRegion>[
  _CowRegion(
    id: 'pork_neck',
    ru: 'Шея',
    en: 'Neck',
    short: 'Ш',
    x: .22,
    y: .30,
    ruDescription: 'Мраморная верхняя часть перед лопаткой.',
    enDescription: 'The marbled upper front.',
    cuts: [('Свиная шея', 'Pork neck')],
  ),
  _CowRegion(
    id: 'pork_shoulder',
    ru: 'Лопатка',
    en: 'Shoulder',
    short: 'Л',
    x: .32,
    y: .48,
    ruDescription: 'Передняя рабочая часть для медленного приготовления.',
    enDescription: 'A hard-working front cut for slow cooking.',
    cuts: [('Свиная лопатка', 'Boston butt')],
  ),
  _CowRegion(
    id: 'pork_loin',
    ru: 'Корейка',
    en: 'Loin',
    short: 'К',
    x: .54,
    y: .28,
    ruDescription: 'Длинная спинная часть вдоль позвоночника.',
    enDescription: 'The long back cut.',
    cuts: [
      ('Свиная корейка', 'Pork loin'),
      ('Свиная вырезка', 'Pork tenderloin'),
    ],
  ),
  _CowRegion(
    id: 'pork_belly',
    ru: 'Грудинка',
    en: 'Belly',
    short: 'Б',
    x: .55,
    y: .57,
    ruDescription: 'Нижняя жирная часть для грудинки и бекона.',
    enDescription: 'The rich lower cut.',
    cuts: [('Свиная грудинка', 'Pork belly')],
  ),
  _CowRegion(
    id: 'pork_ham',
    ru: 'Окорок',
    en: 'Ham',
    short: 'О',
    x: .78,
    y: .40,
    ruDescription: 'Крупная задняя часть ноги.',
    enDescription: 'The large rear leg.',
    cuts: [('Свиной окорок', 'Pork ham')],
  ),
  _CowRegion(
    id: 'pork_shank',
    ru: 'Рулька',
    en: 'Shank',
    short: 'Р',
    x: .82,
    y: .72,
    ruDescription: 'Нижняя часть ноги с костью и коллагеном.',
    enDescription: 'The collagen-rich lower leg.',
    cuts: [('Свиная рулька', 'Pork shank')],
  ),
];

class _CowSilhouettePainter extends CustomPainter {
  const _CowSilhouettePainter({
    required this.selectedId,
    required this.scheme,
    required this.pork,
  });
  final String? selectedId;
  final ColorScheme scheme;
  final bool pork;

  @override
  void paint(Canvas canvas, Size size) {
    final body = Paint()..color = scheme.surfaceContainerHighest;
    final outline = Paint()
      ..color = scheme.outline.withValues(alpha: .75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()
      ..moveTo(size.width * .16, size.height * .26)
      ..lineTo(size.width * .22, size.height * .18)
      ..lineTo(size.width * .31, size.height * .23)
      ..quadraticBezierTo(
        size.width * .58,
        size.height * .08,
        size.width * .86,
        size.height * .24,
      )
      ..quadraticBezierTo(
        size.width * .95,
        size.height * .30,
        size.width * .91,
        size.height * .54,
      )
      ..lineTo(size.width * .90, size.height * .78)
      ..lineTo(size.width * .83, size.height * .78)
      ..lineTo(size.width * .79, size.height * .52)
      ..lineTo(size.width * .58, size.height * .61)
      ..lineTo(size.width * .55, size.height * .79)
      ..lineTo(size.width * .48, size.height * .79)
      ..lineTo(size.width * .45, size.height * .61)
      ..lineTo(size.width * .34, size.height * .60)
      ..lineTo(size.width * .30, size.height * .80)
      ..lineTo(size.width * .23, size.height * .80)
      ..lineTo(size.width * .22, size.height * .56)
      ..lineTo(size.width * .15, size.height * .49)
      ..lineTo(size.width * .08, size.height * .44)
      ..lineTo(size.width * .10, size.height * .29)
      ..close();
    if (pork) {
      // A pig is lower, rounder and has a short snout and curled tail; this
      // deliberately does not reuse the bovine silhouette.
      path
        ..reset()
        ..moveTo(size.width * .10, size.height * .43)
        ..quadraticBezierTo(
          size.width * .06,
          size.height * .29,
          size.width * .18,
          size.height * .25,
        )
        ..lineTo(size.width * .23, size.height * .13)
        ..lineTo(size.width * .29, size.height * .25)
        ..quadraticBezierTo(
          size.width * .57,
          size.height * .04,
          size.width * .84,
          size.height * .23,
        )
        ..quadraticBezierTo(
          size.width * .94,
          size.height * .34,
          size.width * .85,
          size.height * .56,
        )
        ..lineTo(size.width * .83, size.height * .80)
        ..lineTo(size.width * .75, size.height * .80)
        ..lineTo(size.width * .72, size.height * .57)
        ..lineTo(size.width * .49, size.height * .62)
        ..lineTo(size.width * .45, size.height * .80)
        ..lineTo(size.width * .37, size.height * .80)
        ..lineTo(size.width * .33, size.height * .59)
        ..lineTo(size.width * .18, size.height * .57)
        ..lineTo(size.width * .13, size.height * .48)
        ..close();
    }
    canvas.drawPath(path, body);
    for (final region in pork ? _porkRegions : _cowRegions) {
      final chosen = selectedId == region.id;
      final paint = Paint()
        ..color = chosen
            ? scheme.primary.withValues(alpha: .62)
            : scheme.secondaryContainer.withValues(alpha: .70);
      final zone = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(region.x * size.width, region.y * size.height),
          width: size.width * .13,
          height: size.height * .19,
        ),
        Radius.circular(size.width * .025),
      );
      canvas.drawRRect(zone, paint);
      canvas.drawRRect(
        zone,
        Paint()
          ..color = scheme.primary.withValues(alpha: .65)
          ..style = PaintingStyle.stroke
          ..strokeWidth = chosen ? 3 : 1,
      );
    }
    canvas.drawPath(path, outline);
    // A short upward tail makes the side silhouette legible without claiming
    // that any named steak comes from it.
    canvas.drawLine(
      Offset(size.width * .90, size.height * .25),
      Offset(size.width * .99, size.height * .12),
      outline,
    );
  }

  @override
  bool shouldRepaint(covariant _CowSilhouettePainter oldDelegate) =>
      oldDelegate.selectedId != selectedId ||
      oldDelegate.scheme != scheme ||
      oldDelegate.pork != pork;
}
