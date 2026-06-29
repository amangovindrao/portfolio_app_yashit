/// Raw typography tokens (sizes, weights, line-heights, tracking).
///
/// Concrete [TextStyle]s are composed in `app_typography.dart` so themes can
/// re-map the font family without touching the scale.
abstract final class TypeScale {
  TypeScale._();

  // Font sizes (logical px)
  static const double display = 57;
  static const double headlineLg = 40;
  static const double headlineMd = 32;
  static const double headlineSm = 28;
  static const double titleLg = 22;
  static const double titleMd = 18;
  static const double titleSm = 16;
  static const double bodyLg = 16;
  static const double bodyMd = 14;
  static const double bodySm = 12;
  static const double label = 12;
  static const double caption = 11;
}

abstract final class FontWeights {
  FontWeights._();
  static const int regular = 400;
  static const int medium = 500;
  static const int semiBold = 600;
  static const int bold = 700;
}

abstract final class LineHeights {
  LineHeights._();
  static const double tight = 1.1;
  static const double snug = 1.25;
  static const double normal = 1.4;
  static const double relaxed = 1.6;
}

abstract final class LetterSpacings {
  LetterSpacings._();
  static const double tight = -0.5;
  static const double normal = 0;
  static const double wide = 0.5;
}
