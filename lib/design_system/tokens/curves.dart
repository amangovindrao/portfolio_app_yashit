import 'package:flutter/animation.dart';

/// Animation curve tokens. Spring-like easing for a physical, premium feel.
abstract final class AppCurves {
  AppCurves._();

  static const Curve standard = Curves.easeInOutCubic;
  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve decelerate = Curves.decelerate;
  static const Curve spring = Curves.easeOutBack;
  static const Curve bounce = Curves.elasticOut;
  static const Curve enter = Curves.easeOut;
  static const Curve exit = Curves.easeIn;
}
