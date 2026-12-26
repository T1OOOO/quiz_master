/// Interactive periodic table for Quizipedia: a scalable 18-column grid that
/// fits the viewport, colour modes with a legend, search, keyboard navigation,
/// an element panel (side panel on wide screens, bottom sheet on phones) and
/// two training modes. Element values come from `periodic_data.dart`.
library;

import 'element_stories.dart';
import 'element_stories_en.dart';
import 'element_photos.dart';
import 'heavy_stories.dart';

import 'package:quiz_app/quiz_outcome.dart';

import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'map_interaction.dart';
import 'periodic_elements.dart';
import 'ui_text.dart';

export 'periodic_elements.dart'
    show PeriodicElement, periodicElements, ElementColorMode;

/// Side panel instead of a bottom sheet from this width on.
const periodicWideBreakpoint = 840.0;

/// Columns and rows of the drawn grid in cell units (labels and the f-block
/// gap included); the grid keeps this aspect ratio.
const _gridColumns = 18.6, _gridRows = 10.1;

enum PeriodicView { table, list }

String _t(BuildContext context, String en, String ru) =>
    Localizations.localeOf(context).languageCode == 'ru' ? ru : en.tr;

bool _isRussian(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ru';

List<String> _elementStory(BuildContext context, int number) =>
    _isRussian(context)
    ? [
        ...?elementStoriesRu[number],
        ...?heavyStoriesRu[number],
        ?extraElementFacts[number],
      ]
    : elementStoriesEn[number] ?? const [];

/// Cell colour for a legend key in the given mode.
Color legendColor(String key, ElementColorMode mode, Brightness brightness) {
  final (hue, saturation) = switch (mode) {
    ElementColorMode.category => switch (key) {
      'Alkali metal' => (2.0, .62),
      'Alkaline earth metal' => (30.0, .72),
      'Transition metal' => (50.0, .72),
      'Post-transition metal' => (140.0, .42),
      'Metalloid' => (172.0, .48),
      'Nonmetal' => (207.0, .62),
      'Halogen' => (262.0, .5),
      'Noble gas' => (300.0, .45),
      'Lanthanide' => (92.0, .5),
      'Actinide' => (338.0, .5),
      _ => (0.0, 0.0),
    },
    ElementColorMode.state => switch (key) {
      'solid' => (207.0, .55),
      'liquid' => (172.0, .55),
      'gas' => (30.0, .75),
      _ => (0.0, 0.0),
    },
    ElementColorMode.block => switch (key) {
      's' => (2.0, .6),
      'p' => (50.0, .7),
      'd' => (207.0, .6),
      _ => (140.0, .45),
    },
    ElementColorMode.metal => switch (key) {
      'metal' => (207.0, .6),
      'metalloid' => (50.0, .7),
      _ => (30.0, .7),
    },
  };
  final dark = brightness == Brightness.dark;
  final grey = saturation == 0;
  return HSLColor.fromAHSL(
    1,
    hue,
    saturation,
    grey ? (dark ? .3 : .86) : (dark ? .32 : .8),
  ).toColor();
}

Color elementColor(
  PeriodicElement e,
  ElementColorMode mode,
  Brightness brightness,
) => legendColor(e.colorKey(mode), mode, brightness);

class PeriodicTablePage extends StatefulWidget {
  const PeriodicTablePage({super.key});
  @override
  State<PeriodicTablePage> createState() => _PeriodicTablePageState();
}

class _PeriodicTablePageState extends State<PeriodicTablePage> {
  final _search = TextEditingController();
  final _gridFocus = FocusNode(debugLabel: 'periodic-grid');
  final _zoom = TransformationController();
  String _query = '';
  PeriodicView _view = PeriodicView.table;
  ElementColorMode _mode = ElementColorMode.category;
  String? _filterKey;
  bool _radioactiveOnly = false;
  bool get _hasFilters => _filterKey != null || _radioactiveOnly;
  int? _selected, _cursor, _hovered;
  double _panelWidth = 380;
  (int, int)? _zoomTarget;
  var _zoomRevision = 0;

  @override
  void dispose() {
    _search.dispose();
    _gridFocus.dispose();
    _zoom.dispose();
    super.dispose();
  }

  bool _passesFilters(PeriodicElement e) =>
      (!_radioactiveOnly || e.hasNoStableIsotopes) &&
      (_filterKey == null || e.colorKey(_mode) == _filterKey);

  List<PeriodicElement> get _matches =>
      searchElements(_query).where(_passesFilters).toList();

  bool _wide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= periodicWideBreakpoint;

  void _select(PeriodicElement e, {bool open = false, bool focusCell = false}) {
    setState(() {
      _selected = e.number;
      _cursor = e.number;
      if (focusCell) _zoomTarget = (e.number, ++_zoomRevision);
    });
    if (open && !_wide(context)) _openSheet(e);
  }

  void _step(int delta) {
    final current = _selected;
    if (current == null) return;
    final next = current + delta;
    if (next < 1 || next > periodicElements.length) return;
    _select(elementByNumber(next), focusCell: true);
  }

  Future<void> _openSheet(PeriodicElement e) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) => _ElementSheet(
      initial: e,
      mode: _mode,
      onChanged: (next) {
        if (mounted) _select(next, focusCell: true);
      },
      onTrain: (element) {
        Navigator.of(sheetContext).pop();
        _openTraining(element);
      },
    ),
  );

  void _openTraining(PeriodicElement? e) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ElementTrainingPage(initialNumber: e?.number),
    ),
  );

  KeyEventResult _onGridKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final direction = switch (key) {
      LogicalKeyboardKey.arrowLeft => GridDirection.left,
      LogicalKeyboardKey.arrowRight => GridDirection.right,
      LogicalKeyboardKey.arrowUp => GridDirection.up,
      LogicalKeyboardKey.arrowDown => GridDirection.down,
      _ => null,
    };
    if (direction != null) {
      final from = elementByNumber(_cursor ?? _selected ?? 1);
      final next = _cursor == null && _selected == null
          ? from
          : neighborElement(from, direction);
      if (next != null) setState(() => _cursor = next.number);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        key == LogicalKeyboardKey.space) {
      final cursor = _cursor;
      if (cursor != null) _select(elementByNumber(cursor), open: true);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final wide = _wide(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_t(context, 'Periodic table', 'Таблица Менделеева')),
        actions: [
          if (wide)
            TextButton.icon(
              onPressed: () => _openTraining(
                _selected == null ? null : elementByNumber(_selected!),
              ),
              icon: const Icon(Icons.school_outlined),
              label: Text(_t(context, 'Practise', 'Тренировка')),
            )
          else
            IconButton(
              tooltip: _t(context, 'Practise', 'Тренировка'),
              onPressed: () => _openTraining(
                _selected == null ? null : elementByNumber(_selected!),
              ),
              icon: const Icon(Icons.school_outlined),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: wide ? _wideBody(context) : _narrowBody(context),
    );
  }

  Widget _wideBody(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Keep enough room for the table/list even when the reader widens the
      // detail pane. This range also works at the 840px wide breakpoint.
      final maxPanelWidth = max(280.0, constraints.maxWidth * .46);
      final panelWidth = _panelWidth.clamp(280.0, maxPanelWidth).toDouble();
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: _controls(context),
                ),
                Expanded(
                  child: _view == PeriodicView.table
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                          child: _grid(context, zoomable: false),
                        )
                      : _elementList(context, scrollable: true),
                ),
              ],
            ),
          ),
          Semantics(
            label: _t(
              context,
              'Resize element information panel',
              'Изменить ширину панели элемента',
            ),
            child: MouseRegion(
              cursor: SystemMouseCursors.resizeLeftRight,
              child: GestureDetector(
                key: const Key('periodic-panel-resize'),
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (details) => setState(() {
                  _panelWidth = (_panelWidth - details.delta.dx)
                      .clamp(280.0, maxPanelWidth)
                      .toDouble();
                }),
                child: const SizedBox(
                  width: 10,
                  child: Center(child: VerticalDivider(width: 1)),
                ),
              ),
            ),
          ),
          SizedBox(
            width: panelWidth,
            child: _selected == null
                ? _panelPlaceholder(context)
                : SingleChildScrollView(
                    key: ValueKey('panel-$_selected'),
                    padding: const EdgeInsets.all(20),
                    child: _ElementDetails(
                      element: elementByNumber(_selected!),
                      mode: _mode,
                      onPrevious: _selected! > 1 ? () => _step(-1) : null,
                      onNext: _selected! < periodicElements.length
                          ? () => _step(1)
                          : null,
                      onTrain: () => _openTraining(elementByNumber(_selected!)),
                    ),
                  ),
          ),
        ],
      );
    },
  );

  Widget _narrowBody(BuildContext context) => MapScrollView(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _controls(context),
        const SizedBox(height: 8),
        if (_view == PeriodicView.table) ...[
          _mobileGrid(context),
          const SizedBox(height: 8),
          if (_selected != null) ...[
            _selectedStrip(context),
            _selectedStory(context),
          ] else
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 2, 4, 2),
              child: Text(
                _t(
                  context,
                  'Tap an element to read about it. Pinch or use the buttons to zoom.',
                  'Нажмите на элемент, чтобы прочитать о нём. Таблицу можно приблизить.',
                ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 10),
          _inlineLegend(context),
        ] else
          _elementList(context, scrollable: false),
      ],
    ),
  );

  Widget _mobileGrid(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = Size(
        constraints.maxWidth,
        max(260.0, constraints.maxWidth * _gridRows / _gridColumns),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: MapInteraction(
              child: SizedBox(
                height: size.height,
                child: _grid(context, zoomable: true),
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: ListenableBuilder(
              listenable: _zoom,
              builder: (context, _) {
                final scale = _zoom.value.getMaxScaleOnAxis();
                return Wrap(
                  children: [
                    IconButton(
                      tooltip: _t(context, 'Zoom out', 'Уменьшить'),
                      onPressed: scale > 1
                          ? () => _zoomBy(1 / 1.5, size)
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    Tooltip(
                      message: _t(context, 'Reset zoom', 'Сбросить масштаб'),
                      child: TextButton(
                        onPressed: scale > 1
                            ? () => _zoom.value = Matrix4.identity()
                            : null,
                        child: Text(
                          '${scale.toStringAsFixed(scale == scale.round() ? 0 : 1)}×',
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: _t(context, 'Zoom in', 'Увеличить'),
                      onPressed: scale < 6 ? () => _zoomBy(1.5, size) : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      );
    },
  );

  void _zoomBy(double factor, Size size) {
    final scale = (_zoom.value.getMaxScaleOnAxis() * factor).clamp(1.0, 6.0);
    final center = size.center(Offset.zero);
    final oldCenter = _zoom.toScene(center);
    final x = (center.dx - oldCenter.dx * scale).clamp(
      size.width * (1 - scale),
      0.0,
    );
    final y = (center.dy - oldCenter.dy * scale).clamp(
      size.height * (1 - scale),
      0.0,
    );
    _zoom.value = Matrix4.identity()
      ..translateByDouble(x, y, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  Future<void> _openFilters() => showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(
      builder: (context, refreshSheet) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _t(context, 'Filters', 'Фильтры'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _legend(context, (change) {
              setState(change);
              refreshSheet(() {});
            }),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(_t(context, 'Done', 'Готово')),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _controls(BuildContext context) {
    final matches = _query.trim().isEmpty
        ? const <PeriodicElement>[]
        : _matches;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('periodic-search'),
          controller: _search,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: _t(context, 'Clear', 'Очистить'),
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _search.clear();
                      setState(() => _query = '');
                    },
                  ),
            labelText: _t(
              context,
              'Name, symbol or number',
              'Название, символ или номер',
            ),
          ),
          onChanged: (value) => setState(() => _query = value),
          onSubmitted: (_) {
            if (matches.isNotEmpty) {
              _select(matches.first, open: true, focusCell: true);
            }
          },
        ),
        if (_query.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: matches.isEmpty
                ? Text(_t(context, 'No elements found', 'Элементы не найдены'))
                : Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final e in matches.take(8))
                        ActionChip(
                          key: Key('match-${e.number}'),
                          avatar: CircleAvatar(
                            backgroundColor: elementColor(
                              e,
                              _mode,
                              Theme.of(context).brightness,
                            ),
                            child: Text(
                              e.symbol,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                          label: Text(
                            '${_isRussian(context) ? e.nameRu : e.name} · ${e.number}',
                          ),
                          onPressed: () =>
                              _select(e, open: true, focusCell: true),
                        ),
                    ],
                  ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<PeriodicView>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: PeriodicView.table,
                  label: Text(_t(context, 'Table', 'Таблица')),
                ),
                ButtonSegment(
                  value: PeriodicView.list,
                  label: Text(_t(context, 'List', 'Список')),
                ),
              ],
              selected: {_view},
              onSelectionChanged: (s) => setState(() => _view = s.first),
            ),
            OutlinedButton.icon(
              onPressed: _openFilters,
              icon: Icon(
                _hasFilters ? Icons.filter_alt : Icons.filter_alt_outlined,
              ),
              label: Text(
                _hasFilters
                    ? _t(context, 'Filters active', 'Фильтры включены')
                    : _t(context, 'Filters', 'Фильтры'),
              ),
            ),
            if (_view == PeriodicView.table)
              IconButton(
                tooltip: _t(context, 'Periods and groups', 'Периоды и группы'),
                icon: const Icon(Icons.help_outline),
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (context) => AlertDialog(
                    scrollable: true,
                    title: Text(
                      _t(context, 'Periods and groups', 'Периоды и группы'),
                    ),
                    content: Text(
                      '${_t(context, 'Periods', 'Периоды')} —\n${_axisDescriptions(context, period: true)}\n\n'
                      '${_t(context, 'Groups', 'Группы')} —\n${_axisDescriptions(context, period: false)}',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          MaterialLocalizations.of(context).closeButtonLabel,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _grid(BuildContext context, {required bool zoomable}) {
    final brightness = Theme.of(context).brightness;
    final matches =
        (_query.trim().isEmpty
                ? periodicElements.where(_passesFilters)
                : _matches)
            .map((e) => e.number)
            .toSet();
    return _PeriodicGrid(
      key: const Key('periodic-grid'),
      russian: _isRussian(context),
      colorOf: (e) => elementColor(e, _mode, brightness),
      isDimmed: (e) => !matches.contains(e.number),
      hoverHint: (e) {
        final ru = _isRussian(context);
        final name = ru ? e.nameRu : e.name;
        final colour = legendEntries(_mode, russian: ru)
            .firstWhere(
              (entry) => entry.$1 == e.colorKey(_mode),
              orElse: () => ('', familySingular(e.family, russian: ru)),
            )
            .$2;
        return (
          '${e.symbol} — $name',
          [
            (
              '⚛️',
              _t(
                context,
                'Atomic number: ${e.number} ${e.number == 1 ? 'proton' : 'protons'}',
                'Атомный номер: ${e.number} — число протонов',
              ),
            ),
            ('↔️', _t(context, 'Period ${e.period}', 'Период ${e.period}')),
            if (e.group case final group?)
              ('↕️', _t(context, 'Group $group', 'Группа $group')),
            ('🎨', _t(context, 'Colour: $colour', 'Цвет: $colour')),
            if (e.hasNoStableIsotopes)
              (
                '☢️',
                _t(context, 'No stable isotopes', 'Нет стабильных изотопов'),
              ),
          ],
        );
      },
      selected: _selected,
      cursor: _cursor,
      hovered: _hovered,
      onHover: (e) {
        if (e?.number != _hovered) setState(() => _hovered = e?.number);
      },
      onSelect: (e) {
        if (!_wide(context) && _selected == e.number) {
          _openSheet(e);
        } else {
          _select(e);
        }
      },
      zoomable: zoomable,
      controller: zoomable ? _zoom : null,
      zoomTarget: zoomable ? _zoomTarget : null,
      focusNode: _gridFocus,
      onKey: _onGridKey,
    );
  }

  Widget _legend(BuildContext context, StateSetter update) {
    final brightness = Theme.of(context).brightness;
    final russian = _isRussian(context);
    final modes = {
      ElementColorMode.category: _t(context, 'Category', 'Категория'),
      ElementColorMode.state: _t(context, 'State', 'Состояние'),
      ElementColorMode.block: _t(context, 'Block', 'Блок'),
      ElementColorMode.metal: _t(context, 'Metals', 'Металлы'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 2,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              _t(context, 'Colour by:', 'Цвет:'),
              style: Theme.of(context).textTheme.labelLarge,
            ),
            for (final entry in modes.entries)
              ChoiceChip(
                key: Key('mode-${entry.key.name}'),
                label: Text(entry.value),
                selected: _mode == entry.key,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => update(() {
                  _mode = entry.key;
                  _filterKey = null;
                }),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 2,
          children: [
            for (final (key, label) in legendEntries(_mode, russian: russian))
              FilterChip(
                key: Key('legend-$key'),
                avatar: CircleAvatar(
                  backgroundColor: legendColor(key, _mode, brightness),
                ),
                label: Text(label),
                selected: _filterKey == key,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                onSelected: (_) =>
                    update(() => _filterKey = _filterKey == key ? null : key),
              ),
            FilterChip(
              key: const Key('filter-radioactive'),
              label: Text(_t(context, 'Radioactive', 'Радиоактивные')),
              tooltip: _t(
                context,
                'No stable isotopes',
                'Нет стабильных изотопов',
              ),
              selected: _radioactiveOnly,
              onSelected: (value) => update(() => _radioactiveOnly = value),
            ),
            if (_hasFilters)
              TextButton(
                key: const Key('clear-periodic-filters'),
                onPressed: () => update(() {
                  _filterKey = null;
                  _radioactiveOnly = false;
                }),
                child: Text(_t(context, 'Clear filters', 'Сбросить фильтры')),
              ),
          ],
        ),
      ],
    );
  }

  /// The colour key under the phone table: it explains the colours without
  /// opening the filter sheet, and a tap keeps only that group.
  Widget _inlineLegend(BuildContext context) {
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    return Wrap(
      key: const Key('inline-legend'),
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (key, label) in legendEntries(
          _mode,
          russian: _isRussian(context),
        ))
          Material(
            color: _filterKey == key
                ? theme.colorScheme.secondaryContainer
                : theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(20),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: Key('inline-legend-$key'),
              onTap: () =>
                  setState(() => _filterKey = _filterKey == key ? null : key),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 34),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: legendColor(key, _mode, brightness),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Flexible(
                        child: Text(label, style: theme.textTheme.labelMedium),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// A few lines about the chosen element right under the table; the full
  /// article opens on tap.
  Widget _selectedStory(BuildContext context) {
    final e = elementByNumber(_selected!);
    final theme = Theme.of(context);
    final text = _elementStory(context, e.number).firstOrNull;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Card(
        key: const Key('selected-story'),
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openSheet(e),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  text,
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.35),
                ),
                const SizedBox(height: 6),
                Text(
                  _t(context, 'Read in full', 'Читать полностью'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _selectedStrip(BuildContext context) {
    final e = elementByNumber(_selected!);
    final russian = _isRussian(context);
    return Card(
      key: const Key('selected-strip'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openSheet(e),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 6, 2, 6),
          child: Row(
            children: [
              _SymbolTile(element: e, mode: _mode, size: 44),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      russian ? e.nameRu : e.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '№ ${e.number} · ${familySingular(e.family, russian: russian)}',
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: _t(context, 'Previous element', 'Предыдущий элемент'),
                onPressed: e.number > 1 ? () => _step(-1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                tooltip: _t(context, 'Next element', 'Следующий элемент'),
                onPressed: e.number < periodicElements.length
                    ? () => _step(1)
                    : null,
                icon: const Icon(Icons.chevron_right),
              ),
              IconButton(
                tooltip: _t(context, 'Details', 'Подробнее'),
                onPressed: () => _openSheet(e),
                icon: const Icon(Icons.info_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _elementList(BuildContext context, {required bool scrollable}) {
    final russian = _isRussian(context);
    final brightness = Theme.of(context).brightness;
    final items = _query.trim().isEmpty
        ? periodicElements.where(_passesFilters).toList()
        : _matches;
    Widget tile(PeriodicElement e) => ListTile(
      key: Key('element-tile-${e.number}'),
      leading: _listVisual(e, size: 44),
      title: Text(russian ? e.nameRu : e.name),
      subtitle: Text(
        '№ ${e.number} · ${familySingular(e.family, russian: russian)}',
      ),
      trailing: Text(
        e.mass,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      selected: _selected == e.number,
      selectedTileColor: elementColor(
        e,
        _mode,
        brightness,
      ).withValues(alpha: .3),
      onTap: () => _select(e, open: true),
    );
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(_t(context, 'No elements found', 'Элементы не найдены')),
      );
    }
    if (scrollable) {
      return LayoutBuilder(
        builder: (context, constraints) {
          // A grid makes scanning all 118 elements practical on desktop and
          // removes the large empty area a single-column list left behind.
          final columns = (constraints.maxWidth / 250)
              .floor()
              .clamp(2, 4)
              .toInt();
          return GridView.builder(
            key: const Key('periodic-list-grid'),
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              mainAxisExtent: 76,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final e = items[i];
              final selected = _selected == e.number;
              return Material(
                color: selected
                    ? elementColor(e, _mode, brightness).withValues(alpha: .3)
                    : Theme.of(context).colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  key: Key('element-tile-${e.number}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _select(e, open: true),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        _listVisual(e, size: 42),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                russian ? e.nameRu : e.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '№ ${e.number} · ${familySingular(e.family, russian: russian)}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          e.mass,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    }
    return Column(children: [for (final e in items) tile(e)]);
  }

  /// The list is a visual catalogue too: where an editorial element photo is
  /// available, show it without making the symbol (the fastest scanning cue)
  /// disappear.  Elements without an approved photo keep their colour tile.
  Widget _listVisual(PeriodicElement element, {required double size}) {
    if (elementPhotos.containsKey(element.number)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            Image.asset(
              'assets/quizipedia/element-photo-${element.number}.webp',
              width: size,
              height: size,
              fit: BoxFit.contain,
              semanticLabel: _t(
                context,
                'Photo of ${element.name}',
                'Фото: ${element.nameRu}',
              ),
              errorBuilder: (_, _, _) =>
                  _SymbolTile(element: element, mode: _mode, size: size),
            ),
            Container(
              margin: const EdgeInsets.all(2),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: .66),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                element.symbol,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return _SymbolTile(element: element, mode: _mode, size: size);
  }

  Widget _panelPlaceholder(BuildContext context) => Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.science_outlined,
          size: 48,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 12),
        Text(
          _t(
            context,
            'Select an element in the table',
            'Выберите элемент в таблице',
          ),
          style: Theme.of(context).textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          _t(
            context,
            'The upper-left number is atomic number; the upper-right corner is atomic mass. A coral outline means no stable isotopes.',
            'Слева вверху — порядковый номер, справа — атомная масса. Коралловая рамка означает: стабильных изотопов нет.',
          ),
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          _t(
            context,
            '57–71 and 89–103 are placed below to keep their groups aligned with the main table.',
            '57–71 и 89–103 вынесены вниз, чтобы главная таблица сохранила выравнивание групп.',
          ),
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

typedef _PeriodicHint = (String title, List<(String emoji, String text)> lines);

/// The grid itself: a CustomPaint that fits its constraints, with per-cell
/// semantics, hover, optional pinch zoom and manual double-tap detection.
class _PeriodicGrid extends StatefulWidget {
  const _PeriodicGrid({
    super.key,
    required this.russian,
    required this.colorOf,
    required this.isDimmed,
    required this.onSelect,
    this.selected,
    this.cursor,
    this.hovered,
    this.onHover,
    this.hoverHint,
    this.marks = const {},
    this.zoomable = false,
    this.tapZoomsWhenSmall = false,
    this.controller,
    this.zoomTarget,
    this.focusNode,
    this.onKey,
  });

  final bool russian;
  final Color Function(PeriodicElement) colorOf;
  final bool Function(PeriodicElement) isDimmed;
  final ValueChanged<PeriodicElement> onSelect;
  final ValueChanged<PeriodicElement?>? onHover;
  final _PeriodicHint Function(PeriodicElement)? hoverHint;
  final int? selected, cursor, hovered;

  /// Fill overrides, e.g. correct/wrong answers in training.
  final Map<int, Color> marks;
  final bool zoomable;

  /// On small cells a single tap zooms in first instead of selecting.
  final bool tapZoomsWhenSmall;
  final TransformationController? controller;

  /// (element number, revision): when the revision changes the view zooms to
  /// that element (zoomable grids only).
  final (int, int)? zoomTarget;
  final FocusNode? focusNode;
  final FocusOnKeyEventCallback? onKey;

  @override
  State<_PeriodicGrid> createState() => _PeriodicGridState();
}

class _PeriodicGridState extends State<_PeriodicGrid> {
  final _hoverOverlay = OverlayPortalController();
  PeriodicElement? _hintElement;
  ({bool period, int number})? _hintAxis;
  Offset _hintPosition = Offset.zero;

  void _updateHover(
    PeriodicElement? element, [
    Offset? position,
    ({bool period, int number})? axis,
  ]) {
    if (_hintElement == element && _hintAxis == axis) return;
    _hintElement = element;
    _hintAxis = axis;
    widget.onHover?.call(element);
    if ((element == null && axis == null) || position == null) {
      _hoverOverlay.hide();
    } else {
      _hintPosition = position;
      _hoverOverlay.show();
    }
  }

  static const minScale = 1.0, maxScale = 6.0;
  TransformationController? _ownController;
  TransformationController get _controller =>
      widget.controller ?? (_ownController ??= TransformationController());
  final _glyphs = <String, TextPainter>{};
  PeriodicGridGeometry? _geometry;
  Offset? _lastTapAt;
  Timer? _doubleTapTimer;

  @override
  void didUpdateWidget(covariant _PeriodicGrid old) {
    super.didUpdateWidget(old);
    if (widget.zoomable &&
        widget.zoomTarget != null &&
        widget.zoomTarget != old.zoomTarget) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _zoomToElement(widget.zoomTarget!.$1);
      });
    }
  }

  @override
  void dispose() {
    _doubleTapTimer?.cancel();
    _ownController?.dispose();
    for (final painter in _glyphs.values) {
      painter.dispose();
    }
    super.dispose();
  }

  double get _scale => _controller.value.getMaxScaleOnAxis();

  void _zoomTo(double scale, Offset focal) {
    final geometry = _geometry;
    if (geometry == null) return;
    final s = scale.clamp(minScale, maxScale).toDouble();
    if (s <= minScale) {
      _controller.value = Matrix4.identity();
      return;
    }
    final size = geometry.size;
    final tx = (focal.dx * (1 - s)).clamp(size.width * (1 - s), 0.0);
    final ty = (focal.dy * (1 - s)).clamp(size.height * (1 - s), 0.0);
    _controller.value = Matrix4.identity()
      ..translateByDouble(tx, ty, 0, 1)
      ..scaleByDouble(s, s, 1, 1);
  }

  void _zoomToElement(int number) {
    final geometry = _geometry;
    if (geometry == null) return;
    final e = elementByNumber(number);
    final center = geometry.cellRect(e.gridRow, e.gridColumn).center;
    _zoomTo(max(_scale, max(2.5, 44 / geometry.cell)), center);
  }

  void _onTapUp(TapUpDetails details) {
    widget.focusNode?.requestFocus();
    final geometry = _geometry;
    if (geometry == null) return;
    final local = details.localPosition;
    if (widget.zoomable) {
      final previous = _lastTapAt;
      final doubleTap =
          _doubleTapTimer?.isActive == true &&
          previous != null &&
          (local - previous).distance < 40 / _scale;
      _doubleTapTimer?.cancel();
      if (doubleTap) {
        _lastTapAt = null;
        if (_scale > 1.2) {
          _controller.value = Matrix4.identity();
        } else {
          _zoomTo(max(2.5, 44 / geometry.cell), local);
        }
        return;
      }
      _lastTapAt = local;
      final e = geometry.hitElement(local);
      // A tap on the already selected cell opens it, so it waits out the
      // double-tap window; a fresh selection responds at once.
      final deferred = e != null && e.number == widget.selected;
      _doubleTapTimer = Timer(kDoubleTapTimeout, () {
        _lastTapAt = null;
        if (deferred && mounted) widget.onSelect(e);
      });
      if (widget.tapZoomsWhenSmall && geometry.cell * _scale < 32) {
        _zoomTo(max(2.5, 44 / geometry.cell), local);
        return;
      }
      if (deferred) return;
      if (e != null) widget.onSelect(e);
      return;
    }
    final e = geometry.hitElement(local);
    if (e != null) widget.onSelect(e);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth.isFinite
          ? constraints.maxWidth
          : 18 * 56.0;
      final height = constraints.maxHeight.isFinite
          ? constraints.maxHeight
          : width * _gridRows / _gridColumns;
      final geometry = PeriodicGridGeometry.fit(Size(width, height));
      _geometry = geometry;
      return Focus(
        focusNode: widget.focusNode,
        onKeyEvent: widget.onKey,
        child: Builder(
          builder: (context) => _buildPaint(
            context,
            geometry,
            showCursor: Focus.of(context).hasFocus,
          ),
        ),
      );
    },
  );

  Widget _buildPaint(
    BuildContext context,
    PeriodicGridGeometry geometry, {
    required bool showCursor,
  }) {
    final width = geometry.size.width;
    final height = geometry.size.height;
    final theme = Theme.of(context);
    final painter = _TablePainter(
      geometry: geometry,
      glyphs: _glyphs,
      russian: widget.russian,
      colorOf: widget.colorOf,
      isDimmed: widget.isDimmed,
      marks: widget.marks,
      selected: widget.selected,
      cursor: widget.cursor,
      hovered: widget.hovered,
      showCursor: showCursor,
      colors: theme.colorScheme,
      onSelect: widget.onSelect,
    );
    Widget paint = MouseRegion(
      onHover: widget.hoverHint == null
          ? null
          : (event) => _updateHover(
              geometry.hitElement(event.localPosition),
              event.position,
              geometry._hitAxis(event.localPosition),
            ),
      onExit: widget.hoverHint == null ? null : (_) => _updateHover(null),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (details) {
          _updateHover(null);
          _onTapUp(details);
        },
        child: CustomPaint(size: geometry.size, painter: painter),
      ),
    );
    if (widget.zoomable) {
      paint = InteractiveViewer(
        transformationController: _controller,
        onInteractionStart: (_) => _updateHover(null),
        minScale: minScale,
        maxScale: maxScale,
        boundaryMargin: EdgeInsets.zero,
        child: SizedBox(width: width, height: height, child: paint),
      );
    }
    if (widget.hoverHint == null) return paint;
    return OverlayPortal(
      controller: _hoverOverlay,
      overlayChildBuilder: (context) {
        final element = _hintElement;
        final axis = _hintAxis;
        if (element == null && axis == null) return const SizedBox.shrink();
        final (title, lines) = element == null
            ? _axisHint(context, axis!)
            : widget.hoverHint!(element);
        return IgnorePointer(
          child: ExcludeSemantics(
            child: CustomSingleChildLayout(
              delegate: _CellHintLayout(_hintPosition),
              child: Material(
                key: const Key('periodic-hover-card'),
                elevation: 6,
                color: theme.colorScheme.surfaceContainerHigh,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 6),
                      for (final (emoji, line) in lines)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _PeriodicEmoji(emoji),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  line,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      child: paint,
    );
  }
}

_PeriodicHint _axisHint(
  BuildContext context,
  ({bool period, int number}) axis,
) => axis.period
    ? (
        _t(context, 'Period ${axis.number}', 'Период ${axis.number}'),
        [
          (
            '↔️',
            _t(context, 'Horizontal row · ', 'Горизонтальный ряд · ') +
                _axisDescription(context, period: true, number: axis.number),
          ),
        ],
      )
    : (
        _t(context, 'Group ${axis.number}', 'Группа ${axis.number}'),
        [
          (
            '↕️',
            _t(context, 'Vertical column · ', 'Вертикальный столбец · ') +
                _axisDescription(context, period: false, number: axis.number),
          ),
        ],
      );

const _periodFeatures = <int, (String, String)>{
  1: (
    'Only the 1s shell is filled: H and He; ends with the first noble gas.',
    'Самый короткий ряд. На первой оболочке помещаются только два электрона. У водорода один, у гелия уже два.',
  ),
  2: (
    'The 2s and 2p blocks fill: light elements from Li to Ne, ending in a noble gas.',
    'Восемь элементов от лития до неона. По мере заполнения второй оболочки встречаются углерод, азот и кислород — основа множества веществ живой клетки.',
  ),
  3: (
    'The 3s and 3p blocks fill: Na to Ar, with metals changing toward nonmetals.',
    'Слева — активный металл натрий, ближе к правому краю — неметалл хлор. Вместе они образуют поваренную соль. Ряд заканчивает аргон.',
  ),
  4: (
    'The first long period: the 4s, 3d and 4p blocks include the transition metals.',
    'Здесь впервые 18 мест. Между кальцием и галлием расположены десять элементов 3d-ряда, среди них железо, никель и медь.',
  ),
  5: (
    'The 5s, 4d and 5p blocks fill; it contains the full second transition series.',
    'В середине заполняется 4d-подуровень. Здесь находится технеций — первый в порядке атомных номеров элемент, у которого нет стабильных изотопов.',
  ),
  6: (
    'The 6s, 4f, 5d and 6p blocks fill; lanthanides belong to this period.',
    'Первый ряд из 32 элементов. Лантаноиды вынесены под основную таблицу, чтобы она помещалась на экране. На самом деле они стоят между барием и гафнием.',
  ),
  7: (
    'The 7s, 5f, 6d and 7p blocks fill; actinides are here and all elements are radioactive.',
    'Ни у одного элемента этого ряда нет стабильных изотопов. К нему относятся актиноиды, включая торий и уран. Ряд завершает оганесон с номером 118.',
  ),
};
const _groupFeatures = <int, (String, String)>{
  1: (
    'Each atom has one outer electron. Hydrogen is a nonmetal. The alkali metals readily form +1 ions.',
    'У всех по одному электрону на внешней оболочке. Водород — неметалл, а натрий и другие щелочные металлы легко отдают этот электрон и образуют ионы +1.',
  ),
  2: (
    'Two valence electrons; alkaline earth metals commonly form +2 ions.',
    'Два валентных электрона; щёлочноземельные металлы обычно дают ионы +2.',
  ),
  3: (
    'Scandium and yttrium usually form +3 ions.',
    'У скандия и иттрия в соединениях обычно степень окисления +3. Эти лёгкие по сравнению с соседями металлы используют в сплавах.',
  ),
  4: (
    'Transition-metal column; titanium is light and forms durable alloys.',
    'Переходные металлы; титан лёгкий и образует прочные сплавы.',
  ),
  5: (
    'Transition-metal column; vanadium and its neighbours show several oxidation states.',
    'Переходные металлы; ванадий и соседи имеют несколько степеней окисления.',
  ),
  6: (
    'Transition metals including chromium and tungsten; hard, high-temperature materials.',
    'Переходные металлы, включая хром и вольфрам; твёрдые жаростойкие материалы.',
  ),
  7: (
    'Transition metals including manganese; rich redox chemistry.',
    'Переходные металлы, включая марганец; разнообразная окислительно-восстановительная химия.',
  ),
  8: (
    'Iron-group transition metals; Fe, Ru and Os have related chemistry.',
    'Переходные металлы железной группы; Fe, Ru и Os химически родственны.',
  ),
  9: (
    'Cobalt-group transition metals; Co, Rh and Ir are catalytic metals.',
    'Переходные металлы кобальтовой группы; Co, Rh и Ir — катализаторы.',
  ),
  10: (
    'Nickel-group transition metals; Ni, Pd and Pt resist corrosion and catalyse reactions.',
    'Переходные металлы никелевой группы; Ni, Pd и Pt устойчивы и катализируют реакции.',
  ),
  11: (
    'Coinage metals: Cu, Ag and Au conduct electricity and are readily worked.',
    'Монетные металлы: Cu, Ag и Au проводят ток и легко обрабатываются.',
  ),
  12: (
    'Zn-group metals; filled d shell, with Zn, Cd and Hg chemistry.',
    'Металлы цинковой группы; заполненный d-слой, химия Zn, Cd и Hg.',
  ),
  13: (
    'Boron group; three valence electrons, from metalloid B to metallic Tl.',
    'Группа бора. На внешней оболочке три электрона. Вверху находится полуметалл бор, ниже — металлы, в их числе алюминий и таллий.',
  ),
  14: (
    'Carbon group; four valence electrons and the key semiconductor Si.',
    'У углерода и кремния по четыре внешних электрона. Кремний проводит ток хуже металлов, но его проводимость можно менять примесями.',
  ),
  15: (
    'Pnictogens; five valence electrons, including N, P and Bi.',
    'У азота, фосфора и висмута по пять внешних электронов. При этом азот при комнатной температуре — газ, а висмут — твёрдый металл.',
  ),
  16: (
    'Chalcogens; six valence electrons and common −2 compounds.',
    'У халькогенов шесть внешних электронов. В воде у кислорода степень окисления −2, как у серы в сероводороде.',
  ),
  17: (
    'Halogens; seven valence electrons, very reactive nonmetals that form −1 ions.',
    'Галогены. До заполнения внешней оболочки не хватает одного электрона. Принимая его, атом хлора превращается в ион Cl⁻, как в поваренной соли.',
  ),
  18: (
    'Noble gases; closed valence shells make them unusually unreactive.',
    'Благородные газы; замкнутые внешние оболочки делают их малоактивными.',
  ),
};

String _axisDescription(
  BuildContext context, {
  required bool period,
  required int number,
}) {
  final item = (period ? _periodFeatures : _groupFeatures)[number]!;
  return _t(context, item.$1, item.$2);
}

String _axisDescriptions(
  BuildContext context, {
  required bool period,
}) => List.generate((period ? 7 : 18), (i) {
  final n = i + 1;
  return '${period ? _t(context, 'Period', 'Период') : _t(context, 'Group', 'Группа')} $n: ${_axisDescription(context, period: period, number: n)}';
}).join('\n');

class _PeriodicEmoji extends StatelessWidget {
  const _PeriodicEmoji(this.emoji);
  final String emoji;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(child: Text(emoji));
}

class _CellHintLayout extends SingleChildLayoutDelegate {
  const _CellHintLayout(this.anchor);

  final Offset anchor;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints(maxWidth: min(280.0, constraints.maxWidth));

  @override
  Offset getPositionForChild(Size size, Size childSize) => positionDependentBox(
    size: size,
    childSize: childSize,
    target: anchor,
    preferBelow: true,
    verticalOffset: 16,
  );

  @override
  bool shouldRelayout(_CellHintLayout oldDelegate) =>
      oldDelegate.anchor != anchor;
}

/// Cell layout of the drawn grid inside a box of [size]; exposed so tests
/// can tap a cell without duplicating the layout rules.
class PeriodicGridGeometry {
  const PeriodicGridGeometry({
    required this.cell,
    required this.origin,
    required this.size,
  });

  /// The largest grid that fits [size], centred.
  factory PeriodicGridGeometry.fit(Size size) {
    final cell = min(size.width / _gridColumns, size.height / _gridRows);
    return PeriodicGridGeometry(
      cell: cell,
      origin: Offset(
        (size.width - cell * _gridColumns) / 2,
        (size.height - cell * _gridRows) / 2,
      ),
      size: size,
    );
  }
  final double cell;
  final Offset origin;
  final Size size;

  double get labelWidth => cell * .6;
  double get headerHeight => cell * .6;

  /// Vertical cell offset of a logical row (the f-block rows sit lower).
  double rowY(int row) => row <= 6 ? row.toDouble() : row + .5;

  Rect cellRect(int row, int column) => Rect.fromLTWH(
    origin.dx + labelWidth + column * cell,
    origin.dy + headerHeight + rowY(row) * cell,
    cell,
    cell,
  );

  ({bool period, int number})? _hitAxis(Offset point) {
    final local = point - origin;
    if (local.dy >= 0 &&
        local.dy < headerHeight &&
        local.dx >= labelWidth &&
        local.dx < labelWidth + 18 * cell) {
      return (
        period: false,
        number: ((local.dx - labelWidth) / cell).floor() + 1,
      );
    }
    if (local.dx >= 0 &&
        local.dx < labelWidth &&
        local.dy >= headerHeight &&
        local.dy < headerHeight + 7 * cell) {
      return (
        period: true,
        number: ((local.dy - headerHeight) / cell).floor() + 1,
      );
    }
    return null;
  }

  PeriodicElement? hitElement(Offset p) {
    final x = (p.dx - origin.dx - labelWidth) / cell;
    final y = (p.dy - origin.dy - headerHeight) / cell;
    if (x < 0 || x >= 18 || y < 0) return null;
    final int row;
    if (y < 7) {
      row = y.floor();
    } else if (y >= 7.5 && y < 9.5) {
      row = (y - .5).floor();
    } else {
      return null;
    }
    return elementAt(row, x.floor());
  }
}

class _TablePainter extends CustomPainter {
  _TablePainter({
    required this.geometry,
    required this.glyphs,
    required this.russian,
    required this.colorOf,
    required this.isDimmed,
    required this.marks,
    required this.selected,
    required this.cursor,
    required this.hovered,
    required this.showCursor,
    required this.colors,
    required this.onSelect,
  });

  final PeriodicGridGeometry geometry;
  final Map<String, TextPainter> glyphs;
  final bool russian;
  final Color Function(PeriodicElement) colorOf;
  final bool Function(PeriodicElement) isDimmed;
  final Map<int, Color> marks;
  final int? selected, cursor, hovered;
  final bool showCursor;
  final ColorScheme colors;
  final ValueChanged<PeriodicElement> onSelect;

  TextPainter _glyph(
    String text,
    double size,
    Color color, {
    FontWeight weight = FontWeight.normal,
  }) {
    final key = '$text|${size.toStringAsFixed(2)}|${color.toARGB32()}|$weight';
    return glyphs.putIfAbsent(
      key,
      () => TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: size,
            color: color,
            fontWeight: weight,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(),
    );
  }

  void _paintText(
    Canvas canvas,
    String text,
    double size,
    Color color,
    Offset center, {
    FontWeight weight = FontWeight.normal,
    double? maxWidth,
  }) {
    var painter = _glyph(text, size, color, weight: weight);
    if (maxWidth != null && painter.width > maxWidth) {
      final shrunk = size * maxWidth / painter.width;
      if (shrunk < size * .6) return;
      painter = _glyph(text, shrunk, color, weight: weight);
    }
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final g = geometry;
    final cell = g.cell;
    final hoveredElement = hovered == null ? null : elementByNumber(hovered!);
    final labelColor = colors.onSurfaceVariant;
    final labelSize = (cell * .34).clamp(6.0, 14.0);

    // Period and group bands for the hovered element.
    if (hoveredElement != null) {
      final band = Paint()..color = colors.primary.withValues(alpha: .1);
      final row = hoveredElement.gridRow;
      final first = g.cellRect(row, 0);
      final last = g.cellRect(row, 17);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(
            first.left - g.labelWidth,
            first.top,
            last.right,
            first.bottom,
          ),
          Radius.circular(cell * .15),
        ),
        band,
      );
      if (!hoveredElement.isFBlockRow) {
        final col = hoveredElement.gridColumn;
        final top = g.cellRect(0, col);
        final bottom = g.cellRect(6, col);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              top.left,
              top.top - g.headerHeight,
              top.right,
              bottom.bottom,
            ),
            Radius.circular(cell * .15),
          ),
          band,
        );
      }
    }

    // Group numbers above the columns, period numbers left of the rows.
    for (var col = 0; col < 18; col++) {
      final rect = g.cellRect(0, col);
      final active = hoveredElement?.gridColumn == col;
      _paintText(
        canvas,
        '${col + 1}',
        labelSize,
        active ? colors.primary : labelColor,
        Offset(rect.center.dx, rect.top - g.headerHeight / 2),
        weight: active ? FontWeight.bold : FontWeight.normal,
      );
    }
    for (var row = 0; row < 7; row++) {
      final rect = g.cellRect(row, 0);
      final active = hoveredElement?.gridRow == row;
      _paintText(
        canvas,
        '${row + 1}',
        labelSize,
        active ? colors.primary : labelColor,
        Offset(rect.left - g.labelWidth / 2, rect.center.dy),
        weight: active ? FontWeight.bold : FontWeight.normal,
      );
    }
    // These cells are explicit wayfinding links to the detached f-block rows.
    for (final (row, number, name) in [
      (5, '57–71', russian ? 'лантаноиды' : 'lanthanoids'.tr),
      (6, '89–103', russian ? 'актиноиды' : 'actinoids'.tr),
    ]) {
      final rect = g.cellRect(row, 2).deflate(cell * .08);
      final color = colorOf(elementByNumber(row == 5 ? 57 : 89));
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(cell * .12)),
        Paint()
          ..color = color.withValues(alpha: .45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(1, cell * .03),
      );
      _paintText(
        canvas,
        number,
        cell * .17,
        labelColor,
        Offset(rect.center.dx, rect.center.dy - cell * .12),
        weight: FontWeight.bold,
        maxWidth: rect.width * .9,
      );
      _paintText(
        canvas,
        name,
        cell * .12,
        labelColor,
        Offset(rect.center.dx, rect.center.dy + cell * .14),
        maxWidth: rect.width * .9,
      );
    }

    final gap = cell * .06;
    final radius = Radius.circular(cell * .12);
    final showNumber = cell >= 22;
    final showName = cell >= 54;
    for (final e in periodicElements) {
      final rect = g.cellRect(e.gridRow, e.gridColumn).deflate(gap);
      final dimmed = isDimmed(e);
      final mark = marks[e.number];
      var fill = mark ?? colorOf(e);
      var ink = mark == null ? colors.onSurface : Colors.white;
      if (dimmed && mark == null) {
        fill = fill.withValues(alpha: .2);
        ink = ink.withValues(alpha: .35);
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, radius),
        Paint()..color = fill,
      );
      if (hovered == e.number) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, radius),
          Paint()
            ..color = colors.onSurface.withValues(alpha: .7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(1, cell * .04),
        );
      }
      if (selected == e.number) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, radius),
          Paint()
            ..color = colors.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(2, cell * .08),
        );
      }
      // Radioactive elements remain recognisable in every colour mode.
      if (e.hasNoStableIsotopes) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.deflate(cell * .045), radius),
          Paint()
            ..color = const Color(0xffff765f)
                .withValues(alpha: dimmed ? .35 : .9)
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(1, cell * .025),
        );
      }
      if (showCursor && cursor == e.number) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect.inflate(gap * .8), radius),
          Paint()
            ..color = colors.tertiary
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(1.5, cell * .05),
        );
      }
      final symbolSize = showName ? cell * .34 : cell * .42;
      final symbolY = showName
          ? rect.top + cell * .46
          : showNumber
          ? rect.top + cell * .56
          : rect.center.dy;
      _paintText(
        canvas,
        e.symbol,
        symbolSize,
        ink,
        Offset(rect.center.dx, symbolY),
        weight: FontWeight.bold,
        maxWidth: rect.width * .95,
      );
      if (showNumber) {
        _paintText(
          canvas,
          '${e.number}',
          cell * .2,
          ink.withValues(alpha: ink.a * .85),
          Offset(rect.left + cell * .06 + cell * .14, rect.top + cell * .15),
        );
      }
      // Atomic mass uses the otherwise empty upper-right corner.  Keep the
      // compact value readable on a real table instead of a decorative mark.
      if (showName) {
        final mass = e.mass.length > 6 ? e.mass.substring(0, 6) : e.mass;
        _paintText(
          canvas,
          mass,
          cell * .115,
          ink.withValues(alpha: ink.a * .85),
          Offset(rect.right - cell * .07 - cell * .19, rect.top + cell * .15),
          maxWidth: rect.width * .38,
        );
      }
      if (showName) {
        _paintText(
          canvas,
          russian ? e.nameRu : e.name,
          cell * .15,
          ink.withValues(alpha: ink.a * .9),
          Offset(rect.center.dx, rect.bottom - cell * .14),
          maxWidth: rect.width * .92,
        );
      }
    }
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (size) => [
        for (final e in periodicElements)
          CustomPainterSemantics(
            rect: geometry.cellRect(e.gridRow, e.gridColumn),
            properties: SemanticsProperties(
              label:
                  '${e.symbol}, ${(russian ? e.nameRu : e.name).toLowerCase()}, ${e.number}',
              textDirection: TextDirection.ltr,
              button: true,
              selected: selected == e.number,
              onTap: () => onSelect(e),
            ),
          ),
      ];

  @override
  bool shouldRepaint(covariant _TablePainter old) => true;

  @override
  bool shouldRebuildSemantics(covariant _TablePainter old) =>
      old.selected != selected ||
      old.russian != russian ||
      old.geometry.cell != geometry.cell ||
      old.geometry.origin != geometry.origin;
}

/// Coloured square with the symbol and number, for lists and panels.
class _SymbolTile extends StatelessWidget {
  const _SymbolTile({
    required this.element,
    required this.mode,
    required this.size,
  });
  final PeriodicElement element;
  final ElementColorMode mode;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: elementColor(element, mode, theme.brightness),
        borderRadius: BorderRadius.circular(size * .14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            element.symbol,
            style: TextStyle(
              fontSize: size * .38,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
              height: 1,
            ),
            textScaler: TextScaler.noScaling,
          ),
          Text(
            '${element.number}',
            style: TextStyle(
              fontSize: size * .2,
              color: theme.colorScheme.onSurface,
              height: 1.2,
            ),
            textScaler: TextScaler.noScaling,
          ),
        ],
      ),
    );
  }
}

/// Element details for the side panel and the bottom sheet.
const _elementFacts = {
  'He': (
    'Astronomers identified helium in sunlight before it was found on Earth.',
    'Гелий впервые заметили в спектре Солнца, ещё до того, как нашли на Земле.',
    'helium',
  ),
  'Ga': (
    'Gallium melts at about 29.8 °C, below normal body temperature.',
    'Галлий плавится примерно при 29,8 °C. Это ниже температуры человеческого тела.',
    'gallium',
  ),
  'W': (
    'Tungsten melts at about 3,414 °C. It was used for incandescent bulb filaments.',
    'Вольфрам плавится примерно при 3414 °C. Из него делали нити накала ламп.',
    'tungsten',
  ),
  'Ne': (
    'Pure neon glows reddish orange in an electric discharge tube.',
    'Чистый неон светится красно-оранжевым цветом в газоразрядной трубке.',
    'neon',
  ),
};

// Occupancies, not electron trajectories. Expand the noble-gas core from
// the same PubChem configuration used in the properties table.
List<int> _shells(PeriodicElement e) {
  const cores = {
    'He': [2],
    'Ne': [2, 8],
    'Ar': [2, 8, 8],
    'Kr': [2, 8, 18, 8],
    'Xe': [2, 8, 18, 18, 8],
    'Rn': [2, 8, 18, 32, 18, 8],
  };
  final config = e.electronConfiguration;
  final counts = List<int>.filled(e.period, 0);
  final core = RegExp(r'\[([A-Za-z]+)\]').firstMatch(config);
  if (core != null) {
    final values = cores[core[1]];
    if (values == null) return [];
    counts.setAll(0, values);
  }
  for (final m in RegExp(r'([1-7])[spdf](\d+)').allMatches(config)) {
    counts[int.parse(m[1]!) - 1] += int.parse(m[2]!);
  }
  return counts.fold<int>(0, (a, b) => a + b) == e.number ? counts : [];
}

class _AtomPicture extends CustomPainter {
  const _AtomPicture(this.shells, this.color);
  final List<int> shells;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 4;
    final ink = Paint()..color = color;
    canvas.drawCircle(center, 6, ink);
    for (final (i, count) in shells.indexed) {
      if (count == 0) continue;
      final radius = 9 + (r - 9) * (i + 1) / shells.length;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = color.withValues(alpha: .38),
      );
      for (int n = 0; n < count; n++) {
        canvas.drawCircle(
          center + Offset.fromDirection(2 * pi * n / count + i * .35, radius),
          2.25,
          ink,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_AtomPicture old) =>
      old.shells != shells || old.color != color;
}

String _groupStory(PeriodicElement e) {
  if (e.number == 1)
    return 'У водорода один электрон. В отличие от щелочных металлов, он образует двухатомный газ и может как отдавать, так и принимать электрон.';
  if (e.number == 2)
    return 'Два электрона полностью заполняют первую оболочку. Поэтому гелий находится рядом с другими благородными газами.';
  return switch (e.group) {
    1 => 'Один внешний электрон сравнительно легко отдать. Для щелочных металлов характерны ионы с зарядом +1.',
    2 => 'На внешней оболочке два электрона. Отдав их, атом становится ионом с зарядом +2.',
    13 => 'Три электрона на внешней оболочке помогают понять, почему в этой группе часто встречается степень окисления +3.',
    14 => 'Четыре внешних электрона позволяют образовать четыре связи. Углерод и кремний строят из таких связей целые пространственные сетки.',
    15 => 'На внешней оболочке пять электронов. Азот и фосфор часто образуют три связи, оставляя одну неподелённую пару.',
    16 => 'Шесть внешних электронов. До заполнения оболочки не хватает двух, поэтому у кислорода так часто встречаются две связи.',
    17 => 'Семь внешних электронов. Получив ещё один, атом галогена заполняет оболочку и образует ион с зарядом −1.',
    18 => 'Внешняя оболочка заполнена. У лёгких благородных газов это объясняет очень низкую химическую активность.',
    null =>
      e.isLanthanoid
          ? 'Здесь заполняется внутренний подуровень 4f. Сходство внешних оболочек делает многие лантаноиды трудными для разделения.'
          : 'В этом ряду заполняется подуровень 5f. У всех актиноидов нет стабильных изотопов.',
    _ =>
      'В этой части таблицы заполняется d-подуровень. В образовании связей могут участвовать электроны разных подуровней.' +
          (e.oxidationStates.isEmpty
              ? ''
              : ' Для ${e.symbol} в справочнике указаны степени окисления ${e.oxidationStates}.'),
  };
}

class _ElementDetails extends StatelessWidget {
  const _ElementDetails({
    required this.element,
    required this.mode,
    required this.onPrevious,
    required this.onNext,
    required this.onTrain,
  });
  final PeriodicElement element;
  final ElementColorMode mode;
  final VoidCallback? onPrevious, onNext, onTrain;

  String _temperature(double? kelvin, {required bool russian}) {
    if (kelvin == null) return russian ? 'нет данных' : 'no data'.tr;
    final k = kelvin == kelvin.roundToDouble()
        ? kelvin.toStringAsFixed(0)
        : kelvin.toStringAsFixed(2);
    final c = (kelvin - 273.15).toStringAsFixed(
      (kelvin - 273.15).abs() < 10 ? 2 : 0,
    );
    return '$k K ($c °C)';
  }

  @override
  Widget build(BuildContext context) {
    final e = element;
    final theme = Theme.of(context);
    final russian = _isRussian(context);
    String t(String en, String ru) => russian ? ru : en.tr;
    final stateLabel = switch (e.state) {
      MatterState.solid => t('solid', 'твёрдое'),
      MatterState.liquid => t('liquid', 'жидкое'),
      MatterState.gas => t('gas', 'газ'),
      MatterState.unknown => t('unknown', 'неизвестно'),
    };
    final story = _elementFacts[e.symbol];
    final shells = _shells(e);
    final predicted = t(' (predicted)', ' (предсказание)');
    final facts = <(String, String, String, String?)>[
      (
        '⚖️',
        t('Atomic mass', 'Атомная масса'),
        '${e.mass} ${t('u', 'а. е. м.')}',
        e.massIsIsotope
            ? t(
                'Mass of the longest-lived or best-known isotope.',
                'Масса наиболее долгоживущего или известного изотопа.',
              )
            : null,
      ),
      (
        '🧪',
        t('State at standard conditions', 'Состояние при н. у.'),
        '$stateLabel${e.statePredicted ? predicted : ''}',
        null,
      ),
      (
        '⚛️',
        t('Electron configuration', 'Электронная конфигурация'),
        '${e.electronConfiguration}${e.configurationPredicted ? predicted : ''}',
        null,
      ),
      if (e.electronegativity.isNotEmpty)
        (
          '🧲',
          t('Electronegativity (Pauling)', 'Электроотрицательность (Полинг)'),
          e.electronegativity,
          null,
        ),
      if (e.oxidationStates.isNotEmpty)
        (
          '🔁',
          t('Oxidation states', 'Степени окисления'),
          e.oxidationStates,
          null,
        ),
      (
        '🌡️',
        t('Melting point', 'Температура плавления'),
        _temperature(e.meltingPointK, russian: russian),
        null,
      ),
      (
        '♨️',
        t('Boiling point', 'Температура кипения'),
        _temperature(e.boilingPointK, russian: russian),
        null,
      ),
      if (e.density.isNotEmpty)
        (
          '📦',
          t('Density', 'Плотность'),
          '${e.density} ${t('g/cm³', 'г/см³')}',
          null,
        ),
      if (e.yearDiscovered.isNotEmpty)
        (
          '📅',
          t('Discovered', 'Открыт'),
          e.yearDiscovered == 'Ancient'
              ? t('known since antiquity', 'известен с древности')
              : e.yearDiscovered,
          null,
        ),
    ];
    final blockLabel = switch (e.block) {
      ElementBlock.s => t('s-block', 's-блок'),
      ElementBlock.p => t('p-block', 'p-блок'),
      ElementBlock.d => t('d-block', 'd-блок'),
      ElementBlock.f => t('f-block', 'f-блок'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _SymbolTile(element: e, mode: mode, size: 72),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    russian ? e.nameRu : e.name,
                    style: theme.textTheme.headlineSmall,
                  ),
                  Text(
                    '${russian ? e.name : e.nameRu} · № ${e.number}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: t('Previous element', 'Предыдущий элемент'),
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left),
            ),
            IconButton(
              tooltip: t('Next element', 'Следующий элемент'),
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            Chip(
              avatar: CircleAvatar(
                backgroundColor: elementColor(
                  e,
                  ElementColorMode.category,
                  theme.brightness,
                ),
              ),
              label: Text(familyLabel(e.family, russian: russian)),
              visualDensity: VisualDensity.compact,
            ),
            Chip(
              label: Text('${t('Period', 'Период')} ${e.period}'),
              visualDensity: VisualDensity.compact,
            ),
            Chip(
              label: Text(
                e.group == null
                    ? t('No group (f-block row)', 'Вне групп (f-ряд)')
                    : '${t('Group', 'Группа')} ${e.group}',
              ),
              visualDensity: VisualDensity.compact,
            ),
            Chip(label: Text(blockLabel), visualDensity: VisualDensity.compact),
          ],
        ),
        const SizedBox(height: 12),
        ...[
          Text(
            t('Worth knowing', 'Что интересно'),
            style: theme.textTheme.titleMedium,
          ),
          if (elementPhotos[e.number] case final photo?)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Material(
                  color: Colors.black,
                  child: InkWell(
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (dialog) => AlertDialog(
                        scrollable: true,
                        title: Text(russian ? e.nameRu : e.name),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/quizipedia/element-photo-${e.number}.webp',
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 8),
                            SelectableText(
                              '${photo.$1}\n${t('Scaled to WebP. The original license is kept.', 'Масштабировано в WebP. Лицензия оригинала сохранена.')}',
                              style: theme.textTheme.bodySmall,
                            ),
                            TextButton(
                              onPressed: () => launchUrl(Uri.parse(photo.$2)),
                              child: Text(
                                t('Original image', 'Оригинал изображения'),
                              ),
                            ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialog),
                            child: const Text('Закрыть'),
                          ),
                        ],
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 152,
                          child: Image.asset(
                            'assets/quizipedia/element-photo-${e.number}.webp',
                            semanticLabel: russian ? e.nameRu : e.name,
                            fit: BoxFit.contain,
                          ),
                        ),
                        ColoredBox(
                          color: Colors.black54,
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: Text(
                              e.number >= 84 && e.number <= 87
                                  ? '${t('Illustration', 'Иллюстрация')} ⓘ'
                                  : '${t('Source', 'Источник')} ⓘ',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          for (final text in _elementStory(context, e.number))
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                text,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.38),
              ),
            ),
          const SizedBox(height: 16),
        ],
        Text(t('Properties', 'Свойства'), style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        for (final (emoji, label, value, note) in facts)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PeriodicEmoji(emoji),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(value, style: theme.textTheme.bodyLarge),
                      if (note != null)
                        Text(note, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Container(
          key: const Key('periodic-axis-explainer'),
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: theme.colorScheme.surfaceContainerHigh,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (shells.isNotEmpty) ...[
                Center(
                  child: CustomPaint(
                    size: const Size.square(148),
                    painter: _AtomPicture(shells, theme.colorScheme.primary),
                  ),
                ),
                Center(
                  child: Text(
                    '${e.symbol} · ${shells.where((n) => n > 0).join(" · ")}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Center(
                  child: Text(
                    t('Electrons per shell', 'Электроны по оболочкам') +
                        (e.configurationPredicted
                            ? t(' (predicted)', ' (прогноз)')
                            : ''),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (russian) ...[
                Text(_groupStory(e)),
                const SizedBox(height: 10),
              ],
              Text(
                t('How to read this position', 'Как читать это положение'),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              Text(
                t(
                      'Period ${e.period} · horizontal row. ',
                      'Период ${e.period} · горизонтальный ряд. ',
                    ) +
                    _axisDescription(context, period: true, number: e.period),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                e.group == null
                    ? t(
                        'This f-block element is shown below the main table; IUPAC does not assign it a group number.',
                        'Элемент f-блока вынесен вниз; ИЮПАК не присваивает ему номер группы.',
                      )
                    : t(
                            'Group ${e.group} · vertical column. ',
                            'Группа ${e.group} · вертикальный столбец. ',
                          ) +
                          _axisDescription(
                            context,
                            period: false,
                            number: e.group!,
                          ),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const Divider(height: 24),
        if (story != null)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: theme.colorScheme.secondaryContainer,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t(story.$1, story.$2), style: theme.textTheme.bodyLarge),
                TextButton.icon(
                  onPressed: () => launchUrl(
                    Uri.https(
                      'periodic-table.rsc.org',
                      '/element/${e.number}/${story.$3}',
                    ),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(
                    t(
                      'Royal Society of Chemistry',
                      'Королевское химическое общество',
                    ),
                  ),
                ),
              ],
            ),
          ),
        const Divider(height: 24),
        Text(
          t('Sources', 'Источники'),
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(padding: EdgeInsets.zero),
          onPressed: () => launchUrl(
            Uri.parse(e.pubChemUrl),
            mode: LaunchMode.externalApplication,
          ),
          icon: const Icon(Icons.open_in_new, size: 18),
          label: Text('PubChem (NCBI/NLM): ${e.name}'),
        ),
        Text(
          t(
            'Russian names: project glossary.',
            'Русские названия: словарь проекта.',
          ),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const Key('train-element'),
          onPressed: onTrain,
          icon: const Icon(Icons.school_outlined),
          label: Text(t('Practise', 'Тренировать')),
        ),
      ],
    );
  }
}

class _ElementSheet extends StatefulWidget {
  const _ElementSheet({
    required this.initial,
    required this.mode,
    required this.onChanged,
    required this.onTrain,
  });
  final PeriodicElement initial;
  final ElementColorMode mode;
  final ValueChanged<PeriodicElement> onChanged;
  final ValueChanged<PeriodicElement> onTrain;

  @override
  State<_ElementSheet> createState() => _ElementSheetState();
}

class _ElementSheetState extends State<_ElementSheet> {
  late PeriodicElement element = widget.initial;

  void _step(int delta) {
    final next = element.number + delta;
    if (next < 1 || next > periodicElements.length) return;
    setState(() => element = elementByNumber(next));
    widget.onChanged(element);
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .8,
    ),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: _ElementDetails(
        element: element,
        mode: widget.mode,
        onPrevious: element.number > 1 ? () => _step(-1) : null,
        onNext: element.number < periodicElements.length
            ? () => _step(1)
            : null,
        onTrain: () => widget.onTrain(element),
      ),
    ),
  );
}

enum ElementTrainingMode { find, name }

// Clues are keyed by atomic number, independent of the order of a round.
const everydayElements = <int, (String, String)>{
  2: (
    'Каким лёгким негорючим газом наполняют праздничные шары?',
    'Which light, nonflammable gas fills party balloons?',
  ),
  3: (
    'Какой лёгкий металл дал название ионным аккумуляторам смартфонов?',
    'Which light metal gives its name to the ion batteries in smartphones?',
  ),
  6: (
    'И графит карандаша, и алмаз состоят из атомов одного элемента. Какого?',
    'Which element forms both pencil graphite and diamond?',
  ),
  10: (
    'Какой благородный газ даёт красно-оранжевое свечение в рекламных трубках?',
    'Which noble gas glows red-orange in advertising tubes?',
  ),
  11: (
    'Какой металл входит в состав поваренной соли вместе с хлором?',
    'What metal combines with chlorine in table salt?',
  ),
  12: (
    'Какой металл находится в центре молекулы хлорофилла?',
    'Which metal sits at the centre of chlorophyll?',
  ),
  13: (
    'Из какого лёгкого металла обычно делают кухонную фольгу?',
    'Which lightweight metal is common in kitchen foil?',
  ),
  14: (
    'Какой полупроводник получают из сырья, богатого кварцем, для изготовления микрочипов?',
    'Which chip semiconductor comes from quartz-rich raw material?',
  ),
  15: (
    'Название какого элемента скрыто в слове «фосфат» на упаковке удобрения?',
    'Which element is named in the word phosphate on fertiliser labels?',
  ),
  20: (
    'Какой металл входит в состав мела и яичной скорлупы в виде карбоната?',
    'Which metal forms the carbonate in chalk and eggshells?',
  ),
  22: (
    'Диоксид какого металла известен как белый пигмент E171?',
    'Which metal gives the white pigment E171, its dioxide?',
  ),
  24: (
    'Какой металл образует защитную оксидную плёнку на нержавеющей стали?',
    'Which metal forms a protective oxide layer on stainless steel?',
  ),
  26: (
    'Какой металл в составе гемоглобина связывает кислород?',
    'Which metal binds oxygen in haemoglobin?',
  ),
  29: (
    'Какой красноватый металл используют для жил электрических проводов?',
    'Which reddish metal is used in electrical wires?',
  ),
  30: (
    'Каким металлом покрывают сталь при горячем цинковании?',
    'Which metal coats steel during hot-dip galvanising?',
  ),
  47: (
    'Галогениды какого драгоценного металла чувствительны к свету в фотоплёнке?',
    'Which precious metal forms light-sensitive halides in photographic film?',
  ),
  50: (
    'Какой металл вместе с медью образует классическую бронзу?',
    'Which metal combines with copper to make traditional bronze?',
  ),
  53: (
    'Какой галоген добавляют в пищевую соль для профилактики его дефицита?',
    'Which halogen is added to table salt to prevent deficiency?',
  ),
  74: (
    'Из какого тугоплавкого металла делают нити ламп накаливания?',
    'Which refractory metal is used for incandescent lamp filaments?',
  ),
  82: (
    'Какой тяжёлый металл служит основой обычного автомобильного кислотного аккумулятора?',
    'Which heavy metal is used in conventional car starter batteries?',
  ),
};
const propertyElements = <int, (String, String)>{
  1: (
    'У атома какого элемента в ядре всего один протон?',
    'Which element has just one proton in its nucleus?',
  ),
  5: (
    'Какой элемент дал имя семейству полуметаллов и металлов в группе 13 и имеет символ B?',
    'Which element heads group 13 and has the symbol B?',
  ),
  7: (
    'Какой газ составляет около 78% объёма сухого воздуха?',
    'Which gas makes up about 78% of dry air by volume?',
  ),
  8: (
    'Озон состоит из трёх атомов одного элемента. Какого?',
    'Which element makes up all three atoms of ozone?',
  ),
  9: (
    'Какой элемент обладает самой высокой электроотрицательностью по шкале Полинга?',
    'Which element has the highest Pauling electronegativity?',
  ),
  16: (
    'Какой неметалл образует жёлтые кристаллы и входит в состав минерала пирита вместе с железом?',
    'Which nonmetal forms yellow crystals and combines with iron in pyrite?',
  ),
  17: (
    'Какой галоген при комнатной температуре представляет собой жёлто-зелёный газ?',
    'Which halogen is a yellow-green gas at room temperature?',
  ),
  18: (
    'Какого благородного газа больше всего в атмосфере Земли?',
    'Which noble gas is most abundant in Earth’s atmosphere?',
  ),
  19: (
    'Какой щелочной металл окрашивает пламя в лиловый цвет и обозначается буквой K?',
    'Which alkali metal has a lilac flame and the symbol K?',
  ),
  27: (
    'Какой металл дал имя насыщенному синему пигменту и находится в центре витамина B12?',
    'Which metal gives a vivid blue pigment its name and is central to vitamin B12?',
  ),
  28: (
    'Какой магнитный металл входит в состав метеоритного железа и обозначается Ni?',
    'Which magnetic metal in meteoric iron has the symbol Ni?',
  ),
  31: (
    'Какой металл с символом Ga плавится уже при температуре около 30 °C?',
    'Which metal with symbol Ga melts at around 30 °C?',
  ),
  35: (
    'Какой неметалл при 20 °C и обычном давлении является жидкостью?',
    'Which nonmetal is liquid at 20 °C and normal pressure?',
  ),
  36: (
    'Какой благородный газ следует за бромом и завершает четвёртый период?',
    'Which noble gas follows bromine and ends period four?',
  ),
  54: (
    'Какой тяжёлый благородный газ используется в ионных двигателях и обозначается Xe?',
    'Which heavy noble gas used in ion thrusters has the symbol Xe?',
  ),
  55: (
    'По переходу в атоме какого элемента с массовым числом 133 определяют секунду?',
    'The second is defined by a transition in isotope 133 of which element?',
  ),
  78: (
    'Какой драгоценный металл обозначается Pt и дал название целой группе металлов?',
    'Which precious metal has symbol Pt and gives its name to a group of metals?',
  ),
  79: (
    'Какой жёлтый металл настолько ковок, что из него делают сусальные листы?',
    'Which yellow metal is famously malleable enough to be beaten into decorative leaf?',
  ),
  80: (
    'Какой металл при 20 °C представляет собой серебристую жидкость?',
    'Which metal is a silvery liquid at 20 °C?',
  ),
  86: (
    'Какой радиоактивный благородный газ завершает шестой период?',
    'Which radioactive noble gas ends period six?',
  ),
};

/// Two quick drills on the table: find a named element, or name the
/// highlighted one. Distractors are neighbours by period and group.
class ElementTrainingPage extends StatefulWidget {
  const ElementTrainingPage({
    super.key,
    this.initialNumber,
    this.clues,
    this.chapter,
    this.initialMode = ElementTrainingMode.find,
    this.seed,
  });

  /// First question is about this element, if given.
  final int? initialNumber;
  final Map<int, (String, String)>? clues;
  final List<PeriodicElement>? chapter;
  final ElementTrainingMode initialMode;
  final int? seed;

  @override
  State<ElementTrainingPage> createState() => _ElementTrainingPageState();
}

class _ElementTrainingPageState extends State<ElementTrainingPage> {
  late final Random _random = Random(widget.seed);
  late ElementTrainingMode _mode = widget.initialMode;
  late final _chapter =
      (widget.clues?.keys.map(elementByNumber) ?? widget.chapter)?.toList()
        ?..shuffle(_random);
  bool _finished = false;
  final _zoom = TransformationController();
  final _recent = <int>[];
  late PeriodicElement _target;
  List<PeriodicElement> _distractors = const [];
  final _order = <int, double>{};
  int? _answer;
  var _correct = 0, _total = 0;
  (int, int)? _zoomTarget;
  var _zoomRevision = 0;

  @override
  void initState() {
    super.initState();
    _pickQuestion(first: widget.initialNumber);
  }

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  void _nextQuestion() => setState(() {
    if (_chapter != null && _total >= _chapter.length) {
      _finished = true;
      return;
    }
    _pickQuestion();
  });

  void _pickQuestion({int? first}) {
    PeriodicElement target;
    if (first != null) {
      target = elementByNumber(first);
    } else if (_chapter != null) {
      target = _chapter[_total];
    } else {
      do {
        target = periodicElements[_random.nextInt(periodicElements.length)];
      } while (_recent.contains(target.number));
    }
    _recent.add(target.number);
    if (_recent.length > 12) _recent.removeAt(0);
    _target = target;
    _distractors = elementDistractors(target, 5, _random);
    _order
      ..clear()
      ..[target.number] = _random.nextDouble();
    for (final d in _distractors) {
      _order[d.number] = _random.nextDouble();
    }
    _answer = null;
    _zoomTarget = widget.clues == null && _mode == ElementTrainingMode.name
        ? (target.number, ++_zoomRevision)
        : null;
    if (_mode == ElementTrainingMode.find) _zoom.value = Matrix4.identity();
  }

  /// Four options on phones, six on wide screens; the target is always in.
  List<PeriodicElement> _options(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= periodicWideBreakpoint;
    return [_target, ..._distractors.take(wide ? 5 : 3)]
      ..sort((a, b) => _order[a.number]!.compareTo(_order[b.number]!));
  }

  void _answerWith(PeriodicElement e) {
    if (_answer != null) return;
    setState(() {
      _answer = e.number;
      _total++;
      if (e.number == _target.number) _correct++;
      if (_total == _chapter?.length)
        QuizOutcomeScope.report(context, _correct, _total);
    });
  }

  void _switchMode(ElementTrainingMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    if (_chapter != null && _answer == null) {
      setState(() {});
      return;
    }
    _nextQuestion();
  }

  Map<int, Color> get _marks {
    final answer = _answer;
    if (answer == null) return const {};
    return {
      _target.number: const Color(0xFF2E7D32),
      if (answer != _target.number) answer: const Color(0xFFC62828),
    };
  }

  String _describe(PeriodicElement e, {required bool russian}) {
    final name = russian ? e.nameRu : e.name;
    final group = e.group == null
        ? (russian ? 'f-ряд' : 'f-block row'.tr)
        : (russian ? 'группа ${e.group}' : uiText('group {0}', [e.group]));
    final period = russian
        ? 'период ${e.period}'
        : uiText('period {0}', [e.period]);
    return '${e.symbol} — $name, № ${e.number}: ${familySingular(e.family, russian: russian)}, $period, $group.';
  }

  Widget _grid(BuildContext context, {required bool zoomable}) {
    final brightness = Theme.of(context).brightness;
    final naming = _mode == ElementTrainingMode.name;
    return _PeriodicGrid(
      key: const Key('training-grid'),
      russian: _isRussian(context),
      colorOf: (e) => elementColor(e, ElementColorMode.category, brightness),
      isDimmed: (e) =>
          widget.clues == null &&
          naming &&
          _answer == null &&
          e.number != _target.number,
      selected: naming && widget.clues == null ? _target.number : null,
      marks: _marks,
      onSelect: naming ? (_) {} : _answerWith,
      zoomable: zoomable,
      tapZoomsWhenSmall: !naming,
      controller: zoomable ? _zoom : null,
      zoomTarget: zoomable ? _zoomTarget : null,
    );
  }

  Widget _prompt(BuildContext context) {
    final theme = Theme.of(context);
    final russian = _isRussian(context);
    final clue = widget.clues?[_target.number];
    final name = russian ? _target.nameRu : _target.name;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              clue != null
                  ? _t(context, 'Which element?', 'Какой это элемент?')
                  : _mode == ElementTrainingMode.find
                  ? _t(context, 'Find on the table:', 'Найдите в таблице:')
                  : _t(
                      context,
                      'Which element is highlighted?',
                      'Что это за элемент?',
                    ),
              style: theme.textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Text(
              clue != null
                  ? (russian ? clue.$1 : clue.$2.tr)
                  : _mode == ElementTrainingMode.find
                  ? name
                  : _t(
                      context,
                      'Pick the name of the outlined cell',
                      'Выберите название выделенной клетки',
                    ),
              key: const Key('training-prompt'),
              style: clue != null
                  ? theme.textTheme.titleMedium
                  : _mode == ElementTrainingMode.find
                  ? theme.textTheme.headlineSmall
                  : theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              '${_t(context, 'Score', 'Счёт')}: $_correct / $_total',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _optionButtons(BuildContext context) {
    final russian = _isRussian(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in _options(context))
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Builder(
              builder: (context) {
                final answered = _answer != null;
                final isTarget = option.number == _target.number;
                final isChosen = option.number == _answer;
                Color? background;
                if (answered && isTarget) {
                  background = const Color(0xFF2E7D32);
                } else if (answered && isChosen) {
                  background = const Color(0xFFC62828);
                }
                return FilledButton.tonal(
                  key: Key('option-${option.number}'),
                  style: background == null
                      ? null
                      : FilledButton.styleFrom(
                          backgroundColor: background,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: background,
                          disabledForegroundColor: Colors.white,
                        ),
                  onPressed: answered ? null : () => _answerWith(option),
                  child: Text(russian ? option.nameRu : option.name),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _feedback(BuildContext context) {
    final answer = _answer;
    if (answer == null) return const SizedBox.shrink();
    final russian = _isRussian(context);
    final theme = Theme.of(context);
    final correct = answer == _target.number;
    final chosen = elementByNumber(answer);
    return Card(
      key: const Key('training-feedback'),
      margin: EdgeInsets.zero,
      color: correct
          ? const Color(0xFF2E7D32).withValues(alpha: .18)
          : const Color(0xFFC62828).withValues(alpha: .16),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              correct
                  ? _t(context, 'Correct!', 'Верно!')
                  : _t(context, 'Not quite.', 'Неверно.'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            if (!correct)
              Text(
                '${_t(context, 'You chose', 'Вы выбрали')} ${_describe(chosen, russian: russian)}',
              ),
            Text(_describe(_target, russian: russian)),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                key: const Key('training-next'),
                onPressed: _nextQuestion,
                child: Text(_t(context, 'Next', 'Далее')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modeSwitch(BuildContext context) =>
      SegmentedButton<ElementTrainingMode>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: ElementTrainingMode.find,
            label: Text(_t(context, 'Find on table', 'Найти в таблице')),
          ),
          ButtonSegment(
            value: ElementTrainingMode.name,
            label: Text(_t(context, 'Name the element', 'Назвать элемент')),
          ),
        ],
        selected: {_mode},
        onSelectionChanged: (s) => _switchMode(s.first),
      );

  @override
  Widget build(BuildContext context) {
    if (_finished)
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(
            '${_t(context, "Score", "Счёт")}: $_correct / $_total',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
      );
    final wide = MediaQuery.sizeOf(context).width >= periodicWideBreakpoint;
    final naming = _mode == ElementTrainingMode.name;
    return Scaffold(
      appBar: AppBar(
        title: Text(_t(context, 'Element practice', 'Тренировка: элементы')),
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: _grid(context, zoomable: false),
                  ),
                ),
                const VerticalDivider(width: 1),
                SizedBox(
                  width: 380,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _modeSwitch(context),
                      const SizedBox(height: 12),
                      _prompt(context),
                      const SizedBox(height: 12),
                      if (naming) _optionButtons(context),
                      if (!naming && _answer == null)
                        Text(
                          _t(
                            context,
                            'Click the element’s cell in the table.',
                            'Нажмите на клетку элемента в таблице.',
                          ),
                        ),
                      _feedback(context),
                    ],
                  ),
                ),
              ],
            )
          : MapScrollView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _modeSwitch(context),
                  const SizedBox(height: 10),
                  _prompt(context),
                  const SizedBox(height: 10),
                  MapInteraction(
                    child: AspectRatio(
                      aspectRatio: _gridColumns / _gridRows,
                      child: _grid(context, zoomable: true),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (!naming && _answer == null)
                    Text(
                      _t(
                        context,
                        'Tap to zoom in, then tap the element’s cell.',
                        'Нажмите, чтобы приблизить, затем выберите клетку.',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const SizedBox(height: 6),
                  if (naming) _optionButtons(context),
                  _feedback(context),
                ],
              ),
            ),
    );
  }
}
