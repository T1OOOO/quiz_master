import 'package:flutter/material.dart';

import 'glass.dart';

ThemeData quizTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  Color tone(int light, int night) => Color(dark ? night : light);
  final glass = Glass.forBrightness(brightness);
  final primary = tone(0xff105e98, 0xff87caff);
  final colors =
      ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
        primary: primary,
        tertiary: tone(0xff276738, 0xff95d6a4),
        onTertiary: tone(0xffffffff, 0xff0a3315),
        tertiaryContainer: tone(0xffdcf3df, 0xff183e27),
        onTertiaryContainer: tone(0xff143c23, 0xffc4f4cb),
        onPrimary: tone(0xffffffff, 0xff062b49),
        primaryContainer: tone(0xffd4eaff, 0xff164b76),
        onPrimaryContainer: tone(0xff103c64, 0xffd7edff),
        secondaryContainer: tone(0xffd9ecff, 0xff25476b),
        onSecondaryContainer: tone(0xff133e65, 0xffe0f0ff),
        surface: tone(0xfff1f6fc, 0xff102038),
        surfaceContainerLow: tone(0xffffffff, 0xff182840),
        surfaceContainer: tone(0xffe9f2ff, 0xff203551),
        surfaceContainerHigh: tone(0xffdbeaf9, 0xff294566),
        surfaceContainerHighest: tone(0xffcdddf0, 0xff365474),
        onSurface: tone(0xff102038, 0xfff3f8ff),
        onSurfaceVariant: tone(0xff415c79, 0xffbed1e9),
        outlineVariant: tone(0xffcddcec, 0xff395574),
        // A wrong answer is a hint, not an alarm.
        errorContainer: tone(0xffffdad6, 0xff713543),
        onErrorContainer: tone(0xff5c1620, 0xffffe4e6),
      );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    fontFamily: 'Nunito',
  );
  final text = base.textTheme;
  return base.copyWith(
    textTheme: text.copyWith(
      headlineMedium: text.headlineMedium!.copyWith(
        fontWeight: FontWeight.w800,
      ),
      titleLarge: text.titleLarge!.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w800,
      ),
      titleMedium: text.titleMedium!.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
      labelLarge: text.labelLarge!.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
      bodyMedium: text.bodyMedium!.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
    ),
    // Every page lies on the shared sky, see NightBackdrop.
    scaffoldBackgroundColor: Colors.transparent,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const _InstantPages(),
      },
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: glass.core,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
        side: BorderSide(color: glass.border),
      ),
      titleTextStyle: text.titleLarge!.copyWith(
        color: glass.text,
        fontWeight: FontWeight.w800,
        fontSize: 21,
      ),
      iconTheme: IconThemeData(color: primary),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: glass.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surfaceContainerLow,
      selectedColor: colors.secondaryContainer,
      checkmarkColor: colors.onSecondaryContainer,
      side: BorderSide(color: colors.outlineVariant),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 3,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainerLow,
      indicatorColor: colors.secondaryContainer,
      height: 72,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontWeight: FontWeight.w700, color: colors.onSurface),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.surfaceContainerLow,
      indicatorColor: colors.secondaryContainer,
      labelType: NavigationRailLabelType.all,
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const BackGlyph(),
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant),
    dialogTheme: DialogThemeData(
      backgroundColor: glass.core,
      shape: GlassBorder.of(glass),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: glass.core,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: glass.border),
      ),
    ),
    drawerTheme: DrawerThemeData(backgroundColor: glass.core),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: glass.tile,
      contentTextStyle: TextStyle(color: glass.text, fontFamily: 'Nunito'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: glass.border),
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: primary,
      unselectedLabelColor: glass.muted,
      indicatorColor: primary,
      dividerColor: glass.border,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

/// Pages are see-through, so two of them must never overlap in a transition.
class _InstantPages extends PageTransitionsBuilder {
  const _InstantPages();
  @override
  Duration get transitionDuration => Duration.zero;
  @override
  Duration get reverseTransitionDuration => Duration.zero;
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

/// The way back, drawn as a rimmed disc so it reads as a button at a glance.
class BackGlyph extends StatelessWidget {
  const BackGlyph({super.key, this.icon = Icons.arrow_back});
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox.square(
      dimension: 24,
      child: OverflowBox(
        maxWidth: 36,
        maxHeight: 36,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.primary.withValues(alpha: .16),
            border: Border.all(color: colors.primary, width: 1.6),
          ),
          child: SizedBox.square(
            dimension: 36,
            child: Icon(icon, size: 21, color: colors.primary),
          ),
        ),
      ),
    );
  }
}
