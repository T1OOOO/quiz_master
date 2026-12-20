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

  String _t(String ru, String en) => widget.ru ? ru : en;

  void _next() => setState(() {
    _step++;
    _answer = null;
  });

  void _switchAnimal(CutTrainerAnimal animal) => setState(() {
    _animal = animal;
    _selected = null;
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
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final region in _regions)
            ActionChip(
              avatar: CircleAvatar(child: Text(_marker(region))),
              label: Text(region.title(widget.ru)),
              onPressed: () => setState(() => _selected = region.id),
            ),
        ],
      ),
      if (_selected case final selected?)
        _regionCard(
          _regions.firstWhere((region) => region.id == selected),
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
                          .map((cut) => _cutButton(region, cut))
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
      final name = widget.ru ? cut.$1 : cut.$2;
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
    if (part.$2.contains(point)) return part.$4;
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
    x: .138,
    y: .34,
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
    x: .82,
    y: .72,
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

  List<(double, Path, Color, String)> faces(Size size) {
    final view = _CutView(size, yaw, pitch);
    final parts = <(double, Path, Color, String)>[];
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
    }) {
      final steps = 2 * rings;
      final grid = List.generate(rings + 1, (i) {
        final lat = pi * (i / rings - .5);
        return List.generate(steps, (j) {
          final lon = j * pi * 2 / steps;
          final px = x + rx * cos(lat) * cos(lon),
              py = y + ry * sin(lat),
              pz = z + rz * cos(lat) * sin(lon);
          return (view.point(px, py, pz), px, py, pz);
        });
      });
      for (var i = 0; i < rings; i++) {
        for (var j = 0; j < steps; j++) {
          final next = (j + 1) % steps;
          final a = grid[i][j],
              b = grid[i][next],
              c = grid[i + 1][next],
              d = grid[i + 1][j];
          final px = (a.$2 + b.$2 + c.$2 + d.$2) / 4;
          final py = (a.$3 + b.$3 + c.$3 + d.$3) / 4;
          final pz = (a.$4 + b.$4 + c.$4 + d.$4) / 4;
          // The ellipsoid gradient is a normal in the same coordinates
          // as the projection, where height is measured in canvas widths.
          final gx = (px - x) / (rx * rx);
          final gy = (py - y) / (ry * ry) * size.width / size.height;
          final gz = (pz - z) / (rz * rz);
          final length = sqrt(gx * gx + gy * gy + gz * gz);
          final nx = gx / length, ny = gy / length, nz = gz / length;
          final depth = nz * cos(yaw) - nx * sin(yaw);
          if (depth * cos(pitch) + ny * sin(pitch) < -.08) continue;
          var tint = color;
          var closest = double.infinity;
          var region = regions.first;
          for (final r in regions) {
            final dx = px - r.x, dy = (py - r.y) * .52;
            final distance = dx * dx + dy * dy;
            if (distance < closest) {
              closest = distance;
              region = r;
            }
          }
          if (!pork && x >= .88 && rx < .02) region = regions.last;
          if (cut && !pork) {
            // Keep the patches fixed in model coordinates as the cow turns.
            final edge =
                px + .023 * sin(19 * py + 6 * pz) + .013 * sin(37 * py);
            if ((edge > .346 && edge < .428) ||
                (edge > .58 && edge < .704) ||
                (py > .55 + .04 * sin(27 * px) && py < .68) ||
                (px < .29 && py > .41)) {
              tint = const Color(0xfff6ede2);
            }
          }
          if (selectedId == region.id && color != dark)
            tint = const Color(0xffffbc4f);
          final light =
              (-.32 * (nx * cos(yaw) + nz * sin(yaw)) - .65 * ny + .55 * depth)
                  .clamp(-1.0, 1.0);
          final shaded = Color.lerp(
            tint,
            light > 0 ? Colors.white : dark,
            light.abs() * (light > 0 ? .26 : .48),
          )!;
          final face = Path()
            ..addPolygon([a.$1.$1, b.$1.$1, c.$1.$1, d.$1.$1], true);
          parts.add((view.point(px, py, pz).$2, face, shaded, region.id));
        }
      }
    }

    for (final side in [-1.0, 1.0]) {
      for (final x in [.31, .813]) {
        final offset = x < .4 ? -.022 : .021;
        final foot = x + offset + side * (pork ? .019 : .054);
        volume(
          x + side * .022,
          .55,
          side * .064,
          .062,
          .166,
          .055,
          base,
          cut: true,
        );
        volume(
          (foot + x + side * .022) / 2,
          .665,
          side * .067,
          .036,
          .107,
          .033,
          skin,
        );
        volume(foot, .783, side * .067, .022, .119, .024, pork ? skin : cream);
        volume(foot - .009, .899, side * .067, .032, .032, .032, dark);
      }
    }
    volume(
      .57,
      .414,
      0,
      .35,
      pork ? .239 : .227,
      .133,
      base,
      cut: true,
      rings: 25,
    );
    volume(.797, .424, 0, .127, .215, .126, base, cut: true, rings: 15);
    volume(.30, .389, 0, .135, .208, .123, base, cut: true, rings: 15);
    volume(.20, .349, 0, .111, .145, .090, skin, cut: true);
    volume(
      .122,
      pork ? .342 : .283,
      0,
      .079,
      pork ? .144 : .16,
      .079,
      skin,
      rings: 15,
    );
    if (!pork) {
      volume(.08, .35, 0, .056, .128, .066, skin);
      volume(.052, .30, 0, .018, .115, .022, cream);
      volume(.72, .607, 0, .067, .082, .064, const Color(0xffde998e));
      for (final x in [.69, .74]) {
        for (final side in [-1.0, 1.0]) {
          volume(
            x,
            .688,
            side * .03,
            .009,
            .032,
            .009,
            const Color(0xffd68c80),
          );
        }
      }
    }
    volume(
      .072,
      pork ? .401 : .435,
      0,
      .059,
      .074,
      .072,
      pork ? const Color(0xfff4a9a7) : cream,
    );
    for (final side in [-1.0, 1.0]) {
      volume(
        .024,
        pork ? .385 : .426,
        side * .032,
        .01,
        .018,
        .012,
        dark,
        rings: 4,
      );
      volume(
        .082,
        pork ? .314 : .227,
        side * .071,
        .013,
        .025,
        .013,
        dark,
        rings: 6,
      );
      volume(
        .079,
        pork ? .303 : .216,
        side * .082,
        .004,
        .007,
        .004,
        Colors.white,
        rings: 4,
      );
      // Broad side ears make the silhouette read as a farm animal rather
      // than a generic four-legged block at small phone sizes.
      volume(
        .166,
        pork ? .286 : .181,
        side * .115,
        .040,
        .024,
        .056,
        pork ? const Color(0xffe89a8d) : skin,
        rings: 5,
      );
      if (pork) volume(.147, .20, side * .077, .031, .08, .046, skin);
      if (!pork) {
        for (var i = 0; i < 9; i++) {
          final t = i / 8;
          final radius = .017 - .014 * t;
          volume(
            .117 - .043 * t * t,
            .15 - .096 * t,
            side * (.053 + .042 * t),
            radius,
            .023,
            radius,
            cream,
            rings: 5,
          );
        }
      }
    }
    for (var i = 0; i < 12; i++) {
      final t = i / 11;
      volume(
        pork ? .928 - .028 * cos(t * pi * 2) : .88 + .066 * sin(t * pi * .62),
        pork ? .311 - .058 * sin(t * pi * 2) : .314 + t * .34,
        0,
        .011,
        .027,
        .012,
        !pork && i > 9 ? dark : skin,
        rings: 3,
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
    final paint = Paint();
    for (final (_, face, color, _) in faces(size)) {
      paint
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = .85;
      canvas.drawPath(face, paint);
      canvas.drawPath(face, paint..style = PaintingStyle.fill);
    }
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
