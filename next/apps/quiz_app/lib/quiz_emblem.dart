import 'package:flutter/material.dart';

// Source rectangles are in original asset pixels. Keep full marks in the reader
// and when revealing the answer. Clip at every scale, including thumbnails.
class QuizEmblem extends StatelessWidget {
  const QuizEmblem(this.asset, {super.key});
  final String asset;
  static const prefix = 'assets/quizipedia/media-brands-';
  @override
  Widget build(BuildContext context) {
    final name = asset.substring(prefix.length).split('.').first;
    // Honda H, PD-textlogo (trademark), https://commons.wikimedia.org/wiki/File:Honda_new_h_mark.svg
    final path = name == 'honda' ? 'assets/quizipedia/h-mark.png' : asset;
    final crop = switch (name) {
      'audi' => (500, 261, 0, 0, 500, 190),
      'adidas' => (500, 345, 0, 0, 500, 222),
      'bmw' => (500, 500, 104, 104, 292, 292),
      'converse' => (500, 336, 0, 0, 500, 255),
      'gucci' => (330, 340, 0, 120, 330, 220),
      'honda' => (500, 403, 0, 0, 500, 305),
      'lexus' => (500, 110, 0, 0, 134, 110),
      'mercedes-benz' => (500, 336, 150, 0, 200, 200),
      'mini' => (500, 220, 0, 0, 500, 220),
      'pepsi' => (500, 500, 0, 0, 500, 500),
      'spotify' => (500, 121, 0, 0, 128, 121),
      'toyota' => (500, 83, 0, 0, 135, 83),
      'ubisoft' => (500, 458, 65, 0, 370, 345),
      'warner-bros' => (330, 421, 0, 0, 330, 356),
      'youtube' => (500, 112, 0, 0, 165, 112),
      _ => null,
    };
    Widget mark = Image.asset(
      path,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
    if (crop != null) {
      final (w, h, x, y, cw, ch) = crop;
      mark = SizedBox(
        width: cw.toDouble(),
        height: ch.toDouble(),
        child: ClipRect(
          child: Stack(
            children: [
              Positioned(
                left: -x.toDouble(),
                top: -y.toDouble(),
                width: w.toDouble(),
                height: h.toDouble(),
                child: mark,
              ),
              if (name == 'mini')
                const Positioned(
                  left: 170,
                  right: 170,
                  top: 80,
                  bottom: 80,
                  child: ColoredBox(color: Colors.white),
                ),
              if (name == 'pepsi')
                const Positioned(
                  left: 36,
                  right: 36,
                  top: 193,
                  bottom: 193,
                  child: ColoredBox(color: Colors.white),
                ),
            ],
          ),
        ),
      );
      if (name == 'bmw') mark = ClipOval(child: mark);
      mark = FittedBox(fit: BoxFit.contain, child: mark);
    }
    return ColoredBox(
      color: Colors.white,
      child: Padding(padding: const EdgeInsets.all(12), child: mark),
    );
  }
}
