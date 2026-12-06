import 'dart:convert';

import '../../core/constants/storage_keys.dart';
import '../../domain/models/models.dart';
import '../../domain/repositories/user_repository.dart';
import '../sample_data/sample_catalog_data.dart';
import '../services/local_storage_service.dart';

class LocalUserRepository implements UserRepository {
  final LocalStorageService _storage;

  const LocalUserRepository(this._storage);

  @override
  Future<UserProfile?> loadUserProfile() async {
    final raw = _storage.getString(StorageKeys.authUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveUserProfile(UserProfile? profile) async {
    if (profile == null) {
      await _storage.remove(StorageKeys.authUser);
    } else {
      await _storage.setString(
        StorageKeys.authUser,
        jsonEncode(profile.toJson()),
      );
    }
  }

  @override
  Future<bool> isGuest() async {
    return _storage.getBool(StorageKeys.isGuest) ?? false;
  }

  @override
  Future<void> setGuest(bool value) async {
    await _storage.setBool(StorageKeys.isGuest, value);
  }

  @override
  Future<bool> hasCompletedOnboarding() async {
    return _storage.getBool(StorageKeys.onboardingComplete) ?? false;
  }

  @override
  Future<void> setOnboardingComplete(bool value) async {
    await _storage.setBool(StorageKeys.onboardingComplete, value);
  }

  @override
  Future<List<Address>> loadAddresses() async {
    final raw = _storage.getString(StorageKeys.savedAddresses);
    if (raw == null || raw.isEmpty) {
      // Seed default Karachi addresses on first run for smooth demo experience.
      await saveAddresses(SampleCatalogData.defaultAddresses);
      return SampleCatalogData.defaultAddresses;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => Address.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return SampleCatalogData.defaultAddresses;
    }
  }

  @override
  Future<void> saveAddresses(List<Address> addresses) async {
    final encoded = jsonEncode(addresses.map((e) => e.toJson()).toList());
    await _storage.setString(StorageKeys.savedAddresses, encoded);
  }

  @override
  Future<String?> loadSelectedAddressId() async {
    return _storage.getString(StorageKeys.selectedAddressId);
  }

  @override
  Future<void> saveSelectedAddressId(String? id) async {
    if (id == null) {
      await _storage.remove(StorageKeys.selectedAddressId);
    } else {
      await _storage.setString(StorageKeys.selectedAddressId, id);
    }
  }

  @override
  Future<Set<String>> loadWishlistIds() async {
    final list = _storage.getStringList(StorageKeys.wishlistIds);
    return list?.toSet() ?? <String>{};
  }

  @override
  Future<void> saveWishlistIds(Set<String> ids) async {
    await _storage.setStringList(StorageKeys.wishlistIds, ids.toList());
  }

  @override
  Future<Map<String, bool>> loadAppPreferences() async {
    final raw = _storage.getString(StorageKeys.appPreferences);
    if (raw == null || raw.isEmpty) {
      return {'darkMode': false, 'orderAlertsEnabled': true};
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) => MapEntry(key, value as bool));
    } catch (_) {
      return {'darkMode': false, 'orderAlertsEnabled': true};
    }
  }

  @override
  Future<void> saveAppPreferences(Map<String, bool> prefs) async {
    await _storage.setString(StorageKeys.appPreferences, jsonEncode(prefs));
  }

  @override
  Future<void> clearSession() async {
    await _storage.clearAllUserSession();
  }
}
