import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'russian_learning_text.dart';
import 'ui_text.dart';

bool _textSheet(Object? path) =>
    path is String &&
    path.startsWith('assets/quizipedia/media-atlas-') &&
    !path.startsWith('assets/quizipedia/media-atlas-coatsofarms-');

final _mediaByBundle = Expando<Future<Map<String, Map<String, dynamic>>>>();

Future<Map<String, Map<String, dynamic>>> _load(AssetBundle bundle) =>
    _mediaByBundle[bundle] ??= () async {
      try {
        final rows = jsonDecode(
          await bundle.loadString('assets/quizipedia/atlas_media.json'),
        ) as List;
        return {
          for (final row in rows)
            // Text sheets repeat the answer and are unreadable as thumbnails.
            // Skip them so field-level lookups can use the subject photo.
            if (!_textSheet(row['asset']) &&
                !(row['attribution'] ?? '').toString().startsWith(
                  'Иллюстративная карточка',
                ))
              '${row['scope']}:${row['id']}': Map<String, dynamic>.from(
                row as Map,
              ),
        };
      } catch (_) {
        return const <String, Map<String, dynamic>>{};
      }
    }();

/// Metadata loads on first use; each visible widget requests only its own image.
class AtlasMedia extends StatelessWidget {
  const AtlasMedia({
    super.key,
    required this.scope,
    required this.entityId,
    this.fieldPath,
    this.compact = false,
    this.thumbnailSize = 52,
    this.preferFullAsset = false,
    this.hideWhenMissing = false,
    this.imageOnly = false,
    this.placeholder,
    this.caption,
  });
  final String scope, entityId;
  final String? fieldPath;
  final bool compact, preferFullAsset, hideWhenMissing, imageOnly;
  final double thumbnailSize;

  /// Shown instead when the entry has no picture.
  final Widget? placeholder;

  /// Says what a stand-in picture shows; a caption of the picture itself wins.
  final String? caption;

  Map<String, dynamic>? _resolveRow(Map<String, Map<String, dynamic>>? data) {
    if (data == null) return null;
    final fp = fieldPath?.trim() ?? '';
    if (fp.isNotEmpty) {
      final exact = data['$scope:$entityId:$fp'];
      if (exact != null) return exact;
      final prefix = fp.split('.').first;
      final byPrefix = data['$scope:$entityId:$prefix'];
      if (byPrefix != null) return byPrefix;
    }
    return data['$scope:$entityId'];
  }

  static bool _validAssetPath(Object? value) =>
      value is String &&
      (value.startsWith('assets/quizipedia/media-') ||
          value.startsWith('assets/quizipedia/landmark-') ||
          value.startsWith('assets/quizipedia/rare-animal-') ||
          value.startsWith('assets/quizipedia/thumb-')) &&
      !value.contains('..');

