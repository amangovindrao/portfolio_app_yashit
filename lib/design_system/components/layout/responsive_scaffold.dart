import 'package:flutter/material.dart';

import '../../../core/extensions/context_extensions.dart';
import '../../tokens/breakpoints.dart';
import '../../tokens/spacing.dart';

/// Constrains content to a comfortable maximum width and centers it on large
/// screens, while applying device-appropriate gutters. The foundation for
/// consistent responsive layouts across phone → ultra-wide.
class ResponsiveContent extends StatelessWidget {
  const ResponsiveContent({
    required this.child,
    this.maxWidth = Breakpoints.maxContentWidth,
    super.key,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final gutter = context.responsive<double>(
      phone: Gutters.phone,
      tablet: Gutters.tablet,
      desktop: Gutters.desktop,
    );

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: child,
        ),
      ),
    );
  }
}
