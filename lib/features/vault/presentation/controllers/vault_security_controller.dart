import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/di/injector.dart';
import '../../../../core/security/biometric_service.dart';
import '../../../../core/security/crypto_service.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../data/repositories/vault_repository.dart';
import '../../data/services/vault_key_service.dart';

final vaultKeyServiceProvider = Provider<VaultKeyService>(
  (ref) => VaultKeyService(sl<SecureStorageService>(), sl<CryptoService>()),
);

final vaultRepositoryProvider = Provider<VaultRepository>(
  (ref) => VaultRepository(
    ref.watch(supabaseServiceProvider),
    sl<CryptoService>(),
    ref.watch(vaultKeyServiceProvider),
  ),
);

/// Lock state for the Vault gate.
class VaultLockState {
  const VaultLockState({
    required this.isLocked,
    required this.hasPin,
    required this.biometricAvailable,
    required this.attemptsRemaining,
    required this.initializing,
  });

  const VaultLockState.initial(int maxAttempts)
    : isLocked = true,
      hasPin = false,
      biometricAvailable = false,
      attemptsRemaining = maxAttempts,
      initializing = true;

  final bool isLocked;
  final bool hasPin;
  final bool biometricAvailable;
  final int attemptsRemaining;
  final bool initializing;

  bool get lockedOut => attemptsRemaining <= 0;

  VaultLockState copyWith({
    bool? isLocked,
    bool? hasPin,
    bool? biometricAvailable,
    int? attemptsRemaining,
    bool? initializing,
  }) {
    return VaultLockState(
      isLocked: isLocked ?? this.isLocked,
      hasPin: hasPin ?? this.hasPin,
      biometricAvailable: biometricAvailable ?? this.biometricAvailable,
      attemptsRemaining: attemptsRemaining ?? this.attemptsRemaining,
      initializing: initializing ?? this.initializing,
    );
  }
}

/// Controls Vault access: PIN setup/verification (salted SHA-256), biometric
/// unlock, a failed-attempt counter and explicit lock. The PIN hash + salt live
/// only in the keystore; the raw PIN is never stored.
class VaultLockController extends Notifier<VaultLockState> {
  SecureStorageService get _secure => sl<SecureStorageService>();
  BiometricService get _bio => sl<BiometricService>();
  CryptoService get _crypto => sl<CryptoService>();

  late int _maxAttempts;

  static const _saltKey = '${StorageKeys.pinHash}.salt';

  @override
  VaultLockState build() {
    _maxAttempts = sl<EnvConfig>().maxLoginAttempts;
    unawaited(_load());
    return VaultLockState.initial(_maxAttempts);
  }

  Future<void> _load() async {
    final hasPin = await _secure.contains(StorageKeys.pinHash);
    final bio = await _bio.isSupported;
    state = state.copyWith(
      hasPin: hasPin,
      biometricAvailable: bio,
      initializing: false,
    );
  }

  /// First-time PIN creation (also unlocks).
  Future<void> setPin(String pin) async {
    final salt = _crypto.generateSalt();
    final hash = _crypto.hashPin(pin, salt);
    await _secure.write(_saltKey, salt);
    await _secure.write(StorageKeys.pinHash, hash);
    state = state.copyWith(
      hasPin: true,
      isLocked: false,
      attemptsRemaining: _maxAttempts,
    );
  }

  /// Returns true if the PIN is correct and the Vault is unlocked.
  Future<bool> unlockWithPin(String pin) async {
    final salt = await _secure.read(_saltKey);
    final hash = await _secure.read(StorageKeys.pinHash);
    if (salt == null || hash == null) return false;

    if (_crypto.verifyPin(pin, salt, hash)) {
      state = state.copyWith(isLocked: false, attemptsRemaining: _maxAttempts);
      return true;
    }
    state = state.copyWith(
      attemptsRemaining: (state.attemptsRemaining - 1).clamp(0, _maxAttempts),
    );
    return false;
  }

  Future<bool> unlockWithBiometric() async {
    final ok = await _bio.authenticate(reason: 'Unlock your Vault');
    if (ok) {
      state = state.copyWith(isLocked: false, attemptsRemaining: _maxAttempts);
    }
    return ok;
  }

  void lock() => state = state.copyWith(isLocked: true);

  void resetAttempts() =>
      state = state.copyWith(attemptsRemaining: _maxAttempts);
}

final vaultLockControllerProvider =
    NotifierProvider<VaultLockController, VaultLockState>(
      VaultLockController.new,
    );
