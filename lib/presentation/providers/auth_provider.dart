import 'package:flutter/foundation.dart';

import '../../domain/models/models.dart';
import '../../domain/repositories/user_repository.dart';

class AuthProvider extends ChangeNotifier {
  final UserRepository _userRepository;

  AuthProvider(this._userRepository);

  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;
  UserProfile? _currentUser;
  bool _hasCompletedOnboarding = false;
  List<Address> _addresses = [];
  String? _selectedAddressId;
  Set<String> _wishlistIds = {};
  bool _isDarkMode = false;
  bool _orderAlertsEnabled = true;

  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
  UserProfile? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isGuest => _currentUser?.isGuest ?? false;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  List<Address> get addresses => List.unmodifiable(_addresses);
  Set<String> get wishlistIds => Set.unmodifiable(_wishlistIds);
  bool get isDarkMode => _isDarkMode;
  bool get orderAlertsEnabled => _orderAlertsEnabled;

  Address? get selectedAddress {
    if (_addresses.isEmpty) return null;
    if (_selectedAddressId != null) {
      final match = _addresses.where((a) => a.id == _selectedAddressId);
      if (match.isNotEmpty) return match.first;
    }
    final defaultMatch = _addresses.where((a) => a.isDefault);
    return defaultMatch.isNotEmpty ? defaultMatch.first : _addresses.first;
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    try {
      _hasCompletedOnboarding = await _userRepository.hasCompletedOnboarding();
      _currentUser = await _userRepository.loadUserProfile();
      _addresses = await _userRepository.loadAddresses();
      _selectedAddressId = await _userRepository.loadSelectedAddressId();
      _wishlistIds = await _userRepository.loadWishlistIds();
      final prefs = await _userRepository.loadAppPreferences();
      _isDarkMode = prefs['darkMode'] ?? false;
      _orderAlertsEnabled = prefs['orderAlertsEnabled'] ?? true;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to initialize session.';
    } finally {
      _isInitialized = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> completeOnboarding() async {
    _hasCompletedOnboarding = true;
    await _userRepository.setOnboardingComplete(true);
    notifyListeners();
  }

  Future<bool> loginDemo(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final nameFromEmail = email.split('@').first.replaceAll('.', ' ');
      final displayName = nameFromEmail.isEmpty ? 'DukaanGo User' : nameFromEmail;
      final profile = UserProfile(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        fullName: displayName,
        email: email.trim(),
        phone: '0300-1234567',
        isGuest: false,
        avatarInitials: UserProfile.computeInitials(displayName),
        createdAt: DateTime.now(),
      );
      _currentUser = profile;
      await _userRepository.saveUserProfile(profile);
      await _userRepository.setGuest(false);
      return true;
    } catch (_) {
      _errorMessage = 'Unable to sign in. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> registerDemo({
    required String fullName,
    required String email,
    required String phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final profile = UserProfile(
        id: 'user_${DateTime.now().millisecondsSinceEpoch}',
        fullName: fullName.trim(),
        email: email.trim(),
        phone: phone.trim(),
        isGuest: false,
        avatarInitials: UserProfile.computeInitials(fullName),
        createdAt: DateTime.now(),
      );
      _currentUser = profile;
      await _userRepository.saveUserProfile(profile);
      await _userRepository.setGuest(false);
      return true;
    } catch (_) {
      _errorMessage = 'Registration failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> continueAsGuest() async {
    final guest = UserProfile(
      id: 'guest_user',
      fullName: 'Guest Shopper',
      email: 'guest@dukaango.pk',
      phone: '0300-0000000',
      isGuest: true,
      avatarInitials: 'GS',
      createdAt: DateTime.now(),
    );
    _currentUser = guest;
    await _userRepository.saveUserProfile(guest);
    await _userRepository.setGuest(true);
    notifyListeners();
  }

  Future<void> updateProfile({
    required String fullName,
    required String email,
    required String phone,
  }) async {
    if (_currentUser == null) return;
    final updated = _currentUser!.copyWith(
      fullName: fullName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      isGuest: false,
      avatarInitials: UserProfile.computeInitials(fullName),
    );
    _currentUser = updated;
    await _userRepository.saveUserProfile(updated);
    await _userRepository.setGuest(false);
    notifyListeners();
  }

  Future<void> addAddress(Address address) async {
    var updatedList = List<Address>.from(_addresses);
    if (address.isDefault) {
      updatedList = updatedList.map((a) => a.copyWith(isDefault: false)).toList();
    }
    updatedList.add(address);
    _addresses = updatedList;
    if (address.isDefault || _selectedAddressId == null) {
      _selectedAddressId = address.id;
      await _userRepository.saveSelectedAddressId(address.id);
    }
    await _userRepository.saveAddresses(_addresses);
    notifyListeners();
  }

  Future<void> updateAddress(Address address) async {
    var updatedList = _addresses.map((a) {
      if (a.id == address.id) return address;
      return address.isDefault ? a.copyWith(isDefault: false) : a;
    }).toList();
    _addresses = updatedList;
    await _userRepository.saveAddresses(_addresses);
    notifyListeners();
  }

  Future<void> deleteAddress(String id) async {
    _addresses = _addresses.where((a) => a.id != id).toList();
    if (_selectedAddressId == id) {
      _selectedAddressId = _addresses.isNotEmpty ? _addresses.first.id : null;
      await _userRepository.saveSelectedAddressId(_selectedAddressId);
    }
    await _userRepository.saveAddresses(_addresses);
    notifyListeners();
  }

  Future<void> selectAddress(String id) async {
    _selectedAddressId = id;
    await _userRepository.saveSelectedAddressId(id);
    notifyListeners();
  }

  bool isWishlisted(String productId) => _wishlistIds.contains(productId);

  Future<void> toggleWishlist(String productId) async {
    final updated = Set<String>.from(_wishlistIds);
    if (updated.contains(productId)) {
      updated.remove(productId);
    } else {
      updated.add(productId);
    }
    _wishlistIds = updated;
    await _userRepository.saveWishlistIds(_wishlistIds);
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;
    await _userRepository.saveAppPreferences({
      'darkMode': _isDarkMode,
      'orderAlertsEnabled': _orderAlertsEnabled,
    });
    notifyListeners();
  }

  Future<void> toggleOrderAlerts(bool value) async {
    _orderAlertsEnabled = value;
    await _userRepository.saveAppPreferences({
      'darkMode': _isDarkMode,
      'orderAlertsEnabled': _orderAlertsEnabled,
    });
    notifyListeners();
  }

  Future<void> logout() async {
    _currentUser = null;
    await _userRepository.clearSession();
    notifyListeners();
  }
}
