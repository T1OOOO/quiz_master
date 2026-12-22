import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'essay_pack.dart';
import 'ui_text.dart';

class TopicEssay extends StatelessWidget {
  const TopicEssay(this.topic, {super.key, this.fallback, this.page = false});
  final String topic;
  final Widget? fallback;
  final bool page;

  static Future<Map<String, dynamic>> _parse(String data) async =>
      jsonDecode(data) as Map<String, dynamic>;

  @override
  Widget build(BuildContext context) {
    if (Localizations.localeOf(context).languageCode != 'ru')
      return fallback ?? const SizedBox.shrink();
    final key = topic.replaceFirst('/', '-');
    final path = essayPackPath(key);
    final reader = FutureBuilder<Map<String, dynamic>>(
      key: ValueKey(topic),
      future: DefaultAssetBundle.of(context).loadStructuredData(path, _parse),
      builder: (context, snapshot) {
        if (snapshot.hasError)
          return fallback ??
              Center(
                child: Text(
                  localText(
                    context,
                    'Не удалось загрузить статью. Откройте тему ещё раз.',
                    'The article could not load. Open the topic again.',
                  ),
                ),
              );
        if (!snapshot.hasData) return const LinearProgressIndicator();
        final d = snapshot.requireData[key] as Map<String, dynamic>?;
        if (d == null) return fallback ?? const SizedBox.shrink();
        final theme = Theme.of(context);
        final paragraphs = (d['body'] as String).split('\n\n');
        final sources = <String>{
          d['source'] as String,
          ...?(d['sources'] as List?)?.cast<String>(),
        };
        Widget link(String label, String url) => TextButton.icon(
          onPressed: () =>
              launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
          icon: const Icon(Icons.open_in_new, size: 15),
          label: Text(label),
        );
        List<Widget> figure(Map<String, dynamic> d) {
          final image = d['image'] as String;
          return [
            const SizedBox(height: 16),
            Semantics(
              button: true,
              label: d['caption'],
              hint: localText(
                context,
                'Увеличить иллюстрацию',
                'Enlarge illustration',
              ),
              child: InkWell(
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (ctx) => Dialog.fullscreen(
                    backgroundColor: Colors.black,
                    child: SafeArea(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          InteractiveViewer(
                            maxScale: 6,
                            child: Image.asset(
                              image,
                              fit: BoxFit.contain,
                              semanticLabel: d['caption'],
                            ),
                          ),
                          Align(
                            alignment: Alignment.topRight,
                            child: CloseButton(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: ColoredBox(
                    color: theme.colorScheme.surfaceContainerLow,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight:
                                  MediaQuery.sizeOf(context).height
                                      .clamp(420, 820) *
                                  .43,
                            ),
                            child: Image.asset(
                              image,
                              fit: BoxFit.contain,
                              excludeFromSemantics: true,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.all(8),
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: Colors.black54,
                            child: Icon(
                              Icons.zoom_in,
                              color: Colors.white,
                              size: 19,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                d['caption'],
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
            ),
            if (d['credit'] != null)
              Text(d['credit'], style: theme.textTheme.bodySmall),

            if (d['photo'] != null || d['licenseUrl'] != null)
              Wrap(
                children: [
                  if (d['photo'] != null)
                    link(
                      localText(context, 'Иллюстрация', 'Illustration'),
                      d['photo'],
                    ),
                  if (d['licenseUrl'] != null)
                    link(
                      localText(context, 'Лицензия', 'Licence'),
                      d['licenseUrl'],
                    ),
                ],
              ),
          ];
        }

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 710),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: page ? 18 : 4,
                vertical: 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      d['title'],
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.18,
                      ),
                    ),
                  ),
                  for (final (i, text) in paragraphs.indexed) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: SelectableText(
                        text,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          height: 1.55,
                          fontSize: 17,
                        ),
                      ),
                    ),
                    if (i == 0) ...figure(d),
                    if (i == paragraphs.length ~/ 2 && d['extraImage'] != null)
                      ...figure({
                        'image': d['extraImage'],
                        'caption': d['extraCaption'],
                        'credit': d['extraCredit'],
                        'photo': d['extraPhoto'],
                        'licenseUrl': d['extraLicenseUrl'],
                      }),
                  ],
                  const Divider(height: 26),
                  Text(
                    localText(context, 'Источники', 'Sources'),
                    style: theme.textTheme.titleMedium,
                  ),
                  for (final url in sources)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: link(
                        Uri.parse(url).host.replaceFirst('www.', ''),
                        url,
                      ),
                    ),
                  if (!page) const Divider(height: 28),
                ],
              ),
            ),
          ),
        );
      },
    );
    return page
        ? SingleChildScrollView(
            key: PageStorageKey(topic),
            padding: const EdgeInsets.only(bottom: 36),
            child: reader,
          )
        : reader;
  }
}
