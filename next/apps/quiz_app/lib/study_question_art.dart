part of 'main.dart';

/// Theory only. The bank also contains visual answers, so practice must
/// never consult this index while a round is in progress.
class _StudyArtIndex {
  _StudyArtIndex(this.rows, this.icons);
  final Map<String, dynamic> rows, icons;
  static final instance = _load();
  // Read only the volume containing the selected articles. Copy each
  // WebP so the Flutter image cache cannot pin entire volumes in memory.
  final _volumes = <String, Future<ByteData>>{};
  final _pictures = <String, Future<Uint8List>>{};
  Future<Uint8List> picture(List<String> item) {
    final file = item[1];
    final key = '$file:${item[2]}';
    final cached = _pictures[key];
    if (cached != null) return cached;
    if (_pictures.length >= 80) _pictures.remove(_pictures.keys.first);
    if (!_volumes.containsKey(file) && _volumes.length >= 3) {
      _volumes.remove(_volumes.keys.first);
    }
    final volume = _volumes.putIfAbsent(file, () => rootBundle.load(file));
    return _pictures[key] = volume.then(
      (bytes) {
        final offset = int.parse(item[2]);
        return Uint8List.fromList(
          Uint8List.sublistView(bytes, offset, offset + int.parse(item[3])),
        );
      },
      onError: (Object error) {
        _pictures.remove(key);
        if (_volumes[file] == volume) _volumes.remove(file);
        throw error;
      },
    );
  }

  static Future<_StudyArtIndex> _load() async {
    final json = jsonDecode(
      await rootBundle.loadString('assets/study/question-art.json'),
    ) as Map<String, dynamic>;
    return _StudyArtIndex(json['questions'], json['icons']);
  }

  late final _pack = rootBundle.load('assets/quizipedia/question-symbols.bin');
  final _bytes = <String, Uint8List>{};
  Future<List<Uint8List>> symbols(List<String> codes) async {
    final pack = await _pack;
    return [
      for (final code in codes)
        _bytes.putIfAbsent(code, () {
          final offset = icons[code][0] as int;
          return Uint8List.sublistView(
            pack,
            offset,
            offset + (icons[code][1] as int),
          );
        }),
    ];
  }
}

