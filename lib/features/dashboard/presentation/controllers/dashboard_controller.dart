import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../data/dashboard_repository.dart';
import '../../domain/dashboard_stats.dart';
import '../cms_sections.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepository(ref.watch(supabaseServiceProvider)),
);

/// Live home-dashboard metrics for the active workspace.
final dashboardStatsProvider = FutureProvider.autoDispose<DashboardStats>((
  ref,
) async {
  final ws = ref.watch(activeWorkspaceIdProvider);
  if (ws == null) return const DashboardStats.empty();
  final result = await ref.watch(dashboardRepositoryProvider).load(ws);
  return result.fold((failure) => throw failure, (stats) => stats);
});

/// The currently selected CMS section in the dashboard shell.
final activeSectionProvider = StateProvider<CmsSection>(
  (ref) => CmsSection.dashboard,
);
