import 'package:flutter/material.dart';

/// "Атлас" Midnight Indigo / Royal Sapphire glass-panel design tokens.
/// Modeled on Language Learner's double-rim glass grammar with a distinct
/// deep-indigo & sapphire-teal color identity.
@immutable
class QmPalette {
  const QmPalette({required this.isDark});

  factory QmPalette.of(BuildContext context) =>
      QmPalette(isDark: Theme.of(context).brightness == Brightness.dark);

  factory QmPalette.fromBrightness(Brightness brightness) =>
      QmPalette(isDark: brightness == Brightness.dark);

  final bool isDark;

  Color get backdrop =>
      isDark ? const Color(0xFF0F1624) : const Color(0xFFEEF3F9);

  Color get rim => isDark
      ? const Color(0xFF4F8CE8).withValues(alpha: 0.16)
      : Colors.white.withValues(alpha: 0.62);

  Color get rimBorder => isDark
      ? const Color(0xFF7AB3FF).withValues(alpha: 0.36)
      : Colors.white.withValues(alpha: 0.92);

  Color get core => isDark ? const Color(0xFF182336) : Colors.white;

  Color get coreBorder => isDark
      ? const Color(0xFF6FA8E8).withValues(alpha: 0.42)
      : const Color(0xFFD3DFEE);

  Color get tile => isDark ? const Color(0xFF22314A) : const Color(0xFFF4F8FD);

  Color get tileBorder => isDark
      ? const Color(0xFF7DB4F0).withValues(alpha: 0.28)
      : const Color(0xFFC8D8EC);

  Color get sectionHeaderWarm =>
      isDark ? const Color(0xFF233554) : const Color(0xFFDCE8FA);

  Color get headerMint =>
      isDark ? const Color(0xFF163B3A) : const Color(0xFFD8F1EB);

  Color get headerPeach =>
      isDark ? const Color(0xFF32234A) : const Color(0xFFEAE0FA);

  Color get headerAmber =>
      isDark ? const Color(0xFF3A301A) : const Color(0xFFFBF0D5);

  Color get text => isDark ? const Color(0xFFF4F7FC) : const Color(0xFF132033);

  Color get muted =>
      isDark ? const Color(0xFFA8BCD6) : const Color(0xFF526680);

  Color get accent =>
      isDark ? const Color(0xFF56CCF2) : const Color(0xFF1A5EC2);

  /// High-contrast CTA fill paired with white [onAction] in both themes.
  Color get action =>
      isDark ? const Color(0xFF1E6FD9) : const Color(0xFF1A5EC2);

  Color get onAction => Colors.white;

  Color get softAccent => isDark
      ? const Color(0xFF56CCF2).withValues(alpha: 0.16)
      : const Color(0xFFDFECFF);

  List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: isDark ? const Color(0x4D040914) : const Color(0x18132033),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];
}

/// Miniature rounded artwork thumbnail used inside buttons, tabs, and nav items.
class QmMiniArt extends StatelessWidget {
  const QmMiniArt(
    this.asset, {
    super.key,
    this.size = 22,
    this.radius = 6,
    this.highlighted = false,
    this.fallbackIcon = Icons.auto_stories_rounded,
  });

  final String asset;
  final double size;
  final double radius;
  final bool highlighted;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final palette = QmPalette.of(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: highlighted ? palette.accent : palette.tileBorder,
          width: highlighted ? 1.6 : 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: (size * 3).round(),
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => ColoredBox(
          color: palette.softAccent,
          child: Icon(fallbackIcon, size: size * 0.6, color: palette.accent),
        ),
      ),
    );
  }
}

/// Framed surface container with warm/indigo border and optional shadow.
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
          color:
              borderColor ?? (useTile ? palette.tileBorder : palette.coreBorder),
        ),
        boxShadow: useTile ? null : palette.cardShadow,
      ),
      padding: padding,
      child: child,
    );
  }
}

