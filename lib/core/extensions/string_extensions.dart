/// Common string transformations used across the app.
extension StringX on String {
  bool get isBlank => trim().isEmpty;
  bool get isNotBlank => trim().isNotEmpty;

  String get capitalized =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  /// Title Case for headings (e.g. "my portfolio" -> "My Portfolio").
  String get titleCase => split(' ').map((w) => w.capitalized).join(' ');

  /// URL-safe slug (e.g. "My Project!" -> "my-project").
  String get slug => toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'(^-+)|(-+$)'), '');

  String truncate(int max) => length <= max ? this : '${substring(0, max)}…';
}

extension NullableStringX on String? {
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;
  String orEmpty() => this ?? '';
}
