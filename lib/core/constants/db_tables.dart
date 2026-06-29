/// Single source of truth for Supabase/Postgres table & storage bucket names.
///
/// Repositories reference these constants instead of literal strings so a
/// rename is a one-line change.
abstract final class DbTables {
  DbTables._();

  static const String users = 'users';
  static const String profiles = 'profiles';
  static const String workspaces = 'workspaces';
  static const String workspaceMembers = 'workspace_members';

  static const String portfolio = 'portfolio';
  static const String portfolioSections = 'portfolio_sections';

  static const String projects = 'projects';
  static const String projectMedia = 'project_media';
  static const String projectStats = 'project_stats';

  static const String experience = 'experience';
  static const String education = 'education';
  static const String skills = 'skills';
  static const String certificates = 'certificates';
  static const String achievements = 'achievements';

  static const String blogs = 'blogs';
  static const String gallery = 'gallery';

  static const String vaultFiles = 'vault_files';
  static const String vaultCategories = 'vault_categories';

  static const String analytics = 'analytics';
  static const String themes = 'themes';
  static const String settings = 'settings';
  static const String notifications = 'notifications';

  static const String seo = 'seo';
  static const String geo = 'geo';

  static const String resume = 'resume';
  static const String resumeVersions = 'resume_versions';

  static const String versionHistory = 'version_history';
  static const String activityLogs = 'activity_logs';
}

/// Supabase Storage bucket identifiers.
abstract final class StorageBuckets {
  StorageBuckets._();

  static const String avatars = 'avatars';
  static const String projectMedia = 'project-media';
  static const String gallery = 'gallery';
  static const String documents = 'documents';
  static const String resumes = 'resumes';
  static const String vault = 'vault'; // private, encrypted
  static const String themeAssets = 'theme-assets';
}
