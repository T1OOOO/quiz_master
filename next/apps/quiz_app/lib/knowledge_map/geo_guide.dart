import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:url_launcher/url_launcher.dart';

import 'place_article.dart';
import '../ui_text.dart';

/// The atlas index is shared across viewport updates. Photographs are separate
/// assets, loaded only for the selected feature.
class GeoGuide {
  GeoGuide(Map<String, dynamic> data)
    : regions = data['regions'] as Map,
      waters = (data['water'] as Map).cast<String, Map>(),
      ids = data['ids'] as Map;
  final Map regions;
  final Map<String, Map> waters;
  final Map ids;

  static Future<GeoGuide> load(Future<String> Function(String) read) async {
    try {
      return GeoGuide(
        jsonDecode(await read('assets/quizipedia/geo-guide.json'))
            as Map<String, dynamic>,
      );
    } catch (error) {
      debugPrint('Map guide unavailable: $error');
      return GeoGuide({'regions': {}, 'water': {}, 'ids': {}});
    }
  }

  static Map withFacts(Map row, List facts) {
    final fact = facts
        .whereType<List>()
        .where(
          (f) =>
              f.length >= 5 &&
              (f[2] == row['reference'] ||
                  f[3] == row['name_ru'] ||
                  f[4] == row['name_en']),
        )
        .firstOrNull;
    if (fact == null) return row;
    return {
      'summary_ru': fact[0],
      'summary_en': fact[1],
      'reference': fact[2],
      ...row,
    };
  }

  static List<Map> combine(List entries, List gazetteer) {
    final result = entries.cast<Map>().toList();
    String normalize(String s) => s.toLowerCase().replaceAll('ё', 'е').trim();
    final seen = {
      for (final e in result)
        for (final field in ['name_ru', 'name_en'])
          normalize(e[field] as String),
    };
    for (final r in gazetteer) {
      if (r case [
        String kind,
        String ru,
        String en,
        num x,
        num y,
        String ref,
      ]) {
        if (seen.contains(normalize(ru)) || seen.contains(normalize(en))) {
          continue;
        }
        seen.addAll([normalize(ru), normalize(en)]);
        result.add({
          'kind': kind,
          'name_ru': ru,
          'name_en': en,
          'x': x,
          'y': y,
          'reference': ref,
        });
      }
    }
    return result;
  }

  void identify(Map p) {
    final id = ids[p['id']];
    final info = waters[id];
    if (info == null || info['kind'] != p['kind']) return;
    p['water_id'] = id;
    for (final field in ['name_ru', 'name_en']) {
      if ((info[field] as String).isNotEmpty) p[field] = info[field];
    }
  }
}

class GuidePanel extends StatefulWidget {
  const GuidePanel({
    super.key,
    required this.entries,
    required this.ru,
    this.water = false,
    this.onCitySelected,
  });
  final List entries;
  final bool ru, water;

  /// Lets the atlas draw a focus marker while preserving this guide card.
  final ValueChanged<Map>? onCitySelected;
  @override
  State<GuidePanel> createState() => _GuidePanelState();
}

class _GuidePanelState extends State<GuidePanel> {
  int selected = 0;
  String t(String en, String ru) => widget.ru ? ru : en.tr;
  String name(Map row) => row[widget.ru ? 'name_ru' : 'name_en'] as String;
  Widget link(String label, String value) {
    final uri = Uri.tryParse(value);
    if (uri == null || !{'https', 'http'}.contains(uri.scheme)) {
      return Text(label);
    }
    return TextButton(
      onPressed: () => launchUrl(uri, mode: LaunchMode.externalApplication),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.entries.isEmpty) return const SizedBox.shrink();
    final rows = widget.entries.cast<Map>();
    final entry = rows[selected];
    final local =
        entry['photo'] != null &&
        ((widget.ru && entry['body'] != null) ||
            (!widget.ru && entry['body_en'] != null) ||
            entry['kind'] == 'heritage');
    if (local) return render(rows, entry, false);
    return FutureBuilder<Map?>(
      key: ValueKey((selected, widget.ru)),
      future: PlaceArticle.lookup(entry, widget.ru),
      builder: (_, snap) {
        final row = {
          ...entry,
          ...?snap.data,
          if (entry['photo'] != null) 'photo': entry['photo'],
        };
        return render(
          rows,
          row,
          snap.connectionState == ConnectionState.waiting,
        );
      },
    );
  }

