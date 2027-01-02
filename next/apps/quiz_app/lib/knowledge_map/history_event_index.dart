import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../quiz_theme.dart';
import '../ui_text.dart';
import 'history_event_symbol.dart';
import 'history_timeline.dart';

class HistoryEventIndex extends StatefulWidget {
  const HistoryEventIndex({
    super.key,
    required this.rows,
    required this.period,
    required this.region,
    required this.russian,
    required this.countriesOf,
    required this.onRead,
    required this.onClose,
    required this.detail,
    required this.onMap,
    required this.year,
    required this.nearby,
  });
  final List<Map> rows;
  final String period, region;
  final bool russian, nearby;
  final int year;
  final Map? detail;
  final String Function(Map) countriesOf;
  final ValueChanged<Map?> onRead;
  final VoidCallback onClose;
  final void Function(Map, bool) onMap;
  @override
  State<HistoryEventIndex> createState() => _HistoryEventIndexState();
}

class _HistoryEventIndexState extends State<HistoryEventIndex> {
  String query = '';
  bool searching = false;
  final searchText = TextEditingController();
  final searchFocus = FocusNode();

  @override
  void dispose() {
    searchText.dispose();
    searchFocus.dispose();
    super.dispose();
  }

  String t(String ru, String en) => widget.russian ? ru : en.tr;
  String get lang => widget.russian ? 'ru' : 'en';
  String kind(Map r) {
    final style = HistoryEventStyle.forKind(r['kind']);
    return widget.russian ? style.ru : style.en.tr;
  }

