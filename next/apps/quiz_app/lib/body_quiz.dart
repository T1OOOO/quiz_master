import 'package:quiz_app/quiz_outcome.dart';
import 'package:flutter/material.dart';

import 'body_atlas.dart';
import 'organ_atlas.dart';
import 'organ_atlas_models.dart';
import 'ui_text.dart';

class BodyQuizPage extends StatefulWidget {
  const BodyQuizPage({
    super.key,
    required this.layer,
    this.bundle,
    this.embedded = false,
  });

  final BodyLayer layer;
  final AssetBundle? bundle;

  /// Lets a library tab provide the surrounding app bar without nesting one.
  final bool embedded;

  @override
  State<BodyQuizPage> createState() => _BodyQuizPageState();
}

class _BodyQuizPageState extends State<BodyQuizPage> {
  final _camera = TransformationController();
  final _scene = GlobalKey<BodySceneState>();
  late Future<OrganAtlas> _atlas = loadOrganAtlas(widget.bundle);
  late List<String> _round =
      (widget.layer == BodyLayer.skeleton
            ? [
                'skeleton-skull',
                'skeleton-vertebral-column',
                'skeleton-thoracic-cage',
                'skeleton-pelvic-girdle',
                'skeleton-upper-limbs',
                'skeleton-lower-limbs',
              ]
            : ['brain', 'lungs', 'heart', 'liver', 'stomach', 'bladder'])
        ..shuffle();
  int _index = 0, _score = 0;
  String? _answer;

  String _t(String en, String ru) =>
      Localizations.localeOf(context).languageCode == 'ru' ? ru : en.tr;

  @override
  void dispose() {
    _camera.dispose();
    super.dispose();
  }

  void _choose(String? id) {
    if (id == null || _answer != null) return;
    setState(() {
      _answer = id;
      if (id == _round[_index]) _score++;
      if (_index + 1 == _round.length)
        QuizOutcomeScope.report(context, _score, _round.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = FutureBuilder<OrganAtlas>(
      future: _atlas,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: TextButton(
              onPressed: () =>
                  setState(() => _atlas = loadOrganAtlas(widget.bundle)),
              child: Text(_t('Reload the atlas', 'Повторить загрузку атласа')),
            ),
          );
        }
        if (!snapshot.hasData)
          return const Center(child: CircularProgressIndicator());
        if (_index == _round.length) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$_score / ${_round.length}',
                  key: const Key('body-quiz-score'),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                FilledButton(
                  onPressed: () => setState(() {
                    _round.shuffle();
                    _index = _score = 0;
                  }),
                  child: Text(_t('Play again', 'Ещё раунд')),
                ),
              ],
            ),
          );
        }
        return _question(snapshot.data!);
      },
    );
    if (widget.embedded) return SafeArea(child: content);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.layer == BodyLayer.skeleton
              ? _t('Find the bones', 'Найди кости')
              : _t('Find the organ', 'Найди орган'),
        ),
      ),
      body: SafeArea(child: content),
    );
  }

  Widget _question(OrganAtlas atlas) {
    final target = atlas.organ(_round[_index]);
    final picked = _answer;
    final name = _t(target.nameEn, target.nameRu);
    final controls = Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${_index + 1} / ${_round.length}'),
          Text(
            _t('Find on the diagram: $name', 'Найди на схеме: $name'),
            key: const Key('body-quiz-prompt'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (picked != null) ...[
            const SizedBox(height: 6),
            Text(
              picked == target.id
                  ? _t('Correct', 'Верно')
                  : _t('Correct answer: $name', 'Правильный ответ: $name'),
              key: const Key('body-quiz-feedback'),
            ),
            Text(
              _t(target.positionEn, target.positionRu),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            FilledButton(
              onPressed: () => setState(() {
                _index++;
                _answer = null;
              }),
              child: Text(_t('Next', 'Далее')),
            ),
          ],
        ],
      ),
    );
    final scene = Stack(
      children: [
        Positioned.fill(
          child: BodyScene(
            key: _scene,
            controller: _camera,
            layers: {widget.layer},
            selectedId: picked == null ? null : target.id,
            relatedIds: {if (picked != null && picked != target.id) picked},
            names: {if (picked != null) target.id: name},
            onSelect: _choose,
            semanticsLabel: _t('Body diagram', 'Схема тела'),
            unnamedStructureLabel: _t('Structure', 'Структура'),
          ),
        ),
        PositionedDirectional(
          end: 8,
          top: 8,
          child: Column(
            children: [
              IconButton.filledTonal(
                tooltip: _t('Zoom in', 'Увеличить'),
                onPressed: () => _scene.currentState?.zoomBy(1.5),
                icon: const Icon(Icons.add),
              ),
              IconButton.filledTonal(
                tooltip: _t('Fit body', 'Всё тело'),
                onPressed: () => _scene.currentState?.fit(),
                icon: const Icon(Icons.fit_screen),
              ),
            ],
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 640 &&
            constraints.maxWidth > constraints.maxHeight) {
          return Row(
            children: [
              Expanded(child: scene),
              SizedBox(
                width: 300,
                child: SingleChildScrollView(child: controls),
              ),
            ],
          );
        }
        return Column(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight * .48,
              ),
              child: SingleChildScrollView(child: controls),
            ),
            Expanded(child: scene),
          ],
        );
      },
    );
  }
}
