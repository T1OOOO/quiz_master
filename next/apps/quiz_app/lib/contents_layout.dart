import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'glass.dart';
import 'quiz_theme.dart' show BackGlyph;
import 'ui_text.dart';

class ContentsLayout extends StatefulWidget {
  const ContentsLayout({
    required this.title,
    this.onBack,
    this.bottomInset = 0,
    this.breakpoint = 660,
    required this.entries,
    required this.body,
    this.detailPane,
    this.showContentsLabel = false,
    this.onShowContents,
  });
  final String title;
  final VoidCallback? onBack;
  final double breakpoint, bottomInset;
  final Widget Function(VoidCallback close) entries;
  final Widget body;

  /// Replaces the table of contents in the wide-screen side panel.
  final Widget? detailPane;
  final bool showContentsLabel;
  final VoidCallback? onShowContents;
  @override
  State<ContentsLayout> createState() => _ContentsLayoutState();
}

class _ContentsLayoutState extends State<ContentsLayout> {
  bool _sideOpen = true;

  @override
  void didUpdateWidget(ContentsLayout oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.detailPane != null &&
        (oldWidget.detailPane == null ||
            widget.detailPane!.key != oldWidget.detailPane!.key)) {
      _sideOpen = true;
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= widget.breakpoint;
      final glass = Glass.of(context);
      final label = Localizations.localeOf(context).languageCode == 'ru'
          ? 'Оглавление'
          : 'Contents'.tr;
      Widget panel(VoidCallback close) => SafeArea(
        child: Column(
          children: [
            if (box.maxHeight >= 64)
              Material(
                color: glass.title,
                shape: Border(bottom: BorderSide(color: glass.border)),
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Icon(
                      Icons.format_list_bulleted_rounded,
                      color: glass.accent,
                    ),
                    const SizedBox(width: 8),
                    if (wide &&
                        widget.detailPane != null &&
                        widget.onShowContents != null)
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton(
                            key: const Key('study-library-detail-close'),
                            onPressed: widget.onShowContents,
                            child: Text(label),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: glass.text,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    if (!wide)
                      IconButton(
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        onPressed: close,
                        icon: const Icon(Icons.close),
                      )
                    else
                      IconButton(
                        key: const Key('contents-collapse'),
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                        onPressed: close,
                        icon: const Icon(Icons.chevron_right_rounded),
                      ),
                  ],
                ),
              ),
            Expanded(
              child: wide && widget.detailPane != null
                  ? widget.detailPane!
                  : widget.entries(close),
            ),
            if (box.maxHeight >= 340 &&
                (!wide ||
                    widget.onBack != null ||
                    GoRouter.maybeOf(context)?.canPop() == true))
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      key: const Key('contents-back'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 46),
                      ),
                      onPressed: wide
                          ? (widget.onBack ?? () => context.pop())
                          : close,
                      icon: const BackGlyph(icon: Icons.arrow_back_rounded),
                      label: Text(
                        MaterialLocalizations.of(context).backButtonTooltip,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
      if (wide)
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: widget.body),
            if (_sideOpen)
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 14, 14, 14),
                child: Material(
                  key: const Key('contents-side'),
                  shape: GlassBorder.of(glass),
                  clipBehavior: Clip.antiAlias,
                  color: glass.core,
                  child: SizedBox(
                    width: widget.detailPane == null
                        ? 248
                        : (box.maxWidth * .4).clamp(355.0, 570.0),
                    child: panel(() => setState(() => _sideOpen = false)),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 14, 14, 14),
                child: Center(
                  child: widget.showContentsLabel
                      ? RotatedBox(
                          quarterTurns: 3,
                          child: FilledButton.tonalIcon(
                            key: const Key('contents-reopen'),
                            onPressed: () => setState(() => _sideOpen = true),
                            icon: const Icon(Icons.menu_open_rounded),
                            label: Text(label),
                          ),
                        )
                      : IconButton.filledTonal(
                          key: const Key('contents-reopen'),
                          tooltip: widget.title,
                          onPressed: () => setState(() => _sideOpen = true),
                          icon: const Icon(Icons.menu_open_rounded),
                        ),
                ),
              ),
          ],
        );
      return Scaffold(
        backgroundColor: Colors.transparent,
        resizeToAvoidBottomInset: false,
        endDrawer: Drawer(
          width: min(box.maxWidth * .9, 330.0),
          child: Builder(
            builder: (inner) =>
                panel(() => Scaffold.of(inner).closeEndDrawer()),
          ),
        ),
        floatingActionButton: Padding(
          padding: EdgeInsets.only(bottom: widget.bottomInset),
          child: Builder(
            builder: (inner) => widget.showContentsLabel
                ? FloatingActionButton.extended(
                    heroTag: null,
                    key: const Key('contents-open'),
                    onPressed: () => Scaffold.of(inner).openEndDrawer(),
                    icon: const Icon(Icons.format_list_bulleted_rounded),
                    label: Text(label),
                  )
                : FloatingActionButton.small(
                    heroTag: null,
                    key: const Key('contents-open'),
                    tooltip: widget.title,
                    onPressed: () => Scaffold.of(inner).openEndDrawer(),
                    child: const Icon(Icons.format_list_bulleted_rounded),
                  ),
          ),
        ),
        body: widget.body,
      );
    },
  );
}
