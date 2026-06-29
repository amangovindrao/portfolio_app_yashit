import '../../../core/constants/db_tables.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/result/result.dart';
import '../../../infrastructure/supabase/supabase_service.dart';
import '../../dashboard/presentation/cms_sections.dart';
import '../domain/search_result.dart';

/// Global search across every content table + vault metadata. Each table is
/// queried in parallel with an ILIKE over its most relevant columns and capped,
/// then merged into a single normalized result list. RLS keeps it tenant-safe.
class SearchRepository {
  SearchRepository(this._supa);

  final SupabaseService _supa;
  static const _perTable = 8;

  Future<Result<List<SearchResult>>> search(
    String workspaceId,
    String term,
  ) async {
    final q = term.trim();
    if (q.isEmpty) return const Result.success([]);
    final esc = q.replaceAll(',', ' ');

    try {
      final results = await Future.wait([
        _query(
          workspaceId,
          DbTables.projects,
          CmsSection.projects,
          'title, summary',
          'title.ilike.%$esc%,summary.ilike.%$esc%',
          titleKey: 'title',
          subtitleKey: 'summary',
        ),
        _query(
          workspaceId,
          DbTables.skills,
          CmsSection.skills,
          'name, category',
          'name.ilike.%$esc%,category.ilike.%$esc%',
          titleKey: 'name',
          subtitleKey: 'category',
        ),
        _query(
          workspaceId,
          DbTables.experience,
          CmsSection.experience,
          'role, company',
          'role.ilike.%$esc%,company.ilike.%$esc%',
          titleKey: 'role',
          subtitleKey: 'company',
        ),
        _query(
          workspaceId,
          DbTables.education,
          CmsSection.education,
          'institution, degree',
          'institution.ilike.%$esc%,degree.ilike.%$esc%',
          titleKey: 'institution',
          subtitleKey: 'degree',
        ),
        _query(
          workspaceId,
          DbTables.certificates,
          CmsSection.certificates,
          'title, issuer',
          'title.ilike.%$esc%,issuer.ilike.%$esc%',
          titleKey: 'title',
          subtitleKey: 'issuer',
        ),
        _query(
          workspaceId,
          DbTables.achievements,
          CmsSection.achievements,
          'title, description',
          'title.ilike.%$esc%,description.ilike.%$esc%',
          titleKey: 'title',
          subtitleKey: 'description',
        ),
        _query(
          workspaceId,
          DbTables.blogs,
          CmsSection.blogs,
          'title, excerpt',
          'title.ilike.%$esc%,excerpt.ilike.%$esc%',
          titleKey: 'title',
          subtitleKey: 'excerpt',
        ),
        _query(
          workspaceId,
          DbTables.vaultFiles,
          CmsSection.vault,
          'name, extension',
          'name.ilike.%$esc%,ocr_text.ilike.%$esc%',
          titleKey: 'name',
          subtitleKey: 'extension',
        ),
      ]);
      return Result.success(results.expand((e) => e).toList(growable: false));
    } on Object catch (e, s) {
      return Result.failure(ErrorMapper.map(e, s));
    }
  }

  Future<List<SearchResult>> _query(
    String workspaceId,
    String table,
    CmsSection section,
    String columns,
    String orFilter, {
    required String titleKey,
    required String subtitleKey,
  }) async {
    final rows = await _supa.client
        .from(table)
        .select('id, $columns')
        .eq('workspace_id', workspaceId)
        .neq('status', 'deleted')
        .or(orFilter)
        .limit(_perTable);

    return rows
        .cast<Map<String, dynamic>>()
        .map((r) {
          return SearchResult(
            section: section,
            id: r['id'] as String,
            title: (r[titleKey] as String?)?.trim().isNotEmpty ?? false
                ? r[titleKey] as String
                : 'Untitled',
            subtitle: r[subtitleKey] as String?,
          );
        })
        .toList(growable: false);
  }
}
