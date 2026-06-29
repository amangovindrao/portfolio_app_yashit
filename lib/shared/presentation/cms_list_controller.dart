import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/error/failures.dart';
import '../domain/cms_entity.dart';
import '../domain/cms_repository.dart';
import '../domain/query_params.dart';
import '../models/enums.dart';
import 'cms_list_state.dart';

/// Generic, reusable list controller powering every CMS section's screen.
///
/// Subclasses only wire a [repository] and a [workspaceId] (read from the
/// active-workspace provider). Search, filtering, sorting, pagination, bulk
/// selection and every lifecycle action are implemented once here — the same
/// DRY principle as [BaseCmsRepository], applied to presentation state.
abstract class CmsListController<T extends CmsEntity>
    extends AsyncNotifier<CmsListState<T>> {
  /// The feature repository (read from a provider in the subclass).
  CmsRepository<T> get repository;

  /// The active workspace id (watch the provider so the list reloads on switch).
  String? get workspaceId;

  /// Sections may override the default query (e.g. a different default sort).
  QueryParams get defaultParams => const QueryParams();

  /// Workspace id captured during [build]; used by post-build mutators so they
  /// never call `ref.watch` outside the build phase.
  String? _ws;

  @override
  Future<CmsListState<T>> build() async {
    final ws = workspaceId; // ref.watch happens here, during build (correct)
    _ws = ws;
    if (ws == null) return CmsListState<T>.empty();
    return _fetch(defaultParams, ws);
  }

  Future<CmsListState<T>> _fetch(QueryParams params, String ws) async {
    final result = await repository.list(ws, params);
    return result.fold(
      (failure) => throw failure,
      (page) => CmsListState<T>(
        items: page.items,
        params: params,
        hasMore: page.hasMore,
        loadingMore: false,
        selectedIds: state.valueOrNull?.selectedIds ?? const {},
      ),
    );
  }

  Future<void> _apply(QueryParams params) async {
    final ws = _ws;
    if (ws == null) return;
    state = AsyncValue<CmsListState<T>>.loading().copyWithPrevious(state);
    state = await AsyncValue.guard(() => _fetch(params, ws));
  }

  // ── Query mutators ──────────────────────────────────────────────────────--
  Future<void> refresh() {
    final current = state.valueOrNull?.params ?? defaultParams;
    return _apply(current.copyWith(page: 0));
  }

  Future<void> search(String query) {
    final current = state.valueOrNull?.params ?? defaultParams;
    return _apply(
      query.trim().isEmpty
          ? current.copyWith(clearSearch: true, page: 0)
          : current.copyWith(search: query.trim(), page: 0),
    );
  }

  Future<void> setStatuses(Set<RecordStatus> statuses) {
    final current = state.valueOrNull?.params ?? defaultParams;
    return _apply(current.copyWith(statuses: statuses, page: 0));
  }

  Future<void> setSort(SortBy sort) {
    final current = state.valueOrNull?.params ?? defaultParams;
    return _apply(current.copyWith(sort: sort, page: 0));
  }

  Future<void> toggleFeaturedFilter() {
    final current = state.valueOrNull?.params ?? defaultParams;
    return _apply(
      current.copyWith(featuredOnly: !current.featuredOnly, page: 0),
    );
  }

  Future<void> loadMore() async {
    final ws = _ws;
    final current = state.valueOrNull;
    if (ws == null ||
        current == null ||
        !current.hasMore ||
        current.loadingMore) {
      return;
    }
    state = AsyncValue.data(current.copyWith(loadingMore: true));

    final next = current.params.copyWith(page: current.params.page + 1);
    final result = await repository.list(ws, next);
    result.fold(
      (failure) =>
          state = AsyncValue.data(current.copyWith(loadingMore: false)),
      (page) => state = AsyncValue.data(
        current.copyWith(
          items: [...current.items, ...page.items],
          params: next,
          hasMore: page.hasMore,
          loadingMore: false,
        ),
      ),
    );
  }

  // ── Selection / bulk ────────────────────────────────────────────────────--
  void toggleSelection(String id) {
    final current = state.valueOrNull;
    if (current == null) return;
    final next = Set<String>.from(current.selectedIds);
    next.contains(id) ? next.remove(id) : next.add(id);
    state = AsyncValue.data(current.copyWith(selectedIds: next));
  }

  void clearSelection() {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data(current.copyWith(selectedIds: const {}));
  }

  Future<Failure?> bulkArchive() =>
      _runBulk({'status': RecordStatus.archived.name});
  Future<Failure?> bulkDelete() => _runBulk({
    'status': RecordStatus.deleted.name,
    'deleted_at': DateTime.now().toUtc().toIso8601String(),
  });
  Future<Failure?> bulkPublish() => _runBulk({
    'status': RecordStatus.active.name,
    'visibility': Visibility.public.name,
  });

  Future<Failure?> _runBulk(Map<String, dynamic> patch) {
    final ws = _ws;
    final current = state.valueOrNull;
    if (ws == null || current == null || current.selectedIds.isEmpty) {
      return Future.value();
    }
    final future = repository.bulkPatch(
      ws,
      current.selectedIds.toList(),
      patch,
    );
    clearSelection();
    return _afterWrite(future);
  }

  // ── Single-record lifecycle actions ─────────────────────────────────────--
  Future<Failure?> createEntity(T entity) =>
      _afterWrite(repository.create(entity));
  Future<Failure?> updateEntity(T entity) =>
      _afterWrite(repository.update(entity));

  Future<Failure?> delete(String id) =>
      _withWs((ws) => repository.softDelete(ws, id));
  Future<Failure?> duplicate(String id) =>
      _withWs((ws) => repository.duplicate(ws, id));
  Future<Failure?> archive(String id) =>
      _withWs((ws) => repository.archive(ws, id));
  Future<Failure?> restore(String id) =>
      _withWs((ws) => repository.restore(ws, id));
  Future<Failure?> publish(String id) =>
      _withWs((ws) => repository.publish(ws, id));
  Future<Failure?> unpublish(String id) =>
      _withWs((ws) => repository.unpublish(ws, id));
  Future<Failure?> setVisibility(String id, Visibility v) =>
      _withWs((ws) => repository.setVisibility(ws, id, v));
  Future<Failure?> togglePin(T e) =>
      _withWs((ws) => repository.setPinned(ws, e.id, pinned: !e.isPinned));
  Future<Failure?> toggleFeature(T e) => _withWs(
    (ws) => repository.setFeatured(ws, e.id, featured: !e.isFeatured),
  );
  Future<Failure?> reorder(List<String> orderedIds) =>
      _withWs((ws) => repository.reorder(ws, orderedIds));

  Future<Failure?> _withWs(Future<Object?> Function(String ws) op) {
    final ws = _ws;
    if (ws == null) {
      return Future.value(
        const UnknownFailure(message: 'No active workspace.'),
      );
    }
    return _afterWrite(op(ws));
  }

  /// Awaits a Result, refreshes the list on success, and returns the Failure on
  /// error so the calling widget can show a snackbar.
  Future<Failure?> _afterWrite(Future<Object?> resultFuture) async {
    final result = await resultFuture;
    final failure = (result as dynamic).failureOrNull as Failure?;
    if (failure == null) {
      unawaited(refresh());
    }
    return failure;
  }
}
