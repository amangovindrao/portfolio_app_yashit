import 'package:local_auth/local_auth.dart';

/// Wraps `local_auth` for fingerprint / Face unlock.
///
/// Used to gate app re-entry and the private Vault. Biometrics never replace
/// the server session — they only unlock locally-held secrets.
class BiometricService {
  BiometricService([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  Future<bool> get isSupported async =>
      await _auth.isDeviceSupported() && await _auth.canCheckBiometrics;

  Future<List<BiometricType>> availableBiometrics() =>
      _auth.getAvailableBiometrics();

  Future<bool> authenticate({
    String reason = 'Authenticate to continue',
  }) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
    } on Object catch (_) {
      return false;
    }
  }
}
