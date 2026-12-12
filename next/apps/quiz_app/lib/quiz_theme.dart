import 'package:flutter/material.dart';

ThemeData quizTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  Color tone(int light, int night) => Color(dark ? night : light);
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
    scaffoldBackgroundColor: colors.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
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
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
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
    dividerTheme: DividerThemeData(color: colors.outlineVariant),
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
