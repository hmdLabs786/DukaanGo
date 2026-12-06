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
import '../../widgets/quantity_stepper.dart';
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
      appBar: AppBar(
        title: Text(product.brand),
        actions: [
          IconButton(
            onPressed: () => auth.toggleWishlist(product.id),
            icon: Icon(
              isWishlisted ? Icons.favorite : Icons.favorite_border,
              color: isWishlisted ? AppColors.error : null,
            ),
          ),
          IconButton(
            onPressed: () => context.go(AppRoutes.cart),
            icon: Badge(
              isLabelVisible: cart.totalItemCount > 0,
              label: Text('${cart.totalItemCount}'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Image
            Stack(
              children: [
                ProductImage(
                  imageUrl: product.imageUrl,
                  categoryId: product.categoryId,
                  width: double.infinity,
                  height: 240,
                  borderRadius: BorderRadius.circular(18),
                ),
                if (selectedUnit.hasDiscount && product.inStock)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${selectedUnit.discountPercentage}% OFF',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: product.inStock
                          ? AppColors.success
                          : AppColors.error,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      product.inStock
                          ? 'In Stock (${product.stockCount} left)'
                          : 'Out of Stock',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Brand & Title
            Text(
              product.brand,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              product.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),

            // Rating & Price
            Row(
              children: [
                const Icon(
                  Icons.star_rounded,
                  size: 18,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 4),
                Text(
                  '${product.rating.toStringAsFixed(1)} (${product.reviewCount} reviews)',
                  style: theme.textTheme.bodySmall,
                ),
                const Spacer(),
                if (selectedUnit.hasDiscount) ...[
                  Text(
                    CurrencyFormatter.formatPKR(selectedUnit.originalPrice!),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      decoration: TextDecoration.lineThrough,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Text(
                  CurrencyFormatter.formatPKR(selectedUnit.price),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Pack Size / Unit Selection
            Text(
              'Select Pack Size',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(product.unitOptions.length, (index) {
                final option = product.unitOptions[index];
                final isSelected = index == safeUnitIndex;
                return ChoiceChip(
                  label: Text(
                    '${option.label} • ${CurrencyFormatter.formatPKR(option.price)}',
                  ),
                  selected: isSelected,
                  onSelected: (_) {
                    setState(() => _selectedUnitIndex = index);
                  },
                );
              }),
            ),
            const SizedBox(height: 18),

            // Description
            Text(
              'About this product',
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

            // Similar Products
            if (similarProducts.isNotEmpty) ...[
              const SizedBox(height: 24),
              const SectionHeader(title: 'Similar Products'),
              const SizedBox(height: 10),
              SizedBox(
                height: 268,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: similarProducts.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) => ProductCard(
                    product: similarProducts[index],
                  ),
                ),
              ),
            ],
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
          child: Row(
            children: [
              if (product.inStock) ...[
                QuantityStepper(
                  quantity: _quantity,
                  maxQuantity: product.stockCount,
                  onIncrement: () {
                    if (_quantity < product.stockCount) {
                      setState(() => _quantity++);
                    }
                  },
                  onDecrement: () {
                    if (_quantity > 1) {
                      setState(() => _quantity--);
                    }
                  },
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: FilledButton(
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
                                'Added $_quantity x ${product.name} (${selectedUnit.label})',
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
                    product.inStock
                        ? 'Add to Cart • ${CurrencyFormatter.formatPKR(selectedUnit.price * _quantity)}'
                        : 'Out of Stock',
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
