import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_strings.dart';
import '../error/exceptions.dart';

/// Shared local key-value storage helper wrapping [SharedPreferences] with
/// JSON serialization and consistent [CacheException] handling.
class LocalStorageClient {
  const LocalStorageClient(this._prefs);

  final SharedPreferences _prefs;

  /// Serializes [json] and persists it under [key].
  Future<void> writeJson(String key, Map<String, dynamic> json) async {
    await _prefs.setString(key, jsonEncode(json));
  }

  /// Reads and decodes a JSON object stored under [key].
  ///
  /// Throws [CacheException] when no value exists or decoding fails.
  Map<String, dynamic> readJson(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) {
      throw const CacheException(AppStrings.noSavedData);
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      throw const CacheException(AppStrings.unableToLoadSavedData);
    } on CacheException {
      rethrow;
    } catch (_) {
      throw const CacheException(AppStrings.unableToLoadSavedData);
    }
  }
}
