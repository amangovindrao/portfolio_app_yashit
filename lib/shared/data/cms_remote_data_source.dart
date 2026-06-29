import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/constants/db_tables.dart';
import '../../infrastructure/supabase/supabase_service.dart';
import '../domain/query_params.dart';

/// Generic Supabase data access for any workspace-scoped CMS table.
///
/// All tenant isolation is enforced server-side by RLS; we still always filter
/// by `workspace_id` so queries are correct and indexes are used. One extra row
/// is fetched per page to compute `hasMore` without a second COUNT round-trip.
class CmsRemoteDataSource {
  CmsRemoteDataSource(
    this._supa, {
    required this.table,
    this.searchColumns = const ['title'],
  });

  final SupabaseService _supa;
  final String table;
  final List<String> searchColumns;

  SupabaseClient get _c => _supa.client;

  Future<List<Map<String, dynamic>>> list(
    String workspaceId,
    QueryParams p,
  ) async {
    var q = _c.from(table).select().eq('workspace_id', workspaceId);

    if (!p.includeDeleted) {
      q = q.neq('status', 'deleted');
    }
    if (p.statuses.isNotEmpty) {
      q = q.inFilter(
        'status',
        p.statuses.map((e) => e.name).toList(growable: false),
      );
    }
    if (p.visibilities != null && p.visibilities!.isNotEmpty) {
      q = q.inFilter(
        'visibility',
        p.visibilities!.map((e) => e.name).toList(growable: false),
      );
    }
    final search = p.search?.trim();
    if (search != null && search.isNotEmpty && searchColumns.isNotEmpty) {
      final escaped = search.replaceAll(',', ' ');
      q = q.or(searchColumns.map((c) => '$c.ilike.%$escaped%').join(','));
    }
    if (p.tags.isNotEmpty) {
      q = q.contains('tags', p.tags);
    }
    if (p.featuredOnly) {
      q = q.eq('is_featured', true);
    }
    if (p.pinnedOnly) {
      q = q.eq('is_pinned', true);
    }

    final rows = await q
        .order(p.sort.column, ascending: p.sort.dir == SortDir.asc)
        .range(p.rangeFrom, p.rangeFrom + p.pageSize); // +1 extra for hasMore

    return rows.cast<Map<String, dynamic>>();
  }

  Stream<List<Map<String, dynamic>>> watch(String workspaceId) {
    return _c
        .from(table)
        .stream(primaryKey: ['id'])
        .eq('workspace_id', workspaceId)
        .map((rows) => rows.cast<Map<String, dynamic>>());
  }

  Future<Map<String, dynamic>?> getById(String workspaceId, String id) async {
    final row = await _c
        .from(table)
        .select()
        .eq('workspace_id', workspaceId)
        .eq('id', id)
        .maybeSingle();
    return row;
  }

  Future<Map<String, dynamic>> insert(Map<String, dynamic> data) async {
    return _c.from(table).insert(data).select().single();
  }

  Future<Map<String, dynamic>> update(
    String workspaceId,
    String id,
    Map<String, dynamic> patch,
  ) async {
    return _c
        .from(table)
        .update(patch)
        .eq('workspace_id', workspaceId)
        .eq('id', id)
        .select()
        .single();
  }

  Future<void> delete(String workspaceId, String id) async {
    await _c.from(table).delete().eq('workspace_id', workspaceId).eq('id', id);
  }

  Future<void> bulkPatch(
    String workspaceId,
    List<String> ids,
    Map<String, dynamic> patch,
  ) async {
    await _c
        .from(table)
        .update(patch)
        .eq('workspace_id', workspaceId)
        .inFilter('id', ids);
  }

  /// Best-effort version snapshot. Never blocks the primary write.
  Future<void> snapshotVersion({
    required String workspaceId,
    required String entityId,
    required Map<String, dynamic> snapshot,
    String? createdBy,
  }) async {
    try {
      final last = await _c
          .from(DbTables.versionHistory)
          .select('version')
          .eq('entity_table', table)
          .eq('entity_id', entityId)
          .order('version', ascending: false)
          .limit(1)
          .maybeSingle();
      final nextVersion = ((last?['version'] as int?) ?? 0) + 1;

      await _c.from(DbTables.versionHistory).insert({
        'workspace_id': workspaceId,
        'entity_table': table,
        'entity_id': entityId,
        'version': nextVersion,
        'snapshot': snapshot,
        if (createdBy != null) 'created_by': createdBy,
      });
    } on Object {
      // Version history is non-critical; swallow to protect the main write.
    }
  }
}
