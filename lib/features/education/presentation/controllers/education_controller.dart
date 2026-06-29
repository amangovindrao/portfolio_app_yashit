import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../../../shared/presentation/cms_list_controller.dart';
import '../../../../shared/presentation/cms_list_state.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../data/repositories/education_repository_impl.dart';
import '../../domain/entities/education.dart';

final educationRepositoryProvider = Provider<EducationRepository>(
  (ref) => EducationRepositoryImpl(ref.watch(supabaseServiceProvider)),
);

class EducationController extends CmsListController<Education> {
  @override
  CmsRepository<Education> get repository =>
      ref.read(educationRepositoryProvider);

  @override
  String? get workspaceId => ref.watch(activeWorkspaceIdProvider);
}

final educationControllerProvider =
    AsyncNotifierProvider<EducationController, CmsListState<Education>>(
      EducationController.new,
    );
