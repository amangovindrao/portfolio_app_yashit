import '../../core/result/result.dart';
import '../models/enums.dart';
import 'cms_entity.dart';
import 'query_params.dart';

/// The full lifecycle contract every CMS section supports. Implemented once by
/// `BaseCmsRepository` and reused by every feature, so a new section gets
/// create/edit/delete/duplicate/archive/restore/publish/visibility/ordering/
/// pin/feature for free.
abstract interface class CmsRepository<T extends CmsEntity> {
  /// Paginated, filtered, sorted list scoped to [workspaceId].
  Future<Result<PageResult<T>>> list(String workspaceId, QueryParams params);

  /// Realtime stream of the collection for live-updating lists.
  Stream<List<T>> watch(String workspaceId);

  Future<Result<T>> getById(String workspaceId, String id);

  Future<Result<T>> create(T entity);

  Future<Result<T>> update(T entity);

  /// Soft-delete (sets status=deleted, deleted_at=now).
  Future<Result<void>> softDelete(String workspaceId, String id);

  /// Permanent removal (admin/destructive).
  Future<Result<void>> hardDelete(String workspaceId, String id);

  /// Deep-copies a record as a new draft.
  Future<Result<T>> duplicate(String workspaceId, String id);

  Future<Result<T>> archive(String workspaceId, String id);
  Future<Result<T>> restore(String workspaceId, String id);

  Future<Result<T>> publish(String workspaceId, String id);
  Future<Result<T>> unpublish(String workspaceId, String id);

  Future<Result<T>> setVisibility(
    String workspaceId,
    String id,
    Visibility visibility,
  );

  Future<Result<T>> setPinned(
    String workspaceId,
    String id, {
    required bool pinned,
  });
  Future<Result<T>> setFeatured(
    String workspaceId,
    String id, {
    required bool featured,
  });

  /// Persists a new manual ordering (list of ids in display order).
  Future<Result<void>> reorder(String workspaceId, List<String> orderedIds);

  /// Applies [patch] to many rows at once (bulk actions).
  Future<Result<void>> bulkPatch(
    String workspaceId,
    List<String> ids,
    Map<String, dynamic> patch,
  );
}
