library;

import 'fact_practice.dart';
import 'atlas_media.dart';

import 'russian_learning_text.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'food_atlas_models.dart';
import 'ui_text.dart';

part 'food_photos.g.dart';

const _foodPhotoOverrides = <String, _FoodPhoto>{
  ..._dishPhotos,
  // The shared atlas-media manifest predates the standalone Wikimedia image.
  // Do not fall back to its decorative atlas cell: it is not a dish photograph.
  'bibimbap': _FoodPhoto(
    asset: 'assets/quizipedia/world-dish-bibimbap.webp',
    thumbnail: 'assets/quizipedia/world-dish-bibimbap-thumb.webp',
    attribution: 'Sous Chef · Wikimedia Commons',
    license: 'CC BY 2.0',
    sourceUrl: 'https://commons.wikimedia.org/wiki/File:Dolsot-bibimbap.jpg',
    licenseUrl: 'https://creativecommons.org/licenses/by/2.0',
  ),
};

String? foodDishPhotoAsset(String dishId) => _foodPhotoOverrides[dishId]?.asset;

class _FoodPhoto {
  const _FoodPhoto({
    required this.asset,
    required this.thumbnail,
    required this.attribution,
    required this.license,
    required this.sourceUrl,
    required this.licenseUrl,
  });

  final String asset, thumbnail, attribution, license, sourceUrl, licenseUrl;
}

class FoodDishMedia extends StatelessWidget {
  const FoodDishMedia({
    super.key,
    required this.dishId,
    this.compact = false,
    this.thumbnailSize = 52,
  });

  final String dishId;
  final bool compact;
  final double thumbnailSize;

