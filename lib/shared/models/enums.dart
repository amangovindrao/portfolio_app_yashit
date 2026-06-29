/// Cross-cutting enums shared by every entity. Centralised so the same status
/// / visibility / role vocabulary is used app-wide and matches the DB enums.
library;

/// Soft-delete + workflow lifecycle for any record.
enum RecordStatus {
  draft,
  active,
  archived,
  deleted;

  static RecordStatus fromString(String? v) => RecordStatus.values.firstWhere(
    (e) => e.name == v,
    orElse: () => RecordStatus.active,
  );
}

/// Public visibility of a record on the published portfolio.
enum Visibility {
  private,
  unlisted,
  public;

  static Visibility fromString(String? v) => Visibility.values.firstWhere(
    (e) => e.name == v,
    orElse: () => Visibility.private,
  );
}

/// Role-Based Access Control roles within a workspace. Declared from most to
/// least privileged so ordinal comparisons are meaningful and match the
/// Postgres `workspace_role` enum order (see migrations 0001 + 0010).
///
/// [wireName] is the value stored in the database (snake_case); the Dart name
/// stays camelCase. Always (de)serialize via [wireName] / [fromString].
enum WorkspaceRole {
  owner('owner'),
  superAdmin('super_admin'),
  admin('admin'),
  manager('manager'),
  editor('editor'),
  contentWriter('content_writer'),
  viewer('viewer'),
  guest('guest');

  const WorkspaceRole(this.wireName);

  /// The database string for this role.
  final String wireName;

  static WorkspaceRole fromString(String? v) => WorkspaceRole.values.firstWhere(
    (e) => e.wireName == v || e.name == v,
    orElse: () => WorkspaceRole.viewer,
  );

  /// Human-friendly label for the UI.
  String get label => switch (this) {
    WorkspaceRole.owner => 'Owner',
    WorkspaceRole.superAdmin => 'Super Admin',
    WorkspaceRole.admin => 'Admin',
    WorkspaceRole.manager => 'Manager',
    WorkspaceRole.editor => 'Editor',
    WorkspaceRole.contentWriter => 'Content Writer',
    WorkspaceRole.viewer => 'Viewer',
    WorkspaceRole.guest => 'Guest',
  };

  bool get canManageMembers =>
      index <= WorkspaceRole.admin.index; // owner/superAdmin/admin
  bool get canEdit => index <= WorkspaceRole.contentWriter.index;
  bool get canView => index <= WorkspaceRole.guest.index;

  /// Whether this role outranks (is strictly more privileged than) [other].
  bool outranks(WorkspaceRole other) => index < other.index;
}
