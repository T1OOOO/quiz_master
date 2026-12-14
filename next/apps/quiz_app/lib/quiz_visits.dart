part of 'main.dart';

typedef _Visit = ({int count, DateTime time, String? result});

final _quizVisits = NotifierProvider<_QuizVisits, Map<String, _Visit>>(
  _QuizVisits.new,
);

class _QuizVisits extends Notifier<Map<String, _Visit>> {
  static const storage = 'quiz.visits.v1';
  @override
  Map<String, _Visit> build() {
    final result = <String, _Visit>{};
    for (final raw
        in ref.read(_preferences)?.getStringList(storage) ?? const <String>[]) {
      try {
        final data = jsonDecode(raw) as List;
        final [String path, int count, int stamp] = data.take(3).toList();
        result[path] = (
          count: count,
          result: data.length > 3 ? data[3] as String? : null,
          time: DateTime.fromMillisecondsSinceEpoch(stamp),
        );
      } catch (_) {
        // Ignore a malformed entry without dropping the rest of the history.
      }
    }
    return result;
  }

  void open(Set<String> keys, {String? result}) {
    final now = DateTime.now();
    final next = {...state};
    for (final key in keys) {
      final previous = next.remove(key);
      next[key] = (
        count: (previous?.count ?? 0) + (result == null ? 1 : 0),
        time: now,
        result: result ?? previous?.result,
      );
    }
    while (next.length > 1500) {
      next.remove(next.keys.first);
    }
    state = next;
    ref
        .read(_preferences)
        ?.setStringList(storage, [
          for (final entry in next.entries)
            jsonEncode([
              entry.key,
              entry.value.count,
              entry.value.time.millisecondsSinceEpoch,
              if (entry.value.result != null) entry.value.result,
            ]),
        ])
        .catchError((Object _) => false);
  }
}

Set<String> _visitKeys(Uri uri) {
  final segments = uri.pathSegments;
  final query = uri.queryParameters;
  if (segments.length < 2) return {};
  if (segments.first == 'atlas' && query['practice'] != null)
    return {'/atlas/${query['practice']}'};
  final series = segments.first == 'series';
  if (series && segments.length < 3) return {};
  final kind = segments[series ? 1 : 0];
  final id = segments[series ? 2 : 1];
  if (!{'study', 'quiz', 'play'}.contains(kind)) return {};

  final path = '/$kind/$id';
  final index =
      query['part'] ?? query['round'] ?? query['fields'] ?? query['group'];
  return {path, if (index != null) '$path/$index'};
}

class _TrackQuizVisit extends ConsumerStatefulWidget {
  const _TrackQuizVisit({required this.uri, required this.child});
  final Uri uri;
  final Widget child;
  @override
  ConsumerState<_TrackQuizVisit> createState() => _TrackQuizVisitState();
}

class _TrackQuizVisitState extends ConsumerState<_TrackQuizVisit> {
  @override
  void initState() {
    super.initState();
    _track({});
  }

  @override
  void didUpdateWidget(_TrackQuizVisit oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.uri != widget.uri) _track(_visitKeys(oldWidget.uri));
  }

  void _track(Set<String> old) {
    final keys = _visitKeys(widget.uri).difference(old);
    if (keys.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(_quizVisits.notifier).open(keys);
    });
  }

  @override
  Widget build(BuildContext context) {
    final keys = _visitKeys(widget.uri);
    return QuizOutcomeScope(
      save: (correct, total) {
        if (!mounted || keys.isEmpty) return;
        ref
            .read(_quizVisits.notifier)
            .open(
              keys,
              result: '$correct/$total · ${(100 * correct / total).round()}%',
            );
      },
      child: widget.child,
    );
  }
}

class _VisitedArt extends ConsumerWidget {
  const _VisitedArt(this.path, this.art);
  final String path;
  final Widget art;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visit = ref.watch(_quizVisits.select((items) => items[path]));
    if (visit == null) return art;
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final now = DateTime.now(), d = visit.time;
    final sameDay = DateUtils.isSameDay(now, d);
    String two(int n) => n.toString().padLeft(2, '0');
    final date = '${two(d.day)}.${two(d.month)}';
    final time = '${two(d.hour)}:${two(d.minute)}';
    final label = ru
        ? 'Открывали $date в $time · Посещений: ${visit.count}'
        : 'Opened $date at $time · Visits: ${visit.count}';
    return Stack(
      fit: StackFit.expand,
      children: [
        art,
        if (visit.result case final String result)
          Positioned(
            bottom: 3,
            left: 3,
            right: 3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xef102038),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    result,
                    style: const TextStyle(
                      color: Color(0xff99dfd0),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        Positioned(
          top: 4,
          left: 4,
          right: 4,
          child: Tooltip(
            message: label,
            child: DecoratedBox(
              key: ValueKey('visited-$path'),
              decoration: BoxDecoration(
                color: const Color(0xee102038),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        color: Color(0xff99dfd0),
                        size: 14,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        sameDay ? time : '$date $time',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuizLoading extends StatelessWidget {
  const _QuizLoading();
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Localizations.localeOf(context).languageCode == 'ru'
                  ? 'Загружаем материалы…'
                  : 'Loading materials…',
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              minHeight: 7,
              borderRadius: BorderRadius.circular(10),
            ),
          ],
        ),
      ),
    ),
  );
}
