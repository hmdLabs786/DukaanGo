import 'dart:convert';

import '../../core/constants/storage_keys.dart';
import '../../domain/models/models.dart';
import '../../domain/repositories/cart_repository.dart';
import '../services/local_storage_service.dart';

class LocalCartRepository implements CartRepository {
  final LocalStorageService _storage;

  const LocalCartRepository(this._storage);

  @override
  Future<List<CartItem>> loadCartItems() async {
    final raw = _storage.getString(StorageKeys.cartItems);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveCartItems(List<CartItem> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _storage.setString(StorageKeys.cartItems, encoded);
  }

  @override
  Future<String?> loadAppliedPromo() async {
    return _storage.getString(StorageKeys.appliedPromo);
  }

  @override
  Future<void> saveAppliedPromo(String? promoCode) async {
    if (promoCode == null || promoCode.isEmpty) {
      await _storage.remove(StorageKeys.appliedPromo);
    } else {
      await _storage.setString(StorageKeys.appliedPromo, promoCode);
    }
  }

  @override
  Future<void> clearCart() async {
    await _storage.remove(StorageKeys.cartItems);
    await _storage.remove(StorageKeys.appliedPromo);
  }
}
