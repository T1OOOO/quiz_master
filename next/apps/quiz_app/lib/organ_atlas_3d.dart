import 'package:flutter/material.dart';

import 'anatomy_model_view.dart';
import 'organ_atlas_models.dart';

export 'anatomy_model_view.dart' show supportsAnatomy3D;

class OrganAtlas3D extends StatelessWidget {
  const OrganAtlas3D({
    super.key,
    required this.atlas,
    required this.onDetails,
    required this.onDiagrams,
    required this.onPractice,
  });

  final OrganAtlas atlas;
  final ValueChanged<OrganStructure> onDetails;
  final VoidCallback onDiagrams, onPractice;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final ru = language == 'ru';
    return Scaffold(
      appBar: AppBar(
        title: Text(ru ? 'Атлас человека' : 'Human atlas'),
        actions: [
          IconButton(
            onPressed: onPractice,
            tooltip: ru ? 'Тренировка по анатомии' : 'Anatomy practice',
            icon: const Icon(Icons.quiz_outlined),
          ),
          TextButton(onPressed: onDiagrams, child: const Text('2D')),
        ],
      ),
      body: SafeArea(
        top: false,
        child: AnatomyModelView(
          key: ValueKey(language),
          language: ru ? 'ru' : 'en',
          onStructure: (id) {
            for (final organ in atlas.organs) {
              if (organ.id == id) {
                onDetails(organ);
                return;
              }
            }
          },
        ),
      ),
    );
  }
}
