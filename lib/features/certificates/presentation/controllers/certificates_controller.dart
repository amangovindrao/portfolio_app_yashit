import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../../../shared/presentation/cms_list_controller.dart';
import '../../../../shared/presentation/cms_list_state.dart';
import '../../../workspace/presentation/controllers/workspace_controller.dart';
import '../../data/repositories/certificate_repository_impl.dart';
import '../../domain/entities/certificate.dart';

final certificateRepositoryProvider = Provider<CertificateRepository>(
  (ref) => CertificateRepositoryImpl(ref.watch(supabaseServiceProvider)),
);

class CertificatesController extends CmsListController<Certificate> {
  @override
  CmsRepository<Certificate> get repository =>
      ref.read(certificateRepositoryProvider);

  @override
  String? get workspaceId => ref.watch(activeWorkspaceIdProvider);
}

final certificatesControllerProvider =
    AsyncNotifierProvider<CertificatesController, CmsListState<Certificate>>(
      CertificatesController.new,
    );
