import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ui_text.dart';

(int, int) historyPeriod(int year, int length) =>
    (year, (year + length - 1).clamp(year, 2000));

bool historyEventOverlaps(Map event, int start, int end) =>
    event['start'] <= end && event['end'] >= start;

typedef PeriodChoice = (int, int, bool);

const historyCenturyNumerals = ['XVI', 'XVII', 'XVIII', 'XIX', 'XX'];
const historySteps = [1, 5, 10, 25, 50, 100];

Future<PeriodChoice?> showHistoryPeriodMenu(
  BuildContext anchor,
  HistoryPeriodMenu picker,
) => showHistoryMenu<PeriodChoice>(
  anchor,
  label: picker.russian ? 'Выбор периода' : 'Choose period'.tr,
  child: picker,
);

Future<T?> showHistoryMenu<T>(
  BuildContext anchor, {
  required String label,
  required Widget child,
}) {
  final overlay =
      Navigator.of(anchor).overlay!.context.findRenderObject() as RenderBox;
  final box = anchor.findRenderObject() as RenderBox;
  final origin = box.localToGlobal(Offset.zero, ancestor: overlay);
  final width = math.min(392.0, overlay.size.width - 20);
  final height = math.min(
    430.0,
    math.max(140.0, origin.dy - MediaQuery.paddingOf(anchor).top - 12),
  );
  return showMenu<T>(
    context: anchor,
    semanticLabel: label,
    position: RelativeRect.fromRect(
      Rect.fromLTWH(origin.dx, origin.dy - height - 4, box.size.width, height),
      Offset.zero & overlay.size,
    ),
    constraints: BoxConstraints.tightFor(width: width),
    menuPadding: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    items: [_HistoryMenuEntry<T>(height: height, child: child)],
  );
}

class _HistoryMenuEntry<T> extends PopupMenuEntry<T> {
  const _HistoryMenuEntry({required this.height, required this.child});
  @override
  final double height;
  final Widget child;
  @override
  bool represents(T? value) => false;
  @override
  State<_HistoryMenuEntry<T>> createState() => _HistoryMenuEntryState<T>();
}

class _HistoryMenuEntryState<T> extends State<_HistoryMenuEntry<T>> {
  @override
  Widget build(BuildContext context) => SizedBox(
    height: math.min(
      widget.height,
      math.max(
        140.0,
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom -
            32,
      ),
    ),
    child: widget.child,
  );
}

class HistoryPeriodMenu extends StatefulWidget {
  const HistoryPeriodMenu({
    super.key,
    required this.year,
    required this.step,
    required this.customRange,
    required this.events,
    required this.russian,
  });
  final int year, step;
  final bool customRange, russian;
  final List<Map> events;
  @override
  State<HistoryPeriodMenu> createState() => _HistoryPeriodMenuState();
}

