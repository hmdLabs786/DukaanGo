import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../data/services/order_simulation_service.dart';
import '../../domain/models/models.dart';
import '../../domain/repositories/order_repository.dart';
import 'cart_provider.dart';
import 'notification_provider.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _orderRepository;
  final OrderSimulationService _simulationService;

  OrderProvider(this._orderRepository, this._simulationService);

  bool _isLoading = false;
  String? _errorMessage;
  List<Order> _orders = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Order> get orders => List.unmodifiable(_orders);

  List<Order> get activeOrders => _orders
      .where(
        (o) =>
            o.status != OrderStatus.delivered &&
            o.status != OrderStatus.cancelled,
      )
      .toList();

  List<Order> get pastOrders => _orders
      .where(
        (o) =>
            o.status == OrderStatus.delivered ||
            o.status == OrderStatus.cancelled,
      )
      .toList();

  Order? getOrderById(String id) {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadOrders({NotificationProvider? notificationProvider}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _orders = await _orderRepository.loadOrders();
      for (final order in activeOrders) {
        _startOrderSimulation(order, notificationProvider);
      }
    } catch (_) {
      _errorMessage = 'Failed to load orders.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Order?> placeOrder({
    required CartProvider cartProvider,
    required Address deliveryAddress,
    required String customerName,
    required String customerPhone,
    String deliveryInstructions = '',
    NotificationProvider? notificationProvider,
  }) async {
    if (cartProvider.isEmpty) {
      _errorMessage = 'Cannot place an order with an empty cart.';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final now = DateTime.now();
      final randomCode = 1000 + Random().nextInt(9000);
      final orderId = 'ord_${now.millisecondsSinceEpoch}';
      final referenceCode = 'DG-${now.year}-$randomCode';

      final orderItems = cartProvider.items
          .map(
            (item) => OrderItem(
              productId: item.productId,
              productName: item.productName,
              unitLabel: item.selectedUnit.label,
              unitPrice: item.selectedUnit.price,
              quantity: item.quantity,
              imageUrl: item.imageUrl,
            ),
          )
          .toList();

      final newOrder = Order(
        id: orderId,
        referenceCode: referenceCode,
        items: orderItems,
        subtotal: cartProvider.subtotal,
        deliveryFee: cartProvider.deliveryFee,
        discountAmount: cartProvider.discountAmount,
        promoCode: cartProvider.appliedPromoCode,
        totalAmount: cartProvider.grandTotal,
        deliveryAddress: deliveryAddress,
        customerName: customerName.trim(),
        customerPhone: customerPhone.trim(),
        deliveryInstructions: deliveryInstructions.trim(),
        paymentMethod: 'Cash on Delivery (COD)',
        status: OrderStatus.placed,
        createdAt: now,
        updatedAt: now,
        statusTimeline: {OrderStatus.placed: now},
      );

      await _orderRepository.saveOrder(newOrder);
      _orders.insert(0, newOrder);
      await cartProvider.clearCart();

      await notificationProvider?.addNotification(
        title: 'Order Placed ($referenceCode)',
        body:
            'Your Cash on Delivery order has been received and is awaiting confirmation.',
        type: 'order',
        relatedOrderId: orderId,
      );

      _startOrderSimulation(newOrder, notificationProvider);
      return newOrder;
    } catch (_) {
      _errorMessage = 'Failed to place order. Please try again.';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelOrder(
    String orderId, {
    NotificationProvider? notificationProvider,
  }) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return false;

    final order = _orders[index];
    if (!order.canCancel) return false;

    _simulationService.stopSimulation(orderId);
    final now = DateTime.now();
    final updatedTimeline = Map<OrderStatus, DateTime>.from(order.statusTimeline)
      ..[OrderStatus.cancelled] = now;

    final updatedOrder = order.copyWith(
      status: OrderStatus.cancelled,
      updatedAt: now,
      statusTimeline: updatedTimeline,
    );

    _orders[index] = updatedOrder;
    await _orderRepository.updateOrder(updatedOrder);

    await notificationProvider?.addNotification(
      title: 'Order Cancelled (${order.referenceCode})',
      body: 'Your order has been cancelled as requested.',
      type: 'order',
      relatedOrderId: orderId,
    );

    notifyListeners();
    return true;
  }

  Future<void> advanceOrderStatusForDemo(
    String orderId, {
    NotificationProvider? notificationProvider,
  }) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) return;

    final order = _orders[index];
    final nextStatus = _simulationService.nextStatusFor(order.status);
    if (nextStatus == null) {
      _simulationService.stopSimulation(orderId);
      return;
    }

    final now = DateTime.now();
    final updatedTimeline = Map<OrderStatus, DateTime>.from(order.statusTimeline)
      ..[nextStatus] = now;

    final updatedOrder = order.copyWith(
      status: nextStatus,
      updatedAt: now,
      statusTimeline: updatedTimeline,
    );

    _orders[index] = updatedOrder;
    await _orderRepository.updateOrder(updatedOrder);

    if (_simulationService.nextStatusFor(nextStatus) == null) {
      _simulationService.stopSimulation(orderId);
    }

    await notificationProvider?.addNotification(
      title: '${nextStatus.title} (${order.referenceCode})',
      body: nextStatus.description,
      type: 'order',
      relatedOrderId: orderId,
    );

    notifyListeners();
  }

  void _startOrderSimulation(
    Order order,
    NotificationProvider? notificationProvider,
  ) {
    _simulationService.startSimulation(
      orderId: order.id,
      initialStatus: order.status,
      onAdvance: (id, _) {
        advanceOrderStatusForDemo(
          id,
          notificationProvider: notificationProvider,
        );
      },
    );
  }

  @override
  void dispose() {
    _simulationService.dispose();
    super.dispose();
  }
}