/// Double-rim glass section frame modeled on Language Learner's `AppGlassPanel`.
class QmSectionFrame extends StatelessWidget {
  const QmSectionFrame({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.imageAsset,
    this.headerColor,
    this.trailing,
    this.compact = false,
    this.bodyPadding,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final String? imageAsset;
  final Color? headerColor;
  final Widget? trailing;
  final bool compact;
  final EdgeInsetsGeometry? bodyPadding;

  @override
  Widget build(BuildContext context) {
    final palette = QmPalette.of(context);
    final theme = Theme.of(context);
    final outerRadius = compact ? 18.0 : 26.0;
    final innerRadius = compact ? 15.0 : 21.0;
    final rimInset = compact ? 3.0 : 5.0;
    final tint = headerColor ?? palette.sectionHeaderWarm;
    return Container(
      decoration: BoxDecoration(
        color: palette.rim,
        borderRadius: BorderRadius.circular(outerRadius),
        border: Border.all(color: palette.rimBorder),
        boxShadow: palette.cardShadow,
      ),
      padding: EdgeInsets.all(rimInset),
      child: Container(
        decoration: BoxDecoration(
          color: palette.core,
          borderRadius: BorderRadius.circular(innerRadius),
          border: Border.all(color: palette.coreBorder),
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
                  if (imageAsset != null)
                    QmMiniArt(
                      imageAsset!,
                      size: compact ? 22 : 26,
                      radius: 7,
                      fallbackIcon: icon,
                    )
                  else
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
      ),
    );
  }
}

enum QmButtonKind { primary, secondary, tonal }

/// Tactile button with optional miniature artwork picture (`imageAsset`).
class QmButton extends StatelessWidget {
  const QmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.imageAsset,
    this.kind = QmButtonKind.primary,
    this.expand = false,
    this.compact = false,
  });

  const QmButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.imageAsset,
    this.expand = false,
    this.compact = false,
  }) : kind = QmButtonKind.primary;

  const QmButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.imageAsset,
    this.expand = false,
    this.compact = false,
  }) : kind = QmButtonKind.secondary;

  const QmButton.tonal({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.imageAsset,
    this.expand = false,
    this.compact = false,
  }) : kind = QmButtonKind.tonal;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? imageAsset;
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
      horizontal: compact ? 10 : 14,
      vertical: compact ? 7 : 11,
    );
    final minSize = Size(compact ? 0 : 48, compact ? 36 : 44);
    final textStyle = TextStyle(
      fontWeight: FontWeight.w800,
      fontSize: compact ? 13 : 14,
    );

    final Widget? leading = imageAsset != null
        ? QmMiniArt(
            imageAsset!,
            size: compact ? 20 : 22,
            radius: 6,
            fallbackIcon: icon ?? Icons.auto_stories_rounded,
          )
        : icon != null
        ? Icon(icon, size: compact ? 16 : 18)
        : null;

    final Widget content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leading != null) ...[
          leading,
          const SizedBox(width: 7),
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

/// Pill switcher with Theory on the LEFT and Practice on the RIGHT,
/// optionally illustrated with miniature artwork thumbnails.
class QmModeSwitcher extends StatelessWidget {
  const QmModeSwitcher({
    super.key,
    required this.theorySelected,
    required this.theoryLabel,
    required this.practiceLabel,
    required this.onChanged,
    this.theoryImage,
    this.practiceImage,
  });

  final bool theorySelected;
  final String theoryLabel;
  final String practiceLabel;
  final ValueChanged<bool> onChanged;
  final String? theoryImage;
  final String? practiceImage;

  @override
  Widget build(BuildContext context) {
    final palette = QmPalette.of(context);
    return Container(
      decoration: BoxDecoration(
        color: palette.rim,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.rimBorder),
      ),
      padding: const EdgeInsets.all(3),
      child: Container(
        decoration: BoxDecoration(
          color: palette.core,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: palette.coreBorder),
        ),
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            Expanded(
              child: _ModeTabButton(
                selected: theorySelected,
                icon: Icons.menu_book_rounded,
                imageAsset: theoryImage,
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
                imageAsset: practiceImage,
                label: practiceLabel,
                onTap: () {
                  if (theorySelected) onChanged(false);
                },
              ),
            ),
          ],
        ),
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
    this.imageAsset,
  });

  final bool selected;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? imageAsset;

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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (imageAsset != null)
                QmMiniArt(
                  imageAsset!,
                  size: 22,
                  radius: 6,
                  highlighted: selected,
                  fallbackIcon: icon,
                )
              else
                Icon(
                  icon,
                  size: 18,
                  color: selected ? palette.onAction : palette.muted,
                ),
              const SizedBox(width: 7),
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
