import '../../core/error/error_mapper.dart';
import '../../core/result/result.dart';
import '../domain/cms_entity.dart';
import '../domain/cms_repository.dart';
import '../domain/query_params.dart';
import '../models/enums.dart';
import 'cms_remote_data_source.dart';

/// Concrete, reusable implementation of the entire CMS lifecycle.
///
/// A feature provides only three things — a table-bound [CmsRemoteDataSource],
/// a `fromMap` decoder and a `toMap` encoder — and inherits create / edit /
/// delete / duplicate / archive / restore / publish / visibility / ordering /
/// pin / feature / bulk / realtime for free. This is the DRY core of the CMS.
class BaseCmsRepository<T extends CmsEntity> implements CmsRepository<T> {
  BaseCmsRepository({
    required CmsRemoteDataSource dataSource,
    required T Function(Map<String, dynamic>) fromMap,
    required Map<String, dynamic> Function(T) toMap,
    required String? Function() currentUserId,
    this.titleColumn = 'title',
  }) : _ds = dataSource,
       _fromMap = fromMap,
       _toMap = toMap,
       _uid = currentUserId;

  final CmsRemoteDataSource _ds;
  final T Function(Map<String, dynamic>) _fromMap;
  final Map<String, dynamic> Function(T) _toMap;
  final String? Function() _uid;

  /// The column that holds the human-readable title (e.g. `name` for skills).
  final String titleColumn;

  Future<Result<R>> _guard<R>(Future<R> Function() action) async {
    try {
      return Result.success(await action());
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }

  @override
  Future<Result<PageResult<T>>> list(String workspaceId, QueryParams params) {
    return _guard(() async {
      final rows = await _ds.list(workspaceId, params);
      final hasMore = rows.length > params.pageSize;
      final page = (hasMore ? rows.take(params.pageSize) : rows)
          .map(_fromMap)
          .toList(growable: false);
      return PageResult<T>(
        items: page,
        page: params.page,
        pageSize: params.pageSize,
        hasMore: hasMore,
      );
    });
  }

  @override
  Stream<List<T>> watch(String workspaceId) {
    return _ds
        .watch(workspaceId)
        .map(
          (rows) => rows
              .where((r) => r['status'] != RecordStatus.deleted.name)
              .map(_fromMap)
              .toList(growable: false),
        );
  }

  @override
  Future<Result<T>> getById(String workspaceId, String id) {
    return _guard(() async {
      final row = await _ds.getById(workspaceId, id);
      if (row == null) {
        throw StateError('Record $id not found');
      }
      return _fromMap(row);
    });
  }

  @override
  Future<Result<T>> create(T entity) {
    return _guard(() async {
      final row = await _ds.insert(_toMap(entity));
      final created = _fromMap(row);
      await _ds.snapshotVersion(
        workspaceId: created.workspaceId,
        entityId: created.id,
        snapshot: row,
        createdBy: _uid(),
      );
      return created;
    });
  }

  @override
  Future<Result<T>> update(T entity) {
    return _guard(() async {
      final patch = _toMap(entity)
        ..remove('id')
        ..remove('workspace_id')
        ..remove('created_by')
        ..['updated_by'] = _uid();
      final row = await _ds.update(entity.workspaceId, entity.id, patch);
      await _ds.snapshotVersion(
        workspaceId: entity.workspaceId,
        entityId: entity.id,
        snapshot: row,
        createdBy: _uid(),
      );
      return _fromMap(row);
    });
  }

  Future<Result<T>> _patch(
    String workspaceId,
    String id,
    Map<String, dynamic> patch,
  ) {
    return _guard(() async {
      final row = await _ds.update(workspaceId, id, {
        ...patch,
        'updated_by': _uid(),
      });
      return _fromMap(row);
    });
  }

  @override
  Future<Result<void>> softDelete(String workspaceId, String id) {
    return _guard(() async {
      await _ds.update(workspaceId, id, {
        'status': RecordStatus.deleted.name,
        'deleted_at': DateTime.now().toUtc().toIso8601String(),
        'updated_by': _uid(),
      });
    });
  }

  @override
  Future<Result<void>> hardDelete(String workspaceId, String id) {
    return _guard(() => _ds.delete(workspaceId, id));
  }

  @override
  Future<Result<T>> duplicate(String workspaceId, String id) {
    return _guard(() async {
      final row = await _ds.getById(workspaceId, id);
      if (row == null) throw StateError('Record $id not found');

      final copy = Map<String, dynamic>.from(row)
        ..remove('id')
        ..remove('created_at')
        ..remove('updated_at')
        ..remove('deleted_at')
        ..[titleColumn] = '${row[titleColumn] ?? 'Untitled'} (Copy)'
        ..['status'] = RecordStatus.draft.name
        ..['is_pinned'] = false
        ..['is_featured'] = false
        ..['created_by'] = _uid()
        ..['updated_by'] = _uid();

      final inserted = await _ds.insert(copy);
      return _fromMap(inserted);
    });
  }

  @override
  Future<Result<T>> archive(String workspaceId, String id) =>
      _patch(workspaceId, id, {'status': RecordStatus.archived.name});

  @override
  Future<Result<T>> restore(String workspaceId, String id) => _patch(
    workspaceId,
    id,
    {'status': RecordStatus.active.name, 'deleted_at': null},
  );

  @override
  Future<Result<T>> publish(String workspaceId, String id) => _patch(
    workspaceId,
    id,
    {'status': RecordStatus.active.name, 'visibility': Visibility.public.name},
  );

  @override
  Future<Result<T>> unpublish(String workspaceId, String id) =>
      _patch(workspaceId, id, {'visibility': Visibility.private.name});

  @override
  Future<Result<T>> setVisibility(
    String workspaceId,
    String id,
    Visibility visibility,
  ) => _patch(workspaceId, id, {'visibility': visibility.name});

  @override
  Future<Result<T>> setPinned(
    String workspaceId,
    String id, {
    required bool pinned,
  }) => _patch(workspaceId, id, {'is_pinned': pinned});

  @override
  Future<Result<T>> setFeatured(
    String workspaceId,
    String id, {
    required bool featured,
  }) => _patch(workspaceId, id, {'is_featured': featured});

  @override
  Future<Result<void>> reorder(String workspaceId, List<String> orderedIds) {
    return _guard(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await _ds.update(workspaceId, orderedIds[i], {'position': i});
      }
    });
  }

  @override
  Future<Result<void>> bulkPatch(
    String workspaceId,
    List<String> ids,
    Map<String, dynamic> patch,
  ) {
    return _guard(() => _ds.bulkPatch(workspaceId, ids, patch));
  }
}
