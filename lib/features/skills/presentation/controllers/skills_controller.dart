import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../../../shared/domain/query_params.dart';
import '../../../../shared/presentation/cms_list_controller.dart';
import '../../../../shared/presentation/cms_list_state.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../data/repositories/skill_repository_impl.dart';
import '../../domain/entities/skill.dart';

final skillRepositoryProvider = Provider<SkillRepository>(
  (ref) => SkillRepositoryImpl(ref.watch(supabaseServiceProvider)),
);

class SkillsController extends CmsListController<Skill> {
  @override
  CmsRepository<Skill> get repository => ref.read(skillRepositoryProvider);

  @override
  String? get workspaceId => ref.watch(activeWorkspaceIdProvider);

  @override
  QueryParams get defaultParams =>
      const QueryParams(pageSize: 50, sort: SortBy.positionAsc);
}

final skillsControllerProvider =
    AsyncNotifierProvider<SkillsController, CmsListState<Skill>>(
      SkillsController.new,
    );
