import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/views/not_found_page.dart';
import '../../app/views/splash_page.dart';
import '../../features/dashboard/presentation/pages/cms_shell.dart';
import '../../infrastructure/supabase/supabase_service.dart';
import 'app_routes.dart';
import 'refresh_stream.dart';

/// Builds the application [GoRouter].
///
/// The router is auth-aware: it listens to Supabase auth-state changes and
/// redirects accordingly. Auth screens are added in a later prompt; for now the
/// foundation routes between Splash → Home so the app is verifiably bootable.
class AppRouter {
  AppRouter(this._supabase);

  final SupabaseService _supabase;

  late final GoRouter config = GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: true,
    refreshListenable: GoRouterRefreshStream(_supabase.onAuthStateChange),
    errorBuilder: (context, state) => NotFoundPage(uri: state.uri.toString()),
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.nSplash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.dashboard,
        name: AppRoutes.nDashboard,
        builder: (context, state) => const CmsShell(),
        pageBuilder: (context, state) => CustomTransitionPage<void>(
          key: state.pageKey,
          child: const CmsShell(),
          transitionsBuilder: (context, animation, secondary, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
    ],
    redirect: (context, state) {
      // Foundation behaviour: from the splash route, proceed to the home shell
      // once the very first auth-state check has settled. Real auth gating
      // (sign-in / lock screens) is layered in a later prompt.
      final atSplash = state.matchedLocation == AppRoutes.splash;
      if (atSplash) return AppRoutes.dashboard;
      return null;
    },
  );
}
