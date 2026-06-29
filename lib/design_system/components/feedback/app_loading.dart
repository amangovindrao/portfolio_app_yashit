import 'package:flutter/material.dart';

import '../../tokens/spacing.dart';

/// Generic, theme-aware loading indicator. Use everywhere instead of bespoke
/// spinners so loading UX is consistent.
class AppLoading extends StatelessWidget {
  const AppLoading({this.label, this.size = 28, super.key});

  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: const CircularProgressIndicator(strokeWidth: 2.5),
          ),
          if (label != null) ...[
            const SizedBox(height: Spacing.md),
            Text(label!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// Full-screen overlay variant for blocking operations.
class AppLoadingOverlay extends StatelessWidget {
  const AppLoadingOverlay({this.label, super.key});
  final String? label;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withValues(alpha: 0.25),
      child: AppLoading(label: label),
    );
  }
}
