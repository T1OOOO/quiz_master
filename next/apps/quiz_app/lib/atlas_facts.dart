import 'package:flutter/material.dart';

import 'ui_text.dart';

/// The short stories stored with an atlas record, in the reader's language.
List<String> atlasFacts(Map<String, dynamic> row, {required bool russian}) => [
  if (row['facts'] case final List<dynamic> facts)
    for (final fact in facts)
      if (fact is Map)
        if (fact[russian ? 'text_ru' : 'text_en'] case final String text) text,
];

/// «What is interesting» block shared by the atlas cards.
class AtlasFactList extends StatelessWidget {
  const AtlasFactList(this.facts, {super.key});
  final List<String> facts;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        Localizations.localeOf(context).languageCode == 'ru'
            ? 'Что интересно'
            : 'Interesting facts'.tr,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      for (final fact in facts)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ExcludeSemantics(child: Text('•  ')),
              Expanded(child: Text(fact)),
            ],
          ),
        ),
    ],
  );
}
