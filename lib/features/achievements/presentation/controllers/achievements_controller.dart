import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../../../shared/presentation/cms_list_controller.dart';
import '../../../../shared/presentation/cms_list_state.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../data/repositories/achievement_repository_impl.dart';
import '../../domain/entities/achievement.dart';

final achievementRepositoryProvider = Provider<AchievementRepository>(
  (ref) => AchievementRepositoryImpl(ref.watch(supabaseServiceProvider)),
);

class AchievementsController extends CmsListController<Achievement> {
  @override
  CmsRepository<Achievement> get repository =>
      ref.read(achievementRepositoryProvider);

  @override
  String? get workspaceId => ref.watch(activeWorkspaceIdProvider);
}

final achievementsControllerProvider =
    AsyncNotifierProvider<AchievementsController, CmsListState<Achievement>>(
      AchievementsController.new,
    );
