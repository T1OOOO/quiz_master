part of 'main.dart';

typedef _PopularSong = ({
  String id,
  String title,
  String artist,
  int year,
  String genre,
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
      genre: row['genre'] as String,
      video: id,
      url: url.toString(),
    ));
  }
  return songs..sort((a, b) => a.year.compareTo(b.year));
}

class _PopularMusicPage extends StatelessWidget {
  const _PopularMusicPage({this.startInPractice = false});
  final bool startInPractice;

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
          article: 'play/hits',
          startInPractice: startInPractice,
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
  String _genre = '';

  @override
  Widget build(BuildContext context) {
    final decades = <int, List<_PopularSong>>{};
    final genres = widget.songs.map((song) => song.genre).toSet();
    final filtered = <int, List<_PopularSong>>{};
    for (final song in widget.songs) {
      final decade = song.year ~/ 10 * 10;
      (decades[decade] ??= []).add(song);
      if ((_genre.isEmpty || song.genre == _genre) &&
          (_decade == null || _decade == decade)) {
        (filtered[decade] ??= []).add(song);
      }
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
                spacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  DropdownButton<String>(
                    key: const ValueKey('hits-genre'),
                    value: _genre,
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(
                          _atlasQuizLabel(context, 'All genres', 'Все жанры'),
                        ),
                      ),
                      for (final genre in _musicGenres.keys.where(
                        genres.contains,
                      ))
                        DropdownMenuItem(
                          value: genre,
                          child: Text(_musicGenreLabel(context, genre)),
                        ),
                    ],
                    onChanged: (value) => setState(() => _genre = value ?? ''),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.groups_outlined),
                    label: Text(
                      _atlasQuizLabel(
                        context,
                        'Bands and lead singers',
                        'Группы и солисты',
                      ),
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const _BandCatalogPage(),
                      ),
                    ),
                  ),
                ],
              ),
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
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    _atlasQuizLabel(
                      context,
                      'No songs match these filters.',
                      'Нет песен с такими фильтрами.',
                    ),
                  ),
                ),
              for (final MapEntry(key: decade, value: tracks)
                  in filtered.entries) ...[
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
                              onPressed: () => _openPopularSong(context, song),
                            )
                          : IconButton(
                              icon: const Icon(Icons.play_arrow),
                              tooltip: label,
                              onPressed: () => _openPopularSong(context, song),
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
  final credits = _musicCreditKeys(song.artist).toSet();
  final duplicateTitle = songs.any(
    (other) => other.id != song.id && other.title == song.title,
  );
  final title = duplicateTitle
      ? '«${song.title}» (${song.year})'
      : '«${song.title}»';
  final nearest = songs.where((other) => other.title != song.title).toList()
    ..sort(
      (a, b) =>
          (a.year - song.year).abs().compareTo((b.year - song.year).abs()),
    );
  final options = [song.artist];
  for (final other in nearest) {
    final otherCredits = _musicCreditKeys(other.artist).toSet();
    if (otherCredits.any(credits.contains)) continue;
    credits.addAll(otherCredits);
    options.add(other.artist);
    if (options.length == 4) break;
  }
  return StudyQuestion(
    id: song.id,
    text: _atlasQuizLabel(
      context,
      'Which artist released $title?',
      'Кто выпустил песню $title?',
    ),
    options: options,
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
