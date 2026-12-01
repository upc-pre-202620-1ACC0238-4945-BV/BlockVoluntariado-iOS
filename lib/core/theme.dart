import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Official BlockVoluntariado color palette aligned with the project report
/// and configured for Flat UI / iOS San Francisco typography.
class BvColors {
  static const Color blue = Color(0xFF014F92);
  static const Color electricBlue = Color(0xFF0866C6);
  static const Color orange = Color(0xFFFE6802);
  static const Color ink = Color(0xFF17202A);
  static const Color white = Color(0xFFFFFFFF);
  static const Color canvas = Color(0xFFF5F7FA);
  static const Color mutedText = Color(0xFF667085);
  static const Color border = Color(0xFFD9E1E8);
  static const Color darkBg = Color(0xFF0B1220);
  static const Color darkCard = Color(0xFF141F33);
  static const Color darkBorder = Color(0xFF283548);
  static const Color darkText = Color(0xFFEAF0F7);
  static const Color darkMuted = Color(0xFFA8B3C2);
  static const Color success = Color(0xFF15803D);
}

class MaterialTheme {
  final TextTheme textTheme;

  const MaterialTheme(this.textTheme);

  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: BvColors.blue,
      surfaceTint: BvColors.blue,
      onPrimary: BvColors.white,
      primaryContainer: Color(0xFFD6E6F7),
      onPrimaryContainer: Color(0xFF00294D),
      secondary: BvColors.orange,
      onSecondary: BvColors.white,
      secondaryContainer: Color(0xFFFFE0CC),
      onSecondaryContainer: Color(0xFF5A2300),
      tertiary: BvColors.electricBlue,
      onTertiary: BvColors.white,
      tertiaryContainer: Color(0xFFE4E8EE),
      onTertiaryContainer: BvColors.ink,
      error: Color(0xFFDC2626),
      onError: BvColors.white,
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF7F1D1D),
      surface: BvColors.white,
      onSurface: BvColors.ink,
      onSurfaceVariant: BvColors.mutedText,
      outline: Color(0xFF98A2B3),
      outlineVariant: BvColors.border,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: BvColors.ink,
      onInverseSurface: BvColors.canvas,
      inversePrimary: Color(0xFF9CC9FF),
      surfaceDim: Color(0xFFDDE3EA),
      surfaceBright: BvColors.white,
      surfaceContainerLowest: BvColors.white,
      surfaceContainerLow: BvColors.canvas,
      surfaceContainer: Color(0xFFEEF2F6),
      surfaceContainerHigh: Color(0xFFE7ECF1),
      surfaceContainerHighest: Color(0xFFE1E7ED),
    );
  }

  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF9CC9FF),
      surfaceTint: Color(0xFF9CC9FF),
      onPrimary: Color(0xFF00315C),
      primaryContainer: BvColors.blue,
      onPrimaryContainer: Color(0xFFD3E4FF),
      secondary: Color(0xFFFF8A4C),
      onSecondary: Color(0xFF3A1500),
      secondaryContainer: Color(0xFFB84A00),
      onSecondaryContainer: Color(0xFFFFDBC8),
      tertiary: Color(0xFF70B0FF),
      onTertiary: Color(0xFF002855),
      tertiaryContainer: Color(0xFF283548),
      onTertiaryContainer: Color(0xFFD9E1EC),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: BvColors.darkCard,
      onSurface: BvColors.darkText,
      onSurfaceVariant: BvColors.darkMuted,
      outline: Color(0xFF6B7A8D),
      outlineVariant: BvColors.darkBorder,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: BvColors.darkText,
      onInverseSurface: BvColors.darkBg,
      inversePrimary: BvColors.blue,
      surfaceDim: BvColors.darkBg,
      surfaceBright: Color(0xFF2A3541),
      surfaceContainerLowest: Color(0xFF0A1118),
      surfaceContainerLow: BvColors.darkBg,
      surfaceContainer: BvColors.darkCard,
      surfaceContainerHigh: Color(0xFF222D39),
      surfaceContainerHighest: Color(0xFF2D3844),
    );
  }

  ThemeData light() => theme(lightScheme());
  ThemeData dark() => theme(darkScheme());

  ThemeData theme(ColorScheme colorScheme) {
    final baseText = textTheme.apply(
      fontFamily: '.SF Pro Text',
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      fontFamily: '.SF Pro Text',
      scaffoldBackgroundColor:
          colorScheme.brightness == Brightness.light ? BvColors.canvas : BvColors.darkBg,
      canvasColor: colorScheme.surfaceContainerLow,
      cupertinoOverrideTheme: CupertinoThemeData(
        brightness: colorScheme.brightness,
        primaryColor: colorScheme.primary,
        scaffoldBackgroundColor:
            colorScheme.brightness == Brightness.light ? BvColors.canvas : BvColors.darkBg,
      ),
      textTheme: baseText.copyWith(
        headlineMedium: baseText.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
        titleLarge: baseText.titleLarge?.copyWith(fontWeight: FontWeight.w600),
        titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        titleSmall: baseText.titleSmall?.copyWith(fontWeight: FontWeight.w500),
        bodyLarge: baseText.bodyLarge?.copyWith(fontWeight: FontWeight.w400),
        bodyMedium: baseText.bodyMedium?.copyWith(fontWeight: FontWeight.w400),
        labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: TextStyle(
          fontFamily: '.SF Pro Text',
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
        shape: Border(
          bottom: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 0.5,
        space: 0.5,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.outlineVariant, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          minimumSize: const Size.fromHeight(44),
          side: BorderSide(color: colorScheme.outlineVariant, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
        ),
      ),
    );
  }
}
