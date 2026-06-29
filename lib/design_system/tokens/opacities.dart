/// Opacity scale for layering, disabled states and glass surfaces.
abstract final class Opacities {
  Opacities._();

  static const double transparent = 0;
  static const double faint = 0.04;
  static const double subtle = 0.08;
  static const double low = 0.16;
  static const double medium = 0.32;
  static const double high = 0.64;
  static const double strong = 0.80;
  static const double opaque = 1;

  static const double disabled = 0.38;
  static const double glassFill = 0.12;
  static const double glassBorder = 0.18;
}
