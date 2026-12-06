import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/models.dart';
import '../../providers/notification_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/state_views.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
  });

  static const List<OrderStatus> _milestones = [
    OrderStatus.placed,
    OrderStatus.confirmed,
    OrderStatus.packing,
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
  ];

  Future<void> _confirmCancel(
    BuildContext context,
    OrderProvider orderProvider,
    Order order,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Order?'),
        content: Text(
          'Are you sure you want to cancel order ${order.referenceCode}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep Order'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await orderProvider.cancelOrder(
        order.id,
        notificationProvider: context.read<NotificationProvider>(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final orderProvider = context.watch<OrderProvider>();
    final order = orderProvider.getOrderById(orderId);

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Order Tracking')),
        body: ErrorStateView(
          message: 'Order not found.',
          onRetry: () => orderProvider.loadOrders(
            notificationProvider: context.read<NotificationProvider>(),
          ),
        ),
      );
    }

    final isTerminal = order.status == OrderStatus.delivered ||
        order.status == OrderStatus.cancelled;

    return Scaffold(
      appBar: AppBar(
        title: Text(order.referenceCode),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Simulation Control Card
          if (!isTerminal)
            Card(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(
                      Icons.science_outlined,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Simulated Order Tracking',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                          Text(
                            'Tap to advance status for instant demo testing.',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => orderProvider.advanceOrderStatusForDemo(
                        order.id,
                        notificationProvider:
                            context.read<NotificationProvider>(),
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: Size.zero,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: const Text('Advance Status'),
                    ),
                  ],
                ),
              ),
            ),
          if (!isTerminal) const SizedBox(height: 14),

          // Status Timeline or Cancelled Banner
          if (order.status == OrderStatus.cancelled)
            Card(
              color: AppColors.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.cancel_rounded, color: AppColors.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Order Cancelled',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            OrderStatus.cancelled.description,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Status Timeline',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...List.generate(_milestones.length, (index) {
                      final milestone = _milestones[index];
                      final isCompleted =
                          order.status.stepIndex >= milestone.stepIndex;
                      final isCurrent = order.status == milestone;
                      final timestamp = order.statusTimeline[milestone];
                      final isLast = index == _milestones.length - 1;

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: isCompleted
                                      ? AppColors.primary
                                      : theme.colorScheme.surfaceContainerHighest,
                                  shape: BoxShape.circle,
                                  border: isCurrent
                                      ? Border.all(
                                          color: AppColors.primaryContainer,
                                          width: 3,
                                        )
                                      : null,
                                ),
                                child: Icon(
                                  isCompleted
                                      ? Icons.check
                                      : Icons.circle_outlined,
                                  size: 14,
                                  color: isCompleted
                                      ? Colors.white
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              if (!isLast)
                                Container(
                                  width: 2,
                                  height: 36,
                                  color: isCompleted
                                      ? AppColors.primary
                                      : theme.colorScheme.outline,
                                ),
                            ],
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        milestone.title,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                          fontWeight: isCurrent
                                              ? FontWeight.w800
                                              : FontWeight.w600,
                                          color: isCompleted
                                              ? null
                                              : theme.colorScheme
                                                  .onSurfaceVariant,
                                        ),
                                      ),
                                      if (timestamp != null)
                                        Text(
                                          DateFormatter.formatRelativeTime(
                                            timestamp,
                                          ),
                                          style: theme.textTheme.labelSmall,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    milestone.description,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),

          // Delivery & Payment Info Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Delivery & Payment',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${order.customerName} • ${order.customerPhone}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    order.deliveryAddress.formattedSummary,
                    style: theme.textTheme.bodySmall,
                  ),
                  if (order.deliveryInstructions.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Note: ${order.deliveryInstructions}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.payments_outlined, size: 18),
                      const SizedBox(width: 8),
                      Text(order.paymentMethod, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Itemized Receipt Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Itemized Receipt',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...order.items.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.quantity}x ${item.productName} (${item.unitLabel})',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.formatPKR(item.lineTotal),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(),
                  ),
                  _ReceiptRow(
                    label: 'Subtotal',
                    value: CurrencyFormatter.formatPKR(order.subtotal),
                  ),
                  const SizedBox(height: 4),
                  _ReceiptRow(
                    label: 'Delivery Fee',
                    value: order.deliveryFee == 0
                        ? 'FREE'
                        : CurrencyFormatter.formatPKR(order.deliveryFee),
                  ),
                  if (order.discountAmount > 0) ...[
                    const SizedBox(height: 4),
                    _ReceiptRow(
                      label: 'Promo Discount',
                      value:
                          '-${CurrencyFormatter.formatPKR(order.discountAmount)}',
                    ),
                  ],
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(),
                  ),
                  _ReceiptRow(
                    label: 'Total',
                    value: CurrencyFormatter.formatPKR(order.totalAmount),
                    isBold: true,
                  ),
                ],
              ),
            ),
          ),

          if (order.canCancel) ...[
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: () => _confirmCancel(context, orderProvider, order),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
              child: const Text('Cancel Order'),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = isBold
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : theme.textTheme.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}
