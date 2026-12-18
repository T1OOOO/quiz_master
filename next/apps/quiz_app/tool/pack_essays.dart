import 'dart:convert';
import 'dart:io';

import '../lib/essay_pack.dart';

void main() {
  final packs = <String, Map<String, dynamic>>{};
  final files = Directory('assets/study/essays/source').listSync()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in files.whereType<File>()) {
    if (!file.path.endsWith('.json')) continue;
    final key = file.uri.pathSegments.last.replaceFirst(RegExp(r'\.json$'), '');
    (packs[essayPackPath(key)] ??= {})[key] = jsonDecode(
      file.readAsStringSync(),
    );
  }
  Directory('assets/study/essay_packs').createSync(recursive: true);
  for (final entry in packs.entries) {
    File(entry.key).writeAsStringSync(jsonEncode(entry.value));
  }
}
