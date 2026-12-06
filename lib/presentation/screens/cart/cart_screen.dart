import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../domain/models/models.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../widgets/product_image.dart';
import '../../widgets/quantity_stepper.dart';
import '../../widgets/state_views.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promoController = TextEditingController();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  Future<void> _confirmClearCart(BuildContext context, CartProvider cart) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear Basket?'),
        content: const Text('Remove all items from your shopping basket?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await cart.clearCart();
    }
  }

  Future<void> _applyPromo(CartProvider cart, String code) async {
    final result = await cart.applyPromoCode(code);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success ? AppColors.success : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.watch<CartProvider>();
    final catalog = context.read<CatalogProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          cart.isEmpty
              ? 'My Basket'
              : 'My Basket (${cart.totalItemCount})',
        ),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              onPressed: () => _confirmClearCart(context, cart),
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Clear Cart',
            ),
        ],
      ),
      body: cart.isEmpty
          ? EmptyStateView(
              icon: Icons.shopping_basket_outlined,
              title: 'Your basket is empty',
              subtitle:
                  'Add fresh Pakistani groceries, dairy, or daily essentials to get started.',
              actionLabel: 'Start Shopping',
              onAction: () => context.go(AppRoutes.categories),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                // Free Delivery Progress Card
                _FreeDeliveryCard(
                  subtotal: cart.subtotal,
                  amountRemaining: cart.amountUntilFreeDelivery,
                ),
                const SizedBox(height: 14),

                // Cart Items
                ...cart.items.map((item) {
                  final product = catalog.getProductById(item.productId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _CartItemCard(
                      item: item,
                      categoryId: product?.categoryId ?? '',
                      maxStock: product?.stockCount ?? 99,
                      onIncrement: () => cart.updateQuantity(
                        item.productId,
                        item.selectedUnit.id,
                        item.quantity + 1,
                      ),
                      onDecrement: () => cart.updateQuantity(
                        item.productId,
                        item.selectedUnit.id,
                        item.quantity - 1,
                      ),
                      onRemove: () async {
                        await cart.removeItem(
                          item.productId,
                          item.selectedUnit.id,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${item.productName} removed'),
                            action: product != null
                                ? SnackBarAction(
                                    label: 'Undo',
                                    onPressed: () => cart.addItem(
                                      product,
                                      item.selectedUnit,
                                      quantity: item.quantity,
                                    ),
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
                  );
                }),
                const SizedBox(height: 6),

                // Promo Code Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Promo Code',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (cart.appliedPromoCode != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.successContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.local_offer,
                                  size: 18,
                                  color: AppColors.primaryDark,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${cart.appliedPromoCode} applied (-${CurrencyFormatter.formatPKR(cart.discountAmount)})',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: cart.removePromoCode,
                                  child: const Text('Remove'),
                                ),
                              ],
                            ),
                          )
                        else ...[
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _promoController,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  decoration: const InputDecoration(
                                    hintText: 'Enter promo code',
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              FilledButton(
                                onPressed: () =>
                                    _applyPromo(cart, _promoController.text),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(88, 48),
                                ),
                                child: const Text('Apply'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Tap to test demo promo:',
                                style: theme.textTheme.labelSmall,
                              ),
                              ActionChip(
                                label: const Text('WELCOME200'),
                                onPressed: () {
                                  _promoController.text = 'WELCOME200';
                                  _applyPromo(cart, 'WELCOME200');
                                },
                              ),
                              ActionChip(
                                label: const Text('FRESH10'),
                                onPressed: () {
                                  _promoController.text = 'FRESH10';
                                  _applyPromo(cart, 'FRESH10');
                                },
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Bill Summary Card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bill Summary',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _BillRow(
                          label: 'Subtotal',
                          value: CurrencyFormatter.formatPKR(cart.subtotal),
                        ),
                        const SizedBox(height: 6),
                        _BillRow(
                          label: 'Delivery Fee',
                          value: cart.deliveryFee == 0
                              ? 'FREE'
                              : CurrencyFormatter.formatPKR(cart.deliveryFee),
                          valueColor:
                              cart.deliveryFee == 0 ? AppColors.success : null,
                        ),
                        if (cart.discountAmount > 0) ...[
                          const SizedBox(height: 6),
                          _BillRow(
                            label: 'Promo Discount',
                            value:
                                '-${CurrencyFormatter.formatPKR(cart.discountAmount)}',
                            valueColor: AppColors.success,
                          ),
                        ],
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(),
                        ),
                        _BillRow(
                          label: 'Grand Total',
                          value: CurrencyFormatter.formatPKR(cart.grandTotal),
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(
                    top: BorderSide(color: theme.colorScheme.outline),
                  ),
                ),
                child: FilledButton(
                  onPressed: () => context.push(AppRoutes.checkout),
                  child: Text(
                    'Proceed to Checkout • ${CurrencyFormatter.formatPKR(cart.grandTotal)}',
                  ),
                ),
              ),
            ),
    );
  }
}

class _FreeDeliveryCard extends StatelessWidget {
  final double subtotal;
  final double amountRemaining;

  const _FreeDeliveryCard({
    required this.subtotal,
    required this.amountRemaining,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unlocked = amountRemaining <= 0;
    final progress =
        (subtotal / AppConstants.freeDeliveryThreshold).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  unlocked
                      ? Icons.check_circle_rounded
                      : Icons.local_shipping_outlined,
                  size: 18,
                  color: unlocked ? AppColors.success : theme.colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    unlocked
                        ? 'Yay! You unlocked FREE delivery'
                        : 'Add ${CurrencyFormatter.formatPKR(amountRemaining)} more for FREE delivery',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: unlocked ? AppColors.success : null,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: unlocked ? AppColors.success : theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  final CartItem item;
  final String categoryId;
  final int maxStock;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onRemove;

  const _CartItemCard({
    required this.item,
    required this.categoryId,
    required this.maxStock,
    required this.onIncrement,
    required this.onDecrement,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            ProductImage(
              imageUrl: item.imageUrl,
              categoryId: categoryId,
              width: 68,
              height: 68,
              borderRadius: BorderRadius.circular(12),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.productName,
                          style: theme.textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      InkWell(
                        onTap: onRemove,
                        child: Icon(
                          Icons.close,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.brand} • ${item.selectedUnit.label}',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        CurrencyFormatter.formatPKR(item.lineTotal),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      QuantityStepper(
                        quantity: item.quantity,
                        maxQuantity: maxStock,
                        compact: true,
                        onIncrement: onIncrement,
                        onDecrement: onDecrement,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  const _BillRow({
    required this.label,
    required this.value,
    this.valueColor,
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
        Text(
          value,
          style: style?.copyWith(color: valueColor),
        ),
      ],
    );
  }
}
