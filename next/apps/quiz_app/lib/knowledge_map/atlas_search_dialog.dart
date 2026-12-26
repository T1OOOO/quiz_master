import 'package:flutter/material.dart';

import '../ui_text.dart';

class AtlasSearchEntry {
  const AtlasSearchEntry({
    required this.kind,
    required this.id,
    required this.name,
    required this.detail,
    this.searchTerms = const [],
  });
  final String kind, id, name, detail;

  /// Localized labels stay in [name].  Alternate labels make a place findable
  /// when a person types its name from the other supported interface language.
  final List<String> searchTerms;
}

Future<AtlasSearchEntry?> showAtlasSearch(
  BuildContext context, {
  required List<AtlasSearchEntry> entries,
  required bool russian,
}) => showDialog<AtlasSearchEntry>(
  context: context,
  builder: (context) => _AtlasSearchDialog(entries: entries, russian: russian),
);

class _AtlasSearchDialog extends StatefulWidget {
  const _AtlasSearchDialog({required this.entries, required this.russian});
  final List<AtlasSearchEntry> entries;
  final bool russian;
  @override
  State<_AtlasSearchDialog> createState() => _AtlasSearchDialogState();
}

class _AtlasSearchDialogState extends State<_AtlasSearchDialog> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    String normalize(String value) =>
        value.trim().toLowerCase().replaceAll('ё', 'е');
    final needle = normalize(query);
    int rank(AtlasSearchEntry entry) {
      final name = normalize(entry.name);
      if (name == needle) return 0;
      if (name.startsWith(needle)) return 1;
      if (entry.searchTerms.any((term) => normalize(term) == needle)) return 1;
      if (entry.searchTerms.any((term) => normalize(term).startsWith(needle))) {
        return 2;
      }
      if (name.contains(needle)) return 2;
      return 3;
    }

    final results = needle.isEmpty
        ? <AtlasSearchEntry>[]
        : (widget.entries
              .where(
                (entry) =>
                    normalize(entry.name).contains(needle) ||
                    normalize(entry.detail).contains(needle) ||
                    entry.searchTerms.any(
                      (term) => normalize(term).contains(needle),
                    ),
              )
              .toList()
            ..sort((a, b) {
              final order = rank(a).compareTo(rank(b));
              return order != 0
                  ? order
                  : normalize(a.name).compareTo(normalize(b.name));
            }));
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480, maxHeight: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20),
                    child: Text(
                      widget.russian ? 'Поиск на карте' : 'Search the map'.tr,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: widget.russian ? 'Закрыть' : 'Close'.tr,
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                autofocus: true,
                onChanged: (value) => setState(() => query = value),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: widget.russian
                      ? 'Страна, столица, место или водоём'
                      : 'Country, capital, place or waterway'.tr,
                ),
              ),
            ),
            Flexible(
              child: results.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        needle.isEmpty
                            ? (widget.russian
                                  ? 'Начните вводить название'
                                  : 'Start typing a name'.tr)
                            : (widget.russian
                                  ? 'Ничего не найдено'
                                  : 'No results found'.tr),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: results.length > 80 ? 80 : results.length,
                      itemBuilder: (context, index) {
                        final entry = results[index];
                        final (icon, color) = switch (entry.kind) {
                          'country' => (Icons.public, colors.primary),
                          'lake' || 'river' => (Icons.water, colors.primary),
                          'capital' => (Icons.location_city, colors.tertiary),
                          _ => (Icons.place_outlined, colors.secondary),
                        };
                        return ListTile(
                          leading: Icon(icon, color: color),
                          title: Text(entry.name),
                          subtitle: Text(entry.detail),
                          onTap: () => Navigator.pop(context, entry),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
