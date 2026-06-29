import 'package:flutter/material.dart';

import '../tokens/typography_tokens.dart';

/// Composes a [TextTheme] from the raw [TypeScale] tokens. The font family is
/// injected so themes can re-skin typography without redefining the scale.
abstract final class AppTypography {
  AppTypography._();

  static TextTheme textTheme({required Color color, String? fontFamily}) {
    TextStyle s(
      double size,
      int weight, {
      double height = LineHeights.normal,
      double spacing = LetterSpacings.normal,
    }) => TextStyle(
      fontFamily: fontFamily,
      color: color,
      fontSize: size,
      height: height,
      letterSpacing: spacing,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
    );

    return TextTheme(
      displayLarge: s(
        TypeScale.display,
        FontWeights.bold,
        height: LineHeights.tight,
        spacing: LetterSpacings.tight,
      ),
      headlineLarge: s(
        TypeScale.headlineLg,
        FontWeights.bold,
        height: LineHeights.tight,
      ),
      headlineMedium: s(
        TypeScale.headlineMd,
        FontWeights.semiBold,
        height: LineHeights.snug,
      ),
      headlineSmall: s(
        TypeScale.headlineSm,
        FontWeights.semiBold,
        height: LineHeights.snug,
      ),
      titleLarge: s(TypeScale.titleLg, FontWeights.semiBold),
      titleMedium: s(TypeScale.titleMd, FontWeights.medium),
      titleSmall: s(TypeScale.titleSm, FontWeights.medium),
      bodyLarge: s(
        TypeScale.bodyLg,
        FontWeights.regular,
        height: LineHeights.relaxed,
      ),
      bodyMedium: s(
        TypeScale.bodyMd,
        FontWeights.regular,
        height: LineHeights.relaxed,
      ),
      bodySmall: s(
        TypeScale.bodySm,
        FontWeights.regular,
        height: LineHeights.normal,
      ),
      labelLarge: s(
        TypeScale.label,
        FontWeights.semiBold,
        spacing: LetterSpacings.wide,
      ),
      labelMedium: s(
        TypeScale.label,
        FontWeights.medium,
        spacing: LetterSpacings.wide,
      ),
      labelSmall: s(
        TypeScale.caption,
        FontWeights.medium,
        spacing: LetterSpacings.wide,
      ),
    );
  }
}
