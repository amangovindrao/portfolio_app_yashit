import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/extensions/date_extensions.dart';
import '../../../../design_system/components/feedback/app_loading.dart';
import '../../../../design_system/components/feedback/empty_state.dart';
import '../../../../design_system/components/glass/glass_container.dart';
import '../../../../design_system/theme/app_theme_extension.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../domain/dashboard_stats.dart';
import '../controllers/dashboard_controller.dart';
import '../widgets/stat_card.dart';

/// Home dashboard. Every figure is computed live from Supabase
/// (see [DashboardRepository]); there are no hardcoded values.
class HomeDashboardPage extends ConsumerWidget {
  const HomeDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);

    return RefreshIndicator(
      onRefresh: () => ref.refresh(dashboardStatsProvider.future),
      child: statsAsync.when(
        loading: () => const AppLoading(label: 'Loading your workspace…'),
        error: (e, _) => EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load dashboard',
          message: '$e',
          action: FilledButton(
            onPressed: () => ref.invalidate(dashboardStatsProvider),
            child: const Text('Retry'),
          ),
        ),
        data: (stats) => _DashboardBody(stats: stats),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  const _DashboardBody({required this.stats});
  final DashboardStats stats;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final crossAxisCount = context.responsive<int>(
      phone: 2,
      tablet: 3,
      desktop: 4,
    );
    final glass =
        Theme.of(context).extension<AppGlassTheme>() ?? AppGlassTheme.fallback;

    final cards = <Widget>[
      StatCard(
        label: 'Profile completion',
        value: '${stats.profileCompletion}%',
        icon: Icons.account_circle_rounded,
        progress: stats.profileCompletion / 100,
      ),
      StatCard(
        label: 'Portfolio score',
        value: '${stats.portfolioScore}',
        caption: '/ 100',
        icon: Icons.auto_graph_rounded,
        progress: stats.portfolioScore / 100,
        accent: glass.success,
      ),
      StatCard(
        label: 'SEO score',
        value: '${stats.seoScore}',
        caption: '/ 100',
        icon: Icons.travel_explore_rounded,
        progress: stats.seoScore / 100,
      ),
      StatCard(
        label: 'GEO score',
        value: '${stats.geoScore}',
        caption: '/ 100',
        icon: Icons.auto_awesome_rounded,
        progress: stats.geoScore / 100,
        accent: glass.warning,
      ),
      StatCard(
        label: 'Visitors today',
        value: '${stats.visitorsToday}',
        icon: Icons.today_rounded,
      ),
      StatCard(
        label: 'Visitors (7d)',
        value: '${stats.visitorsWeek}',
        icon: Icons.calendar_view_week_rounded,
      ),
      StatCard(
        label: 'Visitors (30d)',
        value: '${stats.visitorsMonth}',
        icon: Icons.calendar_month_rounded,
      ),
      StatCard(
        label: 'Resume downloads',
        value: '${stats.resumeDownloads}',
        icon: Icons.download_rounded,
      ),
      StatCard(
        label: 'Projects',
        value: '${stats.totalProjects}',
        caption: '${stats.publishedProjects} live',
        icon: Icons.rocket_launch_rounded,
      ),
      StatCard(
        label: 'Featured',
        value: '${stats.featuredProjects}',
        caption: '${stats.draftProjects} drafts',
        icon: Icons.star_rounded,
      ),
      StatCard(
        label: 'Skills',
        value: '${stats.totalSkills}',
        icon: Icons.bolt_rounded,
      ),
      StatCard(
        label: 'Certificates',
        value: '${stats.totalCertificates}',
        icon: Icons.verified_rounded,
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(Spacing.lg),
      children: [
        Text('Overview', style: context.textStyles.headlineSmall),
        const SizedBox(height: Spacing.xs),
        Text(
          'A live snapshot of your portfolio.',
          style: context.textStyles.bodyMedium?.copyWith(
            color: context.colors.onSurface.withValues(alpha: 0.6),
          ),
        ),
        const SizedBox(height: Spacing.lg),
        GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: Spacing.md,
          crossAxisSpacing: Spacing.md,
          childAspectRatio: 1.25,
          children: cards,
        ),
        const SizedBox(height: Spacing.xl),
        Text('Latest activity', style: context.textStyles.titleMedium),
        const SizedBox(height: Spacing.md),
        _ActivityList(entries: stats.recentActivity),
      ],
    );
  }
}

class _ActivityList extends StatelessWidget {
  const _ActivityList({required this.entries});
  final List<ActivityEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const GlassContainer(
        child: Padding(
          padding: EdgeInsets.all(Spacing.md),
          child: Text('No activity yet. Your edits will appear here.'),
        ),
      );
    }
    return GlassContainer(
      padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
      child: Column(
        children: [
          for (final e in entries)
            ListTile(
              dense: true,
              leading: const Icon(Icons.bolt_rounded, size: 18),
              title: Text('${e.action} · ${e.entityTable}'),
              trailing: Text(
                e.createdAt.timeAgo,
                style: context.textStyles.labelSmall,
              ),
            ),
        ],
      ),
    );
  }
}
