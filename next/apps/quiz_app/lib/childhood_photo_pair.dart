import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ui_text.dart';

class ChildhoodPhotoPairPage extends StatelessWidget {
  const ChildhoodPhotoPairPage({super.key, required this.entry});

  final Map<String, dynamic> entry;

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
            constraints: const BoxConstraints(maxWidth: 760),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 22),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth;
                  final stack =
                      width < 330 ||
                      MediaQuery.textScalerOf(context).scale(16) > 24;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (final (key, title) in [
                        ('child', ru ? 'В детстве' : 'Childhood'.tr),
                        ('adult', ru ? 'Во взрослом возрасте' : 'Adulthood'.tr),
                      ])
                        SizedBox(
                          width: stack ? width : (width - 12) / 2,
                          child: ChildhoodPortrait(
                            name: name,
                            title: title,
                            photo: (entry[key] as Map).cast<String, String>(),
                            ru: ru,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ChildhoodPortrait extends StatelessWidget {
  const ChildhoodPortrait({
    super.key,
    required this.name,
    required this.title,
    required this.photo,
    required this.ru,
  });

  final String name;
  final String title;
  final Map<String, String> photo;
  final bool ru;

  @override
  Widget build(BuildContext context) {
    final lang = ru ? 'ru' : 'en';
    final date = photo['date_$lang'];
    final label = date == null || date.isEmpty ? title : '$title · $date';
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
          AspectRatio(
            aspectRatio: 4 / 5,
            child: Image.asset(
              photo['asset']!,
              fit: BoxFit.contain,
              semanticLabel: '$name · $label',
              errorBuilder: (_, _, _) =>
                  const Center(child: Icon(Icons.broken_image_outlined)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _link(photo['credit']!, photo['source']!),
                _link(photo['license']!, photo['license_url']!),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _link(String label, String url) {
    final destination = Uri.parse(url);
    return TextButton(
      onPressed: destination.scheme == 'https'
          ? () => launchUrl(destination, mode: LaunchMode.externalApplication)
          : null,
      child: Text(label),
    );
  }
}
