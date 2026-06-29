import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/constants/app_constants.dart';
import '../../design_system/theme/app_theme_extension.dart';
import '../../design_system/tokens/durations.dart';
import '../../design_system/tokens/spacing.dart';

/// Initial route shown while the app resolves session/auth state. Premium,
/// minimal, gradient backdrop with a subtle fade/scale entrance.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = theme.extension<AppGlassTheme>() ?? AppGlassTheme.fallback;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: glass.scaffoldGradient,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                    Icons.dashboard_customize_rounded,
                    size: 64,
                    color: theme.colorScheme.primary,
                  )
                  .animate()
                  .scale(duration: Motion.slow, curve: Curves.easeOutBack)
                  .fadeIn(),
              const SizedBox(height: Spacing.lg),
              Text(
                AppConstants.appName,
                style: theme.textTheme.headlineMedium,
              ).animate().fadeIn(delay: Motion.normal),
              const SizedBox(height: Spacing.xs),
              Text(
                AppConstants.tagline,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ).animate().fadeIn(delay: Motion.moderate),
              const SizedBox(height: Spacing.xxl),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ).animate().fadeIn(delay: Motion.slow),
            ],
          ),
        ),
      ),
    );
  }
}
