part of 'main.dart';

typedef _PopularSong = ({
  String id,
  String title,
  String artist,
  int year,
  String video,
  String url,
});

Future<List<_PopularSong>>? _popularSongs;

String _popularMusicCount(BuildContext context, int songs) {
  final round = min(songs, _studyPracticeRoundLimit);
  return _atlasQuizLabel(
    context,
    '$songs songs · $round questions per round',
    '$songs песен · $round вопросов за раунд',
  );
}

Future<List<_PopularSong>> _loadPopularSongs() =>
    _popularSongs ??= _readPopularSongs();

Future<List<_PopularSong>> _readPopularSongs() async {
  final data = jsonDecode(
    await rootBundle.loadString('assets/quizipedia/music_popular.json'),
  ) as Map<String, dynamic>;
  final rows = (data['entries'] as List).cast<Map<String, dynamic>>();
  final songs = <_PopularSong>[];
  for (final row in rows) {
    final url = Uri.parse(row['url'] as String);
    final id = url.queryParameters['v'] ?? '';
    if (url.scheme != 'https' ||
        url.host != 'www.youtube.com' ||
        url.path != '/watch' ||
        !RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(id)) {
      throw const FormatException('invalid popular song recording');
    }
    songs.add((
      id: row['id'] as String,
      title: row['title'] as String,
      artist: row['artist'] as String,
      year: row['year'] as int,
      video: id,
      url: url.toString(),
    ));
  }
  return songs..sort((a, b) => a.year.compareTo(b.year));
}

class _PopularMusicPage extends StatelessWidget {
  const _PopularMusicPage();

  @override
  Widget build(BuildContext context) {
    final title = _atlasQuizLabel(
      context,
      'Popular songs since the 1960s',
      'Хиты с 1960-х',
    );
    return FutureBuilder<List<_PopularSong>>(
      future: _loadPopularSongs(),
      builder: (context, snapshot) {
        final songs = snapshot.data;
        if (songs == null) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: Center(
              child: snapshot.hasError
                  ? Text(AppLocalizations.of(context)!.studyLoadError)
                  : const CircularProgressIndicator(),
            ),
          );
        }
        final questions = [
          for (final song in songs) _popularSongQuestion(context, song, songs),
        ];
        final module = StudyModule(
          id: 'popular-music',
          title: title,
          description: '',
          category: 'Музыка',
          readingMinutesEstimate: 0,
          articleMarkdown: '',
          objectives: const [],
          sourceQuizIds: const [],
          sources: const [],
          questions: questions,
        );
        return LearningTopicPage(
          title: title,
          theory: (_) => _PopularMusicTheory(songs: songs),
          practice: (_) => StudyPracticePage(
            moduleId: module.id,
            localModule: module,
            embedded: true,
          ),
        );
      },
    );
  }
}

class _PopularMusicTheory extends StatefulWidget {
  const _PopularMusicTheory({required this.songs});

  final List<_PopularSong> songs;

  @override
  State<_PopularMusicTheory> createState() => _PopularMusicTheoryState();
}

class _PopularMusicTheoryState extends State<_PopularMusicTheory> {
  int? _decade;

  @override
  Widget build(BuildContext context) {
    final decades = <int, List<_PopularSong>>{};
    for (final song in widget.songs) {
      (decades[song.year ~/ 10 * 10] ??= []).add(song);
    }
    final label = _atlasQuizLabel(
      context,
      'Play full track',
      'Слушать полностью',
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: LayoutBuilder(
          builder: (context, constraints) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(_popularMusicCount(context, widget.songs.length)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final decade in <int?>[null, ...decades.keys])
                    ChoiceChip(
                      key: ValueKey('hits-decade-${decade ?? 'all'}'),
                      label: Text(
                        decade == null
                            ? _atlasQuizLabel(
                                context,
                                'All decades',
                                'Все десятилетия',
                              )
                            : _atlasQuizLabel(
                                context,
                                '${decade}s',
                                '$decade-е',
                              ),
                      ),
                      selected: _decade == decade,
                      onSelected: (_) => setState(() => _decade = decade),
                    ),
                ],
              ),
              for (final MapEntry(key: decade, value: tracks)
                  in decades.entries)
                if (_decade == null || _decade == decade) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 6),
                    child: Text(
                      _atlasQuizLabel(context, '${decade}s', '$decade-е'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  for (final song in tracks)
                    Card(
                      child: ListTile(
                        title: Text(song.title),
                        subtitle: Text('${song.artist} · ${song.year}'),
                        onTap: () => _openPopularSong(context, song),
                        trailing: constraints.maxWidth >= 560
                            ? TextButton.icon(
                                icon: const Icon(Icons.play_arrow),
                                label: Text(label),
                                onPressed: () =>
                                    _openPopularSong(context, song),
                              )
                            : IconButton(
                                icon: const Icon(Icons.play_arrow),
                                tooltip: label,
                                onPressed: () =>
                                    _openPopularSong(context, song),
                              ),
                      ),
                    ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

StudyQuestion _popularSongQuestion(
  BuildContext context,
  _PopularSong song,
  List<_PopularSong> songs,
) {
  final nearest = songs.where((other) => other.artist != song.artist).toList()
    ..sort(
      (a, b) =>
          (a.year - song.year).abs().compareTo((b.year - song.year).abs()),
    );
  return StudyQuestion(
    id: song.id,
    text: _atlasQuizLabel(
      context,
      'Which artist released “${song.title}”?',
      'Кто выпустил песню «${song.title}»?',
    ),
    options: [
      song.artist,
      ...nearest.map((other) => other.artist).toSet().take(3),
    ],
    correctAnswer: 0,
    explanation: '${song.artist} · ${song.title} · ${song.year}',
    sourceRefs: const [],
  );
}

void _openPopularSong(BuildContext context, _PopularSong song) {
  if (!kIsWeb) {
    _openStudyUrl(song.url);
    return;
  }
  showDialog<void>(
    context: context,
    builder: (context) {
      final width = min(720.0, MediaQuery.sizeOf(context).width - 64);
      return AlertDialog(
        scrollable: true,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        contentPadding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        title: Text(song.title),
        content: SizedBox(
          width: width,
          height: max(200, width * (9 / 16)),
          child: MusicVideo(id: song.video, title: song.title),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => _openStudyUrl(song.url),
            icon: const Icon(Icons.open_in_new),
            label: Text(
              _atlasQuizLabel(context, 'Open in YouTube', 'Открыть на YouTube'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      );
    },
  );
}
