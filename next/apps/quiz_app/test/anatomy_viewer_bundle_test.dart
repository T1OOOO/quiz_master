import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final root = Directory.current.path;

  test('web anatomy iframe points at the bundled viewer and all model layers exist', () {
    final source = File('$root/lib/anatomy_model_view_web.dart')
        .readAsStringSync();
    expect(source, contains("Uri.base.resolve('assets/anatomy/index.html')"));

    final anatomy = Directory('$root/web/assets/anatomy');
    expect(File('${anatomy.path}/index.html').existsSync(), isTrue);
    final document = File('${anatomy.path}/index.html').readAsStringSync();
    final viewer = File('${anatomy.path}/viewer.bundle.js').readAsStringSync();
    expect(document, contains('id="contents"'));
    expect(document, contains('id="contents-list"'));
    // The side contents must select and frame a mesh, rather than only
    // changing a label in the surrounding Flutter view.
    expect(viewer, contains('contents-list'));
    expect(viewer, contains('aria-current'));
    for (final sex in ['male', 'female']) {
      for (final layer in [
        'skin',
        'skeleton',
        'muscles',
        'organs',
        'arteries',
        'veins',
        'nerves',
      ]) {
        expect(
          File('${anatomy.path}/$sex-$layer.glb').existsSync(),
          isTrue,
          reason: '$sex-$layer.glb is missing',
        );
      }
    }
  });
}
