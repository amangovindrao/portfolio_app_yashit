import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/failures.dart';
import '../../core/extensions/context_extensions.dart';
import '../../design_system/components/dialogs/confirm_dialog.dart';
import '../../design_system/components/feedback/app_loading.dart';
import '../../design_system/components/feedback/app_snackbar.dart';
import '../../design_system/components/feedback/empty_state.dart';
import '../../design_system/components/glass/glass_container.dart';
import '../../design_system/components/layout/responsive_scaffold.dart';
import '../../design_system/components/sheets/app_sheet.dart';
import '../../design_system/tokens/radii.dart';
import '../../design_system/tokens/spacing.dart';
import '../../features/version_history/presentation/version_history_sheet.dart';
import '../domain/cms_entity.dart';
import '../models/enums.dart';
import '../widgets/cms_action_menu.dart';
import '../widgets/cms_search_bar.dart';
import '../widgets/status_badge.dart';
import 'cms_list_controller.dart';
import 'cms_list_state.dart';

/// Builds the read-only content (title/subtitle/meta) for a list row. The
/// scaffold wraps it with selection, status badge and the action menu.
typedef CmsRowBuilder<T> = Widget Function(BuildContext context, T entity);

/// Builds the create/edit form for an entity (null => create).
typedef CmsEditorBuilder<T> =
    Widget Function(BuildContext context, T? existing);

/// A complete, generic CMS section screen: search, status filters, create,
/// infinite list, bulk actions, per-item lifecycle actions, preview and version
/// history — all wired to a [CmsListController]. New sections only supply a row
/// builder and an editor builder. This is the same DRY principle as the
/// repository/controller layers, applied to the screen.
class CmsListScaffold<T extends CmsEntity> extends ConsumerStatefulWidget {
  const CmsListScaffold({
    required this.provider,
    required this.tableName,
    required this.title,
    required this.addLabel,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.rowBuilder,
    required this.editorBuilder,
    this.searchHint = 'Search…',
    super.key,
  });

  final AsyncNotifierProvider<CmsListController<T>, CmsListState<T>> provider;
  final String tableName;
  final String title;
  final String addLabel;
  final IconData emptyIcon;
  final String emptyTitle;
  final String searchHint;
  final CmsRowBuilder<T> rowBuilder;
  final CmsEditorBuilder<T> editorBuilder;

  @override
  ConsumerState<CmsListScaffold<T>> createState() => _CmsListScaffoldState<T>();
}

