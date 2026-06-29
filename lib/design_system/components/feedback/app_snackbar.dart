import 'package:flutter/material.dart';

import '../../theme/app_theme_extension.dart';
import '../../tokens/radii.dart';
import '../../tokens/spacing.dart';

/// Severity levels for user feedback.
enum AppMessageType { info, success, warning, error }

/// Centralized, generic snackbar helper. Features never build SnackBars by
/// hand — they call [AppSnackbar.show] so styling stays consistent.
abstract final class AppSnackbar {
  AppSnackbar._();

  static void show(
    BuildContext context,
    String message, {
    AppMessageType type = AppMessageType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final theme = Theme.of(context);
    final glass = theme.extension<AppGlassTheme>() ?? AppGlassTheme.fallback;

    final color = switch (type) {
      AppMessageType.info => theme.colorScheme.primary,
      AppMessageType.success => glass.success,
      AppMessageType.warning => glass.warning,
      AppMessageType.error => theme.colorScheme.error,
    };

    final icon = switch (type) {
      AppMessageType.info => Icons.info_outline,
      AppMessageType.success => Icons.check_circle_outline,
      AppMessageType.warning => Icons.warning_amber_rounded,
      AppMessageType.error => Icons.error_outline,
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: theme.colorScheme.surface,
          duration: duration,
          shape: RoundedRectangleBorder(borderRadius: Radii.all(Radii.md)),
          content: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: Spacing.sm),
              Expanded(child: Text(message, style: theme.textTheme.bodyMedium)),
            ],
          ),
        ),
      );
  }
}
