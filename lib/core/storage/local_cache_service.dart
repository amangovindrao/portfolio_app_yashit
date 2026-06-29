import 'dart:convert';

import 'package:hive_ce_flutter/hive_flutter.dart';

import '../constants/storage_keys.dart';

/// Local persistence + cache layer backed by Hive CE.
///
/// Stores JSON-encoded envelopes (`{ "savedAt": <ms>, "value": <json> }`) so
/// the cache TTL can be enforced without per-type adapters. Non-sensitive only;
/// secrets always go through [SecureStorageService].
class LocalCacheService {
  LocalCacheService(this._box);

  final Box<dynamic> _box;

  /// Opens the Hive boxes. Call once during bootstrap after `Hive.initFlutter`.
  static Future<LocalCacheService> open() async {
    final box = await Hive.openBox<dynamic>(StorageKeys.boxCache);
    return LocalCacheService(box);
  }

  Future<void> putJson(String key, Object value) async {
    final envelope = jsonEncode({
      'savedAt': DateTime.now().millisecondsSinceEpoch,
      'value': value,
    });
    await _box.put(key, envelope);
  }

  /// Returns the decoded value and the time it was saved, or null if missing.
  ({dynamic value, DateTime savedAt})? getJson(String key) {
    final raw = _box.get(key);
    if (raw is! String) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return (
      value: map['value'],
      savedAt: DateTime.fromMillisecondsSinceEpoch(map['savedAt'] as int),
    );
  }

  Future<void> remove(String key) => _box.delete(key);
  Future<void> clear() => _box.clear();
  bool contains(String key) => _box.containsKey(key);
}
