part of 'main.dart';

@visibleForTesting
String? packedCollectionCover(String id) =>
    _packedCovers[id] ??
    _expandedRows[id]?.where((row) => row.$4.contains('.bin#')).firstOrNull?.$4;

const _combinedCards = {..._moreCards, ..._newCards, ..._meatCards};
const _combinedImages = {..._moreImages, ..._newImages, ..._meatImages};
const _softMixNames = {
  'Домашний лимонад',
  'Манговый ласси',
  'Ширли Темпл',
  'Арнольд Палмер',
  'Мазагран',
  'Кафе бомбон',
};
const _plainDrinkNames = {
  'Колд-брю',
  'Матча усуча',
  'Масала-чай',
  'Горячий шоколад',
  'Холодный каркаде',
  'Имбирный чай',
  'Айран',
  'Персиковый компот',
  'Мексиканская орчата',
  'Мугитя',
  'Марокканский мятный чай',
  'Те-тарик',
  'Тайский чай со льдом',
  'Кафе-де-ойя',
  'Салеп',
  'Мате',
  'Терере',
};
const _alcoholMixNames = {
  'Красный глинтвейн',
  'Шведский глёг',
  'Горячий тодди',
  'Красная сангрия',
  'Тинто де верано',
  'Калимочо',
  'Ребухито',
  'Мексиканский рождественский пунш с ромом',
  'Горячий ром с маслом',
  'Чёрный бархат',
  'Мичелада',
  'Винный шпритцер',
  'Кир рояль',
  'Пиммс-кап',
  'Хьюго',
  'Лимончелло-спритц',
  'Фаризей',
  'Кофе по-рюдесхаймски',
  'Карахильо с бренди',
  'Бомбардино',
  'Сноуболл',
  'Эгг-ног с бурбоном',
  'Белый глинтвейн',
  'Снейкбайт',
  'Монако',
  'Подводная лодка',
  'Бойлермейкер',
  'Пунш плантатора',
  'Джин-тоник',
  'Водка-тоник',
  'Сомэк',
  'Саке-бомб с пивом',
  'Хересный кобблер',
  'Отвёртка',
  'Грейхаунд',
  'Солёная собака',
  'Харви Уоллбенгер',
  'Белый русский',
  'Крёстный отец',
  'Ржавый гвоздь',
  'Голубая лагуна',
  'Кейп-коддер',
  'Яблочный мартини',
  'Клубничный дайкири',
  'Бренди краста',
  'Порто-флип',
};
const _waitingImage = Center(
  child: Icon(Icons.image_outlined, color: Color(0xff76a7cf)),
);
final _rawSets = {
  ..._originalSets,
  for (final kind in ['grapes', 'greens', 'delicacies', 'pilaf'])
    kind: <(String, String, String)>[],
  for (final k in _combinedCards.keys)
    k: [...?_originalSets[k], ..._combinedCards[k]!],
};
final _rawImages = {
  ..._originalImages,
  for (final k in _combinedImages.keys)
    k: [
      for (var i = 0; i < (_originalSets[k]?.length ?? 0); i++)
        _originalImages[k]?[i] ??
            'assets/quizipedia/variety-$k-${(i + 1).toString().padLeft(2, '0')}.webp',
      ..._combinedImages[k]!,
    ],
};

// Keep the answer, photograph and source together when a card is retired.
List<(String, String, String, String)> _baseRows(String kind) {
  final result = <(String, String, String, String)>[];
  for (final (i, row) in _rawSets[kind]!.indexed) {
    final asset =
        _rawImages[kind]?[i] ??
        'assets/quizipedia/variety-$kind-${(i + 1).toString().padLeft(2, '0')}.webp';
    if (_excludedAssets.contains('$kind|$asset')) continue;
    final name = _retitled[asset];
    result.add((
      name?.$1 ?? row.$1,
      name?.$2 ?? row.$2,
      row.$3,
      _updatedPhotos[asset] ?? asset,
    ));
  }
  result.addAll(_verifiedRows[kind] ?? const []);
  return result;
}

const _cultivars = <String>{
  "Каберне-совиньон",
  "Мерло",
  "Пино-нуар",
  "Сира",
  "Шардоне",
  "Рислинг",
  "Совиньон-блан",
  "Мальбек",
  "Зинфандель",
  "Санджовезе",
  "Саперави",
};
List<(String, String, String, String)> _catalogRows(String kind) {
  if (kind == 'mocktails')
    return _baseRows('beverages')
        .where((r) => _softMixNames.contains(r.$1))
        .toList();
  final rows = _baseRows(kind == 'grapes' ? 'wine' : kind);
  if (kind == 'mixes') {
    final names = rows.map((row) => row.$1).toSet();
    for (final row in _baseRows('beverages')) {
      if (_alcoholMixNames.contains(row.$1) && names.add(row.$1)) rows.add(row);
    }
  }
  final eligible = rows.where(
    (r) =>
        ((kind != 'wine' && kind != 'grapes') ||
            _cultivars.contains(r.$1) == (kind == 'grapes')) &&
        (kind != 'rice' ||
            !const {'Долма', 'Бибинка', 'Кхао ниао мамуанг'}.contains(r.$1)) &&
        (kind != 'beverages' || _plainDrinkNames.contains(r.$1)),
  );
  return [
    for (final r in eligible)
      if (r.$1 == 'Ледяное вино')
        (
          'Айсвайн (Eiswein)',
          'Ice wine (Eiswein)',
          'Сладкое вино из винограда, замёрзшего на лозе. При отжиме лёд остаётся в прессе, а сок получается концентрированным.',
          r.$4,
        )
      else
        (r.$1, r.$2, r.$3, _replacementArt[r.$4] ?? r.$4),
    ...?_expandedRows[kind],
  ];
}

