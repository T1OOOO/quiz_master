import 'package:flutter/material.dart';

/// Warm glass-panel design tokens modeled on Language Learner's `GlassPalette`.
@immutable
class QmPalette {
  const QmPalette({required this.isDark});

  factory QmPalette.of(BuildContext context) =>
      QmPalette(isDark: Theme.of(context).brightness == Brightness.dark);

  factory QmPalette.fromBrightness(Brightness brightness) =>
      QmPalette(isDark: brightness == Brightness.dark);

  final bool isDark;

  Color get backdrop =>
      isDark ? const Color(0xFF1B110B) : const Color(0xFFF6EFE6);

  Color get core => isDark ? const Color(0xFF352115) : const Color(0xFFFFFDF9);

  Color get coreBorder =>
      isDark ? const Color(0x99E5A45C) : const Color(0xFFE8DED1);

  Color get tile => isDark ? const Color(0xFF462C1C) : const Color(0xFFFAF3E8);

  Color get tileBorder =>
      isDark ? const Color(0x55E5A45C) : const Color(0x40E0CDBC);

  Color get sectionHeaderWarm =>
      isDark ? const Color(0xFF422814) : const Color(0xFFFFDFC2);

  Color get headerMint =>
      isDark ? const Color(0xFF234435) : const Color(0xFFE2F2E8);

  Color get headerPeach =>
      isDark ? const Color(0xFF5A3722) : const Color(0xFFF8E2D4);

  Color get headerAmber =>
      isDark ? const Color(0xFF543A1D) : const Color(0xFFFBEBD2);

  Color get text => isDark ? const Color(0xFFFFF7EB) : const Color(0xFF25170C);

  Color get muted =>
      isDark ? const Color(0xFFD8B493) : const Color(0xFF6E563C);

  Color get accent =>
      isDark ? const Color(0xFFF49C43) : const Color(0xFFA85008);

  /// High-contrast CTA fill paired with white [onAction] in both themes.
  Color get action =>
      isDark ? const Color(0xFFB8560A) : const Color(0xFFA85008);

  Color get onAction => Colors.white;

  Color get softAccent =>
      isDark ? const Color(0x30FFA94D) : const Color(0xFFFDE9D5);

  List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: isDark ? const Color(0x40000000) : const Color(0x165C4228),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];
}

/// Framed surface container with warm border and optional shadow.
class QmPanel extends StatelessWidget {
  const QmPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.radius = 18,
    this.useTile = false,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool useTile;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final palette = QmPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: useTile ? palette.tile : palette.core,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? (useTile ? palette.tileBorder : palette.coreBorder),
        ),
        boxShadow: useTile ? null : palette.cardShadow,
      ),
      padding: padding,
      child: child,
    );
  }
}

/// Framed section card with a tinted header strip, icon badge, and body.
class QmSectionFrame extends StatelessWidget {
  const QmSectionFrame({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.headerColor,
    this.trailing,
    this.compact = false,
    this.bodyPadding,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Color? headerColor;
  final Widget? trailing;
  final bool compact;
  final EdgeInsetsGeometry? bodyPadding;

  @override
  Widget build(BuildContext context) {
    final palette = QmPalette.of(context);
    final theme = Theme.of(context);
    final radius = compact ? 16.0 : 22.0;
    final tint = headerColor ?? palette.sectionHeaderWarm;
    return Container(
      decoration: BoxDecoration(
        color: palette.core,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: palette.coreBorder),
        boxShadow: palette.cardShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: tint,
              border: Border(
                bottom: BorderSide(
                  color: palette.coreBorder.withValues(alpha: 0.45),
                ),
              ),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 14,
              vertical: compact ? 6 : 10,
            ),
            child: Row(
              children: [
                Container(
                  width: compact ? 22 : 26,
                  height: compact ? 22 : 26,
                  decoration: BoxDecoration(
                    color: palette.core.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: palette.tileBorder),
                  ),
                  child: Icon(
                    icon,
                    size: compact ? 14 : 16,
                    color: palette.accent,
                  ),
                ),
                SizedBox(width: compact ? 8 : 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (compact
                            ? theme.textTheme.titleSmall
                            : theme.textTheme.titleMedium)
                        ?.copyWith(
                          color: palette.text,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing!,
                ],
              ],
            ),
          ),
          Padding(
            padding: bodyPadding ?? EdgeInsets.all(compact ? 8 : 12),
            child: child,
          ),
        ],
      ),
    );
  }
}

enum QmButtonKind { primary, secondary, tonal }

/// Tactile button matching Language Learner's `AppButton` hierarchy.
class QmButton extends StatelessWidget {
  const QmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = QmButtonKind.primary,
    this.expand = false,
    this.compact = false,
  });

  const QmButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.compact = false,
  }) : kind = QmButtonKind.primary;

  const QmButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.compact = false,
  }) : kind = QmButtonKind.secondary;

  const QmButton.tonal({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    this.compact = false,
  }) : kind = QmButtonKind.tonal;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final QmButtonKind kind;
  final bool expand;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = QmPalette.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    final padding = EdgeInsets.symmetric(
      horizontal: compact ? 12 : 16,
      vertical: compact ? 8 : 12,
    );
    final minSize = Size(compact ? 0 : 48, compact ? 36 : 44);
    final textStyle = TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: compact ? 13 : 14,
    );

    final Widget content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: compact ? 16 : 18),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return switch (kind) {
      QmButtonKind.primary => FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: palette.action,
            foregroundColor: palette.onAction,
            shape: shape,
            padding: padding,
            minimumSize: minSize,
            textStyle: textStyle,
          ),
          child: content,
        ),
      QmButtonKind.secondary => OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: palette.accent,
            side: BorderSide(color: palette.accent, width: 1.5),
            shape: shape,
            padding: padding,
            minimumSize: minSize,
            textStyle: textStyle,
          ),
          child: content,
        ),
      QmButtonKind.tonal => FilledButton.tonal(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: palette.softAccent,
            foregroundColor: palette.accent,
            shape: shape,
            padding: padding,
            minimumSize: minSize,
            textStyle: textStyle,
          ),
          child: content,
        ),
    };
  }
}

/// Pill switcher with Theory on the LEFT and Practice on the RIGHT.
class QmModeSwitcher extends StatelessWidget {
  const QmModeSwitcher({
    super.key,
    required this.theorySelected,
    required this.theoryLabel,
    required this.practiceLabel,
    required this.onChanged,
  });

  final bool theorySelected;
  final String theoryLabel;
  final String practiceLabel;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = QmPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: palette.core,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: palette.coreBorder),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _ModeTabButton(
              selected: theorySelected,
              icon: Icons.menu_book_rounded,
              label: theoryLabel,
              onTap: () {
                if (!theorySelected) onChanged(true);
              },
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _ModeTabButton(
              selected: !theorySelected,
              icon: Icons.play_arrow_rounded,
              label: practiceLabel,
              onTap: () {
                if (theorySelected) onChanged(false);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.selected,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = QmPalette.of(context);
    return Material(
      color: selected ? palette.action : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected ? palette.onAction : palette.muted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? palette.onAction : palette.muted,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact glass badge for subtopic and question counts.
class QmBadge extends StatelessWidget {
  const QmBadge({
    super.key,
    required this.text,
    this.icon,
  });

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = QmPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.core.withValues(alpha: 0.92),
        border: Border.all(color: palette.coreBorder),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 13, color: palette.accent),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: palette.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
