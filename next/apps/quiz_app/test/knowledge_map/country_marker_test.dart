import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:quiz_app/knowledge_map/country_marker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('dense regions keep readable cartographic names', () {
    expect(mapCountryName('KP', 'КНДР', russian: true), 'Северная Корея');
    expect(
      mapCountryName('CF', 'ЦАР', russian: true),
      'Центральноафриканская Республика',
    );
    expect(mapCountryName('AE', 'ОАЭ', russian: true), 'Арабские Эмираты');
  });

  test(
    'dense label keeps the full flag size and draws a country name',
    () async {
      final flag = image.Image(width: 12, height: 8, numChannels: 4);
      image.fill(flag, color: image.ColorRgba8(255, 0, 0, 255));
      final flagBytes = Uint8List.fromList(image.encodePng(flag));
      Future<image.Image> render(bool dense) async => image.decodePng(
        await renderCountryMarker(
          name: 'Швейцария',
          flagBytes: flagBytes,
          compact: true,
          denseCountryLabel: dense,
          pixelScale: 2,
        ),
      )!;
      final regular = await render(false);
      final dense = await render(true);
      int coloredPixels(image.Image sprite) => sprite
          .where((p) => p.r > 220 && p.g < 30 && p.b < 30 && p.a > 200)
          .length;
      expect(dense.width, lessThan(regular.width));
      expect(coloredPixels(dense), coloredPixels(regular));
      expect(
        dense.where((p) => p.y >= 40 && p.a > 200 && p.r < 90),
        isNotEmpty,
      );
    },
  );

  test('country labels leave the map visible around the flag', () async {
    final flag = image.Image(width: 12, height: 8, numChannels: 4);
    image.fill(flag, color: image.ColorRgba8(255, 0, 0, 255));
    final marker = image.decodePng(
      await renderCountryMarker(
        name: 'France',
        compact: true,
        flagBytes: Uint8List.fromList(image.encodePng(flag)),
      ),
    )!;
    expect(marker.getPixel(3, 7).a, 0);
    expect(marker.getPixel(marker.width ~/ 2, 7).a, 255);
    expect(
      mapCountryName('RU', 'Российская Федерация', russian: true),
      'Россия',
    );
    expect(mapCountryName('RU', 'Russia', russian: false), 'Russia');
  });

  test('selected country uses a muted frame and a dark name', () async {
    final flag = image.Image(width: 12, height: 8, numChannels: 4);
    image.fill(flag, color: image.ColorRgba8(255, 0, 0, 255));
    final bytes = Uint8List.fromList(image.encodePng(flag));
    Future<image.Image> render(bool selected) async => image.decodePng(
      await renderCountryMarker(
        name: 'France',
        compact: true,
        denseCountryLabel: true,
        flagBytes: bytes,
        selected: selected,
        pixelScale: 2,
      ),
    )!;
    final regular = await render(false);
    final selected = await render(true);
    expect((selected.width, selected.height), (regular.width, regular.height));
    expect(
      selected.any((p) => p.y < 40 && p.r == 97 && p.g == 113 && p.b == 100),
      isTrue,
    );
    expect(
      selected.any((p) => p.y >= 40 && p.r == 48 && p.g == 60 && p.b == 52),
      isTrue,
    );
  });

  test(
    'compact country card retains its flag and reduces its footprint',
    () async {
      final flag = image.Image(width: 12, height: 8, numChannels: 4);
      image.fill(flag, color: image.ColorRgba8(255, 0, 0, 255));
      final flagBytes = Uint8List.fromList(image.encodePng(flag));
      final regular = image.decodePng(
        await renderCountryMarker(name: 'Франция', flagBytes: flagBytes),
      )!;
      final compact = image.decodePng(
        await renderCountryMarker(
          name: 'Франция',
          flagBytes: flagBytes,
          compact: true,
        ),
      )!;
      expect(compact.width, lessThan(regular.width));
      expect(compact.height, lessThan(regular.height));
      expect(compact.width, lessThanOrEqualTo(126));
      expect(
        compact.any((p) => p.r > 220 && p.g < 30 && p.b < 30 && p.a > 200),
        isTrue,
      );
    },
  );

  test('long compact country names wrap inside a narrow label', () async {
    final result = image.decodePng(
      await renderCountryMarker(
        name: 'Соединённое Королевство Великобритании',
        compact: true,
      ),
    )!;
    expect(result.width, lessThanOrEqualTo(126));
    expect(result.height, greaterThan(30));
  });

  test('capital labels are compact and have transparent backgrounds', () async {
    final plain = image.decodePng(await renderCountryMarker(name: 'Vienna'))!;
    final capital = image.decodePng(
      await renderCountryMarker(name: 'Vienna', capital: true),
    )!;
    expect(capital.width, lessThan(plain.width));
    expect(capital.height, lessThan(plain.height));
    expect(capital.getPixel(0, 0).a, lessThan(5));
    expect(capital.where((p) => p.a > 0).length, greaterThan(10));
  });

  for (final landmark in [false, true]) {
    test(
      'capital and landmark labels do not render flags: landmark=$landmark',
      () async {
        final flag = image.Image(width: 12, height: 8, numChannels: 4);
        image.fill(flag, color: image.ColorRgba8(255, 0, 0, 255));
        final without = await renderCountryMarker(
          name: 'Vienna',
          capital: !landmark,
          landmark: landmark,
        );
        final withFlag = await renderCountryMarker(
          name: 'Vienna',
          capital: !landmark,
          landmark: landmark,
          flagBytes: Uint8List.fromList(image.encodePng(flag)),
        );
        expect(withFlag, orderedEquals(without));
      },
    );
  }

  test('capital marker renders a visible star without font glyphs', () async {
    final star = image.decodePng(await renderCapitalMarker())!;
    expect(star.width, 24);
    expect(star.height, 24);
    expect(
      star.where((p) => p.r > 140 && p.g < 100 && p.a > 0).length,
      greaterThan(30),
    );
  });

  test('landmark pin renders without relying on a font glyph', () async {
    final plain = image.decodePng(await renderCountryMarker(name: 'Памятник'))!;
    final pinned = image.decodePng(
      await renderCountryMarker(name: 'Памятник', landmark: true),
    )!;
    expect(pinned.width, greaterThan(plain.width));
    expect(
      pinned
          .where(
            (p) => p.r < 60 && p.g > 90 && p.g < 150 && p.b > 90 && p.b < 160,
          )
          .length,
      greaterThan(15),
    );
  });

  test('long country names wrap without truncation', () async {
    final full = image.decodePng(
      await renderCountryMarker(
        name: 'Соединённое Королевство Великобритании и Северной Ирландии',
      ),
    )!;
    final truncated = image.decodePng(
      await renderCountryMarker(
        name: 'Соединённое Королевство Великобритании и Северной Ирландии',
        maxLines: 2,
      ),
    )!;
    expect(full.height, greaterThan(truncated.height));
  });

  test('country names render as an RGBA PNG, including Cyrillic', () async {
    final bytes = await renderCountryMarker(name: 'Франция');
    final decoded = image.decodePng(bytes)!;
    expect(decoded.numChannels, 4);
    expect(decoded.format, image.Format.uint8);
    expect(decoded.width, greaterThan(30));
    expect(decoded.height, greaterThanOrEqualTo(24));
  });

  test(
    'flag retains its colors and adds room beside the country name',
    () async {
      final flag = image.Image(width: 12, height: 8, numChannels: 4);
      image.fill(flag, color: image.ColorRgba8(255, 0, 0, 255));
      final plain = image.decodePng(await renderCountryMarker(name: 'France'))!;
      final withFlag = image.decodePng(
        await renderCountryMarker(
          name: 'France',
          flagBytes: Uint8List.fromList(image.encodePng(flag)),
        ),
      )!;
      expect(withFlag.height, greaterThan(plain.height + 10));
      expect(
        withFlag.any((pixel) => pixel.r > 220 && pixel.g < 30 && pixel.b < 30),
        isTrue,
      );
    },
  );

  test(
    'long country names stay bounded and invalid flags fail explicitly',
    () async {
      final decoded = image.decodePng(
        await renderCountryMarker(
          name: 'Длинное название страны ' * 12,
          maxLines: 2,
        ),
      )!;
      expect(decoded.width, lessThanOrEqualTo(240));
      expect(decoded.height, lessThanOrEqualTo(64));
      await expectLater(
        renderCountryMarker(
          name: 'France',
          flagBytes: Uint8List.fromList([1, 2, 3]),
        ),
        throwsA(isA<Exception>()),
      );
    },
  );
}
