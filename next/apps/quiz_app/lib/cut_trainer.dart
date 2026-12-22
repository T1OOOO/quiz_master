part of 'main.dart';

/// A small, deliberately conservative anatomical guide.  It teaches the
/// broad commercial regions, not an imaginary exact location for every
/// branded steak name (which varies between butchers and countries).
/// The starting view of the unified meat-cut trainer.
///
/// Navigation can use [buildCutTrainerPage] without needing to know whether
/// the visitor arrived from beef, pork or a steak article.  The in-page switch
/// always keeps both animals available.
enum CutTrainerAnimal { beef, pork }

Widget buildCutTrainerPage({
  bool ru = true,
  CutTrainerAnimal initialAnimal = CutTrainerAnimal.beef,
}) => _CutTrainer(
  kind: initialAnimal == CutTrainerAnimal.pork ? 'pork' : 'beef',
  ru: ru,
);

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
  late CutTrainerAnimal _animal;
  double _yaw = -.18;
  double _pitch = .08;

  int _step = 0;
  int _galleryPage = 0;
  String? _answer;
  Future<List<(_Specimen, _VarietyItem)>>? _showcase;
  final _pictures = <String, (_Specimen, _VarietyItem)>{};

  @override
  void initState() {
    super.initState();
    _animal = widget.kind == 'pork'
        ? CutTrainerAnimal.pork
        : CutTrainerAnimal.beef;
    _selected = _regions.first.id;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _showcase ??= _loadShowcase(DefaultAssetBundle.of(context));
  }

  Future<List<(_Specimen, _VarietyItem)>> _loadShowcase(
    AssetBundle bundle,
  ) async {
    final cards = <(_Specimen, _VarietyItem)>[];
    for (final slug in ['beef', 'pork', 'steaks']) {
      final item = _varietyItems.firstWhere(
        (candidate) => candidate.slug == slug,
      );
      final rows = await _baseCards(bundle, item, widget.ru);
      final en = widget.ru ? await _baseCards(bundle, item, false) : rows;
      for (final (index, row) in rows.indexed) {
        if (row.entry.asset?.isNotEmpty != true) continue;
        cards.add((row, item));
        _pictures[en[index].entry.name] = (row, item);
      }
    }
    return cards;
  }

  List<_CowRegion> get _regions =>
      _animal == CutTrainerAnimal.pork ? _porkRegions : _cowRegions;
  String _marker(_CowRegion r) => '${_regions.indexOf(r) + 1}';
  String _areaLabel(_CowRegion r) =>
      _t('Участок ${_marker(r)}', 'Region ${_marker(r)}');
  bool get _conceal => _training && _step.isEven && _answer == null;
  bool get _isPork => _animal == CutTrainerAnimal.pork;
  _CowRegion get _question => _regions[(_step ~/ 2) % _regions.length];

  String _t(String ru, String en) => widget.ru ? ru : en.tr;

  void _next() => setState(() {
    _step++;
    _answer = null;
  });

  void _switchAnimal(CutTrainerAnimal animal) => setState(() {
    _animal = animal;
    _selected = _regions.first.id;
    _answer = null;
    _step = 0;
    _yaw = animal == CutTrainerAnimal.pork ? .18 : -.18;
    _pitch = .08;
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: Text(_t('Отрубы', 'Meat cuts')),
        actions: [
          const _VarietyFeedback(),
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
                (box.maxHeight < 460 || (box.maxWidth >= 960 && !_training)) &&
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
                // Pinned to the top so the contents do not jump when a cut
                // with a longer details card is opened below them.
                Expanded(
                  flex: 5,
                  child: Align(alignment: Alignment.topCenter, child: details),
                ),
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
      Semantics(
        label: _t('Выбор животного', 'Animal selection'),
        child: SegmentedButton<CutTrainerAnimal>(
          segments: [
            ButtonSegment(
              value: CutTrainerAnimal.beef,
              icon: const Icon(Icons.set_meal_outlined),
              label: Text(_t('Говядина', 'Beef')),
            ),
            ButtonSegment(
              value: CutTrainerAnimal.pork,
              icon: const Icon(Icons.restaurant_outlined),
              label: Text(_t('Свинина', 'Pork')),
            ),
          ],
          selected: {_animal},
          onSelectionChanged: (value) => _switchAnimal(value.first),
        ),
      ),
      if (!split) _cowMap(scheme),
      const SizedBox(height: 10),
      const SizedBox(height: 12),
      Text(
        _t(
          'Потяните модель, чтобы повернуть её. Нажмите на цветную область или название, чтобы открыть отруб.',
          'Drag the model to rotate it. Tap a coloured region or name to open a cut.',
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        key: const Key('cut-contents'),
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final region in _regions)
            ChoiceChip(
              key: Key('cut-contents-${region.id}'),
              avatar: CircleAvatar(child: Text(_marker(region))),
              label: Text(region.title(widget.ru)),
              showCheckmark: false,
              selected: _selected == region.id,
              onSelected: (_) => setState(() => _selected = region.id),
            ),
        ],
      ),
      const SizedBox(height: 8),
      _selectedCard(scheme),
      const SizedBox(height: 18),
      FilledButton.icon(
        key: const Key('cut-trainer-start'),
        onPressed: () => setState(() {
          _training = true;
          _answer = null;
        }),
        icon: const Icon(Icons.play_arrow_rounded),
        label: Text(_t('Начать тренировку', 'Start practice')),
      ),
    ],
  );

  Widget showcaseGallery(ColorScheme scheme) =>
      FutureBuilder<List<(_Specimen, _VarietyItem)>>(
        future: _showcase,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const SizedBox(
              height: 176,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final cards = (snapshot.data ?? const <(_Specimen, _VarietyItem)>[])
              .where((row) => (row.$2.slug == 'pork') == _isPork)
              .toList();
          if (cards.isEmpty) {
            return Text(
              _t('Фотографии пока загружаются.', 'Photographs are loading.'),
            );
          }
          return LayoutBuilder(
            builder: (context, box) {
              final cols = box.maxWidth >= 620
                  ? 4
                  : box.maxWidth >= 410
                  ? 3
                  : 2;
              final pages = (cards.length / cols).ceil();
              final page = _galleryPage % pages;
              final start = page * cols;
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _t('Отрубы на фото', 'Cuts in pictures'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: _t('Назад', 'Previous'),
                        onPressed: () =>
                            setState(() => _galleryPage = (page - 1) % pages),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Text('${page + 1} / $pages'),
                      IconButton(
                        tooltip: _t('Дальше', 'Next'),
                        onPressed: () =>
                            setState(() => _galleryPage = (page + 1) % pages),
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  GridView.builder(
                    key: const Key('cut-photo-gallery'),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: min(cols, cards.length - start),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      mainAxisExtent: 170,
                    ),
                    itemBuilder: (context, index) {
                      final (card, item) = cards[start + index];
                      return Semantics(
                        button: true,
                        label: '${card.entry.name}. ${item.title}',
                        child: Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            key: Key('cut-photo-${item.slug}-${index + 1}'),
                            onTap: () => _showSpecimen(card, item),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _SpecimenImage(
                                    card.entry,
                                    widget.ru,
                                    item.slug,
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    10,
                                    7,
                                    10,
                                    8,
                                  ),
                                  child: Text(
                                    card.entry.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          );
        },
      );

  Widget _cowMap(ColorScheme scheme) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth.clamp(0.0, 680.0).toDouble();
      final height = width * .52;
      final selectedRegion = _selected == null || _training
          ? null
          : _regions.firstWhere((region) => region.id == _selected);
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: _t(
                'Интерактивная 3D модель отрубов',
                'Interactive 3D cut model',
              ),
              hint: _t(
                'Проведите пальцем, чтобы повернуть модель',
                'Drag to rotate the model',
              ),
              child: GestureDetector(
                key: const Key('cut-3d-model'),
                onTapUp: (details) {
                  if (_training && _answer != null) return;
                  final region = cutTrainerRegionAt(
                    pork: _isPork,
                    size: Size(width, height),
                    yaw: _yaw,
                    pitch: _pitch,
                    point: details.localPosition,
                  );
                  if (region == null) return;
                  setState(() {
                    if (_training) {
                      _answer = region;
                    } else {
                      _selected = region;
                    }
                  });
                },
                onPanUpdate: (details) => setState(() {
                  _yaw += details.delta.dx / max(width, 1) * pi;
                  _pitch = (_pitch - details.delta.dy / max(height, 1) * .7)
                      .clamp(-.24, .26);
                }),
                child: SizedBox(
                  width: width,
                  height: height,
                  child: Stack(
                    children: [
                      CustomPaint(
                        size: Size(width, height),
                        painter: _CutModelPainter(
                          selectedId: _training
                              ? (_answer == null ? null : _question.id)
                              : _selected,
                          scheme: scheme,
                          pork: _isPork,
                          yaw: _yaw,
                          pitch: _pitch,
                        ),
                      ),
                      if (cos(_yaw).abs() > .45)
                        ..._regions.map((region) {
                          final point = _projectRegion(region, width, height);
                          return Positioned(
                            left: (point.dx - 17).clamp(
                              0.0,
                              max(0.0, width - 34),
                            ),
                            top: point.dy - 18,
                            child: Semantics(
                              key: Key('cut-region-${region.id}'),
                              button: true,
                              label: _conceal
                                  ? _areaLabel(region)
                                  : region.title(widget.ru),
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
                                  width: 34,
                                  height: 36,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color:
                                        (_training ? _answer : _selected) ==
                                            region.id
                                        ? scheme.primary
                                        : scheme.surface.withValues(alpha: .90),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: scheme.primary,
                                      width:
                                          (_training ? _answer : _selected) ==
                                              region.id
                                          ? 2
                                          : 1,
                                    ),
                                  ),
                                  child: Text(
                                    _marker(region),
                                    style: TextStyle(
                                      color:
                                          (_training ? _answer : _selected) ==
                                              region.id
                                          ? scheme.onPrimary
                                          : scheme.primary,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      if (selectedRegion != null)
                        _selectedCutCallout(
                          selectedRegion,
                          width,
                          height,
                          scheme,
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: _t('Повернуть влево', 'Rotate left'),
                  onPressed: () => setState(() => _yaw -= .25),
                  icon: const Icon(Icons.rotate_left_rounded),
                ),
                Text(
                  _t('3D-вид', '3D view'),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                IconButton(
                  tooltip: _t('Повернуть вправо', 'Rotate right'),
                  onPressed: () => setState(() => _yaw += .25),
                  icon: const Icon(Icons.rotate_right_rounded),
                ),
                IconButton(
                  tooltip: _t('Сбросить ракурс', 'Reset view'),
                  onPressed: () => setState(() {
                    _yaw = _isPork ? .18 : -.18;
                    _pitch = .08;
                  }),
                  icon: const Icon(Icons.center_focus_strong_rounded),
                ),
              ],
            ),
            Container(
              key: const Key('cut-map-legend'),
              margin: const EdgeInsets.only(top: 2),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: .72),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: 18,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      _t(
                        'Цифры на схеме — части туши. Нажмите цифру или поверните модель, чтобы различить соседние отрубы.',
                        'Numbers mark cut regions. Tap a number or rotate the model to distinguish neighbouring cuts.',
                      ),
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  Offset _projectRegion(_CowRegion region, double width, double height) {
    return cutTrainerProjectRegion(
      id: region.id,
      pork: _isPork,
      size: Size(width, height),
      yaw: _yaw,
      pitch: _pitch,
    );
  }

  /// A persistent visual answer for guide mode.  Selection may come from the
  /// tree, a cut photo or the 3D surface, so the label is anchored through
  /// the same projection as the highlighted mesh rather than a fixed panel.
  Widget _selectedCutCallout(
    _CowRegion region,
    double width,
    double height,
    ColorScheme scheme,
  ) {
    final point = _projectRegion(region, width, height);
    const calloutWidth = 166.0;
    final left = (point.dx - calloutWidth / 2)
        .clamp(4.0, max(4.0, width - calloutWidth - 4))
        .toDouble();
    final placeBelow = point.dy < height * .29;
    final top = (placeBelow ? point.dy + 24 : point.dy - 58)
        .clamp(2.0, max(2.0, height - 52))
        .toDouble();
    return Positioned(
      left: left,
      top: top,
      width: calloutWidth,
      child: IgnorePointer(
        child: Semantics(
          label: _t(
            'Выбранная область: ${region.title(true)}',
            'Selected area: ${region.title(false)}',
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: .96),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: scheme.primary, width: 1.4),
              boxShadow: [
                BoxShadow(
                  color: scheme.shadow.withValues(alpha: .20),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              child: Text(
                '${_marker(region)} · ${region.title(widget.ru)}',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _target(String name) => switch (name) {
    'Pork ham' => 'Leg of pork',
    'Pork shank' => 'Ham hock',
    _ => name,
  };
  Future<void> _showCut(_CowRegion region, (String, String) cut) async {
    setState(() => _selected = region.id);
    await _showcase;
    if (!mounted) return;
    final pair = _pictures[_target(cut.$2)];
    if (pair != null) await _showSpecimen(pair.$1, pair.$2);
  }

  Future<void> _showSpecimen(_Specimen row, _VarietyItem item) {
    final details = _loadCards(DefaultAssetBundle.of(context), item, widget.ru);
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 920),
      builder: (_) => FractionallySizedBox(
        heightFactor: .88,
        child: SingleChildScrollView(
          key: const Key('cut-detail'),
          padding: const EdgeInsets.all(12),
          child: FutureBuilder<List<_Specimen>>(
            future: details,
            builder: (_, snapshot) {
              final enriched = snapshot.data
                  ?.where((c) => c.entry.asset == row.entry.asset)
                  .firstOrNull;
              return _SpecimenStory(enriched ?? row, item, widget.ru);
            },
          ),
        ),
      ),
    );
  }

  Widget _cutButton(_CowRegion region, (String, String) cut) => FutureBuilder(
    future: _showcase,
    builder: (context, snapshot) {
      final pair = _pictures[_target(cut.$2)];
      final name = widget.ru ? cut.$1 : cut.$2.tr;
      return SizedBox(
        width: 122,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _showCut(region, cut),
            child: Column(
              children: [
                SizedBox(
                  height: 80,
                  width: double.infinity,
                  child: pair == null
                      ? const Icon(Icons.image_outlined)
                      : _SpecimenImage(pair.$1.entry, widget.ru, pair.$2.slug),
                ),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _selectedCard(ColorScheme scheme) => SizedBox(
    width: double.infinity,
    child: _regionCard(
      _regions.firstWhere((region) => region.id == _selected),
      scheme,
    ),
  );

  Widget _regionCard(_CowRegion region, ColorScheme scheme) => Card(
    key: const Key('cut-details'),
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
                .map((cut) => _cutButton(region, cut))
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
        ? [..._regions]
        : q.cuts.take(1).followedBy(_wrongCuts(q)).take(6).toList();
    final correct = locate ? q.id : q.cuts.first.$1;
    if (!locate) options.shuffle(Random(_step + 17));
    final answerCorrect = _answer == correct;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _isPork
              ? _t('Отрубы свинины', 'Pork cuts')
              : _t('Тренажёр частей говядины', 'Beef region trainer'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Text(
          locate
              ? _t(
                  'Где находится отруб «${q.title(true)}»?',
                  'Where is ${q.title(false)}?',
                )
              : _t(
                  'Что получают из области «${q.title(true)}»?',
                  'What is typically cut from ${q.title(false)}?',
                ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => _switchAnimal(
            _isPork ? CutTrainerAnimal.beef : CutTrainerAnimal.pork,
          ),
          icon: const Icon(Icons.swap_horiz_rounded),
          label: Text(
            _isPork
                ? _t('Перейти к говядине', 'Switch to beef')
                : _t('Перейти к свинине', 'Switch to pork'),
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
                ? _areaLabel(option as _CowRegion)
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
                        'Верно! ${locate ? _areaLabel(q) : q.cuts.first.$1}. ${q.description(true)}',
                        'Correct! ${q.description(false)}',
                      )
                    : _t(
                        'Пока нет. Правильный ответ: ${locate ? _areaLabel(q) : q.cuts.first.$1}. ${q.description(true)}',
                        'Not yet. Correct answer: ${locate ? _areaLabel(q) : q.cuts.first.$2}. ${q.description(false)}',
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

/// Projects the centre of a commercial region onto the rotating animal.
/// Exposed for the widget contract test and shared with marker placement.
Offset cutTrainerProjectRegion({
  required String id,
  required bool pork,
  required Size size,
  required double yaw,
  required double pitch,
}) {
  final regions = pork ? _porkRegions : _cowRegions;
  final region = regions.firstWhere((item) => item.id == id);
  return _cutRegionSurfacePoint(region, size, yaw, pitch).$1;
}

/// Reuse the rendered faces in depth order, including the backs of the
/// legs and the head when the animal has been rotated.
String? cutTrainerRegionAt({
  required bool pork,
  required Size size,
  required double yaw,
  required double pitch,
  required Offset point,
}) {
  if (size.isEmpty) return null;
  final model = _CutModelPainter(
    selectedId: null,
    scheme: const ColorScheme.dark(),
    pork: pork,
    yaw: yaw,
    pitch: pitch,
  );
  for (final part in model.faces(size).reversed) {
    // Faces outside the taught regions (the pig's head) carry an empty id.
    if ((Path()..addPolygon(part.$2, true)).contains(point)) {
      return part.$4.isEmpty ? null : part.$4;
    }
  }
  return null;
}

(Offset, double) _cutRegionSurfacePoint(
  _CowRegion region,
  Size size,
  double yaw,
  double pitch,
) {
  final radius = switch (region.id) {
    'tail' => 0.0,
    'head' || 'pork_shank' => .074,
    _ => .122,
  };
  return _CutView(
    size,
    yaw,
    pitch,
  ).point(region.x, region.y, cos(yaw) >= 0 ? radius : -radius);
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

    required this.cuts,
  });
  final String id, ru, en, ruDescription, enDescription;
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
    x: .10,
    y: .33,
    ruDescription: 'Щёки — мышцы головы, а не часть лопатки: они богаты коллагеном и хороши для долгого томления.',
    enDescription: 'Cheeks are working head muscles rather than shoulder meat; their collagen suits long braises.',
    cuts: [('Говяжьи щёки', 'Beef cheek')],
  ),
  _CowRegion(
    id: 'chuck',
    ru: 'Шея и лопатка',
    en: 'Neck and chuck',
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
    x: .66,
    y: .59,
    ruDescription: 'Нижняя брюшная часть позади рёбер. Фланк — длинная плоская мышца с заметным направлением волокон.',
    enDescription: 'The lower abdomen behind the ribs. Flank is a long, flat muscle with very visible grain.',
    cuts: [('Пашина (фланк)', 'Flank steak')],
  ),
  _CowRegion(
    id: 'tail',
    ru: 'Хвост',
    en: 'Tail',
    x: .936,
    y: .45,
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
    x: .21,
    y: .36,
    ruDescription: 'Мраморная верхняя часть перед лопаткой.',
    enDescription: 'The marbled upper front.',
    cuts: [('Свиная шея', 'Pork neck')],
  ),
  _CowRegion(
    id: 'pork_shoulder',
    ru: 'Лопатка',
    en: 'Shoulder',
    x: .32,
    y: .56,
    ruDescription: 'Передняя рабочая часть для медленного приготовления.',
    enDescription: 'A hard-working front cut for slow cooking.',
    cuts: [('Свиная лопатка', 'Boston butt')],
  ),
  _CowRegion(
    id: 'pork_loin',
    ru: 'Корейка',
    en: 'Loin',
    x: .55,
    y: .32,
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
    x: .55,
    y: .62,
    ruDescription: 'Нижняя жирная часть для грудинки и бекона.',
    enDescription: 'The rich lower cut.',
    cuts: [('Свиная грудинка', 'Pork belly')],
  ),
  _CowRegion(
    id: 'pork_ham',
    ru: 'Окорок',
    en: 'Ham',
    x: .80,
    y: .44,
    ruDescription: 'Крупная задняя часть ноги.',
    enDescription: 'The large rear leg.',
    cuts: [('Свиной окорок', 'Pork ham')],
  ),
  _CowRegion(
    id: 'pork_shank',
    ru: 'Рулька',
    en: 'Shank',
    x: .82,
    y: .82,
    ruDescription: 'Нижняя часть ноги с костью и коллагеном.',
    enDescription: 'The collagen-rich lower leg.',
    cuts: [('Свиная рулька', 'Pork shank')],
  ),
];

class _CutModelPainter extends CustomPainter {
  const _CutModelPainter({
    required this.selectedId,
    required this.scheme,
    required this.pork,
    required this.yaw,
    required this.pitch,
  });
  final String? selectedId;
  final ColorScheme scheme;
  final bool pork;
  final double yaw;
  final double pitch;

  /// Depth-sorted quads: depth, corner points, corner colours, region id.
  List<(double, List<Offset>, List<Color>, String)> faces(Size size) {
    final view = _CutView(size, yaw, pitch);
    final parts = <(double, List<Offset>, List<Color>, String)>[];
    // Keep the cut tint readable but start from a coat, not an app-colour
    // blob: brown cattle and a pale-pink pig remain recognisable before a
    // learner has read any label.
    final base = pork ? const Color(0xffd99684) : const Color(0xff54332a);
    final skin = pork ? const Color(0xfff0aa98) : const Color(0xff794533);
    final dark = const Color(0xff283449);
    final cream = const Color(0xffffe6bd);
    final regions = pork ? _porkRegions : _cowRegions;

    // Each closed ellipsoid is tessellated in model space. Sorting the
    // projected faces lets the closer shoulder hide the far leg as it turns.
    // Colour and light are worked out per vertex and blended across a face,
    // so coat patches and the selected cut have soft rims, not stair steps.
    // [square] above 2 flattens the back and flanks into a barrel; [part]
    // pins a limb to one region instead of the nearest region centre.
    void volume(
      double x,
      double y,
      double z,
      double rx,
      double ry,
      double rz,
      Color color, {
      bool cut = false,
      int rings = 10,
      int? around,
      double square = 2,
      String? part,
    }) {
      final steps = around ?? 2 * rings;
      // Radial projection onto the superellipse keeps the faces evenly
      // sized; with [square] at 2 it is the plain circle.
      (double, double) arc(double angle) {
        final c = cos(angle), s = sin(angle);
        final n = pow(pow(c.abs(), square) + pow(s.abs(), square), 1 / square);
        return (c / n, s / n);
      }

      double slope(double d, double r) =>
          d.sign * pow(d.abs() / r, square - 1) / r;
      double soft(double v) {
        final t = (.5 + v / 2).clamp(0.0, 1.0);
        return t * t * (3 - 2 * t);
      }

      final grid = List.generate(rings + 1, (i) {
        final (ring, rise) = arc(pi * (i / rings - .5));
        return List.generate(steps, (j) {
          final (across, deep) = arc(j * pi * 2 / steps);
          final px = x + rx * ring * across,
              py = y + ry * rise,
              pz = z + rz * ring * deep;
          // The surface gradient is a normal in the same coordinates
          // as the projection, where height is measured in canvas widths.
          final gx = slope(px - x, rx);
          final gy = slope(py - y, ry) * size.width / size.height;
          final gz = slope(pz - z, rz);
          final length = sqrt(gx * gx + gy * gy + gz * gz);
          final nx = gx / length, ny = gy / length, nz = gz / length;
          final depth = nz * cos(yaw) - nx * sin(yaw);
          var tint = color;
          var closest = double.infinity;
          var chosen = double.infinity, rest = double.infinity;
          var region = regions.first;
          for (final r in regions) {
            // The tail and the shanks are limbs, assigned through [part].
            if (r.id == 'tail' || r.id == 'pork_shank') continue;
            final dx = px - r.x, dy = (py - r.y) * .52;
            final distance = sqrt(dx * dx + dy * dy);
            if (distance < closest) {
              closest = distance;
              region = r;
            }
            if (r.id == selectedId) {
              chosen = distance;
            } else {
              rest = min(rest, distance);
            }
          }
          if (cut && !pork) {
            // Keep the patches fixed in model coordinates as the cow turns;
            // each is a signed distance, which gives the rim its fade.
            final edge =
                px + .023 * sin(19 * py + 6 * pz) + .013 * sin(37 * py);
            final patch = [
              min(edge - .346, .428 - edge),
              min(edge - .58, .704 - edge),
              py - .54 - .04 * sin(27 * px),
              min(.29 - px, py - .41),
            ].reduce(max);
            tint = Color.lerp(
              tint,
              const Color(0xfff6ede2),
              soft(patch / .012),
            )!;
          }
          final glow = part == null
              ? soft((rest - chosen) / .02)
              : (part == selectedId ? 1.0 : 0.0);
          if (color != dark) {
            tint = Color.lerp(tint, const Color(0xffffbc4f), glow)!;
          }
          final light =
              (-.32 * (nx * cos(yaw) + nz * sin(yaw)) - .65 * ny + .55 * depth)
                  .clamp(-1.0, 1.0);
          final shaded = Color.lerp(
            tint,
            light > 0 ? Colors.white : dark,
            light.abs() * (light > 0 ? .26 : .48),
          )!;
          final (screen, far) = view.point(px, py, pz);
          return (
            screen,
            far,
            depth * cos(pitch) + ny * sin(pitch),
            shaded,
            part ?? region.id,
          );
        });
      });
      for (var i = 0; i < rings; i++) {
        for (var j = 0; j < steps; j++) {
          final next = (j + 1) % steps;
          final corners = [
            grid[i][j],
            grid[i][next],
            grid[i + 1][next],
            grid[i + 1][j],
          ];
          // Skip faces that look away from the viewer.
          if (corners.fold(0.0, (sum, c) => sum + c.$3) < -.32) continue;
          parts.add((
            corners.fold(0.0, (sum, c) => sum + c.$2) / 4,
            [for (final c in corners) c.$1],
            [for (final c in corners) c.$4],
            corners.first.$5,
          ));
        }
      }
    }

    // A neck, leg, horn or tail: ellipsoids blended between two joints,
    // each given as centre x, y, z and radii x, y, z.
    void limb(
      List<double> from,
      List<double> to,
      Color color, {
      int count = 4,
      int rings = 7,
      bool cut = false,
      String? part,
    }) {
      for (var i = 0; i < count; i++) {
        final v = [
          for (var k = 0; k < 6; k++)
            from[k] + (to[k] - from[k]) * i / (count - 1),
        ];
        volume(
          v[0],
          v[1],
          v[2],
          v[3],
          v[4],
          v[5],
          color,
          rings: rings,
          cut: cut,
          part: part,
        );
      }
    }

    if (pork) {
      const pink = Color(0xffe89a8d);
      // A long low barrel on short legs, a heavy head with no visible neck.
      // Shoulders and hams bulge past the barrel so they meet it crisply.
      volume(
        .565,
        .47,
        0,
        .31,
        .25,
        .14,
        base,
        rings: 28,
        around: 96,
        square: 2.25,
      );
      volume(.80, .49, 0, .13, .245, .155, base, rings: 28, around: 88);
      volume(.31, .49, 0, .13, .24, .148, base, rings: 28, around: 88);
      volume(.22, .47, 0, .10, .21, .12, skin, rings: 20, around: 56);
      volume(.14, .455, 0, .085, .17, .10, skin, rings: 14, part: '');
      volume(.065, .50, 0, .065, .08, .052, skin, part: '');
      volume(.012, .505, 0, .012, .062, .042, pink, rings: 6, part: '');
      for (final side in [-1.0, 1.0]) {
        volume(.001, .50, side * .015, .004, .014, .007, dark, rings: 4);
        volume(.09, .39, side * .072, .008, .016, .006, dark, rings: 4);
        // Flat lop ears that hang forward above the eyes.
        volume(.12, .325, side * .082, .058, .05, .016, pink, part: '');
        final z = side * .085;
        volume(.31, .70, z, .045, .10, .042, base);
        volume(.305, .83, z, .027, .1, .027, skin, part: 'pork_shank');
        volume(.295, .91, z, .026, .028, .026, dark, rings: 6);
        volume(.80, .68, z, .055, .11, .045, base, part: 'pork_ham');
        volume(.822, .83, z, .028, .1, .027, skin, part: 'pork_shank');
        volume(.825, .91, z, .026, .028, .026, dark, rings: 6);
      }
      for (var i = 0; i < 12; i++) {
        final turn = i / 11 * pi * 2.5;
        volume(
          .94 - .024 * cos(turn),
          .36 - .045 * sin(turn),
          .003 * (i - 5.5),
          .01,
          .022,
          .011,
          skin,
          rings: 3,
          part: 'pork_ham',
        );
      }
    } else {
      const pink = Color(0xffde998e);
      // A deep flat-backed barrel wider than the shoulders and the square
      // rump, a level neck and a long head that hangs from the poll to a
      // broad muzzle.
      volume(
        .56,
        .40,
        0,
        .29,
        .215,
        .125,
        base,
        cut: true,
        rings: 28,
        around: 96,
        square: 2.6,
      );
      volume(
        .80,
        .405,
        0,
        .125,
        .21,
        .108,
        base,
        cut: true,
        rings: 20,
        around: 56,
        square: 2.3,
      );
      volume(
        .31,
        .40,
        0,
        .125,
        .215,
        .10,
        base,
        cut: true,
        rings: 20,
        around: 56,
      );
      volume(.265, .53, 0, .07, .13, .075, base, cut: true);
      limb(
        [.25, .34, 0, .10, .17, .085],
        [.16, .29, 0, .07, .125, .062],
        skin,
        count: 5,
        rings: 10,
        cut: true,
      );
      limb(
        [.128, .25, 0, .062, .115, .066],
        [.066, .41, 0, .046, .085, .055],
        skin,
        count: 7,
        rings: 10,
      );
      volume(.05, .44, 0, .032, .055, .05, cream);
      volume(.70, .615, 0, .06, .075, .058, pink);
      for (final side in [-1.0, 1.0]) {
        for (final x in [.68, .725]) {
          volume(x, .69, side * .028, .009, .03, .009, pink, rings: 4);
        }
        volume(.024, .435, side * .022, .006, .012, .008, dark, rings: 4);
        volume(.10, .285, side * .06, .011, .022, .008, dark, rings: 5);
        volume(.165, .25, side * .105, .028, .035, .05, skin, rings: 5);
        limb(
          [.14, .175, side * .045, .016, .03, .016],
          [.105, .105, side * .12, .005, .02, .005],
          cream,
          count: 8,
          rings: 4,
        );
        var z = side * .07;
        limb(
          [.31, .60, z, .045, .12, .04],
          [.305, .73, z, .027, .06, .027],
          base,
          count: 3,
          cut: true,
        );
        limb(
          [.305, .74, z, .024, .05, .024],
          [.30, .87, z, .018, .05, .019],
          cream,
        );
        volume(.296, .905, z, .027, .03, .026, dark, rings: 6);
        z = side * .075;
        volume(
          .80,
          .55,
          z,
          .075,
          .16,
          .05,
          base,
          cut: true,
          rings: 14,
          part: 'round',
        );
        limb(
          [.805, .62, z, .045, .09, .038],
          [.85, .745, z, .026, .05, .026],
          base,
          cut: true,
          part: 'round',
        );
        limb(
          [.85, .75, z, .024, .05, .024],
          [.835, .87, z, .018, .05, .019],
          cream,
          part: 'round',
        );
        volume(.828, .905, z, .027, .03, .026, dark, rings: 6);
      }
      limb(
        [.895, .23, 0, .014, .05, .013],
        [.935, .36, 0, .011, .05, .011],
        skin,
        count: 7,
        rings: 4,
        part: 'tail',
      );
      limb(
        [.937, .40, 0, .011, .05, .011],
        [.94, .66, 0, .008, .05, .008],
        skin,
        count: 12,
        rings: 4,
        part: 'tail',
      );
      volume(
        .94,
        .71,
        0,
        .015,
        .06,
        .015,
        const Color(0xff3a2a26),
        part: 'tail',
      );
    }
    parts.sort((a, b) => a.$1.compareTo(b.$1));
    return parts;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * .52, size.height * .9),
        width: size.width * (.30 + .51 * cos(yaw).abs()),
        height: size.height * .095,
      ),
      Paint()..color = scheme.shadow.withValues(alpha: .18),
    );
    final points = <Offset>[], colors = <Color>[];
    for (final (_, corners, shades, _) in faces(size)) {
      for (final k in const [0, 1, 2, 0, 2, 3]) {
        points.add(corners[k]);
        colors.add(shades[k]);
      }
    }
    // One batch of triangles; BlendMode.dst keeps the vertex colours.
    canvas.drawVertices(
      ui.Vertices(ui.VertexMode.triangles, points, colors: colors),
      BlendMode.dst,
      Paint(),
    );
  }

  @override
  bool shouldRepaint(covariant _CutModelPainter oldDelegate) =>
      oldDelegate.selectedId != selectedId ||
      oldDelegate.scheme != scheme ||
      oldDelegate.pork != pork ||
      oldDelegate.yaw != yaw ||
      oldDelegate.pitch != pitch;
}

class _CutView {
  const _CutView(this.size, this.yaw, this.pitch);
  final Size size;
  final double yaw, pitch;

  (Offset, double) point(double x, double y, double z) {
    final dx = x - .50, dy = (y - .5) * size.height / size.width;
    final right = dx * cos(yaw) + z * sin(yaw);
    final depth = z * cos(yaw) - dx * sin(yaw);
    final up = dy * cos(pitch) - depth * sin(pitch);
    return (
      Offset(size.width * (.5 + right), size.height * .5 + size.width * up),
      depth * cos(pitch) + dy * sin(pitch),
    );
  }
}
