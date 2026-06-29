/// Canonical keys for secure storage, preferences and local cache boxes.
///
/// Centralising keys prevents typos and accidental collisions across features.
abstract final class StorageKeys {
  StorageKeys._();

  // ── Secure storage (flutter_secure_storage) ───────────────────────────────
  static const String accessToken = 'pos.secure.access_token';
  static const String refreshToken = 'pos.secure.refresh_token';
  static const String pinHash = 'pos.secure.pin_hash';
  static const String vaultMasterKey = 'pos.secure.vault_master_key';
  static const String biometricEnabled = 'pos.secure.biometric_enabled';

  // ── Shared preferences (non-secret flags) ─────────────────────────────────
  static const String onboardingComplete = 'pos.prefs.onboarding_complete';
  static const String activeWorkspaceId = 'pos.prefs.active_workspace_id';
  static const String activeThemeVariant = 'pos.prefs.active_theme_variant';
  static const String themeMode = 'pos.prefs.theme_mode';
  static const String locale = 'pos.prefs.locale';
  static const String rememberMe = 'pos.prefs.remember_me';
  static const String reducedMotion = 'pos.prefs.reduced_motion';
  static const String highContrast = 'pos.prefs.high_contrast';
  static const String textScale = 'pos.prefs.text_scale';

  // ── Hive box names (local cache) ──────────────────────────────────────────
  static const String boxCache = 'pos_cache';
  static const String boxSettings = 'pos_settings';
}
