import '../models/models.dart';

abstract class CartRepository {
  Future<List<CartItem>> loadCartItems();
  Future<void> saveCartItems(List<CartItem> items);
  Future<String?> loadAppliedPromo();
  Future<void> saveAppliedPromo(String? promoCode);
  Future<void> clearCart();
}
