import '../../../../shared/domain/cms_repository.dart';
import '../entities/project.dart';

/// Project persistence contract. Inherits the full CMS lifecycle from
/// [CmsRepository]; declared as its own type so the domain depends on an
/// abstraction the data layer implements.
abstract interface class ProjectRepository implements CmsRepository<Project> {}
