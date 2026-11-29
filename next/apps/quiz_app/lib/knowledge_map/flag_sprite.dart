import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as image;

/// MapLibre's image decoder retains indexed PNG bit depth unless normalized.
Uint8List normalizeFlagSprite(Uint8List bytes) {
  final decoded = image.decodeImage(bytes);
  if (decoded == null) throw const FormatException('Invalid flag image');
  final rgba = decoded.convert(format: image.Format.uint8, numChannels: 4);
  return image.encodePng(rgba);
}

/// A flag fits inside 12 × 8 screen pixels at the atlas's 2× sprite scale.
Uint8List smallCountryFlagSprite(Uint8List bytes) {
  final source = image.decodeImage(bytes);
  if (source == null) throw const FormatException('Invalid flag image');
  final scale = math.min(24 / source.width, 16 / source.height);
  final flag = image.copyResize(
    source.convert(format: image.Format.uint8, numChannels: 4),
    width: math.max(1, (source.width * scale).round()),
    height: math.max(1, (source.height * scale).round()),
    interpolation: image.Interpolation.average,
  );
  final frame = image.Image(
    width: flag.width + 2,
    height: flag.height + 2,
    numChannels: 4,
  );
  image.fill(frame, color: image.ColorRgba8(255, 251, 239, 255));
  image.compositeImage(frame, flag, dstX: 1, dstY: 1);
  return image.encodePng(frame);
}
