import '../../../../core/constants/db_tables.dart';
import '../../../../infrastructure/supabase/supabase_service.dart';
import '../../../../shared/data/base_cms_repository.dart';
import '../../../../shared/data/cms_remote_data_source.dart';
import '../../../../shared/domain/cms_repository.dart';
import '../../domain/entities/certificate.dart';

abstract interface class CertificateRepository
    implements CmsRepository<Certificate> {}

class CertificateRepositoryImpl extends BaseCmsRepository<Certificate>
    implements CertificateRepository {
  CertificateRepositoryImpl(SupabaseService supabase)
    : super(
        dataSource: CmsRemoteDataSource(
          supabase,
          table: DbTables.certificates,
          searchColumns: const ['title', 'issuer'],
        ),
        fromMap: Certificate.fromMap,
        toMap: (c) => c.toMap(),
        currentUserId: () => supabase.currentUser?.id,
      );
}