class _QuestionArt extends StatelessWidget {
  const _QuestionArt({required this.question});
  final StudyQuestion question;
  @override
  Widget build(BuildContext context) => FutureBuilder<_StudyArtIndex>(
    future: _StudyArtIndex.instance,
    builder: (context, snapshot) {
      final index = snapshot.data;
      final item = (index?.rows[question.id] as List?)?.cast<String>();
      if (index == null || item == null) return const SizedBox.shrink();
      final ru = Localizations.localeOf(context).languageCode == 'ru';
      Widget frame(Widget child) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 312),
          child: child,
        ),
      );
      if (item.first == 'pair') {
        return frame(
          Row(
            children: [
              for (final path in item.skip(1))
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: _ReadingImage(path: path, maxHeight: 312),
                  ),
                ),
            ],
          ),
        );
      }
      if (item.first == 'coat') {
        final cell = int.parse(item[2]);
        final rows = int.parse(item[3]);
        final label = ru ? 'ИИ-иллюстрация' : 'AI illustration';
        Widget coat() => ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRect(
                  child: FractionallySizedBox(
                    widthFactor: 3,
                    heightFactor: rows.toDouble(),
                    alignment: Alignment(
                      cell % 3 - 1.0,
                      2 * (cell ~/ 3) / (rows - 1) - 1,
                    ),
                    child: Image.asset(
                      item[1],
                      fit: BoxFit.fill,
                      semanticLabel: label,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: ColoredBox(
                    color: const Color(0xb0081425),
                    child: FittedBox(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Text(
                          label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        return frame(
          InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (ctx) => Dialog(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Stack(
                    children: [
                      coat(),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: CloseButton(onPressed: () => Navigator.pop(ctx)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            child: coat(),
          ),
        );
      }
      if (item.first == 'picture') {
        return frame(
          FutureBuilder<Uint8List>(
            key: ValueKey(question.id),
            future: index.picture(item),
            builder: (_, data) {
              if (data.hasError) return const _StudyImageFallback(label: null);
              if (!data.hasData)
                return const Center(child: CircularProgressIndicator());
              return _ReadingImage(
                path: item[1],
                maxHeight: 312,
                bytes: data.data,
                credit: item.length > 4 ? item.sublist(4) : null,
              );
            },
          ),
        );
      }
      if (item.first == 'photo') {
        return frame(
          _ReadingImage(
            path: item[1],
            maxHeight: 312,
            credit: item.length > 2 ? item.sublist(2) : null,
          ),
        );
      }
      final focus = item.first == 'focus';
      final scene = item.first == 'scene' || focus;
      Widget diagram() => ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ColoredBox(
          color: const Color(0xff153654),
          child: AspectRatio(
            aspectRatio: 1.65,
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 330,
                height: 200,
                child: scene
                    ? FutureBuilder<List<Uint8List>>(
                        future: index.symbols(item.sublist(focus ? 2 : 1)),
                        builder: (_, images) {
                          final data = images.data;
                          if (data == null) return const SizedBox.shrink();
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              if (focus)
                                Positioned(
                                  left: 6,
                                  top: 6,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Image.asset(
                                      item[1],
                                      width: 194,
                                      height: 188,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              for (final (i, bytes) in data.indexed.map(
                                (e) => (e.$1 + (focus ? 1 : 0), e.$2),
                              ))
                                Positioned(
                                  left: focus
                                      ? 216
                                      : i == 0
                                      ? 25
                                      : i == 1
                                      ? 193
                                      : 218,
                                  top: i == 0
                                      ? 20
                                      : i == 1
                                      ? 3
                                      : 97,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: i == 0
                                          ? const Color(0xffa5d8f3)
                                          : const Color(0xffd8ecf3),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(7),
                                      child: Image.memory(
                                        bytes,
                                        width: i == 0 ? 146 : 82,
                                        height: i == 0 ? 146 : 82,
                                        excludeFromSemantics: true,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      )
                    : Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(painter: _QuestionDiagram(item)),
                          ),
                          if (item.first == 'element' && item[4].isNotEmpty)
                            Positioned(
                              right: 12,
                              top: 34,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.asset(
                                  item[4],
                                  width: 136,
                                  height: 132,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      );
      // The credit stays readable but takes one quiet line, not two bold ones.
      final credit = TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
        textStyle: Theme.of(context).textTheme.bodySmall,
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        minimumSize: const Size(0, 32),
      );
      Widget expanded() => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          frameForDetail(diagram()),
          if (scene)
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                TextButton(
                  style: credit,
                  onPressed: () =>
                      launchUrl(Uri.parse('https://openmoji.org/')),
                  child: Text(
                    ru ? 'Ассоциации · OpenMoji' : 'Visual cues · OpenMoji'.tr,
                  ),
                ),
                TextButton(
                  style: credit,
                  onPressed: () => launchUrl(
                    Uri.parse(
                      'https://creativecommons.org/licenses/by-sa/4.0/',
                    ),
                  ),
                  child: const Text('CC BY-SA 4.0'),
                ),
              ],
            ),
        ],
      );
      return expanded();
    },
  );
  Widget frameForDetail(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: child,
    ),
  );
}

class _QuestionDiagram extends CustomPainter {
  const _QuestionDiagram(this.data);
  final List<String> data;
  static const blue = Color(0xff74cbf9),
      yellow = Color(0xffffcc76),
      white = Color(0xfff2f6fa),
      mint = Color(0xff61dac3);
  @override
  void paint(Canvas c, Size size) {
    void line(Offset a, Offset b, [Color color = blue, double width = 4]) =>
        c.drawLine(
          a,
          b,
          Paint()
            ..strokeWidth = width
            ..color = color
            ..strokeCap = StrokeCap.round,
        );
    void text(
      String label,
      double x,
      double y, {
      double font = 32,
      double width = 300,
      Color color = white,
    }) {
      final t = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            fontFamily: 'Nunito',
            color: color,
            fontSize: font,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      )..layout();
      final scale = min(1.0, width / max(t.width, 1.0));
      c.save();
      c.translate(x, y);
      c.scale(scale);
      t.paint(c, Offset(-t.width / 2, -t.height / 2));
      c.restore();
    }

    void box(double x, double y, double w, double h, Color color) =>
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: w, height: h),
            const Radius.circular(11),
          ),
          Paint()..color = color,
        );
    void arrow(double x, double end, double y, Color color) {
      line(Offset(x, y), Offset(end, y), color, 6);
      for (final sign in [-1, 1]) {
        line(
          Offset(end, y),
          Offset(end - 12 * (end - x).sign, y + 10 * sign),
          color,
          5,
        );
      }
    }

    void moon(double x, int phase) {
      final center = Offset(x, 100);
      c.drawCircle(center, 52, Paint()..color = const Color(0xff081a34));
      final path = Path();
      for (int i = 0; i <= 100; i++) {
        final y = i - 50.0, r = sqrt(2500 - y * y);
        final term = r * cos(phase * pi / 4);
        line(
          center + Offset(phase <= 4 ? term : -r, y),
          center + Offset(phase <= 4 ? r : -term, y),
          white,
          1.3,
        );
      }
      path.addOval(Rect.fromCircle(center: center, radius: 51));
      c.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = blue
          ..strokeWidth = 1.7,
      );
    }

    final a = data[1];
    final b = data.length > 2 ? data[2] : '';
    switch (data.first) {
      case 'moon':
        if (b.isNotEmpty) {
          moon(72, int.parse(b));
          moon(258, int.parse(a));
          arrow(138, 192, 100, yellow);
        } else {
          moon(data[3].isEmpty ? 165 : 83, int.parse(a));
        }
        if (data[3].isNotEmpty) {
          text(
            data[4] + data[3],
            b.isEmpty ? 237 : 165,
            b.isEmpty ? 98 : 55,
            width: b.isEmpty ? 164 : 68,
            font: 28,
            color: yellow,
          );
        }
      case 'latitude':
        final angle = double.parse(a) * pi / 180;
        const center = Offset(100, 98);
        c.drawCircle(center, 81, Paint()..color = const Color(0xff295e92));
        line(const Offset(19, 98), const Offset(181, 98), blue, 2);
        line(const Offset(100, 17), const Offset(100, 179), blue, 2);
        final y = 81 * sin(angle) * (data[3] == '-' ? 1 : -1);
        for (final sign in b.isEmpty ? [-1, 1] : [1]) {
          final w = 81 * cos(angle);
          line(
            center + Offset(-w, y * sign),
            center + Offset(w, y * sign),
            yellow,
          );
          if (b.isNotEmpty) {
            final p =
                center +
                Offset(
                  w *
                      sin(double.parse(b) * pi / 180) *
                      (data[4] == '-' ? -1 : 1),
                  y,
                );
            c.drawCircle(p, 7, Paint()..color = white);
          }
        }
        text(data[5], 254, 56, font: 24, width: 136);
        text('$a°', 255, 102, width: 126, color: yellow);
        if (b.isNotEmpty) {
          text('$b°', 255, 146, font: 26, color: blue);
        }
      case 'dna':
        for (final (i, base) in a.split('').indexed) {
          final x = 165 + (i - (a.length - 1) / 2) * 59;
          box(x, 55, 50, 48, switch (base) {
            'A' => blue,
            'C' => mint,
            'G' => yellow,
            _ => const Color(0xffef94aa),
          });
          text(base, x, 55, color: const Color(0xff0e2440));
          line(Offset(x, 85), Offset(x, 111), blue, 3);
        }
        text(b, 165, 148, font: 36);
      case 'element':
        final x = data[4].isEmpty ? 165.0 : 85.0;
        box(x, 100, 138, 150, const Color(0xff236783));
        text(a, x, 100, font: 61);
        text(b, x - 42, 150, color: mint, font: 25);
        text(data[3], x - 41, 49, color: yellow, font: 24);
      case 'force':
        box(165, 102, 60, 58, mint);
        final scale = 110 / max(double.parse(a), double.parse(b));
        arrow(130, 130 - max(18.0, double.parse(b) * scale), 103, yellow);
        arrow(200, 200 + max(18.0, double.parse(a) * scale), 103, blue);
        text('$b Н', 77, 56, color: yellow);
        text('$a Н', 252, 56, color: blue);
      case 'mass':
        line(const Offset(25, 149), const Offset(300, 149));
        box(100, 100, 134, 94, mint);
        text('$b кг', 100, 100, width: 120, color: const Color(0xff102238));
        arrow(170, 299, 100, yellow);
        text('$a Н', 233, 57, color: yellow);
      case 'units':
      case 'compare':
        text(a, 165, 50, color: blue, font: 40);
        line(const Offset(50, 100), const Offset(280, 100), mint, 2);
        text(b, 165, 149, color: yellow, font: 40);
      case 'word':
        final n = a.indexOf(b);
        final w = min(35.0, 282 / a.length);
        for (int i = 0; i < a.length; i++) {
          final x = 165 + (i - (a.length - 1) / 2) * w;
          final match = i >= n && i < n + b.length;
          text(
            a[i],
            x,
            96,
            font: w * 1.3,
            color: match ? yellow : white,
            width: w,
          );
          if (match)
            line(Offset(x - w / 2, 126), Offset(x + w / 2, 126), yellow);
        }
      case 'scale':
        box(165, 96, 270, 45, yellow);
        for (int i = 0; i <= 20; i++) {
          final x = 39.0 + i * 12.6;
          line(
            Offset(x, 75),
            Offset(x, i % 5 == 0 ? 102 : 89),
            const Color(0xff153654),
            2,
          );
        }
        text(a, 165, 37, width: 286);
        text('$b = ${data[3]}', 165, 157, color: mint);
      case 'contour':
        final count = int.parse(data[3]);
        for (int i = 0; i <= count; i++) {
          c.drawOval(
            Rect.fromCenter(
              center: const Offset(165, 101),
              width: 294 - 134 * i / count,
              height: 173 - 101 * i / count,
            ),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..color = (i == count ? yellow : blue),
          );
        }
        text('$a м', 165, 37, width: 120, font: 20);
        text(b, 165, 101, color: yellow, width: 141);
      case 'freq':
        for (final (i, val) in data.skip(1).indexed) {
          final center = Offset(
            data.length == 2
                ? 165
                : i == 0
                ? 85
                : 245,
            99,
          );
          final oval = Rect.fromCircle(center: center, radius: 56);
          final paint = Paint()
            ..strokeWidth = 13
            ..style = PaintingStyle.stroke
            ..color = const Color(0xff2f577b);
          c.drawOval(oval, paint);
          c.drawArc(
            oval,
            -pi / 2,
            double.parse(val) * pi / 50,
            false,
            paint..color = (i == 0 ? blue : yellow),
          );
          text('$val%', center.dx, 99, font: 27);
        }
    }
  }

  @override
  bool shouldRepaint(_QuestionDiagram old) => !listEquals(data, old.data);
}
