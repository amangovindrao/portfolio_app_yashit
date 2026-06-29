import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../design_system/components/feedback/app_loading.dart';
import '../../../design_system/components/feedback/empty_state.dart';
import '../../../design_system/components/glass/glass_container.dart';
import '../../../design_system/components/layout/responsive_scaffold.dart';
import '../../../design_system/tokens/spacing.dart';
import '../../../shared/widgets/cms_search_bar.dart';
import '../../dashboard/presentation/controllers/dashboard_controller.dart';
import '../../workspace/presentation/controllers/workspace_controller.dart';
import '../data/search_repository.dart';
import '../domain/search_result.dart';

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepository(ref.watch(supabaseServiceProvider)),
);

/// The live search term (debounced by [CmsSearchBar]).
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider.autoDispose<List<SearchResult>>((
  ref,
) async {
  final term = ref.watch(searchQueryProvider);
  final ws = ref.watch(activeWorkspaceIdProvider);
  if (ws == null || term.trim().isEmpty) return const [];
  final result = await ref.watch(searchRepositoryProvider).search(ws, term);
  return result.fold((failure) => throw failure, (list) => list);
});

/// Global search screen — searches Projects, Skills, Experience, Education,
/// Certificates, Achievements, Blogs and Vault metadata at once.
class SearchPage extends ConsumerWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final term = ref.watch(searchQueryProvider);
    final async = ref.watch(searchResultsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: Spacing.md),
            CmsSearchBar(
              hint: 'Search everything…',
              onChanged: (v) =>
                  ref.read(searchQueryProvider.notifier).state = v,
            ),
            const SizedBox(height: Spacing.sm),
            Expanded(
              child: term.trim().isEmpty
                  ? const EmptyState(
                      icon: Icons.search_rounded,
                      title: 'Search your workspace',
                      message:
                          'Find projects, skills, experience, certificates, '
                          'files and more — instantly.',
                    )
                  : async.when(
                      loading: () => const AppLoading(),
                      error: (e, _) => EmptyState(
                        icon: Icons.error_outline_rounded,
                        title: 'Search failed',
                        message: '$e',
                      ),
                      data: (results) => results.isEmpty
                          ? const EmptyState(
                              icon: Icons.search_off_rounded,
                              title: 'No results',
                            )
                          : _Results(results: results),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.results});
  final List<SearchResult> results;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: Spacing.xl),
      itemCount: results.length,
      separatorBuilder: (_, __) => const SizedBox(height: Spacing.sm),
      itemBuilder: (context, i) {
        final r = results[i];
        return GlassContainer(
          padding: EdgeInsets.zero,
          child: ListTile(
            leading: Icon(r.section.icon, color: context.colors.primary),
            title: Text(r.title),
            subtitle: Text(
              [
                r.section.label,
                if (r.subtitle != null) r.subtitle!,
              ].where((s) => s.trim().isNotEmpty).join(' · '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () =>
                ref.read(activeSectionProvider.notifier).state = r.section,
          ),
        );
      },
    );
  }
}
