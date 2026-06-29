import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../design_system/components/dialogs/confirm_dialog.dart';
import '../../../../design_system/components/feedback/app_loading.dart';
import '../../../../design_system/components/feedback/app_snackbar.dart';
import '../../../../design_system/components/feedback/empty_state.dart';
import '../../../../design_system/components/layout/responsive_scaffold.dart';
import '../../../../design_system/components/sheets/app_sheet.dart';
import '../../../../design_system/tokens/spacing.dart';
import '../../../../shared/models/enums.dart';
import '../../../../shared/widgets/cms_action_menu.dart';
import '../../../../shared/widgets/cms_search_bar.dart';
import '../../../version_history/presentation/version_history_sheet.dart';
import '../../domain/entities/project.dart';
import '../controllers/projects_controller.dart';
import '../widgets/project_card.dart';
import '../widgets/project_editor.dart';

/// The Projects CMS screen: search, status filters, create, infinite list,
/// bulk actions and per-item lifecycle actions. The reference implementation
/// every other content section mirrors.
class ProjectsPage extends ConsumerStatefulWidget {
  const ProjectsPage({super.key});

  @override
  ConsumerState<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends ConsumerState<ProjectsPage> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 320) {
      ref.read(projectsControllerProvider.notifier).loadMore();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  ProjectsController get _controller =>
      ref.read(projectsControllerProvider.notifier);

  Future<void> _openEditor([Project? existing]) async {
    await AppSheet.show<bool>(
      context,
      builder: (_) => ProjectEditor(existing: existing),
    );
  }

  Future<void> _handleAction(CmsAction action, Project p) async {
    switch (action) {
      case CmsAction.edit:
        await _openEditor(p);
      case CmsAction.preview:
        await _showPreview(p);
      case CmsAction.versionHistory:
        await AppSheet.show<void>(
          context,
          builder: (_) =>
              VersionHistorySheet(table: 'projects', entityId: p.id),
        );
      case CmsAction.delete:
        final ok = await ConfirmDialog.show(
          context,
          title: 'Delete project?',
          message:
              '"${p.title}" will be moved to trash (soft delete) and hidden '
              'from your portfolio.',
          confirmLabel: 'Delete',
          destructive: true,
        );
        if (ok) await _run(() => _controller.delete(p.id));
      case CmsAction.duplicate:
        await _run(() => _controller.duplicate(p.id));
      case CmsAction.publish:
        await _run(() => _controller.publish(p.id));
      case CmsAction.unpublish:
        await _run(() => _controller.unpublish(p.id));
      case CmsAction.pin:
      case CmsAction.unpin:
        await _run(() => _controller.togglePin(p));
      case CmsAction.feature:
      case CmsAction.unfeature:
        await _run(() => _controller.toggleFeature(p));
      case CmsAction.archive:
        await _run(() => _controller.archive(p.id));
      case CmsAction.restore:
        await _run(() => _controller.restore(p.id));
    }
  }

  Future<void> _run(Future<Failure?> Function() op) async {
    final failure = await op();
    if (!mounted || failure == null) return;
    AppSnackbar.show(context, failure.message, type: AppMessageType.error);
  }

  Future<void> _showPreview(Project p) async {
    await AppSheet.show<void>(
      context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(p.title, style: context.textStyles.titleLarge),
            const SizedBox(height: Spacing.xs),
            if (p.summary.isNotEmpty) Text(p.summary),
            const SizedBox(height: Spacing.md),
            if (p.description.isNotEmpty) Text(p.description),
            const SizedBox(height: Spacing.md),
            if (p.techStack.isNotEmpty)
              Wrap(
                spacing: Spacing.xs,
                children: [for (final t in p.techStack) Chip(label: Text(t))],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(projectsControllerProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditor,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New project'),
      ),
      body: ResponsiveContent(
        child: Column(
          children: [
            const SizedBox(height: Spacing.md),
            CmsSearchBar(
              hint: 'Search projects…',
              onChanged: _controller.search,
            ),
            const SizedBox(height: Spacing.sm),
            _FilterRow(
              params:
                  state.valueOrNull?.params.statuses ??
                  const {RecordStatus.draft, RecordStatus.active},
              onChanged: _controller.setStatuses,
            ),
            if (state.valueOrNull?.isSelectionMode ?? false)
              _BulkBar(
                count: state.valueOrNull!.selectedIds.length,
                onPublish: () => _controller.bulkPublish(),
                onArchive: () => _controller.bulkArchive(),
                onDelete: () => _controller.bulkDelete(),
                onClear: _controller.clearSelection,
              ),
            Expanded(
              child: state.when(
                loading: () => const AppLoading(),
                error: (e, _) => EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load projects',
                  message: '$e',
                  action: FilledButton(
                    onPressed: _controller.refresh,
                    child: const Text('Retry'),
                  ),
                ),
                data: (s) => s.items.isEmpty
                    ? EmptyState(
                        icon: Icons.rocket_launch_rounded,
                        title: 'No projects yet',
                        message: 'Create your first project to get started.',
                        action: FilledButton.icon(
                          onPressed: _openEditor,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New project'),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _controller.refresh,
                        child: ListView.separated(
                          controller: _scroll,
                          padding: const EdgeInsets.only(
                            top: Spacing.sm,
                            bottom: Spacing.huge,
                          ),
                          itemCount: s.items.length + (s.hasMore ? 1 : 0),
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: Spacing.sm),
                          itemBuilder: (context, i) {
                            if (i >= s.items.length) {
                              return const Padding(
                                padding: EdgeInsets.all(Spacing.md),
                                child: AppLoading(size: 20),
                              );
                            }
                            final p = s.items[i];
                            return ProjectCard(
                              project: p,
                              selected: s.selectedIds.contains(p.id),
                              onToggleSelect: () =>
                                  _controller.toggleSelection(p.id),
                              onTap: () => _openEditor(p),
                              onAction: (a) => _handleAction(a, p),
                            );
                          },
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.params, required this.onChanged});

  final Set<RecordStatus> params;
  final ValueChanged<Set<RecordStatus>> onChanged;

  @override
  Widget build(BuildContext context) {
    const options = {
      'Active': {RecordStatus.draft, RecordStatus.active},
      'Drafts': {RecordStatus.draft},
      'Published': {RecordStatus.active},
      'Archived': {RecordStatus.archived},
      'Trash': {RecordStatus.deleted},
    };
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final entry in options.entries)
            Padding(
              padding: const EdgeInsets.only(right: Spacing.xs),
              child: ChoiceChip(
                label: Text(entry.key),
                selected:
                    params.length == entry.value.length &&
                    params.containsAll(entry.value),
                onSelected: (_) => onChanged(entry.value),
              ),
            ),
        ],
      ),
    );
  }
}

class _BulkBar extends StatelessWidget {
  const _BulkBar({
    required this.count,
    required this.onPublish,
    required this.onArchive,
    required this.onDelete,
    required this.onClear,
  });

  final int count;
  final VoidCallback onPublish;
  final VoidCallback onArchive;
  final VoidCallback onDelete;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
      child: Row(
        children: [
          Text('$count selected', style: context.textStyles.labelLarge),
          const Spacer(),
          IconButton(
            tooltip: 'Publish',
            onPressed: onPublish,
            icon: const Icon(Icons.public_rounded),
          ),
          IconButton(
            tooltip: 'Archive',
            onPressed: onArchive,
            icon: const Icon(Icons.archive_rounded),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
          IconButton(
            tooltip: 'Clear',
            onPressed: onClear,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}
