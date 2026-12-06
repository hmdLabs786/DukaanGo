import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../domain/models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/state_views.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _instructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    final address = auth.selectedAddress;
    final user = auth.currentUser;
    _nameController = TextEditingController(
      text: address?.fullName ?? user?.fullName ?? '',
    );
    _phoneController = TextEditingController(
      text: address?.phone ?? user?.phone ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _instructionsController.dispose();
    super.dispose();
  }

  void _showAddressPicker(BuildContext context, AuthProvider auth) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final addresses = auth.addresses;
        final selected = auth.selectedAddress;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Choose Delivery Address',
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                ...addresses.map((addr) {
                  final isSelected = selected?.id == addr.id;
                  return ListTile(
                    leading: Icon(
                      addr.label.toLowerCase() == 'office'
                          ? Icons.work_outline
                          : Icons.home_outlined,
                      color: isSelected
                          ? Theme.of(sheetContext).colorScheme.primary
                          : null,
                    ),
                    title: Text('${addr.label} • ${addr.area}'),
                    subtitle: Text(
                      addr.formattedSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: isSelected
                        ? Icon(
                            Icons.check_circle,
                            color: Theme.of(sheetContext).colorScheme.primary,
                          )
                        : null,
                    onTap: () {
                      auth.selectAddress(addr.id);
                      Navigator.pop(sheetContext);
                    },
                  );
                }),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    context.push(AppRoutes.addresses);
                  },
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: const Text('Add / Manage Addresses'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _placeOrder(
    BuildContext context,
    CartProvider cart,
    Address? address,
  ) async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted customer details.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (address == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a delivery address.')),
      );
      return;
    }

    final orderProvider = context.read<OrderProvider>();
    final notificationProvider = context.read<NotificationProvider>();

    final order = await orderProvider.placeOrder(
      cartProvider: cart,
      deliveryAddress: address,
      customerName: _nameController.text,
      customerPhone: _phoneController.text,
      deliveryInstructions: _instructionsController.text,
      notificationProvider: notificationProvider,
    );

    if (order != null && context.mounted) {
      context.go(AppRoutes.orderConfirmationPath(order.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final activeAddress = auth.selectedAddress;

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: EmptyStateView(
          icon: Icons.shopping_cart_outlined,
          title: 'Your basket is empty',
          subtitle: 'Add groceries to your basket before checking out.',
          actionLabel: 'Browse Groceries',
          onAction: () => context.go(AppRoutes.categories),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            // Customer Details
            Text(
              'Customer Details',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) => Validators.validateRequired(v, 'Full name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Pakistani Mobile Number',
                hintText: '0300-1234567',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: Validators.validatePakistaniPhone,
            ),
            const SizedBox(height: 20),

            // Delivery Address
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Delivery Address',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () => _showAddressPicker(context, auth),
                  child: const Text('Change / Add'),
                ),
              ],
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: activeAddress != null
                    ? Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${activeAddress.label} • ${activeAddress.area}, ${activeAddress.city}',
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  activeAddress.formattedSummary,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : const Text('No delivery address selected.'),
              ),
            ),
            const SizedBox(height: 16),

            // Delivery Instructions
            TextFormField(
              controller: _instructionsController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Delivery Instructions (Optional)',
                hintText: 'e.g., Call on arrival, gate code, ring bell...',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 20),

            // Payment Method
            Text(
              'Payment Method',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.radio_button_checked,
                      color: AppColors.primary,
                    ),
                    title: const Text('Cash on Delivery (COD)'),
                    subtitle: const Text('Pay cash upon doorstep delivery'),
                    trailing: const Icon(
                      Icons.payments_outlined,
                      color: AppColors.primary,
                    ),
                  ),
                  const Divider(),
                  const ListTile(
                    enabled: false,
                    leading: Icon(Icons.account_balance_wallet_outlined),
                    title: Text('JazzCash / EasyPaisa'),
                    subtitle: Text('Simulated Portfolio Mode — COD Only'),
                  ),
                  const Divider(),
                  const ListTile(
                    enabled: false,
                    leading: Icon(Icons.credit_card_outlined),
                    title: Text('Debit / Credit Card'),
                    subtitle: Text('Simulated Portfolio Mode — COD Only'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Order Summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Order Summary (${cart.totalItemCount} items)',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...cart.items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.quantity}x ${item.productName} (${item.selectedUnit.label})',
                                style: theme.textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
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
                    _SummaryRow(
                      label: 'Subtotal',
                      value: CurrencyFormatter.formatPKR(cart.subtotal),
                    ),
                    const SizedBox(height: 4),
                    _SummaryRow(
                      label: 'Delivery Fee',
                      value: cart.deliveryFee == 0
                          ? 'FREE'
                          : CurrencyFormatter.formatPKR(cart.deliveryFee),
                      valueColor:
                          cart.deliveryFee == 0 ? AppColors.success : null,
                    ),
                    if (cart.discountAmount > 0) ...[
                      const SizedBox(height: 4),
                      _SummaryRow(
                        label: 'Promo Discount',
                        value:
                            '-${CurrencyFormatter.formatPKR(cart.discountAmount)}',
                        valueColor: AppColors.success,
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(),
                    ),
                    _SummaryRow(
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
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: theme.colorScheme.outline),
            ),
          ),
          child: FilledButton(
            onPressed: orderProvider.isLoading
                ? null
                : () => _placeOrder(context, cart, activeAddress),
            child: orderProvider.isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Place Order • ${CurrencyFormatter.formatPKR(cart.grandTotal)}',
                  ),
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  const _SummaryRow({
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
        Text(value, style: style?.copyWith(color: valueColor)),
      ],
    );
  }
}
