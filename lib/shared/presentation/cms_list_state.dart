import '../domain/query_params.dart';

/// Immutable UI state for any CMS list: the loaded items, the active query
/// (search/filter/sort/page) and pagination flags. Shared by every section.
class CmsListState<T> {
  const CmsListState({
    required this.items,
    required this.params,
    required this.hasMore,
    required this.loadingMore,
    this.selectedIds = const {},
  });

  const CmsListState.empty()
    : items = const [],
      params = const QueryParams(),
      hasMore = false,
      loadingMore = false,
      selectedIds = const {};

  final List<T> items;
  final QueryParams params;
  final bool hasMore;
  final bool loadingMore;

  /// Ids selected for bulk actions.
  final Set<String> selectedIds;

  bool get isSelectionMode => selectedIds.isNotEmpty;

  CmsListState<T> copyWith({
    List<T>? items,
    QueryParams? params,
    bool? hasMore,
    bool? loadingMore,
    Set<String>? selectedIds,
  }) {
    return CmsListState<T>(
      items: items ?? this.items,
      params: params ?? this.params,
      hasMore: hasMore ?? this.hasMore,
      loadingMore: loadingMore ?? this.loadingMore,
      selectedIds: selectedIds ?? this.selectedIds,
    );
  }
}