  Widget _buildImage(
    BuildContext context,
    String asset,
    Object? rawCell,
    Widget Function() fallback,
  ) {
    // Only the left panel of the legacy 500 × 400 coat template is artwork.
    if (asset.startsWith('assets/quizipedia/media-countries-coat_of_arms_')) {
      return SizedBox(
        width: compact ? thumbnailSize : double.infinity,
        height: compact ? thumbnailSize : 240,
        child: FittedBox(
          fit: BoxFit.contain,
          child: ClipRect(
            child: Align(
              widthFactor: 208 / 500,
              heightFactor: 320 / 400,
              alignment: const Alignment(-.875, .5),
              child: Image.asset(
                asset,
                width: 500,
                height: 400,
                errorBuilder: (_, _, _) => fallback(),
              ),
            ),
          ),
        ),
      );
    }
    if (rawCell is List && rawCell.length == 4) {
      final col = (rawCell[0] as num).toInt();
      final rowIdx = (rawCell[1] as num).toInt();
      final cols = (rawCell[2] as num).toInt();
      final rows = (rawCell[3] as num).toInt();
      if (cols > 0 &&
          rows > 0 &&
          col >= 0 &&
          col < cols &&
          rowIdx >= 0 &&
          rowIdx < rows) {
        final boxW = compact ? thumbnailSize : 300.0;
        final boxH = compact ? thumbnailSize : 240.0;
        final ax = cols <= 1 ? 0.0 : -1.0 + (2.0 * col) / (cols - 1);
        final ay = rows <= 1 ? 0.0 : -1.0 + (2.0 * rowIdx) / (rows - 1);
        final sliced = SizedBox(
          width: boxW,
          height: boxH,
          child: ClipRect(
            child: OverflowBox(
              minWidth: boxW * cols,
              maxWidth: boxW * cols,
              minHeight: boxH * rows,
              maxHeight: boxH * rows,
              alignment: Alignment(ax, ay),
              child: Image.asset(
                asset,
                width: boxW * cols,
                height: boxH * rows,
                fit: BoxFit.fill,
                errorBuilder: (context, error, stack) => fallback(),
              ),
            ),
          ),
        );
        return compact ? sliced : Center(child: sliced);
      }
    }
    return Image.asset(
      asset,
      width: compact ? thumbnailSize : double.infinity,
      height: compact ? thumbnailSize : 240,
      cacheHeight: compact && preferFullAsset
          ? (thumbnailSize * MediaQuery.devicePixelRatioOf(context)).ceil()
          : null,
      // List pictures fill their square; logos and emblems stay whole.
      fit:
          compact &&
              const {'history', 'people', 'works', 'notions'}.contains(scope)
          ? BoxFit.cover
          : BoxFit.contain,
      alignment: scope == 'people' ? Alignment.topCenter : Alignment.center,
      errorBuilder: (context, error, stack) => fallback(),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) => FutureBuilder<Map<String, Map<String, dynamic>>>(
    future: _load(DefaultAssetBundle.of(context)),
    builder: (context, snapshot) {
      final row = _resolveRow(snapshot.data);
      Widget fallback() => compact && !hideWhenMissing
          ? SizedBox.square(
              dimension: thumbnailSize,
              child: placeholder ?? const Icon(Icons.image_outlined),
            )
          : (hideWhenMissing ? null : placeholder) ?? const SizedBox.shrink();
      if (row == null) return fallback();
      final useThumbnail =
          compact && !preferFullAsset && !entityId.startsWith('coat_of_arms_');
      final asset =
          row[useThumbnail ? 'thumbnail_asset' : 'asset'] ??
          row[useThumbnail ? 'asset' : 'thumbnail_asset'];
      if (!_validAssetPath(asset)) {
        return fallback();
      }
      final image = _buildImage(
        context,
        asset as String,
        row['cell'],
        fallback,
      );
      final displayImage = scope == 'brands' && row['cell'] == null
          ? ColoredBox(
              color: Colors.white,
              child: Padding(padding: const EdgeInsets.all(4), child: image),
            )
          : image;
      if (compact || imageOnly) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: displayImage,
        );
      }
      final atlasAsset =
          !_textSheet(row['atlas_asset']) && _validAssetPath(row['atlas_asset'])
          ? row['atlas_asset'] as String
          : (row['cell'] != null && _validAssetPath(row['asset'])
                ? row['asset'] as String
                : null);
      final rawTitle = (row['atlas_title_ru'] ?? row['atlas_title']) as String?;
      final atlasTitle = rawTitle?.trim().isNotEmpty == true
          ? rawTitle!.trim()
          : localText(context, 'Визуальный атлас', 'Visual atlas');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          displayImage,
          if ((localText(
                context,
                '${row['caption_ru'] ?? ''}',
                '${row['caption_en'] ?? ''}',
              ))
              case final own when own.isNotEmpty || caption != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                own.isNotEmpty ? own : caption!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          Wrap(
            spacing: 8,
            children: [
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
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${row['attribution']}\n${russianLearningText('${row['license']}')}',
                          ),
                          TextButton(
                            onPressed: () => _open(row['source_url']),
                            child: Text(
                              localText(
                                context,
                                'Источник изображения',
                                'Image source',
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () => _open(row['license_url']),
                            child: Text(
                              localText(
                                context,
                                'Условия использования',
                                'Terms of use',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: Text(localText(context, 'Закрыть', 'Close')),
                      ),
                    ],
                  ),
                ),
              ),
              if (atlasAsset != null)
                TextButton.icon(
                  icon: const Icon(Icons.grid_view_outlined, size: 16),
                  label: Text(
                    localText(context, 'Визуальный атлас', 'Visual atlas'),
                  ),
                  onPressed: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: Text(atlasTitle),
                      content: SizedBox(
                        width: 640,
                        height: 480,
                        child: InteractiveViewer(
                          minScale: 0.8,
                          maxScale: 4.0,
                          child: Image.asset(
                            atlasAsset,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stack) =>
                                const Center(child: Icon(Icons.image_outlined)),
                          ),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: Text(localText(context, 'Закрыть', 'Close')),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    },
  );

  void _open(Object? value) {
    final uri = Uri.tryParse('$value');
    if (uri?.scheme == 'https' && uri!.host.isNotEmpty) {
      launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