  @override
  Widget build(BuildContext context) {
    final photo = _foodPhotoOverrides[dishId];
    if (photo == null) {
      return AtlasMedia(
        scope: 'food',
        entityId: dishId,
        compact: compact,
        thumbnailSize: thumbnailSize,
      );
    }

    Widget missing() => compact
        ? SizedBox.square(
            dimension: thumbnailSize,
            child: const Icon(Icons.image_outlined),
          )
        : const SizedBox.shrink();
    final image = Image.asset(
      compact ? photo.thumbnail : photo.asset,
      width: compact ? thumbnailSize : double.infinity,
      height: compact ? thumbnailSize : 240,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stack) => missing(),
    );
    if (compact) {
      return ClipRRect(borderRadius: BorderRadius.circular(8), child: image);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(8), child: image),
        TextButton.icon(
          icon: const Icon(Icons.info_outline, size: 16),
          label: Text(
            localText(context, 'Изображение и автор', 'Image and author'),
          ),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(
                localText(context, 'Об изображении', 'About the image'),
              ),
              content: Text('${photo.attribution}\n${photo.license}'),
              actions: [
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse(photo.sourceUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(
                    localText(context, 'Источник изображения', 'Image source'),
                  ),
                ),
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse(photo.licenseUrl),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(
                    localText(context, 'Условия использования', 'Terms of use'),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(localText(context, 'Закрыть', 'Close')),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Future<FoodAtlas> loadFoodAtlas([AssetBundle? bundle]) async {
  final raw = await (bundle ?? rootBundle).loadString(foodAtlasAsset);
  return FoodAtlas.fromJson(Map<String, dynamic>.from(jsonDecode(raw) as Map));
}

class FoodAtlasPage extends StatefulWidget {
  const FoodAtlasPage({super.key, this.bundle, this.initialDish});
  final AssetBundle? bundle;
  final FoodDish? initialDish;
  @override
  State<FoodAtlasPage> createState() => _FoodAtlasPageState();
}

class _FoodAtlasPageState extends State<FoodAtlasPage> {
  late Future<FoodAtlas> _future = loadFoodAtlas(widget.bundle);
  String _query = '', _category = '';
  bool _noteOpen = false;
  bool _ascending = true,
      _training = false,
      _checked = false,
      _finished = false,
      _reviewing = false;
  late FoodDish? _selected = widget.initialDish;
  List<FoodQuestion> _questions = [], _missed = [];
  int _index = 0, _score = 0, _roundSeed = 17;
  int? _firstScore;
  String? _chosen;
  FoodQuestionKind? _topic;
  final _browseScroll = ScrollController(),
      _practiceScroll = ScrollController();

  @override
  void dispose() {
    _browseScroll.dispose();
    _practiceScroll.dispose();
    super.dispose();
  }

  void _scrollToStart(ScrollController controller) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && controller.hasClients) {
        controller.animateTo(
          0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _select(FoodDish dish) {
    setState(() => _selected = dish);
    _scrollToStart(_browseScroll);
  }

  bool get _ru => Localizations.localeOf(context).languageCode == 'ru';
  String _t(String en, String ru) => _ru ? ru : en.tr;
  String _name(FoodDish dish) => _ru ? dish.nameRu : dish.nameEn;
  String _categoryName(FoodDish dish) =>
      _ru ? dish.categoryRu : dish.categoryEn;
  String _region(FoodDish dish) => _ru ? dish.regionRu : dish.regionEn;

  /// Country and region, without saying the same name twice.
  String _place(FoodDish dish) {
    final country = _claim(dish.countryRu, dish.countryEn);
    final region = _region(dish);
    return region.isEmpty || region == country ? country : '$country · $region';
  }

  String _claim(String ru, String en) => _ru ? russianLearningText(ru) : en;

  void _retry() => setState(() {
    _future = loadFoodAtlas(widget.bundle);
  });
  void _start(
    FoodAtlas atlas, {
    List<FoodQuestion>? questions,
    bool reviewing = false,
  }) => setState(() {
    _training = true;
    _reviewing = reviewing;
    _questions = questions ?? atlas.round(seed: _roundSeed++, topic: _topic);
    _index = 0;
    _score = 0;
    _chosen = null;
    _checked = false;
    _finished = false;
    if (!reviewing) {
      _missed = [];
      _firstScore = null;
    }
    _scrollToStart(_practiceScroll);
  });
  void _check() {
    if (_chosen == null || _checked) return;
    setState(() {
      _checked = true;
      if (_chosen ==
          (_ru ? _questions[_index].answerRu : _questions[_index].answerEn)) {
        _score++;
      } else {
        _missed.add(_questions[_index]);
      }
    });
  }

  void _next() => setState(() {
    if (_index + 1 == _questions.length) {
      _finished = true;
      return;
    }
    _index++;
    _chosen = null;
    _checked = false;
    _scrollToStart(_practiceScroll);
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<FoodAtlas>(
    future: _future,
    builder: (context, snapshot) {
      final loading = snapshot.connectionState != ConnectionState.done;
      if (loading || snapshot.hasError || snapshot.data!.dishes.isEmpty) {
        return Scaffold(
          appBar: AppBar(title: Text(_t('Food atlas', 'Атлас блюд'))),
          body: SafeArea(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : _Message(
                    title: snapshot.hasError
                        ? _t(
                            'Food atlas could not load.',
                            'Атлас блюд не удалось загрузить.',
                          )
                        : _t(
                            'No dishes are available yet.',
                            'Блюда пока не добавлены.',
                          ),
                    action: _t('Retry', 'Повторить'),
                    onAction: _retry,
                  ),
          ),
        );
      }
      final atlas = snapshot.data!;
      return _training ? _practice(atlas) : _browse(atlas);
    },
  );

  Widget _browse(FoodAtlas atlas) {
    final categories = atlas.dishes.map(_categoryName).toSet().toList()..sort();
    final visible =
        atlas.dishes.where((dish) {
          final haystack =
              '${dish.nameRu} ${dish.nameEn} ${dish.countryRu} ${dish.countryEn} ${dish.regionRu} ${dish.regionEn} ${dish.ingredients.map((item) => '${item.nameRu} ${item.nameEn}').join(' ')} ${dish.variants.map((item) => '${item.nameRu} ${item.nameEn} ${item.regionRu} ${item.regionEn}').join(' ')}'
                  .toLowerCase();
          return (_category.isEmpty || _categoryName(dish) == _category) &&
              haystack.contains(_query.toLowerCase());
        }).toList()..sort(
          (a, b) => _ascending
              ? _name(a).compareTo(_name(b))
              : _name(b).compareTo(_name(a)),
        );
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('World cuisines', 'Кухни мира')),
        actions: [
          FactPracticeAction(scope: 'food', bundle: widget.bundle),
          IconButton(
            key: const Key('food-train'),
            tooltip: _t('Practice', 'Тренировка'),
            onPressed: atlas.dishes.length >= 10 ? () => _start(atlas) : null,
            icon: const Icon(Icons.quiz_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          key: const Key('food-scroll'),
          controller: _browseScroll,
          padding: const EdgeInsets.all(16),
          children: [
            InkWell(
              key: const Key('food-coverage-note'),
              borderRadius: BorderRadius.circular(8),
              onTap: () => setState(() => _noteOpen = !_noteOpen),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      _claim(atlas.coverageNoteRu, atlas.coverageNoteEn),
                      maxLines: _noteOpen ? null : 1,
                      overflow: _noteOpen ? null : TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Icon(
                    _noteOpen ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('food-search'),
              decoration: InputDecoration(
                labelText: _t(
                  'Search dishes, ingredients, regions',
                  'Поиск блюд, ингредиентов, регионов',
                ),
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  ActionChip(
                    label: Text(
                      _ascending ? _t('A–Z', 'А–Я') : _t('Z–A', 'Я–А'),
                    ),
                    onPressed: () => setState(() => _ascending = !_ascending),
                  ),
                  ChoiceChip(
                    label: Text(_t('All', 'Все')),
                    selected: _category.isEmpty,
                    onSelected: (_) => setState(() => _category = ''),
                  ),
                  for (final category in categories)
                    ChoiceChip(
                      label: Text(category),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_selected != null) _detail(atlas, _selected!),
            if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(_t('No matching dishes.', 'Подходящих блюд нет.')),
              ),
            for (final dish in visible)
              Card(
                child: ListTile(
                  key: Key('food-${dish.id}'),
                  leading: FoodDishMedia(dishId: dish.id, compact: true),
                  title: Text(_name(dish)),
                  subtitle: Text(
                    '${_place(dish)}\n${_claim(dish.summaryRu, dish.summaryEn)}',
                  ),
                  isThreeLine: true,
                  onTap: () => _select(dish),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _detail(FoodAtlas atlas, FoodDish dish) => Card(
    key: const Key('food-detail'),
    margin: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FoodDishMedia(dishId: dish.id),
          Row(
            children: [
              Expanded(
                child: Text(
                  _name(dish),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              IconButton(
                tooltip: _t(
                  'Close detail',
                  localText(context, 'Закрыть', 'Close'),
                ),
                onPressed: () => setState(() => _selected = null),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Text('${_place(dish)}'),
          const SizedBox(height: 8),
          Text(_claim(dish.classicNoteRu, dish.classicNoteEn)),
          _heading(_t('Classic ingredients', 'Классические ингредиенты')),
          Text(_claim(dish.servingsRu, dish.servingsEn)),
          for (final ingredient in dish.ingredients)
            Text(
              '• ${_claim(ingredient.amountRu, ingredient.amountEn)} ${_claim(ingredient.nameRu, ingredient.nameEn)}',
            ),
          _heading(_t('Recipe', 'Рецепт')),
          for (var i = 0; i < dish.steps.length; i++)
            Text(
              '${i + 1}. ${_claim(dish.steps[i].textRu, dish.steps[i].textEn)}',
            ),
          _heading(
            _t(
              'Origin in this reference version',
              'Происхождение в этой справочной версии',
            ),
          ),
          Text(_claim(dish.originRu, dish.originEn)),
          _heading(_t('Facts', 'Факты')),
          for (final fact in dish.facts)
            Text('• ${_claim(fact.textRu, fact.textEn)}'),
          if (dish.variants.isNotEmpty)
            _heading(
              _t('Variants and related dishes', 'Варианты и связанные блюда'),
            ),
          for (final variant in dish.variants)
            Text(
              '• ${_claim(variant.nameRu, variant.nameEn)} — ${_claim(variant.regionRu, variant.regionEn)}: ${_claim(variant.differenceRu, variant.differenceEn)}',
            ),
          _heading(_t('Sources', 'Источники')),
          Wrap(
            spacing: 8,
            children: [
              for (final id in {
                ...dish.sourceIds,
                ...dish.facts.expand((fact) => fact.sourceIds),
                ...dish.variants.expand((variant) => variant.sourceIds),
              })
                TextButton.icon(
                  onPressed: () => launchUrl(
                    Uri.parse(atlas.sourceFor(id).url),
                    mode: LaunchMode.externalApplication,
                  ),
                  icon: const Icon(Icons.open_in_new),
                  label: Text(
                    learningSourceTitle(
                      atlas.sourceFor(id).title,
                      russian: _ru,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
  Widget _heading(String value) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 4),
    child: Text(value, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _practice(FoodAtlas atlas) {
    if (_finished) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_t('Unranked practice', 'Тренировка без рейтинга')),
          leading: BackButton(
            onPressed: () => setState(() => _training = false),
          ),
        ),
        body: _Message(
          title: _reviewing
              ? _t('Mistakes review complete.', 'Повтор ошибок завершён.')
              : _t(
                  'Practice complete: $_score correct of ${_questions.length}.',
                  'Тренировка завершена: $_score из ${_questions.length}.',
                ),
          action: _reviewing || _missed.isEmpty
              ? _t('Start again', 'Начать снова')
              : _t('Retry missed', 'Повторить ошибки'),
          onAction: () => _reviewing || _missed.isEmpty
              ? _start(atlas)
              : _start(atlas, questions: List.of(_missed), reviewing: true),
          extra: Text(
            _t(
              'Original score: ${_firstScore ?? _score} correct.',
              'Первый результат: ${_firstScore ?? _score} верных.',
            ),
            key: const Key('food-score'),
          ),
        ),
      );
    }
    final question = _questions[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('Unranked practice', 'Тренировка без рейтинга')),
        leading: BackButton(onPressed: () => setState(() => _training = false)),
      ),
      body: SafeArea(
        child: ListView(
          controller: _practiceScroll,
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(_t('Mixed', 'Все темы')),
                  selected: _topic == null,
                  onSelected: (_) {
                    setState(() => _topic = null);
                    _start(atlas);
                  },
                ),
                ChoiceChip(
                  label: Text(_t('Origin', 'Происхождение')),
                  selected: _topic == FoodQuestionKind.origin,
                  onSelected: (_) {
                    setState(() => _topic = FoodQuestionKind.origin);
                    _start(atlas);
                  },
                ),
                ChoiceChip(
                  label: Text(_t('Composition', 'Состав')),
                  selected: _topic == FoodQuestionKind.composition,
                  onSelected: (_) {
                    setState(() => _topic = FoodQuestionKind.composition);
                    _start(atlas);
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              _t(
                'Question ${_index + 1} of ${_questions.length}',
                'Вопрос ${_index + 1} из ${_questions.length}',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Text(
              _claim(question.promptRu, question.promptEn),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            for (final option
                in (_ru ? question.optionsRu : question.optionsEn).indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _practiceOption(question, option.$2, option.$1),
              ),
            if (!_checked)
              FilledButton(
                onPressed: _chosen == null ? null : _check,
                child: Text(_t('Check', 'Проверить')),
              ),
            if (_firstScore != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _t(
                    'Original score: $_firstScore correct.',
                    'Первый результат: $_firstScore верных.',
                  ),
                  key: const Key('food-score'),
                ),
              ),
            if (_checked) ...[
              Text(
                _chosen == (_ru ? question.answerRu : question.answerEn)
                    ? _t('Correct.', 'Верно.')
                    : _t('Not quite.', 'Не совсем.'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(_claim(question.explanationRu, question.explanationEn)),
              _heading(_t('Sources', 'Источники')),
              for (final id in question.sourceIds)
                TextButton(
                  onPressed: () => launchUrl(
                    Uri.parse(atlas.sourceFor(id).url),
                    mode: LaunchMode.externalApplication,
                  ),
                  child: Text(
                    learningSourceTitle(
                      atlas.sourceFor(id).title,
                      russian: _ru,
                    ),
                  ),
                ),
              FilledButton(
                onPressed: () {
                  if (!_reviewing && _index + 1 == _questions.length) {
                    _firstScore = _score;
                  }
                  _next();
                },
                child: Text(_t('Next', 'Далее')),
              ),
              _choiceExplanations(atlas, question),
            ],
          ],
        ),
      ),
    );
  }

  Widget _practiceOption(FoodQuestion question, String option, int index) {
    final colors = Theme.of(context).colorScheme;
    final correctAnswer = _ru ? question.answerRu : question.answerEn;
    final correct = option == correctAnswer;
    final selected = option == _chosen;
    final wrongChoice = _checked && selected && !correct;
    final label = !_checked
        ? null
        : correct
        ? _t('Correct answer.', 'Правильный ответ.')
        : wrongChoice
        ? _t('Your choice was incorrect.', 'Ваш выбор неверный.')
        : null;
    final background = !_checked
        ? (selected ? colors.secondaryContainer : null)
        : correct
        ? colors.tertiaryContainer
        : wrongChoice
        ? colors.errorContainer
        : colors.surfaceContainerHighest;
    return OutlinedButton(
      key: Key('food-option-$index'),
      onPressed: _checked ? null : () => setState(() => _chosen = option),
      style: OutlinedButton.styleFrom(
        disabledForegroundColor: colors.onSurface,
        backgroundColor: background,
        minimumSize: const Size.fromHeight(48),
      ),
      child: Row(
        children: [
          if (_checked)
            Icon(
              correct
                  ? Icons.check_circle
                  : wrongChoice
                  ? Icons.cancel
                  : Icons.circle_outlined,
              color: correct
                  ? colors.primary
                  : wrongChoice
                  ? colors.error
                  : colors.onSurfaceVariant,
            ),
          if (_checked) const SizedBox(width: 8),
          Expanded(child: Text(option)),
          if (label != null) ...[
            const SizedBox(width: 8),
            Flexible(child: Text(label, textAlign: TextAlign.end)),
          ],
        ],
      ),
    );
  }

  Widget _choiceExplanations(FoodAtlas atlas, FoodQuestion question) =>
      ExpansionTile(
        key: const Key('food-choice-explanations'),
        title: Text(_t('About every option', 'О каждом варианте')),
        children: [
          for (final option
              in (_ru ? question.optionsRu : question.optionsEn).indexed)
            _choiceExplanation(atlas, question, option.$2, option.$1),
        ],
      );

  Widget _choiceExplanation(
    FoodAtlas atlas,
    FoodQuestion question,
    String option,
    int index,
  ) {
    final matches = question.kind == FoodQuestionKind.composition
        ? atlas.dishes.where((dish) => _name(dish) == option).toList()
        : atlas.dishes.where((dish) => _region(dish) == option).toList();
    final sourceIds = matches
        .expand((dish) => dish.sourceIds)
        .toSet()
        .toList(growable: false);
    final sourceTitles = sourceIds
        .map(
          (id) => learningSourceTitle(atlas.sourceFor(id).title, russian: _ru),
        )
        .join(' · ');
    final text = question.kind == FoodQuestionKind.composition
        ? _compositionExplanation(matches.single)
        : _regionExplanation(matches);
    return ListTile(
      key: Key('food-choice-explanation-$index'),
      title: Text(option),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(text), const SizedBox(height: 4), Text(sourceTitles)],
      ),
    );
  }

  String _compositionExplanation(FoodDish dish) {
    final ingredients = dish.ingredients
        .map((item) => _claim(item.nameRu, item.nameEn))
        .join(', ');
    return '${_claim(dish.nameRu, dish.nameEn)} · ${_claim(dish.countryRu, dish.countryEn)} · ${_claim(dish.regionRu, dish.regionEn)}\n'
        '${_claim(dish.summaryRu, dish.summaryEn)}\n'
        '${_t('Ingredients in this learning card', 'Ингредиенты в этой учебной карточке')}: $ingredients';
  }

  String _regionExplanation(List<FoodDish> dishes) =>
      '${_t('Reference dishes in this region', 'Справочные блюда этого региона')}: '
      '${dishes.map(_name).join(', ')}';
}

class _Message extends StatelessWidget {
  const _Message({
    required this.title,
    required this.action,
    required this.onAction,
    this.extra,
  });
  final String title, action;
  final VoidCallback onAction;
  final Widget? extra;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, textAlign: TextAlign.center),
            if (extra != null) ...[const SizedBox(height: 8), extra!],
            const SizedBox(height: 12),
            FilledButton(onPressed: onAction, child: Text(action)),
          ],
        ),
      ),
    ),
  );
}
