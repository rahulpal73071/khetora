import 'package:hive_flutter/hive_flutter.dart';

import '../constants/app_constants.dart';

/// Thin wrapper around Hive used for offline caching of list screens
/// (land/equipment/crop listings, weather, mandi prices) so the app remains
/// usable with a weak/no connection - a core requirement for rural users.
class HiveService {
  HiveService._();

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(AppConstants.hiveCacheBox);
    await Hive.openBox(AppConstants.hiveSettingsBox);
  }

  static Box get cacheBox => Hive.box(AppConstants.hiveCacheBox);
  static Box get settingsBox => Hive.box(AppConstants.hiveSettingsBox);

  /// Caches a JSON-serializable payload (List or Map) under [key] along with
  /// the time it was written, so callers can decide whether it's stale.
  static Future<void> cacheJson(String key, dynamic jsonData) async {
    await cacheBox.put(key, {
      'data': jsonData,
      'cached_at': DateTime.now().toIso8601String(),
    });
  }

  static Map<String, dynamic>? readCached(String key) {
    final raw = cacheBox.get(key);
    if (raw == null) return null;
    return Map<String, dynamic>.from(raw as Map);
  }

  static bool isStale(String key, Duration maxAge) {
    final entry = readCached(key);
    if (entry == null) return true;
    final cachedAt = DateTime.tryParse(entry['cached_at'] as String);
    if (cachedAt == null) return true;
    return DateTime.now().difference(cachedAt) > maxAge;
  }

  // --- Settings (language preference, onboarding-seen flag, etc.) ---
  static String? get languageCode => settingsBox.get('language_code') as String?;
  static Future<void> setLanguageCode(String code) => settingsBox.put('language_code', code);

  static bool get hasSeenLanguageSelect => settingsBox.get('has_seen_language_select', defaultValue: false) as bool;
  static Future<void> setHasSeenLanguageSelect(bool value) => settingsBox.put('has_seen_language_select', value);
}
