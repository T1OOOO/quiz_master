import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'map_state.dart';

class AtlasPracticePanel extends StatelessWidget {
  const AtlasPracticePanel({
    super.key,
    required this.russian,
    required this.mode,
    required this.target,
    required this.options,
    required this.flagBytes,
    required this.answer,
    required this.round,
    required this.correct,
    required this.hintLevel,
    required this.canUseHint,
    required this.busy,
    required this.onModeChanged,
    required this.onAnswer,
    required this.onHint,
    required this.onNext,
    required this.onClose,
  });

  final bool russian, canUseHint, busy;
  final int mode, round, correct, hintLevel;
  final MapCountry? target;
  final List<MapCountry> options;
  final Uint8List Function(String) flagBytes;
  final String? answer;
  final ValueChanged<int> onModeChanged;
  final ValueChanged<String> onAnswer;
  final VoidCallback onHint, onNext, onClose;

  String tr(String en, String ru) => russian ? ru : en;
  String name(MapCountry country) => russian ? country.nameRu : country.nameEn;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final solved = answer != null && answer == target?.id;
    final modes = [
      tr('Name → map', 'Название → карта'),
      tr('Flag → map', 'Флаг → карта'),
      tr('Map → name', 'Карта → название'),
      tr('Map → flag', 'Карта → флаг'),
    ];
    final subject = target;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  tr('Map practice', 'Тренировка на карте'),
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: tr('Exit practice', 'Выйти из тренировки'),
                onPressed: busy ? null : onClose,
                icon: const Icon(Icons.close, size: 20),
              ),
            ],
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PopupMenuButton<int>(
                    tooltip: tr('Practice mode', 'Режим тренировки'),
                    enabled: !busy,
                    position: PopupMenuPosition.under,
                    initialValue: mode,
                    onSelected: onModeChanged,
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        enabled: false,
                        height: 34,
                        child: Text(tr('Find on the map', 'Показать на карте')),
                      ),
                      for (final index in [0, 1])
                        CheckedPopupMenuItem(
                          value: index,
                          checked: index == mode,
                          child: Text(modes[index]),
                        ),
                      const PopupMenuDivider(),
                      PopupMenuItem(
                        enabled: false,
                        height: 34,
                        child: Text(
                          tr('Identify the outline', 'Узнать по контуру'),
                        ),
                      ),
                      for (final index in [2, 3])
                        CheckedPopupMenuItem(
                          value: index,
                          checked: index == mode,
                          child: Text(modes[index]),
                        ),
                    ],
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              mode < 2
                                  ? Icons.touch_app_outlined
                                  : Icons.quiz_outlined,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(modes[mode])),
                            const Icon(Icons.expand_more, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (subject == null)
                    Text(
                      busy
                          ? tr('Preparing a question…', 'Подбираем вопрос…')
                          : tr(
                              'No countries available for this mode',
                              'Для этого режима нет доступных стран',
                            ),
                    )
                  else ...[
                    Text(switch (mode) {
                      0 || 1 => tr(
                        'Find the country on the map',
                        'Найдите страну на карте',
                      ),
                      2 => tr(
                        'Which country is outlined?',
                        'Какая страна выделена?',
                      ),
                      _ => tr(
                        'Which flag belongs to the outlined country?',
                        'Какой флаг у выделенной страны?',
                      ),
                    }, style: text.bodyMedium),
                    const SizedBox(height: 4),
                    if (mode == 0)
                      Text(
                        name(subject),
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    if (mode == 1)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Image.memory(
                          flagBytes(subject.id),
                          width: 54,
                          height: 34,
                        ),
                      ),
                    if (mode >= 2) _choices(context, colors, solved),
                    if (mode < 2)
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (var i = 0; i < 5; i++)
                            IconButton(
                              tooltip: "${tr('Hint', 'Подсказка')} ${i + 1}",
                              onPressed: canUseHint && i == hintLevel
                                  ? onHint
                                  : null,
                              color: Colors.amber.shade900,
                              icon: Icon(
                                i < hintLevel
                                    ? Icons.lightbulb
                                    : Icons.lightbulb_outline,
                                size: 20,
                                color: i < hintLevel
                                    ? Colors.amber.shade800
                                    : null,
                              ),
                            ),
                          if (hintLevel > 0)
                            Text(
                              hintLevel < 5
                                  ? tr(
                                      'Search area highlighted',
                                      'Область поиска подсвечена',
                                    )
                                  : tr(
                                      'Region highlighted',
                                      'Регион подсвечен',
                                    ),
                              style: text.bodySmall,
                            ),
                        ],
                      ),
                  ],
                ],
              ),
            ),
          ),
          if (subject != null)
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: answer == null
                        ? Text(
                            tr('Question $round', 'Вопрос $round'),
                            style: text.bodySmall,
                          )
                        : Text(
                            solved
                                ? tr('Correct!', 'Верно!')
                                : tr('Try again', 'Попробуйте ещё раз'),
                            style: text.labelLarge?.copyWith(
                              color: solved ? colors.primary : colors.error,
                            ),
                          ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    tr('$correct correct', 'Верно: $correct'),
                    style: text.bodySmall,
                  ),
                ),
                TextButton(
                  onPressed: busy ? null : onNext,
                  style: solved
                      ? TextButton.styleFrom(
                          backgroundColor: colors.primaryContainer,
                        )
                      : null,
                  child: Text(
                    solved ? tr('Next', 'Дальше') : tr('Skip', 'Пропустить'),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _choices(BuildContext context, ColorScheme colors, bool solved) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 6.0;
        final columns = mode == 3
            ? (constraints.maxWidth >= 264 ? 4 : 2)
            : (constraints.maxWidth >=
                      MediaQuery.textScalerOf(context).scale(220)
                  ? 2
                  : 1);
        final width = (constraints.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: 2,
          children: [
            for (final (index, country) in options.indexed)
              SizedBox(
                width: width,
                child: OutlinedButton(
                  onPressed: solved || busy ? null : () => onAnswer(country.id),
                  style: OutlinedButton.styleFrom(
                    alignment: mode == 3
                        ? Alignment.center
                        : Alignment.centerLeft,
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    backgroundColor: country.id == answer
                        ? colors.errorContainer
                        : null,
                    disabledBackgroundColor: solved && country.id == answer
                        ? colors.primaryContainer
                        : null,
                    disabledForegroundColor: solved && country.id == answer
                        ? colors.onPrimaryContainer
                        : null,
                  ),
                  child: mode == 3
                      ? Image.memory(
                          flagBytes(country.id),
                          width: 38,
                          height: 26,
                          semanticLabel: tr(
                            'Flag ${index + 1}',
                            'Флаг ${index + 1}',
                          ),
                        )
                      : Text(name(country)),
                ),
              ),
          ],
        );
      },
    );
  }
}
