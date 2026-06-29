/// Responsive breakpoints (logical pixels) and layout width constraints.
abstract final class Breakpoints {
  Breakpoints._();

  static const double phone = 0;
  static const double largePhone = 480;
  static const double tablet = 768;
  static const double desktop = 1024;
  static const double largeDesktop = 1440;
  static const double ultraWide = 1920;

  /// Maximum content width so reading lines never get uncomfortably long on
  /// ultra-wide monitors. Content centers beyond this.
  static const double maxContentWidth = 1200;
  static const double maxReadableWidth = 720;
}
