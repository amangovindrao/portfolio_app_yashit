import 'package:flutter/widgets.dart';

/// Elevation + shadow tokens. Shadows are soft and diffuse for a premium,
/// floating feel rather than harsh Material drop shadows.
abstract final class Elevations {
  Elevations._();

  static const double level0 = 0;
  static const double level1 = 1;
  static const double level2 = 3;
  static const double level3 = 6;
  static const double level4 = 12;
  static const double level5 = 24;

  static List<BoxShadow> soft({
    Color color = const Color(0x1A000000),
    double blur = 24,
    Offset offset = const Offset(0, 8),
  }) => [BoxShadow(color: color, blurRadius: blur, offset: offset)];

  static List<BoxShadow> get card => soft();

  static List<BoxShadow> get floating => [
    const BoxShadow(
      color: Color(0x14000000),
      blurRadius: 40,
      offset: Offset(0, 16),
    ),
    const BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];
}
