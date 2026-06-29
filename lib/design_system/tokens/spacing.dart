/// Spacing scale (8pt grid). Use these everywhere instead of literal numbers.
abstract final class Spacing {
  Spacing._();

  static const double none = 0;
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
  static const double huge = 96;
}

/// Standard page / section gutters per device tier.
abstract final class Gutters {
  Gutters._();
  static const double phone = Spacing.md;
  static const double tablet = Spacing.xl;
  static const double desktop = Spacing.xxl;
}
