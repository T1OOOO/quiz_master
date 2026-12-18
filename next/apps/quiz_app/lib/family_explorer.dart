import 'family_data.dart';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const _greekPortraits = <String, String>{
  'zeus': 'assets/quizipedia/media-greek-zeus.jpg',
  'hera': 'assets/quizipedia/media-greek-hera.jpg',
  'poseidon': 'assets/quizipedia/media-greek-poseidon.jpg',
  'athena': 'assets/quizipedia/media-greek-athena.jpg',
  'apollo': 'assets/quizipedia/media-greek-apollo.jpg',
  'artemis': 'assets/quizipedia/media-greek-artemis.jpg',
};

/// A bounded, embeddable relationship explorer. It has no route assumptions:
/// callers may put it in a 540px panel or directly in a full-screen route.
class FamilyExplorer extends StatefulWidget {
  const FamilyExplorer({super.key, required this.royal, this.showTitle = true});
  final bool royal, showTitle;
  @override
  State<FamilyExplorer> createState() => _FamilyExplorerState();
}

class _FamilyExplorerState extends State<FamilyExplorer> {
  final _search = TextEditingController();
  String? _selected;
  @override
  void initState() {
    super.initState();
    if (!widget.royal) _selected = 'zeus';
  }

  bool _training = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final all = widget.royal ? royalFamily : greekFamily;
    final q = _search.text.trim().toLowerCase();
    final shown = q.isEmpty
        ? all
        : all
              .where(
                (m) => '${m.ru} ${m.en} ${m.group}'.toLowerCase().contains(q),
              )
              .toList();
    FamilyMember? current;
    for (final member in all) {
      if (member.id == _selected && shown.contains(member)) {
        current = member;
        break;
      }
    }
    return SizedBox(
      height: 580,
      child: Column(
        children: [
          if (widget.showTitle)
            Row(
              children: [
                Icon(
                  widget.royal
                      ? Icons.account_balance_outlined
                      : Icons.account_tree_outlined,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ru
                        ? (widget.royal
                              ? 'Династии английских монархов'
                              : 'Родословная древнегреческих богов')
                        : (widget.royal
                              ? 'English royal dynasties'
                              : 'Ancient Greek gods genealogy'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          if (!widget.royal)
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(ru ? 'Родословная' : 'Family tree'),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(ru ? 'Тренировка' : 'Practice'),
                ),
              ],
              selected: {_training},
              onSelectionChanged: (choice) =>
                  setState(() => _training = choice.first),
              showSelectedIcon: false,
            ),
          if (!widget.royal) const SizedBox(height: 8),
          if (_training && !widget.royal)
            Expanded(child: _DivinePractice(ru: ru))
          else ...[
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search),
                hintText: ru
                    ? 'Найти имя или династию'
                    : 'Find a name or dynasty',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: _Diagram(
                      members: shown,
                      ru: ru,
                      selected: _selected,
                      onPick: (id) => setState(() => _selected = id),
                    ),
                  ),
                  const VerticalDivider(width: 20),
                  Expanded(
                    flex: 2,
                    child: _Details(
                      member: current,
                      all: all,
                      ru: ru,
                      royal: widget.royal,
                      onPick: (id) => setState(() => _selected = id),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Diagram extends StatelessWidget {
  const _Diagram({
    required this.members,
    required this.ru,
    required this.selected,
    required this.onPick,
  });
  final List<FamilyMember> members;
  final bool ru;
  final String? selected;
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context) {
    final groups = <String, List<FamilyMember>>{};
    for (final m in members) {
      (groups[m.group] ??= []).add(m);
    }
    return Semantics(
      label: ru ? 'Интерактивная схема родства' : 'Interactive family diagram',
      child: ListView(
        children: [
          for (final entry in groups.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 5),
              child: Text(
                entry.key,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in entry.value)
                  _PersonNode(
                    member: m,
                    ru: ru,
                    selected: selected == m.id,
                    onTap: () => onPick(m.id),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PersonNode extends StatelessWidget {
  const _PersonNode({
    required this.member,
    required this.ru,
    required this.selected,
    required this.onTap,
  });
  final FamilyMember member;
  final bool ru, selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: ru ? member.ru : member.en,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 112,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_greekPortraits[member.id] case final portrait?)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  portrait,
                  width: 42,
                  height: 42,
                  fit: BoxFit.cover,
                  semanticLabel: ru ? member.ru : member.en,
                ),
              )
            else
              Icon(
                member.parents.isEmpty
                    ? Icons.auto_awesome
                    : Icons.person_outline,
                size: 17,
              ),
            const SizedBox(height: 4),
            Text(
              ru ? member.ru : member.en,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            if (member.parents.isNotEmpty)
              Text(
                '↑ ${member.parents.length}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
          ],
        ),
      ),
    ),
  );
}

class _Details extends StatelessWidget {
  const _Details({
    required this.member,
    required this.all,
    required this.ru,
    required this.royal,
    required this.onPick,
  });
  final FamilyMember? member;
  final List<FamilyMember> all;
  final bool ru, royal;
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context) {
    if (member == null)
      return Center(
        child: Text(
          ru
              ? 'Выберите человека или божество на схеме. У карточки показаны родители и дети.'
              : 'Choose a person or deity. The card shows parents and children.',
          textAlign: TextAlign.center,
        ),
      );
    final children = all.where((m) => m.parents.contains(member!.id)).toList();
    final parents = all.where((m) => member!.parents.contains(m.id)).toList();
    final portrait = royal ? null : _greekPortraits[member!.id];
    return ListView(
      children: [
        if (portrait != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              portrait,
              height: 156,
              width: double.infinity,
              fit: BoxFit.cover,
              semanticLabel: ru ? member!.ru : member!.en,
            ),
          ),
        if (portrait != null) const SizedBox(height: 10),
        Text(
          ru ? member!.ru : member!.en,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(ru ? member!.detailRu : member!.detailEn),
        const SizedBox(height: 12),
        _Links(
          title: ru ? 'Родители в этой версии мифа' : 'Parents in this version',
          items: parents,
          ru: ru,
          onPick: onPick,
        ),
        _Links(
          title: ru ? 'Дети в этой версии мифа' : 'Children in this version',
          items: children,
          ru: ru,
          onPick: onPick,
        ),
        const SizedBox(height: 10),
        Text(
          ru ? 'Источник' : 'Source',
          style: Theme.of(context).textTheme.labelLarge,
        ),
        TextButton.icon(
          onPressed: () => launchUrl(
            Uri.parse(
              royal
                  ? 'https://www.royal.uk/kings-and-queens-1066'
                  : 'https://www.theoi.com/Tree.html',
            ),
            mode: LaunchMode.externalApplication,
          ),
          icon: const Icon(Icons.open_in_new, size: 16),
          label: Text(
            member!.source,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (!royal)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              ru
                  ? 'Связи в мифах могут различаться по авторам; эта схема следует выбранной учебной традиции.'
                  : 'Mythic relationships vary by author; this diagram follows the named teaching tradition.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class _Links extends StatelessWidget {
  const _Links({
    required this.title,
    required this.items,
    required this.ru,
    required this.onPick,
  });
  final String title;
  final List<FamilyMember> items;
  final bool ru;
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.labelLarge),
        if (items.isEmpty)
          Text(ru ? 'Нет связи в этой выборке' : 'No link in this selection')
        else
          Wrap(
            spacing: 4,
            children: [
              for (final m in items)
                ActionChip(
                  label: Text(ru ? m.ru : m.en),
                  onPressed: () => onPick(m.id),
                ),
            ],
          ),
      ],
    ),
  );
}

class _DivinePractice extends StatefulWidget {
  const _DivinePractice({required this.ru});
  final bool ru;
  @override
  State<_DivinePractice> createState() => _DivinePracticeState();
}

class _DivinePracticeState extends State<_DivinePractice> {
  final deck =
      greekFamily
          .where(
            (m) => greekFamily.any((parent) => m.parents.contains(parent.id)),
          )
          .toList()
        ..shuffle();
  int step = 0, score = 0;
  String? picked;
  late List<FamilyMember> choices;
  @override
  void initState() {
    super.initState();
    deal();
  }

  void deal() {
    final child = deck[step];
    final parents =
        greekFamily.where((p) => child.parents.contains(p.id)).toList()
          ..shuffle();
    final others =
        greekFamily
            .where((p) => p.id != child.id && !child.parents.contains(p.id))
            .toList()
          ..shuffle();
    choices = [parents.first, ...others.take(3)]..shuffle();
    picked = null;
  }

  @override
  Widget build(BuildContext context) {
    final ru = widget.ru;
    final child = deck[step];
    String name(FamilyMember m) => ru ? m.ru : m.en;
    final done = picked != null;
    final last = step == deck.length - 1;
    return ListView(
      key: ValueKey(step),
      padding: const EdgeInsets.all(12),
      children: [
        Text(
          ru
              ? 'Вопрос ${step + 1} из ${deck.length}   ·   Верно $score'
              : '${step + 1} / ${deck.length}   ·   Correct $score',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          name(child),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(
          ru
              ? 'Кто из этих древнегреческих персонажей — один из родителей по этой родословной?'
              : 'Which of these figures is a parent in this family tree?',
          textAlign: TextAlign.center,
        ),
        for (final c in choices)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: OutlinedButton.icon(
              icon: Icon(
                !done
                    ? Icons.help_outline
                    : child.parents.contains(c.id)
                    ? Icons.check_circle
                    : picked == c.id
                    ? Icons.cancel
                    : Icons.remove,
                color: !done
                    ? null
                    : child.parents.contains(c.id)
                    ? Colors.green
                    : picked == c.id
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
              label: Text(name(c)),
              onPressed: done
                  ? null
                  : () => setState(() {
                      picked = c.id;
                      if (child.parents.contains(c.id)) score++;
                    }),
            ),
          ),
        if (done) ...[
          const SizedBox(height: 8),
          Text(
            (child.parents.contains(picked)
                    ? (ru ? 'Верно! ' : 'Correct! ')
                    : (ru ? 'Ответ: ' : 'Answer: ')) +
                greekFamily
                    .where((p) => child.parents.contains(p.id))
                    .map(name)
                    .join(' · '),
          ),
          Text(ru ? child.detailRu : child.detailEn),
          FilledButton(
            onPressed: () => setState(() {
              if (last) {
                deck.shuffle();
                step = 0;
                score = 0;
              } else {
                step++;
              }
              deal();
            }),
            child: Text(
              last ? (ru ? 'Ещё раз' : 'Again') : (ru ? 'Дальше' : 'Next'),
            ),
          ),
        ],
      ],
    );
  }
}
