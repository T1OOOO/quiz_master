part of 'main.dart';

const _musicGenres = {
  'rock': ('Rock', 'Рок'),
  'pop': ('Pop', 'Поп'),
  'soul': ('Soul and R&B', 'Соул и R&B'),
  'hiphop': ('Hip-hop', 'Хип-хоп'),
  'electronic': ('Electronic and dance', 'Электроника и танцевальная музыка'),
  'world': ('World music', 'Музыка мира'),
  'country': ('Country and folk', 'Кантри и фолк'),
  'jazz': ('Jazz and blues', 'Джаз и блюз'),
};

String _musicGenreLabel(BuildContext context, String genre) {
  final (en, ru) = _musicGenres[genre] ?? (genre, genre);
  return _atlasQuizLabel(context, en, ru);
}

String _musicArtistKey(String name) => name
    .trim()
    .toLowerCase()
    .replaceAll('’', "'")
    .replaceFirst(RegExp(r'^the '), '')
    .replaceFirst(RegExp(r'\.$'), '');

Iterable<String> _musicCreditKeys(String artist) sync* {
  yield _musicArtistKey(artist);
  yield* artist
      .split(RegExp(r' +(?:feat\.?|ft\.?|&) +', caseSensitive: false))
      .map(_musicArtistKey);
}

typedef _BandProfile = ({
  String name,
  String? alias,
  List<String> genres,
  String summary,
  List<({String name, String role, String? period})> members,
  List<({int? year, String text})> changes,
  List<({String title, String url})> sources,
});

Future<List<_BandProfile>> _loadBandProfiles(bool ru) async {
  final rows = jsonDecode(
    await rootBundle.loadString('assets/quizipedia/music_bands.json'),
  ) as List;
  String local(dynamic row, String field) =>
      row['${field}_${ru ? 'ru' : 'en'}'] as String;
  final bands = <_BandProfile>[
    for (final row in rows)
      (
        name: row['name'] as String,
        alias: row['alias'] as String?,
        genres: (row['genres'] as List).cast<String>(),
        summary: local(row, 'summary'),
        members: [
          for (final member in row['members'] as List)
            (
              name: member['name'] as String,
              role: local(member, 'role'),
              period: ru
                  ? (member['period'] as String?)?.replaceAll(
                      'present',
                      'н. в.',
                    )
                  : member['period'] as String?,
            ),
        ],
        changes: [
          for (final change in row['changes'] as List)
            (year: change['year'] as int?, text: local(change, 'text')),
        ],
        sources: [
          for (final source in row['sources'] as List)
            (title: source['title'] as String, url: source['url'] as String),
        ],
      ),
  ];
  return bands..sort(
    (a, b) => _musicArtistKey(a.name).compareTo(_musicArtistKey(b.name)),
  );
}

class _BandCatalogPage extends StatefulWidget {
  const _BandCatalogPage();

  @override
  State<_BandCatalogPage> createState() => _BandCatalogPageState();
}

class _BandCatalogPageState extends State<_BandCatalogPage> {
  Future<List<_BandProfile>>? _bands;
  String _query = '';
  String? _genre;
  bool? _russian;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    if (_russian != ru) {
      _russian = ru;
      _bands = _loadBandProfiles(ru);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        _atlasQuizLabel(context, 'Bands and lead singers', 'Группы и солисты'),
      ),
    ),
    body: FutureBuilder<List<_BandProfile>>(
      future: _bands,
      builder: (context, snapshot) {
        final bands = snapshot.data;
        if (bands == null) {
          return Center(
            child: snapshot.hasError
                ? FilledButton(
                    onPressed: () =>
                        setState(() => _bands = _loadBandProfiles(_russian!)),
                    child: Text(AppLocalizations.of(context)!.retry),
                  )
                : const CircularProgressIndicator(),
          );
        }
        final genres = bands.expand((band) => band.genres).toSet();
        final matches = bands
            .where((band) {
              if (_genre != null && !band.genres.contains(_genre)) return false;
              return _musicArtistKey(band.name).contains(_query) ||
                  (_musicArtistKey(band.alias ?? '').contains(_query)) ||
                  band.members.any(
                    (member) => _musicArtistKey(member.name).contains(_query),
                  );
            })
            .toList(growable: false);
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: matches.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        onChanged: (text) =>
                            setState(() => _query = _musicArtistKey(text)),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          labelText: _atlasQuizLabel(
                            context,
                            'Find a band or musician',
                            'Найти группу или участника',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: Text(
                              _atlasQuizLabel(
                                context,
                                'All genres',
                                'Все жанры',
                              ),
                            ),
                            selected: _genre == null,
                            onSelected: (_) => setState(() => _genre = null),
                          ),
                          for (final genre in _musicGenres.keys.where(
                            genres.contains,
                          ))
                            ChoiceChip(
                              label: Text(_musicGenreLabel(context, genre)),
                              selected: _genre == genre,
                              onSelected: (_) => setState(() => _genre = genre),
                            ),
                        ],
                      ),
                      if (matches.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Text(
                            AppLocalizations.of(context)!.noSearchResults,
                          ),
                        ),
                    ],
                  );
                }
                final band = matches[index - 1];
                return Card(
                  child: ListTile(
                    title: Text(band.name),
                    subtitle: Text(
                      band.genres
                          .map((genre) => _musicGenreLabel(context, genre))
                          .join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _BandProfilePage(band: band),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    ),
  );
}

class _BandProfilePage extends StatelessWidget {
  const _BandProfilePage({required this.band});

  final _BandProfile band;

  @override
  Widget build(BuildContext context) {
    Widget heading(String en, String ru) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 4),
      child: Text(
        _atlasQuizLabel(context, en, ru),
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(band.name)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(band.summary, style: Theme.of(context).textTheme.bodyLarge),
              heading('Members and vocals', 'Состав и вокал'),
              for (final member in band.members)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(member.name),
                  subtitle: Text([member.role, ?member.period].join(' · ')),
                ),
              if (band.changes.isNotEmpty) ...[
                heading('Lineup changes', 'Изменения состава'),
                for (final change in band.changes)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: change.year == null
                        ? null
                        : Text('${change.year}'),
                    title: Text(change.text),
                  ),
              ],
              FutureBuilder<List<_PopularSong>>(
                future: _loadPopularSongs(),
                builder: (context, snapshot) {
                  final key = _musicArtistKey(band.name);
                  final tracks = snapshot.data
                      ?.where(
                        (song) => _musicCreditKeys(song.artist).contains(key),
                      )
                      .toList();
                  if (tracks == null || tracks.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      heading('Listen', 'Послушать'),
                      for (final track in tracks)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.play_circle_outline),
                          title: Text(track.title),
                          subtitle: Text('${track.year}'),
                          onTap: () => _openPopularSong(context, track),
                        ),
                    ],
                  );
                },
              ),
              heading('Sources', 'Источники'),
              for (final source in band.sources)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () => _openStudyUrl(source.url),
                    icon: const Icon(Icons.open_in_new),
                    label: Text(source.title),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
