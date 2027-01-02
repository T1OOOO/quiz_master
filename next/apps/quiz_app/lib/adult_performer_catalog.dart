import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'photo_study_directory.dart';
import 'ui_text.dart';

class AdultPerformerCatalog extends StatelessWidget {
  const AdultPerformerCatalog({super.key});

  @override
  Widget build(BuildContext context) => PhotoStudyDirectory(
    title: const ('Актрисы кино для взрослых', 'Adult film actresses'),
    asset: 'adult_performers',
    detailBuilder: (entry) => PhotoStudyDetail(
      entry: entry,
      sourceLabel: ('Источник биографии', 'Biography source'),
    ),
  );
}

class PhotoStudyDetail extends StatelessWidget {
  const PhotoStudyDetail({
    super.key,
    required this.entry,
    this.sourceLabel = ('Источник', 'Reference'),
  });

  final Map<String, dynamic> entry;
  final (String, String) sourceLabel;

  @override
  Widget build(BuildContext context) {
    final ru = Localizations.localeOf(context).languageCode == 'ru';
    final lang = ru ? 'ru' : 'en';
    final name = entry['name_$lang'] as String;
    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(name, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(entry['caption_$lang'] as String),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    entry['asset'] as String,
                    height: 265,
                    fit: BoxFit.contain,
                    semanticLabel: name,
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: 265,
                      child: Center(child: Icon(Icons.broken_image_outlined)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  entry['fact_$lang'] as String,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 10),
                Wrap(
                  children: [
                    _link(ru ? sourceLabel.$1 : sourceLabel.$2.tr, 'source'),
                    _link(entry['credit'] as String, 'photo_source'),
                    _link(entry['license'] as String, 'license_url'),
                  ],
                ),
                Text(ru ? 'Размер снимка изменён' : 'Photo resized'.tr),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _link(String name, String field) {
    final uri = Uri.parse(entry[field] as String);
    return TextButton(
      onPressed: uri.scheme == 'https'
          ? () => launchUrl(uri, mode: LaunchMode.externalApplication)
          : null,
      child: Text(name),
    );
  }
}
