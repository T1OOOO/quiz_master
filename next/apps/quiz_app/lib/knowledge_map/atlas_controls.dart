import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:quiz_app/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

import '../ui_text.dart';

Future<void> showWorldBoundaryLegend(BuildContext context, bool russian) =>
    showDialog<void>(
      context: context,
      builder: (dialogContext) => PointerInterceptor(
        child: AlertDialog(
          title: Text(russian ? 'Границы на карте' : 'Map boundaries'.tr),
          scrollable: true,
          content: Text(
            russian
                ? 'Границы стран показаны по состоянию на декабрь 2021 года. '
                      'Сплошная линия между Россией и Украиной обозначает международно признанную границу. '
                      'Пунктир в Крыму и на востоке Украины показывает приблизительные линии фактического контроля того периода. '
                      'Даты остальных слоёв могут отличаться.'
                : 'Country boundaries are shown as of December 2021. '
                          'The solid line between Russia and Ukraine marks the internationally recognized border. '
                          'Dashed lines in Crimea and eastern Ukraine show approximate lines of control at the time. '
                          'Other layers may use different dates.'
                      .tr,
          ),
          actions: [
            TextButton(
              onPressed: () => launchUrl(
                Uri.parse('https://docs.un.org/A/RES/68/262'),
                mode: LaunchMode.externalApplication,
              ),
              child: Text(russian ? 'Резолюция ООН' : 'UN resolution'.tr),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(russian ? 'Закрыть' : 'Close'.tr),
            ),
          ],
        ),
      ),
    );

typedef AtlasFeedbackCapture = Future<Uint8List?> Function(
  Future<Uint8List?> Function() captureUi,
);

class AtlasFeedbackScope extends InheritedWidget {
  const AtlasFeedbackScope({
    super.key,
    required this.onFeedback,
    required super.child,
  });

  final void Function(
    bool history,
    List<String> mapDetails,
    AtlasFeedbackCapture? capture,
  )
  onFeedback;

  @override
  bool updateShouldNotify(AtlasFeedbackScope oldWidget) =>
      oldWidget.onFeedback != onFeedback;
}

List<(String, String, IconData)> atlasWorldMenuEntries(bool russian) => [
  ('search', russian ? 'Поиск' : 'Search'.tr, Icons.search_rounded),
  ('countries', russian ? 'Страны' : 'Countries'.tr, Icons.flag_outlined),
  (
    'visible',
    russian ? 'Страны на карте' : 'Visible countries'.tr,
    Icons.crop_free_rounded,
  ),
  ('places', russian ? 'Места' : 'Places'.tr, Icons.place_outlined),
  ('practice', russian ? 'Тренировка' : 'Practice'.tr, Icons.school_outlined),
  (
    'data',
    russian ? 'Данные на карте' : 'Map data'.tr,
    Icons.bar_chart_rounded,
  ),
];

class AtlasHeader extends StatelessWidget {
  const AtlasHeader({
    super.key,
    required this.russian,
    required this.onBack,
    required this.title,
    required this.globe,
    this.showProjection = true,
    this.onProjection,
    this.onAtlasSwitch,
    this.showAtlasSwitch = false,
    this.history = false,
    this.onBoundaryLegend,
    this.onHome,
    this.feedbackDetails,
    this.feedbackCapture,
  });

