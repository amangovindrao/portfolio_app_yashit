import 'package:flutter/material.dart';

import '../tokens/blur.dart';

/// Carries design-system specific tokens (glass/liquid) on [ThemeData] so any
/// widget can read them via `Theme.of(context).extension<AppGlassTheme>()`.
/// This keeps glass styling data-driven and theme-aware.
@immutable
class AppGlassTheme extends ThemeExtension<AppGlassTheme> {
  const AppGlassTheme({
    required this.glassTint,
    required this.glassBorder,
    required this.glassBlur,
    required this.liquidBlur,
    required this.scaffoldGradient,
    required this.success,
    required this.warning,
  });

  final Color glassTint;
  final Color glassBorder;
  final double glassBlur;
  final double liquidBlur;
  final List<Color> scaffoldGradient;
  final Color success;
  final Color warning;

  @override
  AppGlassTheme copyWith({
    Color? glassTint,
    Color? glassBorder,
    double? glassBlur,
    double? liquidBlur,
    List<Color>? scaffoldGradient,
    Color? success,
    Color? warning,
  }) {
    return AppGlassTheme(
      glassTint: glassTint ?? this.glassTint,
      glassBorder: glassBorder ?? this.glassBorder,
      glassBlur: glassBlur ?? this.glassBlur,
      liquidBlur: liquidBlur ?? this.liquidBlur,
      scaffoldGradient: scaffoldGradient ?? this.scaffoldGradient,
      success: success ?? this.success,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppGlassTheme lerp(covariant AppGlassTheme? other, double t) {
    if (other == null) return this;
    return AppGlassTheme(
      glassTint: Color.lerp(glassTint, other.glassTint, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassBlur: _lerpD(glassBlur, other.glassBlur, t),
      liquidBlur: _lerpD(liquidBlur, other.liquidBlur, t),
      scaffoldGradient: t < 0.5 ? scaffoldGradient : other.scaffoldGradient,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }

  static double _lerpD(double a, double b, double t) => a + (b - a) * t;

  static const AppGlassTheme fallback = AppGlassTheme(
    glassTint: Color(0x80FFFFFF),
    glassBorder: Color(0x4DFFFFFF),
    glassBlur: Blurs.glass,
    liquidBlur: Blurs.liquid,
    scaffoldGradient: [Color(0xFFF7F8FC), Color(0xFFEAF0FF)],
    success: Color(0xFF30A46C),
    warning: Color(0xFFE2A336),
  );
}
