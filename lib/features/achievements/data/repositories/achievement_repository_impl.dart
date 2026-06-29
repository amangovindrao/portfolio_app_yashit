import '../../../../core/constants/db_tables.dart';
import '../../../../infrastructure/supabase/supabase_service.dart';
import '../../../../shared/data/base_cms_repository.dart';
import '../../../../shared/data/cms_remote_data_source.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../domain/entities/achievement.dart';

abstract interface class AchievementRepository
    implements CmsRepository<Achievement> {}

class AchievementRepositoryImpl extends BaseCmsRepository<Achievement>
    implements AchievementRepository {
  AchievementRepositoryImpl(SupabaseService supabase)
    : super(
        dataSource: CmsRemoteDataSource(
          supabase,
          table: DbTables.achievements,
          searchColumns: const ['title', 'description'],
        ),
        fromMap: Achievement.fromMap,
        toMap: (a) => a.toMap(),
        currentUserId: () => supabase.currentUser?.id,
      );
}