  final bool russian, globe, showProjection, history, showAtlasSwitch;
  final String title;
  final VoidCallback onBack;
  final VoidCallback? onProjection, onAtlasSwitch;
  final VoidCallback? onBoundaryLegend;
  final VoidCallback? onHome;
  final List<String> Function()? feedbackDetails;
  final AtlasFeedbackCapture? feedbackCapture;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xff182840),
    elevation: 2,
    shadowColor: const Color(0x55473425),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: Color(0xff395574)),
    ),
    child: LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth - 4;
        final paired = showAtlasSwitch || onAtlasSwitch != null;
        final feedback = context
            .dependOnInheritedWidgetOfExactType<AtlasFeedbackScope>()
            ?.onFeedback;
        final scale = math.max(
          1.0,
          MediaQuery.textScalerOf(context).scale(14) / 14,
        );
        final actions =
            1 + (onBoundaryLegend == null ? 0 : 1) + (feedback == null ? 0 : 1);
        final compact =
            width <
            48 * (paired && feedback != null ? 3 : actions) +
                (paired ? 130 * scale + 7 : 0) +
                (showProjection ? 96 * scale + 7 : 0);
        final iconsOnly = width < 210;
        final modeWidth = compact ? 50.0 : 65.0;
        final projectionWidth = compact ? 33.0 : 48.0;
        final animate = !MediaQuery.disableAnimationsOf(context);
        final routeMotion = animate && history
            ? ModalRoute.of(context)?.animation
            : null;
        final flat = russian ? '2D-карта' : '2D map'.tr;
        final globeName = russian ? '3D-глобус' : '3D globe'.tr;
        final world = russian ? 'Атлас мира' : 'World atlas'.tr;
        final chronology = russian
            ? 'Исторический атлас'
            : 'Historical atlas'.tr;
        const ink = Color(0xfff3f8ff);
        const accent = Color(0xff87caff);
        Widget action(String tooltip, IconData icon, VoidCallback? callback) =>
            SizedBox(
              width: compact ? 37 : 48,
              height: 48,
              child: IconButton(
                tooltip: tooltip,
                onPressed: callback,
                color: ink,
                icon: Icon(icon, size: 19),
              ),
            );
        Widget option(
          String label,
          String tooltip,
          bool active,
          double width,
          VoidCallback? change,
        ) => Semantics(
          selected: active,
          child: Tooltip(
            message: tooltip,
            child: SizedBox(
              width: width * scale,
              height: 44,
              child: TextButton(
                onPressed: active ? null : change,
                style: TextButton.styleFrom(
                  foregroundColor: ink,
                  disabledForegroundColor: active ? accent : ink,
                  // Derive from the theme: a bare TextStyle drops the bundled
                  // font and the label waits for a downloaded fallback.
                  textStyle: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(7),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
              ),
            ),
          ),
        );
        Widget group(
          List<Widget> options,
          bool second,
          double width, {
          Animation<double>? motion,
        }) {
          final indicator = Container(
            width: width * scale,
            height: 36,
            decoration: BoxDecoration(
              color: const Color(0xff29547e),
              borderRadius: BorderRadius.circular(9),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x261f160c),
                  blurRadius: 4,
                  offset: Offset(0, 1),
                ),
              ],
            ),
          );
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 1.5),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xff203551),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: motion != null
                          ? AnimatedBuilder(
                              animation: motion,
                              child: indicator,
                              builder: (context, child) => Align(
                                alignment: AlignmentDirectional(
                                  2 *
                                          Curves.easeInOut.transform(
                                            motion.value.clamp(0.0, 1.0),
                                          ) -
                                      1,
                                  0,
                                ),
                                child: child,
                              ),
                            )
                          : AnimatedAlign(
                              duration: animate
                                  ? const Duration(milliseconds: 200)
                                  : Duration.zero,
                              curve: Curves.easeOutCubic,
                              alignment: second
                                  ? AlignmentDirectional.centerEnd
                                  : AlignmentDirectional.centerStart,
                              child: indicator,
                            ),
                    ),
                    Row(mainAxisSize: MainAxisSize.min, children: options),
                  ],
                ),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(2),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              action(
                onHome == null
                    ? (russian ? 'Назад' : 'Back'.tr)
                    : (russian ? 'На главную' : 'Home'.tr),
                onHome == null ? Icons.arrow_back_rounded : Icons.home_outlined,
                onHome ?? onBack,
              ),
              if (paired)
                if (iconsOnly)
                  action(
                    history ? world : chronology,
                    history ? Icons.public : Icons.history_edu_outlined,
                    onAtlasSwitch,
                  )
                else
                  group(
                    [
                      option(
                        russian ? 'Мир' : 'World'.tr,
                        world,
                        !history,
                        modeWidth,
                        onAtlasSwitch,
                      ),
                      option(
                        russian ? 'История' : 'History'.tr,
                        chronology,
                        history,
                        modeWidth,
                        onAtlasSwitch,
                      ),
                    ],
                    history,
                    modeWidth,
                    motion: routeMotion,
                  ),
              if (!paired && title.isNotEmpty && width >= 245 * scale)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: ink,
                    ),
                  ),
                ),
              if (showProjection)
                if (iconsOnly)
                  action(
                    globe ? flat : globeName,
                    globe ? Icons.map_outlined : Icons.public,
                    onProjection,
                  )
                else
                  group(
                    [
                      option('2D', flat, !globe, projectionWidth, onProjection),
                      option(
                        '3D',
                        globeName,
                        globe,
                        projectionWidth,
                        onProjection,
                      ),
                    ],
                    globe,
                    projectionWidth,
                  ),
              if (onBoundaryLegend != null)
                action(
                  russian ? 'Границы на карте' : 'Map boundaries'.tr,
                  Icons.info_outline,
                  onBoundaryLegend,
                ),
              if (feedback != null)
                action(
                  AppLocalizations.of(context)!.feedbackSendFeedback,
                  Icons.support_agent,
                  () => feedback(
                    history,
                    feedbackDetails?.call() ?? const [],
                    feedbackCapture,
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}

class AtlasLayerPanel extends StatefulWidget {
  const AtlasLayerPanel({
    super.key,
    required this.russian,
    required this.onClose,
    required this.children,
    this.title,
    this.closeLabel,
    this.actions,
  });

  final bool russian;
  final VoidCallback onClose;
  final List<Widget> children;
  final String? title, closeLabel;
  final Widget? actions;

  @override
  State<AtlasLayerPanel> createState() => _AtlasLayerPanelState();
}

class _AtlasLayerPanelState extends State<AtlasLayerPanel> {
  final scroll = ScrollController();

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PointerInterceptor(
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      elevation: 6,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title ??
                        (widget.russian ? 'Слои карты' : 'Map layers'.tr),
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                ?widget.actions,
                IconButton(
                  tooltip:
                      widget.closeLabel ??
                      (widget.russian ? 'Закрыть слои' : 'Close layers'.tr),
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: Scrollbar(
              controller: scroll,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 8),
                child: Column(children: widget.children),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget atlasLayerSwitch(
  IconData icon,
  String label,
  bool value,
  ValueChanged<bool> onChanged,
) => SwitchListTile.adaptive(
  dense: true,
  visualDensity: VisualDensity.compact,
  contentPadding: EdgeInsets.zero,
  secondary: Icon(icon, size: 18),
  title: Text(label),
  value: value,
  onChanged: onChanged,
);

ButtonStyle atlasToolButtonStyle() => IconButton.styleFrom(
  backgroundColor: const Color(0xff182840),
  foregroundColor: const Color(0xff87caff),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
);

class AtlasCameraControls extends StatelessWidget {
  const AtlasCameraControls({
    super.key,
    required this.russian,
    required this.viewport,
    required this.onFit,
    required this.onZoomIn,
    required this.onZoomOut,
    this.showSearch = false,
    this.onSearch,
  });

  final bool russian, showSearch;
  final Size viewport;
  final VoidCallback? onFit, onZoomIn, onZoomOut, onSearch;

  static Rect bounds(Size viewport, {required bool search}) {
    final length = 44.0 * (search ? 4 : 3);
    final horizontal =
        viewport.height < length + 88 &&
        viewport.width >= length + (search ? 200 : 24);
    return Rect.fromLTWH(
      math.max(0, viewport.width - 12 - (horizontal ? length : 44)),
      math.max(0, viewport.height - 12 - (horizontal ? 44 : length)),
      horizontal ? length : 44,
      horizontal ? 44 : length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final rect = bounds(viewport, search: showSearch);
    final horizontal = rect.width > rect.height;
    Widget button(
      String en,
      String ru,
      IconData icon,
      VoidCallback? action,
    ) => Tooltip(
      message: russian ? ru : en.tr,
      excludeFromSemantics: true,
      positionDelegate: (c) {
        // Place the hint beside the rail so it cannot cover the next button.
        final hint = c.tooltipSize;
        final x = horizontal
            ? c.target.dx - hint.width / 2
            : c.target.dx - c.targetSize.width / 2 - 6 - hint.width;
        final y = horizontal
            ? c.target.dy - c.targetSize.height / 2 - 6 - hint.height
            : c.target.dy - hint.height / 2;
        return Offset(
          x.clamp(0.0, math.max(0.0, c.overlaySize.width - hint.width)),
          y.clamp(0.0, math.max(0.0, c.overlaySize.height - hint.height)),
        );
      },
      child: SizedBox.square(
        dimension: 44,
        child: IconButton(
          style: atlasToolButtonStyle(),
          onPressed: action,
          icon: Icon(icon, size: 21, semanticLabel: russian ? ru : en.tr),
        ),
      ),
    );
    return Material(
      color: const Color(0xff182840),
      elevation: 2,
      borderRadius: BorderRadius.circular(14),
      shadowColor: const Color(0x5562482e),
      child: Flex(
        direction: horizontal ? Axis.horizontal : Axis.vertical,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showSearch) button('Search', 'Поиск', Icons.search, onSearch),
          button('Whole map', 'Вся карта', Icons.public_rounded, onFit),
          button('Zoom in', 'Увеличить', Icons.add_rounded, onZoomIn),
          button('Zoom out', 'Уменьшить', Icons.remove_rounded, onZoomOut),
        ],
      ),
    );
  }
}