class _CmsListScaffoldState<T extends CmsEntity>
    extends ConsumerState<CmsListScaffold<T>> {
  final _scroll = ScrollController();

  CmsListController<T> get _c => ref.read(widget.provider.notifier);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 320) {
        _c.loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openEditor([T? existing]) => AppSheet.show<bool>(
    context,
    builder: (_) => widget.editorBuilder(context, existing),
  );

  Future<void> _report(Future<Failure?> future) async {
    final failure = await future;
    if (!mounted || failure == null) return;
    AppSnackbar.show(context, failure.message, type: AppMessageType.error);
  }

  Future<void> _handle(CmsAction action, T entity) async {
    switch (action) {
      case CmsAction.edit:
        await _openEditor(entity);
      case CmsAction.preview:
        await AppSheet.show<void>(
          context,
          builder: (_) => Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: widget.rowBuilder(context, entity),
          ),
        );
      case CmsAction.versionHistory:
        await AppSheet.show<void>(
          context,
          builder: (_) =>
              VersionHistorySheet(table: widget.tableName, entityId: entity.id),
        );
      case CmsAction.delete:
        final ok = await ConfirmDialog.show(
          context,
          title: 'Delete ${widget.title.toLowerCase()}?',
          message: '"${entity.title}" will be moved to trash.',
          confirmLabel: 'Delete',
          destructive: true,
        );
        if (ok) await _report(_c.delete(entity.id));
      case CmsAction.duplicate:
        await _report(_c.duplicate(entity.id));
      case CmsAction.publish:
        await _report(_c.publish(entity.id));
      case CmsAction.unpublish:
        await _report(_c.unpublish(entity.id));
      case CmsAction.pin:
      case CmsAction.unpin:
        await _report(_c.togglePin(entity));
      case CmsAction.feature:
      case CmsAction.unfeature:
        await _report(_c.toggleFeature(entity));
      case CmsAction.archive:
        await _report(_c.archive(entity.id));
      case CmsAction.restore:
        await _report(_c.restore(entity.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(widget.provider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditor,
        icon: const Icon(Icons.add_rounded),
        label: Text(widget.addLabel),
      ),
      body: ResponsiveContent(
        child: Column(
          children: [
            const SizedBox(height: Spacing.md),
            CmsSearchBar(hint: widget.searchHint, onChanged: _c.search),
            const SizedBox(height: Spacing.sm),
            _StatusFilters(
              selected:
                  state.valueOrNull?.params.statuses ??
                  const {RecordStatus.draft, RecordStatus.active},
              onChanged: _c.setStatuses,
            ),
            if (state.valueOrNull?.isSelectionMode ?? false)
              _BulkBar(
                count: state.valueOrNull!.selectedIds.length,
                onPublish: () => _report(_c.bulkPublish()),
                onArchive: () => _report(_c.bulkArchive()),
                onDelete: () => _report(_c.bulkDelete()),
                onClear: _c.clearSelection,
              ),
            Expanded(
              child: state.when(
                loading: () => const AppLoading(),
                error: (e, _) => EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Could not load ${widget.title.toLowerCase()}',
                  message: '$e',
                  action: FilledButton(
                    onPressed: _c.refresh,
                    child: const Text('Retry'),
                  ),
                ),
                data: (s) => s.items.isEmpty
                    ? EmptyState(
                        icon: widget.emptyIcon,
                        title: widget.emptyTitle,
                        action: FilledButton.icon(
                          onPressed: _openEditor,
                          icon: const Icon(Icons.add_rounded),
                          label: Text(widget.addLabel),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _c.refresh,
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
                            final entity = s.items[i];
                            return _Row<T>(
                              entity: entity,
                              selected: s.selectedIds.contains(entity.id),
                              onToggleSelect: () =>
                                  _c.toggleSelection(entity.id),
                              onTap: () => _openEditor(entity),
                              onAction: (a) => _handle(a, entity),
                              content: widget.rowBuilder(context, entity),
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

class _Row<T extends CmsEntity> extends StatelessWidget {
  const _Row({
    required this.entity,
    required this.selected,
    required this.onToggleSelect,
    required this.onTap,
    required this.onAction,
    required this.content,
  });

  final T entity;
  final bool selected;
  final VoidCallback onToggleSelect;
  final VoidCallback onTap;
  final ValueChanged<CmsAction> onAction;
  final Widget content;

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
                        if (entity.isPinned)
                          const Padding(
                            padding: EdgeInsets.only(right: Spacing.xs),
                            child: Icon(Icons.push_pin_rounded, size: 14),
                          ),
                        if (entity.isFeatured)
                          const Padding(
                            padding: EdgeInsets.only(right: Spacing.xs),
                            child: Icon(
                              Icons.star_rounded,
                              size: 14,
                              color: Colors.amber,
                            ),
                          ),
                        StatusBadge(
                          status: entity.status,
                          visibility: entity.visibility,
                        ),
                      ],
                    ),
                    const SizedBox(height: Spacing.sm),
                    content,
                  ],
                ),
              ),
              CmsActionMenu(entity: entity, onSelected: onAction),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusFilters extends StatelessWidget {
  const _StatusFilters({required this.selected, required this.onChanged});

  final Set<RecordStatus> selected;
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
                    selected.length == entry.value.length &&
                    selected.containsAll(entry.value),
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
