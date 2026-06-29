import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers/app_providers.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/extensions/date_extensions.dart';
import '../../../design_system/components/feedback/app_loading.dart';
import '../../../design_system/components/feedback/empty_state.dart';
import '../../../design_system/tokens/spacing.dart';
import '../data/version_history_repository.dart';
import '../domain/version_snapshot.dart';

final versionHistoryRepositoryProvider = Provider<VersionHistoryRepository>(
  (ref) => VersionHistoryRepository(ref.watch(supabaseServiceProvider)),
);

typedef VersionKey = ({String table, String entityId});

final versionsProvider =
    FutureProvider.family<List<VersionSnapshot>, VersionKey>((ref, key) async {
      final result = await ref
          .watch(versionHistoryRepositoryProvider)
          .list(key.table, key.entityId);
      return result.fold((failure) => throw failure, (list) => list);
    });

/// Lists every saved version of a record (newest first). Each edit adds a new
/// version automatically, so this gives a full audit trail per entity.
class VersionHistorySheet extends ConsumerWidget {
  const VersionHistorySheet({
    required this.table,
    required this.entityId,
    super.key,
  });

  final String table;
  final String entityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(
      versionsProvider((table: table, entityId: entityId)),
    );

    return Padding(
      padding: const EdgeInsets.all(Spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Version history', style: context.textStyles.titleLarge),
          const SizedBox(height: Spacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 420),
            child: async.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(Spacing.xl),
                child: AppLoading(),
              ),
              error: (e, _) => EmptyState(
                icon: Icons.history_toggle_off_rounded,
                title: 'Could not load history',
                message: '$e',
              ),
              data: (versions) => versions.isEmpty
                  ? const EmptyState(
                      icon: Icons.history_rounded,
                      title: 'No versions yet',
                      message: 'Versions are captured each time you save.',
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: versions.length,
                      itemBuilder: (context, i) {
                        final v = versions[i];
                        return ListTile(
                          leading: CircleAvatar(child: Text('${v.version}')),
                          title: Text(v.title),
                          subtitle: Text(v.createdAt.timeAgo),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
