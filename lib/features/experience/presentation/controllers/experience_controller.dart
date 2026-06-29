import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../../../shared/presentation/cms_list_controller.dart';
import '../../../../shared/presentation/cms_list_state.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../data/repositories/experience_repository_impl.dart';
import '../../domain/entities/experience.dart';

final experienceRepositoryProvider = Provider<ExperienceRepository>(
  (ref) => ExperienceRepositoryImpl(ref.watch(supabaseServiceProvider)),
);

class ExperienceController extends CmsListController<Experience> {
  @override
  CmsRepository<Experience> get repository =>
      ref.read(experienceRepositoryProvider);

  @override
  String? get workspaceId => ref.watch(activeWorkspaceIdProvider);
}

final experienceControllerProvider =
    AsyncNotifierProvider<ExperienceController, CmsListState<Experience>>(
      ExperienceController.new,
    );
