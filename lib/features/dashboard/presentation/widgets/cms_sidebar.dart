import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/tokens/radii.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../cms_sections.dart';
import '../controllers/dashboard_controller.dart';

/// The glass navigation sidebar for the CMS shell. Sections are grouped
/// (content · growth · system) from the [CmsSection] registry, so the nav is
/// data-driven — adding a section to the enum adds it here automatically.
class CmsSidebar extends ConsumerWidget {
  const CmsSidebar({this.onSelect, super.key});

  /// Called after a selection (used by the phone drawer to close itself).
  final VoidCallback? onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeSectionProvider);
    final workspace = ref.watch(activeWorkspaceProvider);

    return Container(
      width: 264,
      padding: const EdgeInsets.symmetric(
        horizontal: Spacing.sm,
        vertical: Spacing.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(Spacing.sm),
            child: Row(
              children: [
                Icon(
                  Icons.dashboard_customize_rounded,
                  color: context.colors.primary,
                ),
                const SizedBox(width: Spacing.sm),
                Text(
                  AppConstants.appName,
                  style: context.textStyles.titleMedium,
                ),
              ],
            ),
          ),
          if (workspace != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
              child: _WorkspaceSwitcher(activeName: workspace.name),
            ),
          const SizedBox(height: Spacing.md),
          Expanded(
            child: ListView(
              children: [
                _group(context, ref, active, 'CONTENT', CmsSection.primary),
                _group(context, ref, active, 'GROWTH', CmsSection.growth),
                _group(context, ref, active, 'SYSTEM', CmsSection.system),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _group(
    BuildContext context,
    WidgetRef ref,
    CmsSection active,
    String label,
    List<CmsSection> sections,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.sm,
            Spacing.md,
            Spacing.sm,
            Spacing.xs,
          ),
          child: Text(
            label,
            style: context.textStyles.labelSmall?.copyWith(
              letterSpacing: 1.2,
              color: context.colors.onSurface.withValues(alpha: 0.4),
            ),
          ),
        ),
        for (final section in sections)
          _NavTile(
            section: section,
            selected: section == active,
            onTap: () {
              ref.read(activeSectionProvider.notifier).state = section;
              onSelect?.call();
            },
          ),
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final CmsSection section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? context.colors.primary
        : context.colors.onSurface.withValues(alpha: 0.75);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected
            ? context.colors.primary.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: Radii.all(Radii.sm),
        child: InkWell(
          borderRadius: Radii.all(Radii.sm),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.sm,
              vertical: Spacing.sm,
            ),
            child: Row(
              children: [
                Icon(section.icon, size: 20, color: color),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(
                    section.label,
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
                if (!section.isLive)
                  Icon(
                    Icons.circle,
                    size: 6,
                    color: context.colors.onSurface.withValues(alpha: 0.2),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tappable workspace name that opens a menu to switch between the user's
/// workspaces — the core of multi-tenant navigation.
class _WorkspaceSwitcher extends ConsumerWidget {
  const _WorkspaceSwitcher({required this.activeName});
  final String activeName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workspaces = ref.watch(workspacesProvider).valueOrNull ?? const [];
    return PopupMenuButton<String>(
      tooltip: 'Switch workspace',
      onSelected: (id) =>
          ref.read(activeWorkspaceIdProvider.notifier).select(id),
      itemBuilder: (context) => [
        for (final w in workspaces)
          PopupMenuItem<String>(
            value: w.id,
            child: Row(
              children: [
                const Icon(Icons.workspaces_rounded, size: 18),
                const SizedBox(width: Spacing.sm),
                Expanded(child: Text(w.name)),
                Text(
                  w.role.label,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: context.colors.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
      ],
      child: Row(
        children: [
          Flexible(
            child: Text(
              activeName,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelMedium?.copyWith(
                color: context.colors.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ),
          const Icon(Icons.unfold_more_rounded, size: 16),
        ],
      ),
    );
  }
}
