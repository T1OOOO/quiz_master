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

  // The contents tree lives in the viewer page, so its rules are checked by
  // the page's own test: section selection yields all member meshes, the
  // intestine is sectioned, and every row has a description.
  test('contents tree groups, sections and descriptions hold', () {
    final ProcessResult result;
    try {
      result = Process.runSync('node', [
        'tree.test.mjs',
      ], workingDirectory: '$root/tool/anatomy_web');
    } on ProcessException {
      markTestSkipped('node is not installed');
      return;
    }
    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(
      result.stdout,
      contains(
        'structures 1694 specific + 6 general, '
        'sections 707 specific + 21 general',
      ),
    );
  });

  test('contents stay expanded and the shipped bundle has the tree', () {
    final source = File('$root/tool/anatomy_web/viewer.js').readAsStringSync();
    // Branches are created open, and selecting never rebuilds the list.
    expect(source, contains('branch.open = true;'));
    final select = source.substring(
      source.indexOf('  function select('),
      source.indexOf('  const titleOf'),
    );
    expect(select, contains('function selectNode(node)'));
    expect(select, isNot(contains('updateContents(')));
    expect(select, isNot(contains('updateChoices(')));
    expect(select, isNot(contains('.open = false')));

    final anatomy = '$root/web/assets/anatomy';
    final viewer = File('$anatomy/viewer.bundle.js').readAsStringSync();
    // Rebuilt from the sources above (`npm run bundle`), not edited by hand.
    expect(viewer, contains('contents-thumb'));
    expect(viewer, contains('Кишечник — отдел пищеварительного тракта'));
    expect(viewer, contains('Бедренная кость — самая длинная'));
    final page = File('$anatomy/index.html').readAsStringSync();
    expect(page, contains('id="structure-description"'));
    expect(page, contains('id="structure-parts"'));
    expect(
      File('$anatomy/viewer.css').readAsStringSync(),
      contains('.contents-thumb'),
    );
  });
}
