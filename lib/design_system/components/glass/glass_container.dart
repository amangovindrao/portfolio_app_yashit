import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/radii.dart';

/// A reusable glassmorphic surface: backdrop blur + translucent tint + hairline
/// border. Reads glass tokens from the active theme so it adapts to every
/// variant automatically.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = Radii.glassCard,
    this.blur,
    this.tint,
    this.border = true,
    this.width,
    this.height,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final double? blur;
  final Color? tint;
  final bool border;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final glass =
        Theme.of(context).extension<AppGlassTheme>() ?? AppGlassTheme.fallback;
    final sigma = blur ?? glass.glassBlur;

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: Container(
          width: width,
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: tint ?? glass.glassTint,
            borderRadius: borderRadius,
            border: border
                ? Border.all(color: glass.glassBorder, width: 1)
                : null,
          ),
          child: child,
        ),
      ),
    );
  }
}
