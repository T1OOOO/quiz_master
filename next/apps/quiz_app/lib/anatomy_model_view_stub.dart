import 'package:flutter/widgets.dart';

import 'anatomy_practice.dart';

const supportsAnatomy3D = false;

class AnatomyModelView extends StatelessWidget {
  const AnatomyModelView({
    super.key,
    required this.language,
    this.practice,
    required this.onStructure,
  });

  final String language;
  final AnatomyPractice? practice;
  final ValueChanged<String> onStructure;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
