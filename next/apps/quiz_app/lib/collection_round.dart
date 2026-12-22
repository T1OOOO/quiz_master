part of 'main.dart';

String _continent(PictureEntry e) => e.region == 'Americas'
    ? (e.comparisonGroup == 'South America' ? 'South America' : 'North America')
    : e.region;
String _continentTitle(String key, bool ru) => key.isEmpty
    ? (ru ? 'Все' : 'All'.tr)
    : !ru
    ? key
    : const {
            'North America': 'Северная Америка',
            'South America': 'Южная Америка',
            'Oceania': 'Океания',
            'Europe': 'Европа',
            'Asia': 'Азия',
            'Africa': 'Африка',
            'Antarctic': 'Антарктика',
          }[key] ??
          key;

class _CollectionRound extends StatefulWidget {
  const _CollectionRound(
    this.item,
    this.cards,
    this.ru, {
    super.key,
    this.ingredients = false,
  });
  final bool ingredients;
  final _VarietyItem item;
  final List<_Specimen> cards;
  final bool ru;
  @override
  State<_CollectionRound> createState() => _CollectionRoundState();
}

class _CollectionRoundState extends State<_CollectionRound> {
  final scroll = ScrollController();
  final _next = GlobalKey();
  late final pool = {
    for (final c in widget.cards) c.entry.name: c,
  }.values.toList()..shuffle();
  int get limit => min(20, pool.length);
  int step = 0, score = 0;
  _Specimen? chosen;
  late List<_Specimen> options = choices();
  List<_Specimen> choices() {
    final rest = List.of(pool)
      ..removeAt(step)
      ..shuffle();
    return [pool[step], ...rest.take(5)]..shuffle();
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ru = widget.ru;
    final done = step == limit;
    final current = done ? null : pool[step];
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () {
            if (widget.ingredients) {
              Navigator.of(context).pop();
            } else if (context.canPop()) {
              context.pop();
            } else {
              context.go('/varieties/${widget.item.slug}');
            }
          },
        ),
        title: Text(widget.item.label(ru)),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: ListView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 80),
              children: [
                if (current == null) ...[
                  Text(
                    ru ? 'Результат' : 'Result'.tr,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    '$score / $limit',
                    style: Theme.of(context).textTheme.displayMedium,
                  ),
                  FilledButton(
                    onPressed: () => setState(() {
                      pool.shuffle();
                      step = score = 0;
                      chosen = null;
                      options = choices();
                    }),
                    child: Text(ru ? 'Ещё раз' : 'Again'.tr),
                  ),
                ] else ...[
                  LinearProgressIndicator(value: (step + 1) / limit),
                  const SizedBox(height: 10),
                  Text('${step + 1} / $limit', textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                  if (widget.ingredients &&
                      _recipeMethods.containsKey(current.entry.asset))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        ru
                            ? _recipeMethods[current.entry.asset]!.$1
                            : _recipeMethods[current.entry.asset]!.$2,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  if (widget.ingredients)
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final ingredient in _ingredientsFor(current, ru))
                          Chip(label: Text(ingredient, softWrap: true)),
                      ],
                    )
                  else
                    SizedBox(
                      height: min(
                        MediaQuery.sizeOf(context).height * .25,
                        210.0,
                      ),
                      child: _SpecimenImage(
                        current.entry,
                        ru,
                        widget.item.slug,
                        small: true,
                      ),
                    ),
                  const SizedBox(height: 14),
                  Text(
                    widget.ingredients
                        ? (widget.item.slug == 'cocktails'
                              ? (ru
                                    ? 'Какой это коктейль?'
                                    : 'Which cocktail is this?'.tr)
                              : (ru
                                    ? (widget.item.slug == 'sauces'
                                          ? 'Какой это соус?'
                                          : 'Какое это блюдо?')
                                    : 'Which dish is this?'))
                        : widget.item.slug == 'flags'
                        ? (ru ? 'Чей это флаг?' : 'Whose flag is this?'.tr)
                        : widget.item.slug == 'cars'
                        ? (ru ? 'Какая это марка?' : 'Which make is this?'.tr)
                        : (ru ? 'Что на фото?' : 'What is pictured?'.tr),
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  if (!widget.ingredients)
                    if (_recognitionHint(current.entry, ru) case final hint?)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          hint,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                  const SizedBox(height: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      LayoutBuilder(
                        builder: (context, b) => Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in options)
                              SizedBox(
                                width: b.maxWidth < 300
                                    ? b.maxWidth
                                    : (b.maxWidth - 8) / 2,
                                child: OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 12,
                                    ),
                                    disabledForegroundColor: colors.onSurface,
                                    backgroundColor: chosen == null
                                        ? null
                                        : c == current
                                        ? colors.primaryContainer
                                        : c == chosen
                                        ? colors.errorContainer
                                        : null,
                                  ),
                                  onPressed: chosen != null
                                      ? null
                                      : () => setState(() {
                                          chosen = c;
                                          if (c == current) score++;
                                          WidgetsBinding.instance
                                              .addPostFrameCallback((_) {
                                                final target =
                                                    _next.currentContext;
                                                if (target != null) {
                                                  Scrollable.ensureVisible(
                                                    target,
                                                    duration: const Duration(
                                                      milliseconds: 200,
                                                    ),
                                                    alignmentPolicy:
                                                        ScrollPositionAlignmentPolicy
                                                            .keepVisibleAtEnd,
                                                  );
                                                }
                                              });
                                        }),
                                  child: Text(
                                    c.entry.name,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (chosen != null) ...[
                        if (widget.ingredients)
                          SizedBox(
                            height: 150,
                            child: _SpecimenImage(
                              current.entry,
                              ru,
                              widget.item.slug,
                              small: true,
                            ),
                          ),
                        const SizedBox(height: 16),
                        Text(
                          (chosen == current
                                  ? (ru ? 'Верно! ' : 'Correct! '.tr)
                                  : (ru ? 'Ответ — ' : 'Answer — '.tr)) +
                              current.entry.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        FilledButton(
                          key: _next,
                          onPressed: () {
                            scroll.jumpTo(0);
                            setState(() {
                              step++;
                              chosen = null;
                              if (step < limit) options = choices();
                            });
                          },
                          child: Text(
                            step + 1 == limit
                                ? (ru ? 'Итог' : 'Results'.tr)
                                : (ru ? 'Дальше' : 'Next'.tr),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (chosen != null) ...[
                    if (_showCollectionFact(current.entry.fact, ru))
                      Text(current.entry.fact),
                    if (current.note.isNotEmpty) Text(current.note),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