final _catalogRowsByKind = {
  for (final k in {..._rawSets.keys, 'mocktails'}) k: _catalogRows(k),
};
final _visualSets = {
  for (final e in _catalogRowsByKind.entries)
    e.key: [for (final r in e.value) (r.$1, r.$2, r.$3)],
};
final _visualImages = {
  for (final e in _catalogRowsByKind.entries)
    e.key: [for (final r in e.value) r.$4],
};

// The light client downloads individual packs on demand.
class _PackedPhoto extends StatefulWidget {
  const _PackedPhoto(this.asset, {this.fallback});
  final Widget Function()? fallback;
  final String asset;
  @override
  State<_PackedPhoto> createState() => _PackedPhotoState();
}

class _PackedPhotoState extends State<_PackedPhoto> {
  static final _files = <String, Future<ByteData>>{};
  static Future<Uint8List> read(String asset) async {
    final parts = asset.split('#');
    final range = parts.last.split(',').map(int.parse);
    final file = parts.first;
    final pending = _files.remove(file) ?? rootBundle.load(file);
    _files[file] = pending;
    if (_files.length > 5) _files.remove(_files.keys.first);
    try {
      final bytes = await pending;
      return Uint8List.sublistView(
        bytes,
        range.first,
        range.first + range.last,
      );
    } catch (_) {
      if (identical(_files[file], pending)) _files.remove(file);
      rethrow;
    }
  }

  late Future<Uint8List> bytes = read(widget.asset);
  @override
  void didUpdateWidget(_PackedPhoto oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.asset != oldWidget.asset) bytes = read(widget.asset);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    key: ValueKey(widget.asset),
    future: bytes,
    builder: (context, s) {
      if (s.hasError && widget.fallback != null) return widget.fallback!();
      if (s.hasError)
        return Center(
          child: IconButton(
            onPressed: () => setState(() => bytes = read(widget.asset)),
            icon: const Icon(Icons.refresh),
          ),
        );
      if (!s.hasData) return _waitingImage;
      return Image.memory(
        s.requireData,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        cacheWidth: widget.fallback == null ? 540 : 240,
        frameBuilder: (_, child, frame, _) =>
            frame == null ? _waitingImage : child,
        errorBuilder: (_, _, _) =>
            widget.fallback?.call() ??
            const Center(child: Icon(Icons.broken_image_outlined)),
      );
    },
  );
}

bool _hasMark(String? asset) =>
    asset != null &&
    (asset.startsWith(QuizEmblem.prefix) || _carMarks.containsKey(asset));

Widget _mark(String asset) {
  // Nissan Motor Corporation, https://commons.wikimedia.org/wiki/File:Nissan_2020_logo.svg
  if (asset == _nissanVehicleAsset) {
    return ColoredBox(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Image.asset(
          'assets/quizipedia/nissan-badge.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
  final rect = _carMarks[asset];
  if (rect == null) return QuizEmblem(asset);
  final (image, width, height, crop) = rect;
  return FractionallySizedBox(
    widthFactor: .86,
    heightFactor: .84,
    child: FittedBox(
      fit: BoxFit.contain,
      child: SizedBox.fromSize(
        size: crop.size,
        child: ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: -crop.left,
                top: -crop.top,
                width: width.toDouble(),
                height: height.toDouble(),
                child: _PackedPhoto(image),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

const _nissanVehicleAsset = 'assets/quizipedia/quiz-cars-9590148.webp';

bool _carMarkNeedsVehiclePhoto(String? asset) =>
    asset != null &&
    const {
      'assets/quizipedia/quiz-cars-344083.webp', // Lamborghini
      _nissanVehicleAsset, // Nissan: wordmark-bearing badge, reader only
      'assets/quizipedia/quiz-cars-548599.webp', // Lotus
      'assets/quizipedia/quiz-cars-393076.webp', // Volvo
      'assets/quizipedia/quiz-cars-1273305.webp', // Morgan
      'assets/quizipedia/quiz-cars-59429953.webp', // Pininfarina
      'assets/quizipedia/quiz-cars-2131305.webp', // Rolls-Royce
      'assets/quizipedia/quiz-cars-377634.webp', // Peugeot
      'assets/quizipedia/quiz-cars-1317211.webp', // Pagani
      'assets/quizipedia/quiz-cars-8421774.webp', // Wartburg
      'assets/quizipedia/quiz-cars-24050852.webp', // Alfa Romeo
      'assets/quizipedia/quiz-cars-1002298.webp', // Aston Martin
      'assets/quizipedia/quiz-cars-105908.webp', // Ford
      'assets/quizipedia/quiz-cars-306735.webp', // Plymouth
      'assets/quizipedia/quiz-cars-763466.webp', // Lancia
    }.contains(asset);

// A word inside a shield is still an answer. Keep these badges in the
// catalogue, while limiting the drill to recognisable pictorial marks.
bool _quizMark(String? asset) =>
    _hasMark(asset) && !_carMarkNeedsVehiclePhoto(asset);
