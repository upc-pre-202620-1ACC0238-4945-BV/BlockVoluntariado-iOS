import "package:flutter/material.dart";

class MaterialTheme {
  final TextTheme textTheme;

  const MaterialTheme(this.textTheme);

  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff014f92),
      surfaceTint: Color(0xff014f92),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xffd6e6f7),
      onPrimaryContainer: Color(0xff00294d),
      secondary: Color(0xfffe6802),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xffffe0cc),
      onSecondaryContainer: Color(0xff5a2300),
      tertiary: Color(0xff667085),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xffe4e8ee),
      onTertiaryContainer: Color(0xff17202a),
      error: Color(0xffdc2626),
      onError: Color(0xffffffff),
      errorContainer: Color(0xfffee2e2),
      onErrorContainer: Color(0xff7f1d1d),
      surface: Color(0xffffffff),
      onSurface: Color(0xff17202a),
      onSurfaceVariant: Color(0xff667085),
      outline: Color(0xff98a2b3),
      outlineVariant: Color(0xffd9e1e8),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff17202a),
      onInverseSurface: Color(0xfff5f7fa),
      inversePrimary: Color(0xff9cc9ff),
      surfaceDim: Color(0xffdde3ea),
      surfaceBright: Color(0xffffffff),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff5f7fa),
      surfaceContainer: Color(0xffeef2f6),
      surfaceContainerHigh: Color(0xffe7ecf1),
      surfaceContainerHighest: Color(0xffe1e7ed),
    );
  }

  ThemeData light() {
    return theme(lightScheme());
  }

  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xff9cc9ff),
      surfaceTint: Color(0xff9cc9ff),
      onPrimary: Color(0xff00315c),
      primaryContainer: Color(0xff014f92),
      onPrimaryContainer: Color(0xffd3e4ff),
      secondary: Color(0xffff8a4c),
      onSecondary: Color(0xff3a1500),
      secondaryContainer: Color(0xffb84a00),
      onSecondaryContainer: Color(0xffffdbc8),
      tertiary: Color(0xffb4bdcb),
      onTertiary: Color(0xff212a36),
      tertiaryContainer: Color(0xff384352),
      onTertiaryContainer: Color(0xffd9e1ec),
      error: Color(0xffffb4ab),
      onError: Color(0xff690005),
      errorContainer: Color(0xff93000a),
      onErrorContainer: Color(0xffffdad6),
      surface: Color(0xff0f1720),
      onSurface: Color(0xffe6ebf1),
      onSurfaceVariant: Color(0xffa8b3c2),
      outline: Color(0xff6b7a8d),
      outlineVariant: Color(0xff2e3a48),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffe6ebf1),
      onInverseSurface: Color(0xff17202a),
      inversePrimary: Color(0xff014f92),
      surfaceDim: Color(0xff0f1720),
      surfaceBright: Color(0xff2a3541),
      surfaceContainerLowest: Color(0xff0a1118),
      surfaceContainerLow: Color(0xff141d27),
      surfaceContainer: Color(0xff18222d),
      surfaceContainerHigh: Color(0xff222d39),
      surfaceContainerHighest: Color(0xff2d3844),
    );
  }

  ThemeData dark() {
    return theme(darkScheme());
  }

  ThemeData theme(ColorScheme colorScheme) => ThemeData(
        useMaterial3: true,
        brightness: colorScheme.brightness,
        colorScheme: colorScheme,
        textTheme: textTheme.apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        ),
        scaffoldBackgroundColor: colorScheme.surface,
        canvasColor: colorScheme.surface,
        dividerTheme: DividerThemeData(
          color: colorScheme.outlineVariant,
        ),
    
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.secondary,
            foregroundColor: colorScheme.onSecondary,
            minimumSize: const Size.fromHeight(50),
          ),
        ),
      );

  
  List<ExtendedColor> get extendedColors => [
        ExtendedColor(
          seed: const Color(0xff16a34a),
          value: const Color(0xff16a34a),
          light: _successLight,
          lightHighContrast: _successLight,
          lightMediumContrast: _successLight,
          dark: _successDark,
          darkHighContrast: _successDark,
          darkMediumContrast: _successDark,
        ),
        ExtendedColor(
          seed: const Color(0xfff59e0b),
          value: const Color(0xfff59e0b),
          light: _warningLight,
          lightHighContrast: _warningLight,
          lightMediumContrast: _warningLight,
          dark: _warningDark,
          darkHighContrast: _warningDark,
          darkMediumContrast: _warningDark,
        ),
      ];

  static const ColorFamily _successLight = ColorFamily(
    color: Color(0xff16a34a),
    onColor: Color(0xffffffff),
    colorContainer: Color(0xffdcfce7),
    onColorContainer: Color(0xff14532d),
  );

  static const ColorFamily _successDark = ColorFamily(
    color: Color(0xff4ade80),
    onColor: Color(0xff052e16),
    colorContainer: Color(0xff166534),
    onColorContainer: Color(0xffdcfce7),
  );

  static const ColorFamily _warningLight = ColorFamily(
    color: Color(0xfff59e0b),
    onColor: Color(0xff17202a),
    colorContainer: Color(0xfffef3c7),
    onColorContainer: Color(0xff78350f),
  );

  static const ColorFamily _warningDark = ColorFamily(
    color: Color(0xfffbbf24),
    onColor: Color(0xff3a2600),
    colorContainer: Color(0xff92400e),
    onColorContainer: Color(0xfffef3c7),
  );
}

class ExtendedColor {
  final Color seed, value;
  final ColorFamily light;
  final ColorFamily lightHighContrast;
  final ColorFamily lightMediumContrast;
  final ColorFamily dark;
  final ColorFamily darkHighContrast;
  final ColorFamily darkMediumContrast;

  const ExtendedColor({
    required this.seed,
    required this.value,
    required this.light,
    required this.lightHighContrast,
    required this.lightMediumContrast,
    required this.dark,
    required this.darkHighContrast,
    required this.darkMediumContrast,
  });
}

class ColorFamily {
  const ColorFamily({
    required this.color,
    required this.onColor,
    required this.colorContainer,
    required this.onColorContainer,
  });

  final Color color;
  final Color onColor;
  final Color colorContainer;
  final Color onColorContainer;
}