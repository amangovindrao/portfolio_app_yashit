import 'package:flutter/material.dart';

import 'theme_variant.dart';

/// A fully data-driven palette. Everything the [AppTheme] builder needs is
/// described here, so a theme is just *data*. A custom SaaS theme can be
/// constructed from a JSON row in the `themes` table via [ThemePalette.fromMap].
@immutable
class ThemePalette {
  const ThemePalette({
    required this.id,
    required this.label,
    required this.brightness,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.onSurface,
    required this.surfaceVariant,
    required this.outline,
    required this.error,
    required this.success,
    required this.warning,
    required this.glassTint,
    required this.glassBorder,
    required this.scaffoldGradient,
  });

  final String id;
  final String label;
  final Brightness brightness;

  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color background;
  final Color surface;
  final Color onSurface;
  final Color surfaceVariant;
  final Color outline;
  final Color error;
  final Color success;
  final Color warning;

  /// Translucent fill painted over a backdrop blur for glass surfaces.
  final Color glassTint;
  final Color glassBorder;

  /// Soft scaffold background gradient (premium, depth-y feel).
  final List<Color> scaffoldGradient;

  bool get isDark => brightness == Brightness.dark;

  /// Builds a palette from a Supabase `themes` row (custom user themes).
  factory ThemePalette.fromMap(Map<String, dynamic> map) {
    Color c(String key, int fallback) =>
        Color(map[key] is int ? map[key] as int : fallback);
    final isDark = (map['brightness'] as String?) == 'dark';
    return ThemePalette(
      id: map['id'] as String? ?? 'custom',
      label: map['label'] as String? ?? 'Custom',
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: c('primary', 0xFF5B6CFF),
      onPrimary: c('on_primary', 0xFFFFFFFF),
      secondary: c('secondary', 0xFF8C7BFF),
      background: c('background', isDark ? 0xFF0B0D12 : 0xFFF6F7FB),
      surface: c('surface', isDark ? 0xFF14171F : 0xFFFFFFFF),
      onSurface: c('on_surface', isDark ? 0xFFE9EBF2 : 0xFF14171F),
      surfaceVariant: c('surface_variant', isDark ? 0xFF1C2029 : 0xFFEDEFF5),
      outline: c('outline', isDark ? 0xFF2A2F3A : 0xFFD9DCE6),
      error: c('error', 0xFFE5484D),
      success: c('success', 0xFF30A46C),
      warning: c('warning', 0xFFE2A336),
      glassTint: c('glass_tint', isDark ? 0x33FFFFFF : 0x66FFFFFF),
      glassBorder: c('glass_border', isDark ? 0x33FFFFFF : 0x4DFFFFFF),
      scaffoldGradient: [
        c('gradient_start', isDark ? 0xFF0B0D12 : 0xFFF6F7FB),
        c('gradient_end', isDark ? 0xFF11141C : 0xFFEAF0FF),
      ],
    );
  }

  /// Resolves the built-in palette for a [ThemeVariant].
  static ThemePalette of(ThemeVariant variant) => _builtIn[variant]!;

  static final Map<ThemeVariant, ThemePalette> _builtIn = {
    ThemeVariant.glass: const ThemePalette(
      id: 'glass',
      label: 'Glass',
      brightness: Brightness.light,
      primary: Color(0xFF5B6CFF),
      onPrimary: Color(0xFFFFFFFF),
      secondary: Color(0xFF8C7BFF),
      background: Color(0xFFF6F7FB),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF14171F),
      surfaceVariant: Color(0xFFEDEFF5),
      outline: Color(0xFFD9DCE6),
      error: Color(0xFFE5484D),
      success: Color(0xFF30A46C),
      warning: Color(0xFFE2A336),
      glassTint: Color(0x80FFFFFF),
      glassBorder: Color(0x4DFFFFFF),
      scaffoldGradient: [Color(0xFFF7F8FC), Color(0xFFEAF0FF)],
    ),
    ThemeVariant.liquidGlass: const ThemePalette(
      id: 'liquidGlass',
      label: 'Liquid Glass',
      brightness: Brightness.light,
      primary: Color(0xFF00C2D1),
      onPrimary: Color(0xFF002227),
      secondary: Color(0xFF6A8BFF),
      background: Color(0xFFEFF6F8),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF0E1B1F),
      surfaceVariant: Color(0xFFE2EEF1),
      outline: Color(0xFFCBDDE2),
      error: Color(0xFFE5484D),
      success: Color(0xFF30A46C),
      warning: Color(0xFFE2A336),
      glassTint: Color(0x73E6FBFF),
      glassBorder: Color(0x66FFFFFF),
      scaffoldGradient: [Color(0xFFEAF7FA), Color(0xFFDDE9FF)],
    ),
    ThemeVariant.darkGlass: const ThemePalette(
      id: 'darkGlass',
      label: 'Dark Glass',
      brightness: Brightness.dark,
      primary: Color(0xFF7C8CFF),
      onPrimary: Color(0xFF0A0C14),
      secondary: Color(0xFFB39CFF),
      background: Color(0xFF0B0D12),
      surface: Color(0xFF14171F),
      onSurface: Color(0xFFE9EBF2),
      surfaceVariant: Color(0xFF1C2029),
      outline: Color(0xFF2A2F3A),
      error: Color(0xFFFF6369),
      success: Color(0xFF4CC38A),
      warning: Color(0xFFF5C451),
      glassTint: Color(0x1FFFFFFF),
      glassBorder: Color(0x29FFFFFF),
      scaffoldGradient: [Color(0xFF0B0D12), Color(0xFF131826)],
    ),
    ThemeVariant.minimal: const ThemePalette(
      id: 'minimal',
      label: 'Minimal',
      brightness: Brightness.light,
      primary: Color(0xFF111111),
      onPrimary: Color(0xFFFFFFFF),
      secondary: Color(0xFF555555),
      background: Color(0xFFFAFAFA),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF111111),
      surfaceVariant: Color(0xFFF0F0F0),
      outline: Color(0xFFE2E2E2),
      error: Color(0xFFD92D20),
      success: Color(0xFF12B76A),
      warning: Color(0xFFF79009),
      glassTint: Color(0xCCFFFFFF),
      glassBorder: Color(0x1A000000),
      scaffoldGradient: [Color(0xFFFAFAFA), Color(0xFFF2F2F2)],
    ),
    ThemeVariant.professional: const ThemePalette(
      id: 'professional',
      label: 'Professional',
      brightness: Brightness.light,
      primary: Color(0xFF0A66C2),
      onPrimary: Color(0xFFFFFFFF),
      secondary: Color(0xFF155EEF),
      background: Color(0xFFF4F6F9),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF1A2433),
      surfaceVariant: Color(0xFFE8EDF3),
      outline: Color(0xFFD2DAE5),
      error: Color(0xFFD92D20),
      success: Color(0xFF12B76A),
      warning: Color(0xFFF79009),
      glassTint: Color(0x99FFFFFF),
      glassBorder: Color(0x33FFFFFF),
      scaffoldGradient: [Color(0xFFF4F6F9), Color(0xFFE9F0FA)],
    ),
  };
}
