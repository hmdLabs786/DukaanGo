import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/storage_keys.dart';

/// Clean wrapper around [SharedPreferences] with safe error handling.
class LocalStorageService {
  final SharedPreferences _prefs;

  const LocalStorageService(this._prefs);

  String? getString(String key) {
    try {
      return _prefs.getString(key);
    } catch (_) {
      return null;
    }
  }

  Future<bool> setString(String key, String value) async {
    try {
      return await _prefs.setString(key, value);
    } catch (_) {
      return false;
    }
  }

  bool? getBool(String key) {
    try {
      return _prefs.getBool(key);
    } catch (_) {
      return null;
    }
  }

  Future<bool> setBool(String key, bool value) async {
    try {
      return await _prefs.setBool(key, value);
    } catch (_) {
      return false;
    }
  }

  List<String>? getStringList(String key) {
    try {
      return _prefs.getStringList(key);
    } catch (_) {
      return null;
    }
  }

  Future<bool> setStringList(String key, List<String> value) async {
    try {
      return await _prefs.setStringList(key, value);
    } catch (_) {
      return false;
    }
  }

  Future<bool> remove(String key) async {
    try {
      return await _prefs.remove(key);
    } catch (_) {
      return false;
    }
  }

  /// Clears user session keys while preserving onboarding and app preferences.
  Future<void> clearAllUserSession() async {
    await remove(StorageKeys.authUser);
    await remove(StorageKeys.isGuest);
    await remove(StorageKeys.cartItems);
    await remove(StorageKeys.appliedPromo);
  }
}
