import 'package:flutter/widgets.dart';

const supportsAnatomy3D = false;

class AnatomyModelView extends StatelessWidget {
  const AnatomyModelView({
    super.key,
    required this.language,
    required this.onStructure,
  });

  final String language;
  final ValueChanged<String> onStructure;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
