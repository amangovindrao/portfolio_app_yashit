/// Centralized route path + name registry. Features reference these constants
/// instead of hardcoding path strings, which keeps deep links consistent.
abstract final class AppRoutes {
  AppRoutes._();

  // Bootstrapping
  static const String splash = '/';

  // Auth (implemented in a later prompt)
  static const String signIn = '/sign-in';
  static const String signUp = '/sign-up';
  static const String forgotPassword = '/forgot-password';
  static const String lock = '/lock'; // biometric / PIN gate

  // Authenticated shell
  static const String dashboard = '/dashboard';
  static const String settings = '/settings';

  // Error
  static const String notFound = '/404';

  // Route names (for `context.goNamed`)
  static const String nSplash = 'splash';
  static const String nSignIn = 'signIn';
  static const String nDashboard = 'dashboard';
  static const String nSettings = 'settings';
}
