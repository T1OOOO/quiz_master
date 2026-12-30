import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

part 'frame_index.dart';

class AlbumFrame extends StatelessWidget {
  const AlbumFrame(
    this.picture, {
    super.key,
    this.tile,
    this.focus = Alignment.center,
    this.zoom = 1,
  });
  final int picture;
  final int? tile;
  final Alignment focus;
  final double zoom;

  static Future<List<MemoryImage>>? _images;
  // Once loaded, frames are available synchronously, without a spinner.
  static List<MemoryImage>? _ready;
  static Future<MemoryImage> source(int i) async =>
      (_ready ?? await (_images ??= _read()))[i];
  static Future<List<MemoryImage>> _read() async {
    final data = await rootBundle.load('assets/quizipedia/frame.bin');
    return _ready = [
      for (final (start, count) in _spans)
        MemoryImage(
          Uint8List.view(data.buffer, data.offsetInBytes + start, count),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cell = tile;
    final a = cell == null
        ? focus
        : Alignment((cell % 4) * 2 / 3 - 1, (cell ~/ 4) * .5 - 1);
    return FutureBuilder(
      future: _images ??= _read(),
      initialData: _ready,
      builder: (context, snap) {
        if (snap.hasError) {
          _images = null;
          return const Center(child: Icon(Icons.broken_image_outlined));
        }
        if (!snap.hasData)
          return const Center(child: CircularProgressIndicator());
        final image = Image(
          image: snap.requireData[picture],
          fit: cell == null ? BoxFit.cover : BoxFit.fill,
          alignment: a,
        );
        if (cell == null) {
          return ClipRect(
            child: Transform.scale(scale: zoom, alignment: a, child: image),
          );
        }
        return ClipRect(
          child: Transform.scale(
            scale: 1.035,
            child: FractionallySizedBox(
              widthFactor: 4,
              heightFactor: 5,
              alignment: a,
              child: image,
            ),
          ),
        );
      },
    );
  }
}
