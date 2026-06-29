import '../../../../core/constants/db_tables.dart';
import '../../../../infrastructure/supabase/supabase_service.dart';
import '../../../../shared/data/base_cms_repository.dart';
import '../../../../shared/data/cms_remote_data_source.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';

/// Project repository. All behaviour comes from [BaseCmsRepository]; this class
/// only binds the table, search columns and Project (de)serialization.
class ProjectRepositoryImpl extends BaseCmsRepository<Project>
    implements ProjectRepository {
  ProjectRepositoryImpl(SupabaseService supabase)
    : super(
        dataSource: CmsRemoteDataSource(
          supabase,
          table: DbTables.projects,
          searchColumns: const ['title', 'summary', 'description'],
        ),
        fromMap: Project.fromMap,
        toMap: (p) => p.toMap(),
        currentUserId: () => supabase.currentUser?.id,
      );
}
