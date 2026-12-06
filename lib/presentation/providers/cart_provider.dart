import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/models/models.dart';
import '../../domain/repositories/cart_repository.dart';

class PromoApplyResult {
  final bool success;
  final String message;

  const PromoApplyResult({required this.success, required this.message});
}

class CartProvider extends ChangeNotifier {
  final CartRepository _cartRepository;

  CartProvider(this._cartRepository);

  bool _isLoading = false;
  List<CartItem> _items = [];
  String? _appliedPromoCode;

  bool get isLoading => _isLoading;
  List<CartItem> get items => List.unmodifiable(_items);
  String? get appliedPromoCode => _appliedPromoCode;
  bool get isEmpty => _items.isEmpty;

  int get totalItemCount =>
      _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.fold(0.0, (sum, item) => sum + item.lineTotal);

  double get deliveryFee {
    if (_items.isEmpty || subtotal >= AppConstants.freeDeliveryThreshold) {
      return 0.0;
    }
    return AppConstants.standardDeliveryFee;
  }

  double get amountUntilFreeDelivery {
    if (subtotal >= AppConstants.freeDeliveryThreshold) return 0.0;
    return AppConstants.freeDeliveryThreshold - subtotal;
  }

  double get discountAmount {
    if (_appliedPromoCode == null) return 0.0;
    final rule = AppConstants.promoCodes[_appliedPromoCode!.toUpperCase()];
    if (rule == null) return 0.0;
    return rule.calculateDiscount(subtotal);
  }

  double get grandTotal {
    final total = subtotal + deliveryFee - discountAmount;
    return total < 0 ? 0.0 : total;
  }

  Future<void> loadCart() async {
    _isLoading = true;
    notifyListeners();
    try {
      _items = await _cartRepository.loadCartItems();
      _appliedPromoCode = await _cartRepository.loadAppliedPromo();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addItem(
    Product product,
    ProductUnitOption unit, {
    int quantity = 1,
  }) async {
    if (!product.inStock || quantity <= 0) return false;

    final existingIndex = _items.indexWhere(
      (i) => i.productId == product.id && i.selectedUnit.id == unit.id,
    );

    if (existingIndex != -1) {
      final existing = _items[existingIndex];
      _items[existingIndex] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _items.add(
        CartItem(
          productId: product.id,
          productName: product.name,
          brand: product.brand,
          imageUrl: product.imageUrl,
          selectedUnit: unit,
          quantity: quantity,
        ),
      );
    }

    await _cartRepository.saveCartItems(_items);
    notifyListeners();
    return true;
  }

  Future<void> updateQuantity(
    String productId,
    String unitId,
    int newQuantity,
  ) async {
    if (newQuantity <= 0) {
      await removeItem(productId, unitId);
      return;
    }

    final index = _items.indexWhere(
      (i) => i.productId == productId && i.selectedUnit.id == unitId,
    );
    if (index != -1) {
      _items[index] = _items[index].copyWith(quantity: newQuantity);
      await _cartRepository.saveCartItems(_items);
      notifyListeners();
    }
  }

  Future<void> removeItem(String productId, String unitId) async {
    _items.removeWhere(
      (i) => i.productId == productId && i.selectedUnit.id == unitId,
    );
    await _cartRepository.saveCartItems(_items);
    notifyListeners();
  }

  Future<PromoApplyResult> applyPromoCode(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) {
      return const PromoApplyResult(
        success: false,
        message: 'Please enter a promo code.',
      );
    }

    final rule = AppConstants.promoCodes[normalized];
    if (rule == null) {
      return const PromoApplyResult(
        success: false,
        message: 'Invalid promo code. Try WELCOME200 or FRESH10.',
      );
    }

    if (subtotal < rule.minOrderAmount) {
      return PromoApplyResult(
        success: false,
        message:
            'Minimum order of Rs. ${rule.minOrderAmount.toInt()} required for ${rule.code}.',
      );
    }

    _appliedPromoCode = rule.code;
    await _cartRepository.saveAppliedPromo(_appliedPromoCode);
    notifyListeners();
    return PromoApplyResult(
      success: true,
      message: '${rule.code} applied! (${rule.description})',
    );
  }

  Future<void> removePromoCode() async {
    _appliedPromoCode = null;
    await _cartRepository.saveAppliedPromo(null);
    notifyListeners();
  }

  Future<void> clearCart() async {
    _items = [];
    _appliedPromoCode = null;
    await _cartRepository.clearCart();
    notifyListeners();
  }
}
