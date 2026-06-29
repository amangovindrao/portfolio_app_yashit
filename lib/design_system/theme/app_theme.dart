import 'package:flutter/material.dart';

import '../tokens/blur.dart';
import '../tokens/durations.dart';
import '../tokens/radii.dart';
import '../tokens/spacing.dart';
import 'app_theme_extension.dart';
import 'app_typography.dart';
import 'theme_palette.dart';
import 'theme_variant.dart';

/// Builds a complete [ThemeData] from a [ThemePalette]. Because everything is
/// derived from palette *data*, adding or editing a theme never requires
/// touching widget code — satisfying the "data-driven theme engine" goal.
abstract final class AppTheme {
  AppTheme._();

  static ThemeData fromVariant(ThemeVariant variant) =>
      fromPalette(ThemePalette.of(variant));

  static ThemeData fromPalette(ThemePalette p) {
    final colorScheme = ColorScheme(
      brightness: p.brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      secondary: p.secondary,
      onSecondary: p.onPrimary,
      error: p.error,
      onError: Colors.white,
      surface: p.surface,
      onSurface: p.onSurface,
      surfaceContainerHighest: p.surfaceVariant,
      outline: p.outline,
    );

    final textTheme = AppTypography.textTheme(color: p.onSurface);

    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.background,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: p.onSurface,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: p.surface,
        margin: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(borderRadius: Radii.card),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.lg,
            vertical: Spacing.md,
          ),
          shape: RoundedRectangleBorder(borderRadius: Radii.all(Radii.md)),
          textStyle: textTheme.labelLarge,
          animationDuration: Motion.fast,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceVariant.withValues(alpha: 0.6),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Spacing.md,
          vertical: Spacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: Radii.all(Radii.md),
          borderSide: BorderSide(color: p.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: Radii.all(Radii.md),
          borderSide: BorderSide(color: p.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Radii.all(Radii.md),
          borderSide: BorderSide(color: p.primary, width: 1.5),
        ),
      ),
      dividerTheme: DividerThemeData(color: p.outline, thickness: 1, space: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: Radii.sheet),
      ),
      extensions: [
        AppGlassTheme(
          glassTint: p.glassTint,
          glassBorder: p.glassBorder,
          glassBlur: Blurs.glass,
          liquidBlur: Blurs.liquid,
          scaffoldGradient: p.scaffoldGradient,
          success: p.success,
          warning: p.warning,
        ),
      ],
    );
  }
}
