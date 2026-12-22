import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'ui_text.dart';

class PhotoStudyDirectory extends StatefulWidget {
  const PhotoStudyDirectory({
    super.key,
    required this.title,
    required this.asset,
    this.kind,
    this.practice,
    this.practiceLabel = ('Угадай по фото', 'Identify by photo'),
    this.detailBuilder,
  });

  final (String, String) title;
  final String asset;
  final String? kind;
  final WidgetBuilder? practice;
  final (String, String) practiceLabel;
  final Widget Function(Map<String, dynamic>)? detailBuilder;

  @override
  State<PhotoStudyDirectory> createState() => _PhotoStudyDirectoryState();
}

class _PhotoStudyDirectoryState extends State<PhotoStudyDirectory> {
  late Future<List<Map<String, dynamic>>> _rows;
  final _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _search = '';
  bool? _alcoholic;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rows = DefaultAssetBundle.of(context)
        .loadString('assets/quizipedia/${widget.asset}.json')
        .then((raw) {
          final rows = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
          final kind = widget.kind;
          return kind == null
              ? rows
              : rows.where((row) => row['kind'] == kind).toList();
        });
  }

  String _normalize(String value) => value.toLowerCase().replaceAll('ё', 'е');

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final lang = ru ? 'ru' : 'en';
    final practice = widget.practice;
    void openPractice(WidgetBuilder builder) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: builder));
    return Scaffold(
      appBar: AppBar(title: Text(ru ? widget.title.$1 : widget.title.$2.tr)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                if (practice != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => openPractice(practice),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          ru
                              ? widget.practiceLabel.$1
                              : widget.practiceLabel.$2.tr,
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: TextField(
                    controller: _controller,
                    onChanged: (value) =>
                        setState(() => _search = _normalize(value.trim())),
                    decoration: InputDecoration(
                      isDense: true,
                      prefixIcon: const Icon(Icons.search),
                      hintText: ru
                          ? 'Поиск по подборке'
                          : 'Search collection'.tr,
                      suffixIcon: _controller.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: ru ? 'Очистить' : 'Clear'.tr,
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _controller.clear();
                                setState(() => _search = '');
                              },
                            ),
                    ),
                  ),
                ),
                if (widget.kind == 'drink')
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: 6,
                        children: [
                          for (final (isAlcoholic, label) in [
                            (null, ru ? 'Все' : 'All'.tr),
                            (true, ru ? 'С алкоголем' : 'Alcoholic'.tr),
                            (false, ru ? 'Без алкоголя' : 'Alcohol-free'.tr),
                          ])
                            ChoiceChip(
                              label: Text(label),
                              selected: _alcoholic == isAlcoholic,
                              onSelected: (_) =>
                                  setState(() => _alcoholic = isAlcoholic),
                            ),
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: FutureBuilder(
                    future: _rows,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Text(
                            ru
                                ? 'Подборка недоступна'
                                : 'Collection unavailable'.tr,
                          ),
                        );
                      }
                      final rows = snapshot.data;
                      if (rows == null) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final visible = rows.where((row) {
                        final terms =
                            '${row['name_ru']} ${row['name_en']} ${row['caption_ru']} ${row['caption_en']} ${row['latin'] ?? ''}';
                        final alcoholic = row['alcoholic'] == true;
                        return (_alcoholic == null ||
                                _alcoholic == alcoholic) &&
                            _normalize(terms).contains(_search);
                      }).toList();
                      if (visible.isEmpty) {
                        return Center(
                          child: Text(
                            ru ? 'Ничего не найдено' : 'No matches'.tr,
                          ),
                        );
                      }
                      return ListView.builder(
                        itemCount: visible.length + 1,
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(8, 2, 8, 6),
                              child: Text(
                                ru
                                    ? 'Найдено: ${visible.length}'
                                    : uiText('Found: {0}', [visible.length]),
                              ),
                            );
                          }
                          final row = visible[index - 1];
                          return Card(
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(
                                  row['thumbnail_asset'] as String,
                                  width: 68,
                                  height: 56,
                                  fit: BoxFit.contain,
                                  alignment: widget.asset == 'sports_athletes'
                                      ? Alignment.topCenter
                                      : Alignment.center,
                                  excludeFromSemantics: true,
                                ),
                              ),
                              title: Text(row['name_$lang'] as String),
                              subtitle: Text(row['caption_$lang'] as String),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                final detail = widget.detailBuilder;
                                if (detail == null) {
                                  context.push('/study/${row['article_id']}');
                                } else {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => detail(row),
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
