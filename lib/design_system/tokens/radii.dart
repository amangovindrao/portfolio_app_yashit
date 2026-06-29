import 'package:flutter/widgets.dart';

/// Corner-radius scale. Glass/liquid surfaces favour larger, softer radii.
abstract final class Radii {
  Radii._();

  static const double none = 0;
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double xxl = 36;
  static const double pill = 999;

  /// Default radius for glassmorphic surfaces.
  static const double glass = xl;

  static BorderRadius all(double r) => BorderRadius.circular(r);
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius sheet = BorderRadius.vertical(
    top: Radius.circular(xxl),
  );
  static const BorderRadius glassCard = BorderRadius.all(
    Radius.circular(glass),
  );
}
