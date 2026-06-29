import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/storage_keys.dart';
import '../../design_system/theme/theme_variant.dart';

/// Exposes the [SharedPreferences] instance. Overridden in `bootstrap` so it is
/// ready synchronously for the rest of the provider graph.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in bootstrap'),
);

/// App-wide theme mode (light/dark/system). Persisted across launches.
class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stored = prefs.getString(StorageKeys.themeMode);
    return ThemeMode.values.firstWhere(
      (m) => m.name == stored,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref
        .read(sharedPreferencesProvider)
        .setString(StorageKeys.themeMode, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

/// Active design-system variant (Glass, Liquid Glass, …). Persisted, and
/// data-driven: switching is just changing state — no rebuild of theme code.
class ThemeController extends Notifier<ThemeVariant> {
  @override
  ThemeVariant build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return ThemeVariant.fromId(prefs.getString(StorageKeys.activeThemeVariant));
  }

  Future<void> setVariant(ThemeVariant variant) async {
    state = variant;
    await ref
        .read(sharedPreferencesProvider)
        .setString(StorageKeys.activeThemeVariant, variant.name);
  }
}

final themeControllerProvider = NotifierProvider<ThemeController, ThemeVariant>(
  ThemeController.new,
);