  String place(Map r) => r['place_$lang'] ?? widget.countriesOf(r);
  @override
  Widget build(BuildContext context) {
    final entry = widget.detail;
    const paper = Color(0xff182840);
    const ink = Color(0xfff3f8ff);
    const rule = Color(0xff395574);
    final title = widget.nearby
        ? t('События рядом', 'Nearby events')
        : t('События', 'Events');
    final found = widget.rows
        .where(
          (r) =>
              query.isEmpty ||
              [
                r['title_$lang'],
                place(r),
                widget.countriesOf(r),
                kind(r),
                historyEventDate(r),
              ].join(' ').toLowerCase().contains(query),
        )
        .toList();
    final sequence = found.contains(entry) ? found : widget.rows;
    final visible = entry == null || found.contains(entry)
        ? found
        : [entry, ...found];
    final index = entry == null ? -1 : sequence.indexOf(entry);
    final position = index < 0
        ? widget.region
        : t(
            '${index + 1} из ${sequence.length}',
            '${index + 1} of ${sequence.length}',
          );
    final header = Material(
      color: paper,
      textStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ink),
      child: IconTheme(
        data: const IconThemeData(color: ink),
        child: Row(
          children: [
            if (entry != null)
              IconButton(
                color: ink,
                tooltip: t('К списку событий', 'Back to events'),
                onPressed: () => widget.onRead(null),
                icon: const BackGlyph(),
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$title · ${widget.period}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      position,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xffbed1e9),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            if (widget.rows.isNotEmpty)
              IconButton(
                color: ink,
                tooltip: t('Поиск событий', 'Search events'),
                onPressed: () => setState(() {
                  searching = !searching;
                  query = '';
                  searchText.clear();
                  if (searching) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && searching) {
                        searchFocus.requestFocus();
                      }
                    });
                  }
                }),
                icon: Icon(searching ? Icons.search_off : Icons.search),
              ),
            IconButton(
              tooltip: t('Закрыть', 'Close'),
              color: ink,
              onPressed: widget.onClose,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
    ListView eventList(Widget? details) => ListView(
      key: PageStorageKey((
        'events',
        widget.period,
        widget.region,
        widget.nearby,
      )),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      children: [
        if (searching)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: TextField(
              controller: searchText,
              focusNode: searchFocus,
              decoration: InputDecoration(
                hintText: t(
                  'Событие, страна или тема',
                  'Event, country or topic',
                ),
              ),
              onChanged: (v) => setState(() => query = v.trim().toLowerCase()),
            ),
          ),

        if (found.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(
              query.isEmpty
                  ? t(
                      'За этот период событий нет. Выберите другие годы или страну.',
                      'No events in this period. Choose other years or a country.',
                    )
                  : t('По этому запросу событий нет.', 'No matching events.'),
            ),
          ),
        for (var i = 0; i < visible.length; i++) ...[
          if (i == 0 || visible[i - 1]['start'] != visible[i]['start'])
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                '${visible[i]["start"]}',
                style: TextStyle(
                  color: ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: HistoryEventSeal(visible[i]['kind'], size: 28),
            title: Text(
              visible[i]['title_$lang'],
              style: TextStyle(
                color: ink,
                fontSize: 17,
                fontFamily: 'serif',
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              [
                if (visible[i]['start'] != visible[i]['end'])
                  historyEventDate(visible[i]),
                kind(visible[i]),
                if (place(visible[i]).isNotEmpty) place(visible[i]),
              ].join(' · '),
            ),
            trailing: Icon(
              visible[i] == entry ? Icons.expand_less : Icons.expand_more,
              size: 18,
            ),
            onTap: () {
              FocusScope.of(context).unfocus();
              widget.onRead(visible[i] == entry ? null : visible[i]);
            },
          ),
          if (visible[i] == entry && details != null) details,
          Divider(height: 1, color: rule),
        ],
      ],
    );
    Widget detailActions(Map event) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          if (sequence.length > 1)
            IconButton(
              tooltip: t('Предыдущее событие', 'Previous event'),
              onPressed: index > 0
                  ? () => widget.onRead(sequence[index - 1])
                  : null,
              icon: const Icon(Icons.chevron_left),
            ),
          Expanded(
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              icon: const Icon(Icons.place_outlined, size: 18),
              onPressed: () => widget.onMap(event, false),
              label: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(t('На карте', 'Show on map')),
              ),
            ),
          ),
          if (sequence.length > 1)
            IconButton(
              tooltip: t('Следующее событие', 'Next event'),
              onPressed: index >= 0 && index < sequence.length - 1
                  ? () => widget.onRead(sequence[index + 1])
                  : null,
              icon: const Icon(Icons.chevron_right),
            ),
        ],
      ),
    );

    final eventPlace = entry == null ? '' : place(entry);
    final countries = entry == null ? '' : widget.countriesOf(entry);
    final location = [
      if (eventPlace.isNotEmpty) eventPlace,
      if (countries.isNotEmpty && countries != eventPlace) countries,
      if (entry != null && entry['location'] == null)
        t('Регион события', 'Event region'),
    ].join(' · ');
    return Theme(
      data: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xff87caff),
          secondaryContainer: Color(0xff29547e),
          onSecondaryContainer: ink,
          surface: paper,
          onSurface: ink,
        ),
      ),
      child: Material(
        color: paper,
        child: LayoutBuilder(
          builder: (context, box) {
            final pinnedActions = entry != null && box.maxHeight >= 170;
            return Column(
              children: [
                header,
                Expanded(
                  child: eventList(
                    entry == null
                        ? null
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(3, 2, 3, 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  entry['summary_$lang'],
                                  style: TextStyle(
                                    color: ink,
                                    fontSize: 16,
                                    height: 1.45,
                                  ),
                                ),
                                if (entry['details_$lang']
                                    case final String details)
                                  for (final paragraph in details.split('\n\n'))
                                    Padding(
                                      padding: const EdgeInsets.only(top: 9),
                                      child: Text(
                                        paragraph,
                                        style: const TextStyle(
                                          color: ink,
                                          fontSize: 15,
                                          height: 1.45,
                                        ),
                                      ),
                                    ),
                                if (location.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.place_outlined,
                                          size: 18,
                                          color: ink,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(child: Text(location)),
                                      ],
                                    ),
                                  ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    TextButton.icon(
                                      icon: const Icon(
                                        Icons.open_in_new,
                                        size: 16,
                                      ),
                                      onPressed: () => launchUrl(
                                        Uri.parse(entry['source_url']),
                                        mode: LaunchMode.externalApplication,
                                      ),
                                      label: Text(t('Источник', 'Source')),
                                    ),
                                    if (entry['detail_source_url']
                                        case final String source
                                        when source != entry['source_url'])
                                      TextButton(
                                        onPressed: () => launchUrl(
                                          Uri.parse(source),
                                          mode: LaunchMode.externalApplication,
                                        ),
                                        child: Text(
                                          t('Подробнее', 'Further reading'),
                                        ),
                                      ),
                                    if (widget.year < entry['start'] ||
                                        widget.year > entry['end'])
                                      TextButton(
                                        onPressed: () =>
                                            widget.onMap(entry, true),
                                        child: Text(
                                          t(
                                            'Перейти к ${entry["start"]} году',
                                            'Go to ${entry["start"]}',
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (!pinnedActions) detailActions(entry),
                              ],
                            ),
                          ),
                  ),
                ),
                if (pinnedActions) ...[
                  Divider(height: 1, color: rule),
                  detailActions(entry),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
