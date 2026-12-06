import 'dart:convert';

import '../../core/constants/storage_keys.dart';
import '../../domain/models/models.dart';
import '../../domain/repositories/order_repository.dart';
import '../services/local_storage_service.dart';

class LocalOrderRepository implements OrderRepository {
  final LocalStorageService _storage;

  const LocalOrderRepository(this._storage);

  @override
  Future<List<Order>> loadOrders() async {
    final raw = _storage.getString(StorageKeys.ordersHistory);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final orders = decoded
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList();
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> saveOrder(Order order) async {
    final orders = await loadOrders();
    orders.insert(0, order);
    await _persist(orders);
  }

  @override
  Future<void> updateOrder(Order order) async {
    final orders = await loadOrders();
    final index = orders.indexWhere((o) => o.id == order.id);
    if (index != -1) {
      orders[index] = order;
      await _persist(orders);
    }
  }

  Future<void> _persist(List<Order> orders) async {
    final encoded = jsonEncode(orders.map((e) => e.toJson()).toList());
    await _storage.setString(StorageKeys.ordersHistory, encoded);
  }
}