  Widget render(List<Map> rows, Map row, bool waiting) {
    final text = Theme.of(context).textTheme;
    final body =
        (widget.ru
                ? row['body_ru'] ?? row['body'] ?? row['summary_ru']
                : row['body_en'] ?? row['summary_en'])
            as String?;
    final photo = row['photo'] as List?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.water) ...[
          const SizedBox(height: 10),
          Text(
            rows.every((e) => e['kind'] == 'region')
                ? t('Region', 'Регион')
                : rows.every((e) => e['kind'] == 'city')
                ? t('Cities and towns', 'Города и посёлки')
                : rows.every((e) => e['kind'] != 'city')
                ? t('Places to visit', 'Достопримечательности')
                : t('Cities and sights', 'Города и достопримечательности'),
            style: text.titleMedium,
          ),
          if (rows.length > 1)
            Wrap(
              spacing: 6,
              children: [
                for (final (i, r) in rows.indexed)
                  ChoiceChip(
                    label: Text(
                      name(r),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    avatar: Icon(
                      r['kind'] == 'city'
                          ? Icons.location_city
                          : Icons.landscape_outlined,
                      size: 17,
                    ),
                    selected: i == selected,
                    onSelected: (_) {
                      setState(() => selected = i);
                      if (r['kind'] == 'city') widget.onCitySelected?.call(r);
                    },
                    showCheckmark: false,
                  ),
              ],
            )
          else
            Text(name(row), style: text.titleSmall),
        ],
        if (waiting) const LinearProgressIndicator(minHeight: 2),
        if (photo != null) ...[
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: (photo[0] as String).startsWith('https://')
                ? Image.network(
                    photo[0] as String,
                    fit: BoxFit.fitWidth,
                    semanticLabel: name(row),
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  )
                : photo.length == 7
                ? _GuidePhoto(
                    key: ValueKey((photo[0], photo[5])),
                    photo: photo,
                    label: name(row),
                  )
                : Image.asset(
                    photo[0] as String,
                    semanticLabel: name(row),
                    fit: BoxFit.fitWidth,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
          ),
        ],
        if (body != null) ...[
          const SizedBox(height: 10),
          Text(body, style: text.bodyLarge),
        ],
        if (row['span'] case [num w, num h])
          if (w > 0 && h > 0 && w < 5000)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                t(
                  'Approximate extent on the map · $w km west to east and $h km north to south (Natural Earth).',
                  'По контуру на карте с запада на восток около $w км, с севера на юг — $h км. Данные Natural Earth.',
                ).replaceAllMapped(
                  RegExp(r'(\d)\.(\d)'),
                  (m) => widget.ru ? '${m[1]},${m[2]}' : m[0]!,
                ),
              ),
            ),
        if (row['y'] != null && (widget.water || body == null))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              "${t('Map reference', 'Ориентир на карте')} · ${(row['y'] as num).toStringAsFixed(3)}°, ${(row['x'] as num).toStringAsFixed(3)}°",
              style: text.bodySmall,
            ),
          ),
        if (photo != null || row['source'] != null || row['reference'] != null)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            childrenPadding: EdgeInsets.zero,
            title: Text(
              t('Sources and credits', 'Источники и авторы'),
              style: text.bodyMedium,
            ),
            children: [
              if (row['reference'] case final String ref)
                link(
                  ref.startsWith('https://www.geonames.org/')
                      ? 'GeoNames · CC BY 4.0'
                      : t('Place details', 'О месте'),
                  ref,
                ),
              if ((!widget.ru
                      ? row['source_en'] ?? row['source']
                      : row['source'])
                  case final String source) ...[
                link(
                  t(
                    'Wikipedia contributors · original article',
                    'Авторы Википедии · исходная статья',
                  ),
                  source,
                ),
                link(
                  'CC BY-SA 4.0',
                  'https://creativecommons.org/licenses/by-sa/4.0/',
                ),
              ],
              if (photo != null) ...[
                link("${t('Photo', 'Фото')} · ${photo[1]}", photo[3] as String),
                link(photo[2] as String, photo[4] as String),
              ],
            ],
          ),
      ],
    );
  }
}

/// Keep the Light update index small. Only load the selected photo's pack,
/// then expose the original WebP bytes to the Flutter image decoder.
class _GuidePhoto extends StatefulWidget {
  const _GuidePhoto({super.key, required this.photo, required this.label});
  final List photo;
  final String label;
  @override
  State<_GuidePhoto> createState() => _GuidePhotoState();
}

class _GuidePhotoState extends State<_GuidePhoto> {
  late final Future<Uint8List> bytes;

  @override
  void initState() {
    super.initState();
    final p = widget.photo;
    bytes = rootBundle
        .load(p[0] as String)
        .then(
          (data) => Uint8List.sublistView(
            data,
            p[5] as int,
            (p[5] as int) + (p[6] as int),
          ),
        );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: bytes,
    builder: (_, snap) => snap.hasData
        ? Image.memory(
            snap.requireData,
            semanticLabel: widget.label,
            fit: BoxFit.fitWidth,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          )
        : const SizedBox.shrink(),
  );
}
