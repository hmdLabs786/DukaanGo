import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_views.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final catalog = context.watch<CatalogProvider>();

    final wishlistedProducts = catalog.allProducts
        .where((p) => auth.wishlistIds.contains(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Wishlist')),
      body: wishlistedProducts.isEmpty
          ? EmptyStateView(
              icon: Icons.favorite_border_rounded,
              title: 'Your wishlist is empty',
              subtitle: 'Save your favorite groceries for quick reordering.',
              actionLabel: 'Browse Groceries',
              onAction: () => context.go(AppRoutes.categories),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final crossAxisCount = width >= 900
                    ? 4
                    : width >= 600
                        ? 3
                        : 2;
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.74,
                  ),
                  itemCount: wishlistedProducts.length,
                  itemBuilder: (context, index) => ProductCard(
                    product: wishlistedProducts[index],
                    width: null,
                  ),
                );
              },
            ),
    );
  }
}
