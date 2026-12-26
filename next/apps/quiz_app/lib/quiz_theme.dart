import 'package:flutter/material.dart';

ThemeData quizTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  Color tone(int light, int night) => Color(dark ? night : light);
  // The night palette follows Kotopedia: golden actions and cream text
  // on deep blue panels with a visible rim.
  final primary = tone(0xff105e98, 0xffffc857);
  final colors =
      ColorScheme.fromSeed(seedColor: primary, brightness: brightness).copyWith(
        primary: primary,
        secondary: tone(0xff3d6187, 0xffffe0a0),
        onSecondary: tone(0xffffffff, 0xff2a1c00),
        tertiary: tone(0xff276738, 0xff7fd9a8),
        onTertiary: tone(0xffffffff, 0xff06301d),
        tertiaryContainer: tone(0xffdcf3df, 0xff17493a),
        onTertiaryContainer: tone(0xff143c23, 0xffc9f5dd),
        onPrimary: tone(0xffffffff, 0xff2a1c00),
        primaryContainer: tone(0xffd4eaff, 0xff5c4410),
        onPrimaryContainer: tone(0xff103c64, 0xffffeab8),
        secondaryContainer: tone(0xffd9ecff, 0xff6b5012),
        onSecondaryContainer: tone(0xff133e65, 0xfffff0d9),
        surface: tone(0xfff1f6fc, 0xff0f1d33),
        surfaceContainerLowest: tone(0xffffffff, 0xff0b1627),
        surfaceContainerLow: tone(0xffffffff, 0xff162845),
        surfaceContainer: tone(0xffe9f2ff, 0xff1c3254),
        surfaceContainerHigh: tone(0xffdbeaf9, 0xff244066),
        surfaceContainerHighest: tone(0xffcdddf0, 0xff2e4d79),
        onSurface: tone(0xff102038, 0xfffff3e0),
        onSurfaceVariant: tone(0xff415c79, 0xffd9cdb8),
        outline: tone(0xff6f8399, 0xff7f9cc9),
        outlineVariant: tone(0xffcddcec, 0xff3d5c8c),
      );
  final rim = dark ? 1.6 : 1.0;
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
        fontWeight: FontWeight.w600,
      ),
    ),
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? colors.surfaceContainerLow : colors.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      shape: dark
          ? RoundedRectangleBorder(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
              side: BorderSide(color: colors.outlineVariant, width: rim),
            )
          : null,
      titleTextStyle: text.titleLarge!.copyWith(
        fontWeight: FontWeight.w800,
        fontSize: 21,
      ),
      iconTheme: IconThemeData(color: primary),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.outlineVariant, width: rim),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceContainerLow,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(22)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(color: colors.outlineVariant, width: rim),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surfaceContainerLow,
      selectedColor: colors.secondaryContainer,
      checkmarkColor: colors.onSecondaryContainer,
      side: BorderSide(color: colors.outlineVariant, width: rim),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(48, 44)),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant, width: rim),
      ),
      elevation: 3,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colors.surfaceContainerLow,
      indicatorColor: dark ? colors.primary : colors.secondaryContainer,
      height: 72,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontWeight: FontWeight.w700, color: colors.onSurface),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colors.surfaceContainerLow,
      indicatorColor: dark ? colors.primary : colors.secondaryContainer,
      labelType: NavigationRailLabelType.all,
    ),
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const BackGlyph(),
    ),
    tabBarTheme: TabBarThemeData(
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      labelStyle: const TextStyle(
        fontFamily: 'Nunito',
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: dark ? colors.primary : null,
      foregroundColor: dark ? colors.onPrimary : null,
      shape: const StadiumBorder(),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(color: colors.outlineVariant, width: rim),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        side: BorderSide(color: colors.outlineVariant, width: rim),
      ),
    ),
    dividerTheme: DividerThemeData(color: colors.outlineVariant),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 44),
        shape: const StadiumBorder(),
        side: BorderSide(color: colors.outline, width: rim),
      ),
    ),
  );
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
