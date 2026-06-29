import '../constants/app_constants.dart';

/// Describes how a cached entry should be treated by the multi-layer cache.
class CachePolicy {
  const CachePolicy({
    this.ttl = AppConstants.defaultCacheTtl,
    this.staleWhileRevalidate = true,
  });

  /// How long the entry is considered fresh.
  final Duration ttl;

  /// When true, stale data is returned immediately while a background refresh
  /// updates the cache (great for instant-feeling UIs).
  final bool staleWhileRevalidate;

  static const CachePolicy networkOnly = CachePolicy(
    ttl: Duration.zero,
    staleWhileRevalidate: false,
  );

  static const CachePolicy longLived = CachePolicy(ttl: Duration(hours: 24));
}

/// A cache entry envelope storing the payload + when it was written.
class CacheEntry<T> {
  const CacheEntry({required this.value, required this.savedAt});

  final T value;
  final DateTime savedAt;

  bool isFresh(Duration ttl) => DateTime.now().difference(savedAt) < ttl;
}
