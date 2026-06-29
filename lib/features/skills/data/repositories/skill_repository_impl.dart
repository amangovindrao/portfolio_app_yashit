import '../../../../core/constants/db_tables.dart';
import '../../../../infrastructure/supabase/supabase_service.dart';
import '../../../../shared/data/base_cms_repository.dart';
import '../../../../shared/data/cms_remote_data_source.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../domain/entities/skill.dart';

/// Skill repository. Note `titleColumn: 'name'` — the only difference from
/// Projects, proving the generic engine adapts with a single parameter.
abstract interface class SkillRepository implements CmsRepository<Skill> {}

class SkillRepositoryImpl extends BaseCmsRepository<Skill>
    implements SkillRepository {
  SkillRepositoryImpl(SupabaseService supabase)
    : super(
        dataSource: CmsRemoteDataSource(
          supabase,
          table: DbTables.skills,
          searchColumns: const ['name', 'category'],
        ),
        fromMap: Skill.fromMap,
        toMap: (s) => s.toMap(),
        currentUserId: () => supabase.currentUser?.id,
        titleColumn: 'name',
      );
}
