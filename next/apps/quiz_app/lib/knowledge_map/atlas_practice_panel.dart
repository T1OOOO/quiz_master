import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'map_state.dart';
import '../ui_text.dart';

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
    required this.total,
    required this.guesses,
    required this.guessCountry,
    required this.results,
    required this.finished,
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
  final int mode, round, correct, hintLevel, total;
  final bool finished;
  final List<String> guesses;
  final MapCountry? guessCountry;
  final List<({MapCountry country, int attempts, bool solved})> results;
  final MapCountry? target;
  final List<MapCountry> options;
  final Uint8List Function(String) flagBytes;
  final String? answer;
  final ValueChanged<int> onModeChanged;
  final ValueChanged<String> onAnswer;
  final VoidCallback onHint, onNext, onClose;

  String tr(String en, String ru) => russian ? ru : en.tr;
  String name(MapCountry country) =>
      russian ? country.nameRu : country.nameEn.tr;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final solved = answer != null && answer == target?.id;
    final modes = [
      tr('Name › map', 'Название › карта'),
      tr('Flag › map', 'Флаг › карта'),
      tr('Map › name', 'Карта › название'),
      tr('Map › flag', 'Карта › флаг'),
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
                child: PopupMenuButton<int>(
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
                          Expanded(
                            child: Text(
                              modes[mode],
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.expand_more, size: 18),
                        ],
                      ),
                    ),
                  ),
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
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      'Question $round of $total · remaining ${total - results.length}',
                      'Вопрос $round из $total · осталось ${total - results.length}',
                    ),
                    style: text.bodySmall,
                  ),
                  if (finished)
                    Text(
                      tr('Round complete', 'Раунд завершён'),
                      style: text.titleMedium,
                    )
                  else if (subject == null)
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
                    if (mode < 2)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Text(
                          tr(
                            'Choose the answer by tapping the country itself on the map.',
                            'Выберите ответ, нажав на саму страну на карте.',
                          ),
                          style: text.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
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
                    if (solved && mode != 0)
                      Text(name(subject), style: text.titleMedium)
                    else if (mode < 2 && guessCountry != null)
                      Text(name(guessCountry!), style: text.bodyMedium),
                    if (guesses.isNotEmpty)
                      Text(
                        tr(
                          'Attempts: ${guesses.length}',
                          'Попыток: ${guesses.length}',
                        ),
                        style: text.bodySmall,
                      ),
                    if (subject.capital case final capital?
                        when solved && capital.isNotEmpty)
                      Text(
                        '${tr('Capital', 'Столица')}: $capital',
                        style: text.bodySmall,
                      ),
                  ],
                  if (results.isNotEmpty)
                    ExpansionTile(
                      key: PageStorageKey(('atlas-practice-results', finished)),
                      initiallyExpanded: finished,
                      tilePadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(tr('Round results', 'Результаты раунда')),
                      children: [
                        for (final (index, result) in results.indexed)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(
                              result.solved
                                  ? Icons.check_circle_outline
                                  : Icons.cancel_outlined,
                              color: result.solved
                                  ? colors.primary
                                  : colors.error,
                            ),
                            title: Text(
                              '${index + 1}. ${name(result.country)}',
                            ),
                            subtitle: Text(
                              result.solved
                                  ? tr(
                                      'Solved on attempt ${result.attempts}',
                                      'Верно с попытки ${result.attempts}',
                                    )
                                  : tr(
                                      'Skipped · ${result.attempts} attempts',
                                      'Пропущено · попыток ${result.attempts}',
                                    ),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          if (!finished && subject != null && mode < 2 && !solved)
            Row(
              children: [
                for (var i = 0; i < 5; i++)
                  Expanded(
                    child: IconButton(
                      tooltip: "${tr('Hint', 'Подсказка')} ${i + 1}",
                      onPressed: canUseHint && i == hintLevel ? onHint : null,
                      color: Colors.amber.shade900,
                      style: IconButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: EdgeInsets.zero,
                      ),
                      icon: Icon(
                        i < hintLevel
                            ? Icons.lightbulb
                            : Icons.lightbulb_outline,
                        size: 20,
                      ),
                    ),
                  ),
              ],
            ),
          if (subject != null)
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: finished
                        ? const SizedBox.shrink()
                        : answer != null
                        ? Text(
                            solved
                                ? tr('Correct!', 'Верно!')
                                : tr('Try again', 'Попробуйте ещё раз'),
                            style: text.labelLarge?.copyWith(
                              color: solved ? colors.primary : colors.error,
                            ),
                          )
                        : hintLevel == 0
                        ? const SizedBox.shrink()
                        : Text(
                            hintLevel == 5
                                ? tr('Region highlighted', 'Регион подсвечен')
                                : tr(
                                    'Search area highlighted',
                                    'Область поиска подсвечена',
                                  ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall,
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
                    finished
                        ? tr('New round', 'Новый раунд')
                        : round == total
                        ? tr('Finish round', 'Завершить раунд')
                        : solved
                        ? tr('Next', 'Дальше')
                        : tr('Skip', 'Пропустить'),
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
                  onPressed: busy || solved || guesses.contains(country.id)
                      ? null
                      : () => onAnswer(country.id),
                  style: OutlinedButton.styleFrom(
                    alignment: mode == 3
                        ? Alignment.center
                        : Alignment.centerLeft,
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    backgroundColor: guesses.contains(country.id)
                        ? (country.id == target?.id
                              ? colors.primaryContainer
                              : colors.errorContainer)
                        : null,
                    disabledBackgroundColor: guesses.contains(country.id)
                        ? (country.id == target?.id
                              ? colors.primaryContainer
                              : colors.errorContainer)
                        : null,
                    disabledForegroundColor: colors.onSurface,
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
