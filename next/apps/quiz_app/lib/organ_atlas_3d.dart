import 'package:flutter/material.dart';

import 'anatomy_model_view.dart';
import 'anatomy_practice.dart';
import 'organ_atlas_models.dart';
import 'ui_text.dart';

export 'anatomy_model_view.dart' show supportsAnatomy3D;

class OrganAtlas3D extends StatelessWidget {
  const OrganAtlas3D({
    super.key,
    required this.atlas,
    required this.onDetails,
    this.onPreview,
    required this.onDiagrams,
    this.practice,
    this.embedded = false,
  });

  final OrganAtlas atlas;
  final ValueChanged<OrganStructure> onDetails;
  final ValueChanged<String>? onPreview;
  final VoidCallback onDiagrams;
  final AnatomyPractice? practice;
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final ru = language == 'ru';
    final model = AnatomyModelView(
      key: ValueKey(language),
      language: ru ? 'ru' : 'en',
      practice: practice,
      onStructure: (id) {
        if (id.startsWith('{')) {
          onPreview?.call(id);
          return;
        }
        for (final organ in atlas.organs) {
          if (organ.id == id) {
            onDetails(organ);
            return;
          }
        }
      },
    );
    if (embedded) return model;
    return Scaffold(
      appBar: AppBar(
        title: Text(ru ? 'Атлас человека' : 'Human atlas'.tr),
        actions: [TextButton(onPressed: onDiagrams, child: const Text('2D'))],
      ),
      body: SafeArea(top: false, child: model),
    );
  }
}
