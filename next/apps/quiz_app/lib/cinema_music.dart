part of 'main.dart';

class _CinemaMusicPage extends StatefulWidget {
  const _CinemaMusicPage();

  @override
  State<_CinemaMusicPage> createState() => _CinemaMusicPageState();
}

class _CinemaMusicPageState extends State<_CinemaMusicPage> {
  late Future<List<int>> _counts;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final russian = Localizations.localeOf(context).languageCode == 'ru';
    _counts = _loadCounts(DefaultAssetBundle.of(context), russian);
  }

  Future<List<int>> _loadCounts(AssetBundle bundle, bool russian) async {
    final (screens, songs, bands) = await (
      ScreenCatalogPage.counts(bundle),
      _loadPopularSongs(),
      _loadBandProfiles(russian),
    ).wait;
    return [screens.$1, screens.$2, songs.length, bands.length];
  }

  @override
  Widget build(BuildContext context) {
    final sections = <(IconData, String, String, Widget)>[
      (
        Icons.movie_outlined,
        'Films and posters',
        'Фильмы и афиши',
        const ScreenCatalogPage(actors: false),
      ),
      (
        Icons.people_outline,
        'Actors and roles',
        'Актёры и роли',
        const ScreenCatalogPage(actors: true),
      ),
      (
        Icons.music_note_outlined,
        'Popular songs since the 1960s',
        'Хиты с 1960-х',
        const _PopularMusicPage(),
      ),
      (
        Icons.groups_outlined,
        'Bands and lead singers',
        'Группы и солисты',
        const _BandCatalogPage(),
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go('/library'),
        ),
        title: Text(
          _atlasQuizLabel(context, 'Cinema and music', 'Кино и музыка'),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: FutureBuilder<List<int>>(
            future: _counts,
            builder: (context, snapshot) {
              final counts = snapshot.data;
              final total = counts?.fold(0, (sum, count) => sum + count);
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (total != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        _atlasQuizLabel(
                          context,
                          '$total entries',
                          'Всего $total материалов',
                        ),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  for (final (index, (icon, en, ru, page)) in sections.indexed)
                    Card(
                      child: ListTile(
                        leading: Icon(icon),
                        title: Text(_atlasQuizLabel(context, en, ru)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (counts != null) Text('${counts[index]}'),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                        onTap: () => Navigator.of(
                          context,
                        ).push(MaterialPageRoute<void>(builder: (_) => page)),
                      ),
                    ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.theaters_outlined),
                      title: Text(
                        _atlasQuizLabel(
                          context,
                          'Adult film actresses',
                          'Актрисы кино для взрослых',
                        ),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/topics/adult-performers'),
                    ),
                  ),
                  for (final (route, icon, en, ru) in const [
                    (
                      'presenters',
                      Icons.mic_outlined,
                      'TV presenters',
                      'Телеведущие',
                    ),
                    (
                      'notable-people',
                      Icons.people_outline,
                      'Notable people',
                      'Известные люди',
                    ),
                  ])
                    Card(
                      child: ListTile(
                        leading: Icon(icon),
                        title: Text(_atlasQuizLabel(context, en, ru)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push('/topics/$route'),
                      ),
                    ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => context.push('/library/literature'),
                      icon: const Icon(Icons.menu_book_outlined),
                      label: Text(
                        _atlasQuizLabel(context, 'Literature', 'Литература'),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
