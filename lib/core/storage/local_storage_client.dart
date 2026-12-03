import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_strings.dart';
import '../error/exceptions.dart';

/// Shared local key-value storage wrapper around [SharedPreferences] that
/// handles JSON encoding/decoding and throws [CacheException] on errors.
class LocalStorageClient {
  const LocalStorageClient(this._prefs);

  final SharedPreferences _prefs;

  /// Converts [json] into a JSON string and saves it under [key].
  Future<void> writeJson(String key, Map<String, dynamic> json) async {
    await _prefs.setString(key, jsonEncode(json));
  }

  /// Reads and decodes a JSON map stored under [key].
  ///
  /// Throws [CacheException] when nothing is saved or the JSON is invalid.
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
