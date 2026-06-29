import 'package:intl/intl.dart';

/// Date/time formatting helpers backed by `intl`.
extension DateTimeX on DateTime {
  String get yMMMd => DateFormat.yMMMd().format(this);
  String get yMMMMd => DateFormat.yMMMMd().format(this);
  String get monthYear => DateFormat.yMMMM().format(this);

  /// Relative, human-friendly "time ago" label.
  String get timeAgo {
    final diff = DateTime.now().difference(this);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays < 365) return '${(diff.inDays / 30).floor()}mo ago';
    return '${(diff.inDays / 365).floor()}y ago';
  }
}
