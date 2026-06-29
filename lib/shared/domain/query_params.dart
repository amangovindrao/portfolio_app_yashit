import '../models/enums.dart';

/// Sort direction for list queries.
enum SortDir { asc, desc }

/// A single ordering instruction (column + direction).
class SortBy {
  const SortBy(this.column, [this.dir = SortDir.asc]);
  final String column;
  final SortDir dir;

  static const SortBy positionAsc = SortBy('position');
  static const SortBy newestFirst = SortBy('created_at', SortDir.desc);
  static const SortBy recentlyUpdated = SortBy('updated_at', SortDir.desc);
}

/// Immutable, reusable query descriptor for any CMS list.
///
/// Repositories translate this into a Supabase query. Keeping it as data makes
/// list controllers trivially testable and lets the same widget drive search,
/// filter, sort and pagination for every section.
class QueryParams {
  const QueryParams({
    this.search,
    this.statuses = const {RecordStatus.draft, RecordStatus.active},
    this.visibilities,
    this.tags = const [],
    this.featuredOnly = false,
    this.pinnedOnly = false,
    this.sort = SortBy.positionAsc,
    this.page = 0,
    this.pageSize = 20,
    this.includeDeleted = false,
  });

  final String? search;
  final Set<RecordStatus> statuses;
  final Set<Visibility>? visibilities;
  final List<String> tags;
  final bool featuredOnly;
  final bool pinnedOnly;
  final SortBy sort;
  final int page;
  final int pageSize;
  final bool includeDeleted;

  int get rangeFrom => page * pageSize;
  int get rangeTo => rangeFrom + pageSize - 1;

  QueryParams copyWith({
    String? search,
    bool clearSearch = false,
    Set<RecordStatus>? statuses,
    Set<Visibility>? visibilities,
    List<String>? tags,
    bool? featuredOnly,
    bool? pinnedOnly,
    SortBy? sort,
    int? page,
    int? pageSize,
    bool? includeDeleted,
  }) {
    return QueryParams(
      search: clearSearch ? null : (search ?? this.search),
      statuses: statuses ?? this.statuses,
      visibilities: visibilities ?? this.visibilities,
      tags: tags ?? this.tags,
      featuredOnly: featuredOnly ?? this.featuredOnly,
      pinnedOnly: pinnedOnly ?? this.pinnedOnly,
      sort: sort ?? this.sort,
      page: page ?? this.page,
      pageSize: pageSize ?? this.pageSize,
      includeDeleted: includeDeleted ?? this.includeDeleted,
    );
  }
}

/// A page of results plus enough metadata to drive infinite scroll / pagers.
///
/// We model [hasMore] directly (computed by fetching one extra row) rather than
/// relying on a server `COUNT`, which keeps list queries fast and avoids a
/// second round-trip per page.
class PageResult<T> {
  const PageResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  const PageResult.empty()
    : items = const [],
      page = 0,
      pageSize = 20,
      hasMore = false;

  final List<T> items;
  final int page;
  final int pageSize;
  final bool hasMore;

  PageResult<R> mapItems<R>(R Function(T) transform) => PageResult<R>(
    items: items.map(transform).toList(),
    page: page,
    pageSize: pageSize,
    hasMore: hasMore,
  );
}
