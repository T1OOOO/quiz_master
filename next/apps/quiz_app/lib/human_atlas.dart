import 'package:flutter/material.dart';

import 'body_atlas.dart';
import 'fact_practice.dart';
import 'organ_atlas.dart';
import 'organ_atlas_3d.dart' show supportsAnatomy3D;
import 'ui_text.dart';

enum _AtlasLevel { body, systems, brain, structures, model }

class HumanAtlasPage extends StatefulWidget {
  const HumanAtlasPage({super.key, this.bundle, this.startInPractice = false});

  final AssetBundle? bundle;
  final bool startInPractice;

  @override
  State<HumanAtlasPage> createState() => _HumanAtlasPageState();
}

class _HumanAtlasPageState extends State<HumanAtlasPage> {
  late bool _startInPractice = widget.startInPractice;
  late _AtlasLevel _level = _startInPractice
      ? _AtlasLevel.structures
      : supportsAnatomy3D
      ? _AtlasLevel.model
      : _AtlasLevel.body;
  final _bodyKey = GlobalKey();
  final _detailSelection = ValueNotifier<String?>(null);

  @override
  void dispose() {
    _detailSelection.dispose();
    super.dispose();
  }

  String _t(String en, String ru) =>
      Localizations.localeOf(context).languageCode == 'ru' ? ru : en.tr;

  String _label(_AtlasLevel level) => switch (level) {
    _AtlasLevel.body => _t('Whole body', 'Всё тело'),
    _AtlasLevel.systems => _t('Systems', 'Системы'),
    _AtlasLevel.brain => _t('Brain', 'Головной мозг'),
    _AtlasLevel.structures => _t('Structures', 'Структуры'),
    _AtlasLevel.model => '3D',
  };

  void _openPractice(OrganAtlasScope scope) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => scope == OrganAtlasScope.all
          ? FactPracticePage(scope: 'vascular', bundle: widget.bundle)
          : OrganAtlasPage(
              bundle: widget.bundle,
              initialScope: scope,
              training: true,
            ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_t('Human atlas', 'Атлас человека')),
      actions: [
        PopupMenuButton<OrganAtlasScope>(
          icon: const Icon(Icons.quiz_outlined),
          tooltip: _t('Practice by topic', 'Тренировка по темам'),
          onSelected: _openPractice,
          itemBuilder: (_) => [
            for (final (scope, en, ru) in [
              (OrganAtlasScope.organs, 'Organs', 'Органы'),
              (OrganAtlasScope.bones, 'Skeleton', 'Скелет'),
              (OrganAtlasScope.brain, 'Brain', 'Головной мозг'),
              (OrganAtlasScope.systems, 'Systems', 'Системы'),
              (OrganAtlasScope.all, 'Vessels', 'Сосуды'),
            ])
              PopupMenuItem(value: scope, child: Text(_t(en, ru))),
          ],
        ),
      ],
    ),
    body: SafeArea(
      top: false,
      child: Column(
        children: [
          if (!supportsAnatomy3D || _level != _AtlasLevel.model) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  for (final level in _AtlasLevel.values)
                    if (level != _AtlasLevel.model || supportsAnatomy3D)
                      ChoiceChip(
                        key: Key('human-atlas-${level.name}'),
                        shape: const StadiumBorder(),
                        side: BorderSide.none,
                        backgroundColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainer,
                        selectedColor: Theme.of(context).colorScheme.primary,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: _level == level
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                        showCheckmark: false,
                        label: Text(_label(level)),
                        selected: _level == level,
                        onSelected: (_) => setState(() {
                          _level = level;
                          _startInPractice = false;
                        }),
                      ),
                ],
              ),
            ),
            const Divider(height: 1),
          ],
          Expanded(child: LayoutBuilder(builder: _atlas)),
        ],
      ),
    ),
  );

  Widget _atlas(BuildContext context, BoxConstraints constraints) {
    final overview = _level == _AtlasLevel.body;
    final model = _level == _AtlasLevel.model;
    final sideBySide = constraints.maxWidth >= 680;
    final showBody =
        overview || (!model && (sideBySide || _level == _AtlasLevel.systems));
    // Keep layers, camera and selection when the body moves between panes.
    final body = BodyAtlasPage(
      key: _bodyKey,
      bundle: widget.bundle,
      initialLayers: const {BodyLayer.skeleton, BodyLayer.organs},
      embedded: true,
      showActions: overview,
      detailSelection: _detailSelection,
    );
    return Flex(
      direction: sideBySide ? Axis.horizontal : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!showBody)
          Offstage(
            child: ExcludeFocus(
              child: SizedBox.fromSize(size: constraints.biggest, child: body),
            ),
          )
        else
          Expanded(
            flex: sideBySide ? 2 : 1,
            child: KeyedSubtree(
              key: overview ? null : const Key('human-atlas-context'),
              child: body,
            ),
          ),
        if (!overview && showBody)
          if (sideBySide)
            const VerticalDivider(width: 1)
          else
            const Divider(height: 1),
        if (!overview)
          Expanded(
            flex: sideBySide ? 3 : 2,
            child: OrganAtlasPage(
              key: ValueKey((_level, _startInPractice)),
              bundle: widget.bundle,
              embedded: true,
              startIn3D: model,
              training: _startInPractice,
              onStructureSelected: (id) {
                _detailSelection.value = id;
                _detailSelection.value = null;
              },
              initialScope: switch (_level) {
                _AtlasLevel.brain => OrganAtlasScope.brain,
                _AtlasLevel.systems => OrganAtlasScope.systems,
                _ => OrganAtlasScope.all,
              },
            ),
          ),
      ],
    );
  }
}
