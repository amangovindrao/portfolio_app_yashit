import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../design_system/tokens/spacing.dart';

/// Generic 404 / unknown-route page used by the router's error builder.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({this.uri, super.key});
  final String? uri;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('404', style: theme.textTheme.displayLarge),
            const SizedBox(height: Spacing.sm),
            Text(
              'This page could not be found.',
              style: theme.textTheme.bodyLarge,
            ),
            if (uri != null) ...[
              const SizedBox(height: Spacing.xs),
              Text(uri!, style: theme.textTheme.bodySmall),
            ],
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: () => context.go(AppRoutes.splash),
              child: const Text('Back to start'),
            ),
          ],
        ),
      ),
    );
  }
}
