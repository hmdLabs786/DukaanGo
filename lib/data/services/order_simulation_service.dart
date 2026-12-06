import 'dart:async';

import '../../domain/models/order.dart';

/// Portfolio simulation engine that drives local order status progression:
/// `placed` -> `confirmed` -> `packing` -> `outForDelivery` -> `delivered`.
///
/// Supports both timed automatic progression and on-demand manual advancement
/// for instant portfolio demo testing.
class OrderSimulationService {
  final Map<String, Timer> _activeTimers = {};

  static const List<OrderStatus> _progressionSequence = [
    OrderStatus.placed,
    OrderStatus.confirmed,
    OrderStatus.packing,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  /// Returns the next [OrderStatus] in the progression, or `null` if terminal.
  OrderStatus? nextStatusFor(OrderStatus current) {
    final index = _progressionSequence.indexOf(current);
    if (index == -1 || index >= _progressionSequence.length - 1) {
      return null;
    }
    return _progressionSequence[index + 1];
  }

  /// Starts periodic simulated progression for [orderId].
  void startSimulation({
    required String orderId,
    required OrderStatus initialStatus,
    required void Function(String orderId, OrderStatus nextStatus) onAdvance,
    Duration stepInterval = const Duration(seconds: 12),
  }) {
    stopSimulation(orderId);
    if (nextStatusFor(initialStatus) == null) return;

    _activeTimers[orderId] = Timer.periodic(stepInterval, (timer) {
      onAdvance(orderId, initialStatus);
    });
  }

  void stopSimulation(String orderId) {
    _activeTimers.remove(orderId)?.cancel();
  }

  void dispose() {
    for (final timer in _activeTimers.values) {
      timer.cancel();
    }
    _activeTimers.clear();
  }
}
