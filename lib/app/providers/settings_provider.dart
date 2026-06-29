import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/storage_keys.dart';
import 'theme_provider.dart';

/// Accessibility + localization preferences, persisted across launches and
/// applied app-wide in [PortfolioOsApp] (text scaling, reduced motion, high
/// contrast and locale).
class AppSettings {
  const AppSettings({
    required this.reducedMotion,
    required this.highContrast,
    required this.textScale,
    required this.localeCode,
  });

  final bool reducedMotion;
  final bool highContrast;
  final double textScale; // 0.8 .. 1.6
  final String localeCode; // 'system' | 'en' | 'hi' | 'es'

  Locale? get locale => localeCode == 'system' ? null : Locale(localeCode);

  AppSettings copyWith({
    bool? reducedMotion,
    bool? highContrast,
    double? textScale,
    String? localeCode,
  }) {
    return AppSettings(
      reducedMotion: reducedMotion ?? this.reducedMotion,
      highContrast: highContrast ?? this.highContrast,
      textScale: textScale ?? this.textScale,
      localeCode: localeCode ?? this.localeCode,
    );
  }
}

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return AppSettings(
      reducedMotion: prefs.getBool(StorageKeys.reducedMotion) ?? false,
      highContrast: prefs.getBool(StorageKeys.highContrast) ?? false,
      textScale: prefs.getDouble(StorageKeys.textScale) ?? 1.0,
      localeCode: prefs.getString(StorageKeys.locale) ?? 'system',
    );
  }

  Future<void> setReducedMotion({required bool value}) async {
    state = state.copyWith(reducedMotion: value);
    await ref
        .read(sharedPreferencesProvider)
        .setBool(StorageKeys.reducedMotion, value);
  }

  Future<void> setHighContrast({required bool value}) async {
    state = state.copyWith(highContrast: value);
    await ref
        .read(sharedPreferencesProvider)
        .setBool(StorageKeys.highContrast, value);
  }

  Future<void> setTextScale(double value) async {
    final clamped = value.clamp(0.8, 1.6);
    state = state.copyWith(textScale: clamped);
    await ref
        .read(sharedPreferencesProvider)
        .setDouble(StorageKeys.textScale, clamped);
  }

  Future<void> setLocale(String code) async {
    state = state.copyWith(localeCode: code);
    await ref
        .read(sharedPreferencesProvider)
        .setString(StorageKeys.locale, code);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);
