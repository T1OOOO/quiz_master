import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// web/vr.js runs outside Flutter: check the data it relies on.
void main() {
  final script = File('web/vr.js').readAsStringSync();
  final codes = RegExp(r"const CODES = \(([^;]+)\)\.split")
      .firstMatch(script)![1]!
      .replaceAll(RegExp(r"['+\n]"), '')
      .trim()
      .split(RegExp(' +'));

  test('every VR quiz country has its own flag picture', () {
    expect(codes.length, greaterThan(150));
    expect(codes.toSet().length, codes.length);
    final pictures = {
      for (final code in codes)
        code: String.fromCharCodes(
          File('assets/quizipedia/flag-$code.png').readAsBytesSync(),
        ),
    };
    expect(pictures.values.toSet().length, codes.length);
  });

  test('pictures of the VR scene are in the app', () {
    for (final file in [
      'assets/knowledge_map_relief.webp',
      'assets/fonts/Nunito-wght.ttf',
      for (final cat in ['holiday', 'psychology', 'preparation', 'geography'])
        'assets/categories/cat-atlas/$cat.webp',
    ]) {
      expect(File(file).existsSync(), isTrue, reason: file);
      if (!file.contains('cat-atlas'))
        expect(script + File('web/vr.html').readAsStringSync(), contains(file));
    }
  });
}
