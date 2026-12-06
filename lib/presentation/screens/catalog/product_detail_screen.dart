import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';

class ProductDetailScreen extends StatefulWidget {
  final String productId;

  const ProductDetailScreen({
    super.key,
    required this.productId,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _selectedUnitIndex = 0;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = context.watch<CatalogProvider>();
    final auth = context.watch<AuthProvider>();
    final cart = context.watch<CartProvider>();

    final product = catalog.getProductById(widget.productId);
    if (product == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Product')),
        body: ErrorStateView(
          message: 'Product not found or no longer available.',
          onRetry: catalog.loadCatalog,
        ),
      );
    }

    final safeUnitIndex = _selectedUnitIndex.clamp(
      0,
      product.unitOptions.length - 1,
    );
    final selectedUnit = product.unitOptions[safeUnitIndex];
    final isWishlisted = auth.isWishlisted(product.id);

    final similarProducts = catalog.allProducts
        .where((p) => p.categoryId == product.categoryId && p.id != product.id)
        .take(6)
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Top soft sage-mint header with floating back & heart buttons
          SliverToBoxAdapter(
            child: Stack(
              children: [
                Container(
                  height: 290,
                  width: double.infinity,
                  color: AppColors.sageHeader,
                  padding: const EdgeInsets.fromLTRB(32, 64, 32, 36),
                  child: Center(
                    child: ProductImage(
                      imageUrl: product.imageUrl,
                      categoryId: product.categoryId,
                      width: 210,
                      height: 190,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _FloatingCircleButton(
                          icon: Icons.chevron_left_rounded,
                          onTap: () => context.pop(),
                        ),
                        _FloatingCircleButton(
                          icon: isWishlisted
                              ? Icons.favorite
                              : Icons.favorite_border,
                          iconColor: isWishlisted ? AppColors.error : null,
                          onTap: () => auth.toggleWishlist(product.id),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Overlapping pure-white rounded body
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!product.inStock)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.errorContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Out of Stock',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: AppColors.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        ...List.generate(
                          5,
                          (i) => Icon(
                            i < product.rating.round()
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 16,
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${product.rating.toStringAsFixed(1)} (${product.reviewCount} reviews)',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Price + inline circular stepper
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${CurrencyFormatter.formatPKR(selectedUnit.price)} / ${selectedUnit.label}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (product.inStock)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _RoundStepperBtn(
                                icon: Icons.remove,
                                onTap: _quantity > 1
                                    ? () => setState(() => _quantity--)
                                    : null,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                child: Text(
                                  '$_quantity',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              _RoundStepperBtn(
                                icon: Icons.add,
                                filled: true,
                                onTap: _quantity < product.stockCount
                                    ? () => setState(() => _quantity++)
                                    : null,
                              ),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Pack Size Chips
                    Text(
                      'Pack Size',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(product.unitOptions.length, (i) {
                        final opt = product.unitOptions[i];
                        return ChoiceChip(
                          label: Text(
                            '${opt.label} • ${CurrencyFormatter.formatPKR(opt.price)}',
                          ),
                          selected: i == safeUnitIndex,
                          onSelected: (_) =>
                              setState(() => _selectedUnitIndex = i),
                        );
                      }),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      'Product Details',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      product.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),

                    if (similarProducts.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      const SectionHeader(title: 'Related Products'),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 232,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: similarProducts.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) => ProductCard(
                            product: similarProducts[index],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: theme.colorScheme.outline),
            ),
          ),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Total Price', style: theme.textTheme.labelSmall),
                  Text(
                    CurrencyFormatter.formatPKR(
                      selectedUnit.price * _quantity,
                    ),
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    shape: const StadiumBorder(),
                  ),
                  onPressed: product.inStock
                      ? () async {
                          await cart.addItem(
                            product,
                            selectedUnit,
                            quantity: _quantity,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Added $_quantity x ${product.name}',
                              ),
                              action: SnackBarAction(
                                label: 'View Cart',
                                onPressed: () => context.go(AppRoutes.cart),
                              ),
                            ),
                          );
                        }
                      : null,
                  child: Text(
                    product.inStock ? 'Add to Cart' : 'Out of Stock',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FloatingCircleButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final VoidCallback onTap;

  const _FloatingCircleButton({
    required this.icon,
    this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            icon,
            color: iconColor ?? AppColors.textPrimary,
            size: 22,
          ),
        ),
      ),
    );
  }
}

class _RoundStepperBtn extends StatelessWidget {
  final IconData icon;
  final bool filled;
  final VoidCallback? onTap;

  const _RoundStepperBtn({
    required this.icon,
    this.filled = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? AppColors.primary : AppColors.primaryContainer,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(
            icon,
            size: 18,
            color: filled ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }
}
