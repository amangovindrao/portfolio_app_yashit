import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/components/glass/glass_container.dart';
import '../../../../design_system/tokens/durations.dart';
import '../../../../design_system/tokens/radii.dart';
import '../../../../design_system/tokens/spacing.dart';

/// A floating glass metric card for the home dashboard. Optional [progress]
/// renders a slim indicator (used for completion/score metrics).
class StatCard extends StatelessWidget {
  const StatCard({
    required this.label,
    required this.value,
    required this.icon,
    this.caption,
    this.progress,
    this.accent,
    super.key,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? caption;
  final double? progress; // 0..1
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? context.colors.primary;
    return GlassContainer(
      padding: const EdgeInsets.all(Spacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(Spacing.sm),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: Radii.all(Radii.sm),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const Spacer(),
              if (caption != null)
                Text(
                  caption!,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: context.colors.onSurface.withValues(alpha: 0.55),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          Text(value, style: context.textStyles.headlineSmall),
          const SizedBox(height: Spacing.xxs),
          Text(
            label,
            style: context.textStyles.bodySmall?.copyWith(
              color: context.colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: Spacing.sm),
            ClipRRect(
              borderRadius: Radii.all(Radii.pill),
              child: LinearProgressIndicator(
                value: progress!.clamp(0, 1),
                minHeight: 6,
                backgroundColor: color.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: Motion.normal).slideY(begin: 0.08, end: 0);
  }
}
