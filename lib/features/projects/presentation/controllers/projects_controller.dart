import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../../../shared/presentation/cms_list_controller.dart';
import '../../../../shared/presentation/cms_list_state.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../data/repositories/project_repository_impl.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';

/// Project repository provider — binds the concrete impl to its interface.
final projectRepositoryProvider = Provider<ProjectRepository>(
  (ref) => ProjectRepositoryImpl(ref.watch(supabaseServiceProvider)),
);

/// List controller for the Projects section. Inherits all search/filter/sort/
/// pagination/bulk/lifecycle behaviour from [CmsListController].
class ProjectsController extends CmsListController<Project> {
  @override
  CmsRepository<Project> get repository => ref.read(projectRepositoryProvider);

  @override
  String? get workspaceId => ref.watch(activeWorkspaceIdProvider);
}

final projectsControllerProvider =
    AsyncNotifierProvider<ProjectsController, CmsListState<Project>>(
      ProjectsController.new,
    );

/// Loads a single project for the editor / detail / preview.
final projectByIdProvider = FutureProvider.family<Project?, String>((
  ref,
  id,
) async {
  final ws = ref.watch(activeWorkspaceIdProvider);
  if (ws == null) return null;
  final result = await ref.watch(projectRepositoryProvider).getById(ws, id);
  return result.valueOrNull;
});
