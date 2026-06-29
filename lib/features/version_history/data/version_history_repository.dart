import '../../../core/constants/db_tables.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/result/result.dart';
import '../../../infrastructure/supabase/supabase_service.dart';
import '../domain/version_snapshot.dart';

/// Reads the immutable version trail for any entity. Snapshots are written by
/// [CmsRemoteDataSource.snapshotVersion] on every create/update.
class VersionHistoryRepository {
  VersionHistoryRepository(this._supa);

  final SupabaseService _supa;

  Future<Result<List<VersionSnapshot>>> list(
    String entityTable,
    String entityId,
  ) async {
    try {
      final rows = await _supa.client
          .from(DbTables.versionHistory)
          .select()
          .eq('entity_table', entityTable)
          .eq('entity_id', entityId)
          .order('version', ascending: false)
          .limit(50);
      return Result.success(
        rows
            .cast<Map<String, dynamic>>()
            .map(VersionSnapshot.fromMap)
            .toList(growable: false),
      );
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }
}
