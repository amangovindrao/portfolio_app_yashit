import 'package:flutter/material.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/components/glass/glass_container.dart';
import '../../../../design_system/tokens/radii.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../../shared/widgets/cms_action_menu.dart';
import '../../../../shared/widgets/status_badge.dart';
import '../../domain/entities/project.dart';

/// A single project row/card in the Projects list. Interactive (tap to edit),
/// shows lifecycle status, pin/feature markers, tags and the action menu.
class ProjectCard extends StatelessWidget {
  const ProjectCard({
    required this.project,
    required this.onTap,
    required this.onAction,
    required this.selected,
    required this.onToggleSelect,
    super.key,
  });

  final Project project;
  final VoidCallback onTap;
  final ValueChanged<CmsAction> onAction;
  final bool selected;
  final VoidCallback onToggleSelect;

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        onLongPress: onToggleSelect,
        borderRadius: Radii.glassCard,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: selected,
                onChanged: (_) => onToggleSelect(),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: Spacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            project.title.isEmpty ? 'Untitled' : project.title,
                            style: context.textStyles.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (project.isPinned)
                          const Padding(
                            padding: EdgeInsets.only(left: Spacing.xs),
                            child: Icon(Icons.push_pin_rounded, size: 14),
                          ),
                        if (project.isFeatured)
                          const Padding(
                            padding: EdgeInsets.only(left: Spacing.xs),
                            child: Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Colors.amber,
                            ),
                          ),
                      ],
                    ),
                    if (project.summary.isNotEmpty) ...[
                      const SizedBox(height: Spacing.xxs),
                      Text(
                        project.summary,
                        style: context.textStyles.bodySmall?.copyWith(
                          color: context.colors.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: Spacing.sm),
                    Wrap(
                      spacing: Spacing.xs,
                      runSpacing: Spacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(
                          status: project.status,
                          visibility: project.visibility,
                        ),
                        for (final tag in project.tags.take(3))
                          Chip(
                            label: Text(tag),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: Radii.all(Radii.sm),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              CmsActionMenu(entity: project, onSelected: onAction),
            ],
          ),
        ),
      ),
    );
  }
}
