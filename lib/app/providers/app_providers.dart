import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/di/injector.dart';
import '../../core/logging/app_logger.dart';
import '../../infrastructure/supabase/supabase_service.dart';

/// Bridges the GetIt service locator (infrastructure singletons) into the
/// Riverpod graph (reactive app/feature state). Features depend on these
/// providers, never on `sl` directly, which keeps them overridable in tests.
final supabaseServiceProvider = Provider<SupabaseService>(
  (ref) => sl<SupabaseService>(),
);

final loggerProvider = Provider<AppLogger>((ref) => sl<AppLogger>());

/// Reactive auth state, re-emitting on sign-in / sign-out / token refresh.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseServiceProvider).onAuthStateChange;
});

/// The currently authenticated user id, or null when signed out.
final currentUserIdProvider = Provider<String?>((ref) {
  // Re-read whenever auth state changes.
  ref.watch(authStateProvider);
  return ref.watch(supabaseServiceProvider).currentUser?.id;
});
