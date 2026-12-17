import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ContentsLayout extends StatelessWidget {
  const ContentsLayout({
    required this.title,
    this.onBack,
    this.bottomInset = 0,
    this.breakpoint = 660,
    required this.entries,
    required this.body,
  });
  final String title;
  final VoidCallback? onBack;
  final double breakpoint, bottomInset;
  final Widget Function(VoidCallback close) entries;
  final Widget body;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= breakpoint;
      final colors = Theme.of(context).colorScheme;
      Widget panel(VoidCallback close) => SafeArea(
        child: Column(
          children: [
            if (box.maxHeight >= 64)
              Material(
                color: colors.primaryContainer,
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Icon(
                      Icons.format_list_bulleted_rounded,
                      color: colors.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: colors.onPrimaryContainer,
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
                      const SizedBox(height: 48, width: 8),
                  ],
                ),
              ),
            Expanded(child: entries(close)),
            if (box.maxHeight >= 340 &&
                (!wide ||
                    onBack != null ||
                    GoRouter.maybeOf(context)?.canPop() == true))
              Align(
                alignment: Alignment.bottomRight,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: FilledButton.tonalIcon(
                    key: const Key('contents-back'),
                    onPressed: wide ? (onBack ?? () => context.pop()) : close,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: Text(
                      MaterialLocalizations.of(context).backButtonTooltip,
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
            Expanded(child: body),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 8, 10, 8),
              child: Material(
                key: const Key('contents-side'),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: colors.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                color: colors.surfaceContainerLow,
                child: SizedBox(width: 248, child: panel(() {})),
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
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Builder(
            builder: (inner) => FloatingActionButton.small(
              heroTag: null,
              key: const Key('contents-open'),
              tooltip: title,
              onPressed: () => Scaffold.of(inner).openEndDrawer(),
              child: const Icon(Icons.format_list_bulleted_rounded),
            ),
          ),
        ),
        body: body,
      );
    },
  );
}
