/// Reusable, pure input validators. Returns `null` when valid, or an error
/// message string when invalid (matching Flutter's `FormFieldValidator`).
abstract final class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$');

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required.';
    if (!_email.hasMatch(v)) return 'Enter a valid email address.';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required.';
    if (v.length < 8) return 'Use at least 8 characters.';
    if (!v.contains(RegExp('[A-Z]'))) return 'Add an uppercase letter.';
    if (!v.contains(RegExp('[0-9]'))) return 'Add a number.';
    return null;
  }

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required.';
    return null;
  }

  static String? pin(String? value, {int length = 6}) {
    final v = value ?? '';
    if (v.length != length) return 'PIN must be $length digits.';
    if (!RegExp(r'^\d+$').hasMatch(v)) return 'PIN must be numeric.';
    return null;
  }
}
