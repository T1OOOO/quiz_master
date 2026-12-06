import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SciencePage extends StatelessWidget {
  const SciencePage({super.key});

  static const _disciplines = [
    (
      'biology',
      Icons.biotech_outlined,
      'Биология',
      'Biology',
      'Как ДНК хранит информацию',
      'How DNA stores information',
    ),
    (
      'chemistry',
      Icons.science_outlined,
      'Химия',
      'Chemistry',
      'Что определяет химический элемент',
      'What defines a chemical element',
    ),
    (
      'physics',
      Icons.speed_outlined,
      'Физика',
      'Physics',
      'Как сила меняет скорость',
      'How force changes velocity',
    ),
    (
      'astronomy',
      Icons.nights_stay_outlined,
      'Астрономия',
      'Astronomy',
      'Почему Луна меняет форму на небе',
      'Why the Moon changes shape in the sky',
    ),
    (
      'geology',
      Icons.terrain_outlined,
      'Геология',
      'Geology',
      'Как образуются горные породы',
      'How rocks form',
    ),
    (
      'ecology',
      Icons.eco_outlined,
      'Экология',
      'Ecology',
      'Как читать пищевую сеть',
      'How to read a food web',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final russian = Localizations.localeOf(context).languageCode == 'ru';
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(russian ? 'Наука' : 'Science')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                for (final (id, icon, ru, en, topicRu, topicEn) in _disciplines)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      key: Key('science-$id'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.secondaryContainer,
                        foregroundColor: theme.colorScheme.onSecondaryContainer,
                        child: Icon(icon),
                      ),
                      title: Text(russian ? ru : en),
                      subtitle: Text(russian ? topicRu : topicEn),
                      trailing: const Icon(Icons.arrow_forward_rounded),
                      onTap: () => context.push('/study/science-$id'),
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
