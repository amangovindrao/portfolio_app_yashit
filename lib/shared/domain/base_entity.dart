import '../models/enums.dart';

/// Common contract shared by every persisted domain entity.
///
/// Mirrors the mandatory columns present on every table (see the SQL schema):
/// every record is UUID-keyed, workspace-scoped, fully audited and
/// soft-deletable from day one — which is what makes the data model
/// multi-tenant and SaaS-ready without retrofitting.
abstract interface class BaseEntity {
  String get id; // uuid (primary key)
  String get workspaceId; // uuid (tenant scope)

  DateTime get createdAt;
  DateTime get updatedAt;
  DateTime? get deletedAt; // soft delete

  String? get createdBy; // uuid (audit)
  String? get updatedBy; // uuid (audit)

  RecordStatus get status;
  Visibility get visibility;
}
