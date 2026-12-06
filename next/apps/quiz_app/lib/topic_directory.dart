import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

typedef TopicLink = (String, IconData, String, String, String, String);

class TopicDirectory extends StatelessWidget {
  const TopicDirectory({
    super.key,
    required this.title,
    required this.items,
    this.header,
    this.footer,
    this.mediaAssets = const {},
  });

  final (String, String) title;
  final List<TopicLink> items;
  final Widget? header, footer;
  final Map<String, String> mediaAssets;

  @override
  Widget build(BuildContext context) {
    final russian = Localizations.localeOf(context).languageCode == 'ru';
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(russian ? title.$1 : title.$2)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                ?header,
                for (final (path, icon, ru, en, detailRu, detailEn) in items)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      key: Key(path.split('/').last),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: switch (mediaAssets[path.split('/').last]) {
                        final asset? => Semantics(
                          image: true,
                          label: russian ? 'Обложка: $ru' : 'Cover: $en',
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              asset,
                              key: Key('topic-cover-${path.split('/').last}'),
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => CircleAvatar(
                                backgroundColor: colors.secondaryContainer,
                                foregroundColor: colors.onSecondaryContainer,
                                child: Icon(icon),
                              ),
                            ),
                          ),
                        ),
                        null => CircleAvatar(
                          backgroundColor: colors.secondaryContainer,
                          foregroundColor: colors.onSecondaryContainer,
                          child: Icon(icon),
                        ),
                      },
                      title: Text(russian ? ru : en),
                      subtitle: Text(russian ? detailRu : detailEn),
                      trailing: const Icon(Icons.arrow_forward_rounded),
                      onTap: () => context.push(path),
                    ),
                  ),
                ?footer,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
