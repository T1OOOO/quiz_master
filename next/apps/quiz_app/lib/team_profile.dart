import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ui_text.dart';

final _profiles = rootBundle
    .loadString('assets/quizipedia/team_profiles.json')
    .then((text) => jsonDecode(text) as Map<String, dynamic>);

class TeamProfile extends StatelessWidget {
  const TeamProfile(this.id, {super.key});
  final String id;
  @override
  Widget build(BuildContext context) {
    final russian = Localizations.localeOf(context).languageCode == 'ru';
    return FutureBuilder(
      future: _profiles,
      builder: (context, snapshot) {
        final row = snapshot.data?[id] as Map<String, dynamic>?;
        if (row == null) return const SizedBox.shrink();
        String text(String field) => row[russian ? field : '${field}_en'];
        final theme = Theme.of(context);
        final code = row['flag'];
        final flag = code == 'eng' || code == 'sct'
            ? 'team-$code'
            : 'flag-$code';
        Widget detail(IconData icon, String label, String body) => Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(label, style: theme.textTheme.titleMedium),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                body,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.42),
              ),
            ],
          ),
        );
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/quizipedia/$flag.png',
                    width: 38,
                    height: 26,
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      text('title'),
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
              detail(Icons.pets_rounded, text('label'), text('symbol')),
              detail(
                Icons.emoji_events_outlined,
                localText(
                  context,
                  'В истории команды',
                  "From the team's history",
                ),
                text('highlight'),
              ),
              TextButton.icon(
                onPressed: () => launchUrl(Uri.parse(row['source'])),
                icon: const Icon(Icons.open_in_new, size: 16),
                label: Text(
                  localText(
                    context,
                    'Подробнее о команде',
                    'More about the team',
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
