/// Global, environment-independent application constants.
///
/// No magic numbers or strings should ever live inside widgets or services.
/// They belong here (or in a feature-scoped constants file).
abstract final class AppConstants {
  AppConstants._();

  static const String appName = 'PortfolioOS';
  static const String tagline = 'Your Digital Identity. Beautifully Managed.';

  /// Default workspace slug created for every brand-new account.
  static const String defaultWorkspaceName = 'My Workspace';

  /// Default pagination page size for list endpoints.
  static const int defaultPageSize = 20;

  /// Maximum upload size (bytes) accepted by the client before rejecting.
  static const int maxUploadBytes = 25 * 1024 * 1024; // 25 MB

  /// Debounce window for search inputs.
  static const Duration searchDebounce = Duration(milliseconds: 350);

  /// How long cached remote data is considered fresh by default.
  static const Duration defaultCacheTtl = Duration(minutes: 10);
}
