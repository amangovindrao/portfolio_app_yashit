import 'package:flutter/material.dart';

import '../../design_system/tokens/breakpoints.dart';

/// Ergonomic shortcuts over [BuildContext]. Avoids verbose `MediaQuery`/`Theme`
/// lookups throughout the UI.
extension ContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get textStyles => Theme.of(this).textTheme;

  MediaQueryData get mq => MediaQuery.of(this);
  Size get screenSize => MediaQuery.sizeOf(this);
  double get width => MediaQuery.sizeOf(this).width;
  double get height => MediaQuery.sizeOf(this).height;
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);

  bool get isPhone => width < Breakpoints.tablet;
  bool get isTablet =>
      width >= Breakpoints.tablet && width < Breakpoints.desktop;
  bool get isDesktop => width >= Breakpoints.desktop;

  /// Resolves a value by the active breakpoint, falling back to smaller tiers.
  T responsive<T>({required T phone, T? tablet, T? desktop}) {
    if (isDesktop) return desktop ?? tablet ?? phone;
    if (isTablet) return tablet ?? phone;
    return phone;
  }
}
