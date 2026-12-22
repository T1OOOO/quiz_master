import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../ui_text.dart';

/// Only public gazetteer coordinates and water names are used. Never send
/// device locations, quiz answers or account cookies to article providers.
class PlaceArticle {
  static final _client = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 7),
      receiveTimeout: const Duration(seconds: 9),
    ),
  );
  static final _recent = <String, Future<Map?>>{};

  static Future<Map?> lookup(Map row, bool ru) {
    final key =
        '${row["kind"]}/${row["id"]}/${row["x"]}/${row["y"]}/${row["name_en"]}/$ru';
    if (_recent.length >= 60) _recent.remove(_recent.keys.first);
    return _recent.putIfAbsent(key, () async {
      try {
        return await _load(row, ru);
      } catch (_) {
        return null;
      }
    });
  }

  static bool matches(Map row, Map page) {
    final id = row['id'];
    if (id is String && RegExp(r'^Q[0-9]+$').hasMatch(id)) {
      return page['pageprops']?['wikibase_item'] == id;
    }
    final coords = page['coordinates'];
    if (coords is! List ||
        coords.isEmpty ||
        row['x'] == null ||
        row['y'] == null) {
      return false;
    }
    final dy = (coords.first['lat'] as num) - row['y'];
    final dx =
        ((coords.first['lon'] as num) - row['x']) *
        math.cos(row['y'] * math.pi / 180);
    // A park's listed visitor point and the geographic centre are often far apart.
    final isPark =
        row['kind'] == 'sight' &&
        (row['name_en'] ?? '').toString().toLowerCase().contains(
          'national park',
        );
    final radius = isPark
        ? 55
        : row['kind'] == 'city'
        ? 12
        : row['kind'] == 'sight'
        ? 2
        : 5;
    return dx * dx + dy * dy < radius * radius / 12321;
  }

  static Future<List> _pages(String lang, Map<String, String> params) async {
    final result = await _client.get<Map<String, dynamic>>(
      'https://$lang.wikipedia.org/w/api.php',
      queryParameters: {
        'action': 'query',
        'format': 'json',
        'formatversion': '2',
        'origin': '*',
        ...params,
      },
    );
    return result.data?['query']?['pages'] as List? ?? const [];
  }

  static String _plain(dynamic value) => value
      .toString()
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&amp;', '&')
      .replaceAll('&nbsp;', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static Future<Map?> _load(Map row, bool ru) async {
    final lang = ru ? 'ru' : 'en';
    final title = row['name_$lang'] as String?;
    if (title == null || title.isEmpty || title.contains('|')) return null;
    final kind = row['kind'];
    final titles = <String>{title};
    if (kind == 'river')
      titles.add(ru ? '$title (река)' : uiText('{0} River', [title]));
    if (kind == 'lake')
      titles.add(ru ? '$title (озеро)' : uiText('Lake {0}', [title]));
    if (kind == 'city')
      titles.add(ru ? '$title (город)' : uiText('{0} (city)', [title]));
    final pages = await _pages(lang, {
      'prop': 'pageimages|extracts|coordinates|info|pageprops',
      'inprop': 'url',
      'exintro': '1',
      'explaintext': '1',
      'exsentences': '5',
      'exlimit': '4',
      'pithumbsize': '500',
      'pilimit': '4',
      'redirects': '1',
      'titles': titles.join('|'),
    });
    for (final page in pages.whereType<Map>()) {
      if (!matches(row, page)) continue;
      final source = Uri.tryParse(page['canonicalurl'] as String? ?? '');
      if (source?.scheme != 'https' || source?.host != '$lang.wikipedia.org') {
        continue;
      }
      final text = _plain(page['extract'] ?? '').replaceAll('\u0301', '');
      final result = <String, dynamic>{
        'source': source.toString(),
        if (text.length > 50) 'body_$lang': text,
      };
      final image = Uri.tryParse(page['thumbnail']?['source'] as String? ?? '');
      if (image == null ||
          !{
            'upload.wikimedia.org',
            'thumb.wikimedia.org',
          }.contains(image.host) ||
          !image.path.startsWith('/wikipedia/commons/thumb/')) {
        return result;
      }
      final filename = page['pageimage'] as String? ?? '';
      if (!RegExp(r'\.jpe?g$', caseSensitive: false).hasMatch(filename) ||
          RegExp(
            r'flag|coat.of|монтаж|карта|map\b|locator|montage|collage|герб|коллаж|logo|емблем|signboard',
            caseSensitive: false,
          ).hasMatch(filename)) {
        return result;
      }
      try {
        final files = await _pages(lang, {
          'prop': 'imageinfo',
          'iiprop': 'extmetadata',
          'titles': 'File:$filename',
        });
        final m = files.first['imageinfo'].first['extmetadata'];
        final author = _plain(m['Artist']['value']);
        final license = _plain(m['LicenseShortName']['value']);
        if (author.isEmpty ||
            author.length > 220 ||
            !RegExp(r'^(CC BY(-SA)? |CC0|Public domain|FAL)')
                .hasMatch(license)) {
          return result;
        }
        final info = Uri.tryParse(m['LicenseUrl']?['value'] as String? ?? '');
        final link =
            info != null &&
                {
                  'creativecommons.org',
                  'artlibre.org',
                  'commons.wikimedia.org',
                }.contains(info.host)
            ? info.replace(scheme: 'https').toString()
            : '';
        result['photo'] = [
          image
              .replace(scheme: 'https', host: 'upload.wikimedia.org')
              .toString(),
          author,
          license,
          Uri.https('commons.wikimedia.org', '/wiki/File:$filename').toString(),
          link,
        ];
      } catch (_) {
        /* The article remains useful without a licensed thumbnail. */
      }
      return result;
    }
    return null;
  }
}
