import 'package:flutter/material.dart' hide Visibility;

import '../../design_system/theme/app_theme_extension.dart';
import '../../design_system/tokens/radii.dart';
import '../../design_system/tokens/spacing.dart';
import '../models/enums.dart';

/// Small pill conveying a record's lifecycle [RecordStatus] (and optionally its
/// published [Visibility]). Reused in every CMS list row and editor header.
class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, this.visibility, super.key});

  final RecordStatus status;
  final Visibility? visibility;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = theme.extension<AppGlassTheme>() ?? AppGlassTheme.fallback;

    final (label, color) = switch (status) {
      RecordStatus.draft => ('Draft', theme.colorScheme.outline),
      RecordStatus.active =>
        visibility == Visibility.public
            ? ('Published', glass.success)
            : ('Active', theme.colorScheme.primary),
      RecordStatus.archived => ('Archived', glass.warning),
      RecordStatus.deleted => ('Deleted', theme.colorScheme.error),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: Radii.all(Radii.pill),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
