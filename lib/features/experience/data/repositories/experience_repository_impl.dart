import '../../../../core/constants/db_tables.dart';
import '../../../../infrastructure/supabase/supabase_service.dart';
import '../../../../shared/data/base_cms_repository.dart';
import '../../../../shared/data/cms_remote_data_source.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../domain/entities/experience.dart';

abstract interface class ExperienceRepository
    implements CmsRepository<Experience> {}

class ExperienceRepositoryImpl extends BaseCmsRepository<Experience>
    implements ExperienceRepository {
  ExperienceRepositoryImpl(SupabaseService supabase)
    : super(
        dataSource: CmsRemoteDataSource(
          supabase,
          table: DbTables.experience,
          searchColumns: const ['company', 'role', 'description'],
        ),
        fromMap: Experience.fromMap,
        toMap: (e) => e.toMap(),
        currentUserId: () => supabase.currentUser?.id,
        titleColumn: 'role',
      );
}
