import '../../../../core/constants/db_tables.dart';
import '../../../../infrastructure/supabase/supabase_service.dart';
import '../../../../shared/data/base_cms_repository.dart';
import '../../../../shared/data/cms_remote_data_source.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../domain/entities/education.dart';

abstract interface class EducationRepository
    implements CmsRepository<Education> {}

class EducationRepositoryImpl extends BaseCmsRepository<Education>
    implements EducationRepository {
  EducationRepositoryImpl(SupabaseService supabase)
    : super(
        dataSource: CmsRemoteDataSource(
          supabase,
          table: DbTables.education,
          searchColumns: const ['institution', 'degree', 'field'],
        ),
        fromMap: Education.fromMap,
        toMap: (e) => e.toMap(),
        currentUserId: () => supabase.currentUser?.id,
        titleColumn: 'institution',
      );
}