class _HistoryPeriodMenuState extends State<HistoryPeriodMenu> {
  late int step = widget.customRange ? 1 : widget.step;
  late bool custom = widget.customRange;
  bool typing = false;
  final currentRow = GlobalKey();
  (int, int)? revealed;
  late int anchorYear = widget.year;
  late String from = '${widget.year}',
      to = '${historyPeriod(widget.year, widget.step).$2}';
  String exact = '';
  bool editedRange = false;
  String t(String ru, String en) => widget.russian ? ru : en.tr;
  String span(int a, int b) => a == b ? '$a' : '$a–$b';
  int count(int a, int b) =>
      widget.events.where((r) => historyEventOverlaps(r, a, b)).length;
  String amount(int n) {
    if (!widget.russian) return '$n ${n == 1 ? "event" : "events"}';
    if (n % 100 >= 11 && n % 100 <= 14) return '$n событий';
    return '$n ${n % 10 == 1
        ? "событие"
        : n % 10 >= 2 && n % 10 <= 4
        ? "события"
        : "событий"}';
  }

  void choose(int a, int length, bool range) =>
      Navigator.pop(context, (a, length, range));
  int get century => 1501 + (anchorYear - 1501) ~/ 100 * 100;
  int get block => 1501 + (anchorYear - 1501) ~/ (10 * step) * 10 * step;
  int get last => math.min(2000, block + 10 * step - 1);
  int? get nearby {
    int? nearest;
    int distance = 501;
    for (final r in widget.events) {
      if (historyEventOverlaps(r, block, last)) return null;
      final later = r['start'] > last;
      final int y = later ? r['start'] : r['end'];
      final d = later ? y - last : block - y;
      if (y >= 1501 && y <= 2000 && (d < distance || d == distance && later)) {
        nearest = y;
        distance = d;
      }
    }
    return nearest;
  }

  Widget numericField(
    String label,
    String value,
    ValueChanged<String> change, {
    VoidCallback? submit,
    bool autofocus = false,
  }) => TextFormField(
    key: ValueKey(label),
    initialValue: value,
    autofocus: autofocus,
    decoration: InputDecoration(
      labelText: label,
      isDense: true,
      border: const OutlineInputBorder(),
    ),
    keyboardType: TextInputType.number,
    textInputAction: TextInputAction.done,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(4),
    ],
    onChanged: (v) => setState(() => change(v)),
    onFieldSubmitted: (_) => submit?.call(),
  );

  (int, int)? get entered {
    final first = int.tryParse(custom ? from : exact);
    if (first == null || first < 1501 || first > 2000) return null;
    final end = custom ? int.tryParse(to) : historyPeriod(first, step).$2;
    return end == null || end < first || end > 2000 ? null : (first, end);
  }

  void apply() {
    final dates = entered;
    if (dates != null) {
      choose(dates.$1, custom ? dates.$2 - dates.$1 + 1 : step, custom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dates = entered;
    Widget option(
      String text,
      String label,
      bool selected,
      VoidCallback select,
    ) {
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          excludeSemantics: true,
          onTap: select,
          child: TextButton(
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 42),
              padding: const EdgeInsets.symmetric(horizontal: 1),
              foregroundColor: selected ? colors.onPrimary : colors.onSurface,
              backgroundColor: selected
                  ? colors.primary
                  : colors.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(7),
              ),
            ),
            onPressed: select,
            child: Text(
              text,
              maxLines: 1,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      );
    }

    void browse(int start) {
      FocusManager.instance.primaryFocus?.unfocus();
      setState(() {
        anchorYear = start;
        custom = false;
        typing = false;
      });
    }

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${t("Век", "Century")} · $century–${century + 99}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            TextButton(
              onPressed: () => choose(century, 100, false),
              child: Text(t('Весь век', 'Full century')),
            ),
            IconButton(
              tooltip: t('Закрыть', 'Close'),
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, size: 20),
            ),
          ],
        ),
        Row(
          spacing: 3,
          children: [
            for (var i = 0; i < historyCenturyNumerals.length; i++)
              option(
                historyCenturyNumerals[i],
                '${historyCenturyNumerals[i]} ${t("век", "century")} · ${1501 + i * 100}–${1600 + i * 100}',
                century == 1501 + i * 100,
                () => browse(1501 + i * 100),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          spacing: 2,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: Text(
                t('Шаг, лет', 'Years'),
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            for (final n in historySteps)
              option(
                '$n',
                n == 1 ? t('1 год', '1 year') : '$n ${t("лет", "years")}',
                !custom && step == n,
                () {
                  setState(() {
                    step = n;
                    custom = false;
                    typing = false;
                  });
                },
              ),
          ],
        ),
        if ((typing || custom ? null : nearby) case final y?)
          TextButton.icon(
            icon: const Icon(Icons.event_available, size: 18),
            onPressed: () => setState(() => anchorYear = y),
            label: Text(t('К событиям $y года', 'Browse events in $y')),
          ),
      ],
    );
    Widget tile(int y) {
      final e = historyPeriod(y, step).$2, n = count(y, e);
      final active =
          !widget.customRange && step == widget.step && y == widget.year;
      final label = span(y, e);
      void select() => choose(y, step, false);
      return Semantics(
        key: y <= anchorYear && anchorYear <= e ? currentRow : null,
        button: true,
        selected: active,
        label: '$label · ${amount(n)}',
        onTap: select,
        excludeSemantics: true,
        child: ListTile(
          dense: true,
          minTileHeight: 46,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          tileColor: active ? colors.primaryContainer : null,
          title: Text(
            label,
            style: TextStyle(
              fontWeight: active ? FontWeight.bold : FontWeight.w500,
            ),
          ),
          trailing: Text(
            amount(n),
            style: TextStyle(
              color: n > 0 ? colors.primary : colors.onSurfaceVariant,
            ),
          ),
          onTap: select,
        ),
      );
    }

    final periodList = [
      for (var y = century; y < century + 100; y += step) tile(y),
    ];
    final fields = <Widget>[
      if (custom)
        Row(
          children: [
            Expanded(
              child: numericField(t('С года', 'From'), from, (v) {
                from = v;
                editedRange = true;
              }),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: numericField(t('По год', 'Through'), to, (v) {
                to = v;
                editedRange = true;
              }, submit: apply),
            ),
          ],
        )
      else
        numericField(
          t('Год начала', 'Starting year'),
          exact,
          (v) => exact = v,
          submit: apply,
          autofocus: true,
        ),
      const SizedBox(height: 8),
      Text(
        dates != null
            ? '${span(dates.$1, dates.$2)} · ${amount(count(dates.$1, dates.$2))}'
            : custom &&
                  from.length == 4 &&
                  to.length == 4 &&
                  from.compareTo(to) > 0
            ? t(
                'Последний год должен быть не раньше первого',
                'End year must be on or after the start',
              )
            : t('Годы от 1501 до 2000', 'Years from 1501 to 2000'),
      ),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FilledButton(
          onPressed: dates == null ? null : apply,
          child: Text(custom ? t('Применить', 'Apply') : t('Перейти', 'Go')),
        ),
      ),
    ];
    final controls = Wrap(
      alignment: WrapAlignment.spaceBetween,
      children: [
        TextButton.icon(
          icon: Icon(
            typing || custom ? Icons.list : Icons.keyboard_outlined,
            size: 17,
          ),
          onPressed: () => setState(() {
            if (custom) {
              custom = false;
              typing = false;
            } else {
              typing = !typing;
            }
            exact = '';
          }),
          label: Text(
            typing || custom
                ? t('К списку дат', 'Date list')
                : t('Ввести год', 'Enter a year'),
          ),
        ),
        if (!custom)
          TextButton(
            onPressed: () => setState(() {
              if (!editedRange && !widget.customRange) {
                from = '$anchorYear';
                to = '${historyPeriod(anchorYear, step).$2}';
              }
              custom = true;
              typing = false;
            }),
            child: Text(t('Свой диапазон', 'Custom range')),
          ),
      ],
    );
    return Material(
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: LayoutBuilder(
          builder: (context, box) {
            if (custom ||
                typing ||
                box.maxHeight < (nearby == null ? 265 : 320) ||
                MediaQuery.textScalerOf(context).scale(16) > 22) {
              return ListView(
                key: ValueKey((custom, typing, block, step)),
                padding: EdgeInsets.zero,
                children: [
                  header,
                  if (custom || typing) ...fields else ...periodList,
                  controls,
                ],
              );
            }
            if (revealed != (anchorYear, step)) {
              revealed = (anchorYear, step);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final row = currentRow.currentContext;
                if (row != null && row.mounted) {
                  Scrollable.of(row).position.ensureVisible(
                    row.findRenderObject()!,
                    alignmentPolicy:
                        ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
                  );
                }
              });
            }
            return Column(
              children: [
                header,
                Divider(height: 1, color: colors.outlineVariant),
                Expanded(
                  child: SingleChildScrollView(
                    key: ValueKey((century, step)),
                    child: Column(children: periodList),
                  ),
                ),
                SizedBox(width: double.infinity, child: controls),
              ],
            );
          },
        ),
      ),
    );
  }
}
