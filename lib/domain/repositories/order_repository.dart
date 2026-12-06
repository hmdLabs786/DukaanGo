import '../models/models.dart';

abstract class OrderRepository {
  Future<List<Order>> loadOrders();
  Future<void> saveOrder(Order order);
  Future<void> updateOrder(Order order);
}
