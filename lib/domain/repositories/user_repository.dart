import '../models/models.dart';

abstract class UserRepository {
  Future<UserProfile?> loadUserProfile();
  Future<void> saveUserProfile(UserProfile? profile);
  Future<bool> isGuest();
  Future<void> setGuest(bool value);
  Future<bool> hasCompletedOnboarding();
  Future<void> setOnboardingComplete(bool value);
  Future<List<Address>> loadAddresses();
  Future<void> saveAddresses(List<Address> addresses);
  Future<String?> loadSelectedAddressId();
  Future<void> saveSelectedAddressId(String? id);
  Future<Set<String>> loadWishlistIds();
  Future<void> saveWishlistIds(Set<String> ids);
  Future<Map<String, bool>> loadAppPreferences();
  Future<void> saveAppPreferences(Map<String, bool> prefs);
  Future<void> clearSession();
}
