import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/env_config.dart';

/// Thin wrapper that owns Supabase initialization and exposes typed accessors
/// for auth, the Postgres client, storage and realtime. Repositories depend on
/// this service (via DI) rather than the global `Supabase.instance`, keeping
/// them testable.
class SupabaseService {
  SupabaseService(this._client);

  final SupabaseClient _client;

  static Future<SupabaseService> initialize(EnvConfig env) async {
    await Supabase.initialize(
      url: env.supabaseUrl,
      // anonKey remains the supported public client key for our SDK version;
      // publishableKey migration is tracked for a future SDK upgrade.
      // ignore: deprecated_member_use
      anonKey: env.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce, // secure auth code flow
      ),
      realtimeClientOptions: const RealtimeClientOptions(
        logLevel: RealtimeLogLevel.error,
      ),
    );
    return SupabaseService(Supabase.instance.client);
  }

  SupabaseClient get client => _client;
  GoTrueClient get auth => _client.auth;
  SupabaseStorageClient get storage => _client.storage;

  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;
  String? get accessToken => currentSession?.accessToken;
  bool get isSignedIn => currentSession != null;

  /// Emits on every auth state transition (sign-in, sign-out, token refresh).
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  /// Returns a query builder for [table], scoped by RLS on the server.
  SupabaseQueryBuilder from(String table) => _client.from(table);

  Future<String?> refreshSession() async {
    final res = await _client.auth.refreshSession();
    return res.session?.accessToken;
  }
}
