import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../domain/models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/green_curved_header.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_image.dart';
import '../../widgets/section_header.dart';
import '../../widgets/state_views.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController(viewportFraction: 0.92);
  int _bannerIndex = 0;

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  String _shortCategoryLabel(String name) {
    switch (name) {
      case 'Fresh Fruits':
        return 'Fruits';
      case 'Farm Vegetables':
        return 'Veggies';
      case 'Dairy & Eggs':
        return 'Dairy';
      case 'Bakery & Breakfast':
        return 'Bakery';
      case 'Tea & Beverages':
        return 'Drinks';
      case 'Pantry & Spices':
        return 'Spices';
      case 'Snacks & Sweets':
        return 'Snacks';
      case 'Household Essentials':
        return 'Home';
      default:
        return name;
    }
  }

  void _showAddressPicker(BuildContext context) {
    final auth = context.read<AuthProvider>();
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
                  'Select Delivery Address',
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                ...addresses.map((addr) {
                  final isSelected = selected?.id == addr.id;
                  return ListTile(
                    leading: Icon(
                      addr.label.toLowerCase() == 'office'
                          ? Icons.work_outline
                          : Icons.home_outlined,
                      color: isSelected ? AppColors.primary : null,
                    ),
                    title: Text('${addr.label} • ${addr.area}'),
                    subtitle: Text(
                      addr.formattedSummary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle,
                            color: AppColors.primary,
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
                  label: const Text('Manage Addresses'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthProvider>();
    final catalog = context.watch<CatalogProvider>();
    final unreadCount = context.watch<NotificationProvider>().unreadCount;
    final activeAddress = auth.selectedAddress;

    return Scaffold(
      body: catalog.isLoading && catalog.allProducts.isEmpty
          ? const LoadingStateView(message: 'Loading fresh groceries...')
          : catalog.errorMessage != null && catalog.allProducts.isEmpty
              ? ErrorStateView(
                  message: catalog.errorMessage!,
                  onRetry: catalog.loadCatalog,
                )
              : RefreshIndicator(
                  onRefresh: catalog.loadCatalog,
                  child: CustomScrollView(
                    slivers: [
                      // Curved Emerald Header with Location & Search
                      SliverToBoxAdapter(
                        child: GreenCurvedHeader(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  HeaderCircleButton(
                                    icon: Icons.person_outline_rounded,
                                    onTap: () => context.go(AppRoutes.profile),
                                  ),
                                  Expanded(
                                    child: InkWell(
                                      onTap: () => _showAddressPicker(context),
                                      borderRadius: BorderRadius.circular(12),
                                      child: Column(
                                        children: [
                                          Text(
                                            'Location',
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                              color: Colors.white
                                                  .withValues(alpha: 0.8),
                                            ),
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                Icons.location_on,
                                                color: Colors.white,
                                                size: 15,
                                              ),
                                              const SizedBox(width: 4),
                                              Flexible(
                                                child: Text(
                                                  activeAddress != null
                                                      ? '${activeAddress.area}, ${activeAddress.city}'
                                                      : 'Select Address',
                                                  style: theme
                                                      .textTheme.titleSmall
                                                      ?.copyWith(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const Icon(
                                                Icons.keyboard_arrow_down,
                                                color: Colors.white,
                                                size: 18,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  HeaderCircleButton(
                                    icon: Icons.notifications_outlined,
                                    badgeCount: unreadCount,
                                    onTap: () =>
                                        context.push(AppRoutes.notifications),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Pure-white pill search bar
                              InkWell(
                                onTap: () => context.go(AppRoutes.categories),
                                borderRadius: BorderRadius.circular(28),
                                child: Container(
                                  height: 46,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(28),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.search_rounded,
                                        color: AppColors.primary,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Search Your Groceries...',
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Promo Banner Carousel
                      if (catalog.promoBanners.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 148,
                                  child: PageView.builder(
                                    controller: _bannerController,
                                    itemCount: catalog.promoBanners.length,
                                    onPageChanged: (i) =>
                                        setState(() => _bannerIndex = i),
                                    itemBuilder: (context, index) {
                                      final banner =
                                          catalog.promoBanners[index];
                                      return _PromoBannerCard(
                                        banner: banner,
                                        onCopyCode: () {
                                          Clipboard.setData(
                                            ClipboardData(
                                              text: banner.promoCode,
                                            ),
                                          );
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Promo code ${banner.promoCode} copied!',
                                              ),
                                            ),
                                          );
                                        },
                                        onTapCta: () {
                                          if (banner.targetCategoryId != null) {
                                            catalog.setCategoryFilter(
                                              banner.targetCategoryId,
                                            );
                                          }
                                          context.go(AppRoutes.categories);
                                        },
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    catalog.promoBanners.length,
                                    (index) {
                                      final active = index == _bannerIndex;
                                      return AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 200),
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 3,
                                        ),
                                        width: active ? 18 : 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: active
                                              ? AppColors.primary
                                              : AppColors.border,
                                          borderRadius:
                                              BorderRadius.circular(3),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // Categories Strip
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
                          child: SectionHeader(
                            title: 'Categories',
                            actionLabel: 'See all',
                            onAction: () {
                              catalog.clearFilters();
                              context.go(AppRoutes.categories);
                            },
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: SizedBox(
                          height: 94,
                          child: ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            scrollDirection: Axis.horizontal,
                            itemCount: catalog.categories.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 14),
                            itemBuilder: (context, index) {
                              final cat = catalog.categories[index];
                              return InkWell(
                                onTap: () {
                                  catalog.setCategoryFilter(cat.id);
                                  context.go(AppRoutes.categories);
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: SizedBox(
                                  width: 66,
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 62,
                                        height: 62,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primaryContainer,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          ProductImage.iconForCategory(cat.id),
                                          color: AppColors.primary,
                                          size: 26,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        _shortCategoryLabel(cat.name),
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          color: theme.colorScheme.onSurface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      // Product Shelves
                      _ProductShelf(
                        title: 'Popular',
                        products: catalog.featuredProducts,
                        onSeeAll: () => context.go(AppRoutes.categories),
                      ),
                      _ProductShelf(
                        title: 'Best Sellers',
                        products: catalog.bestSellerProducts,
                        onSeeAll: () => context.go(AppRoutes.categories),
                      ),
                      _ProductShelf(
                        title: 'Recently Added',
                        products: catalog.recentlyAddedProducts,
                        onSeeAll: () => context.go(AppRoutes.categories),
                      ),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: 24),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _PromoBannerCard extends StatelessWidget {
  final PromoBanner banner;
  final VoidCallback onCopyCode;
  final VoidCallback onTapCta;

  const _PromoBannerCard({
    required this.banner,
    required this.onCopyCode,
    required this.onTapCta,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF149E47)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      banner.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      banner.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 11.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
                Row(
                  children: [
                    InkWell(
                      onTap: onTapCta,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Shop Now',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onCopyCode,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          banner.promoCode,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_basket_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductShelf extends StatelessWidget {
  final String title;
  final List<Product> products;
  final VoidCallback onSeeAll;

  const _ProductShelf({
    required this.title,
    required this.products,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
            child: SectionHeader(
              title: title,
              actionLabel: 'See all',
              onAction: onSeeAll,
            ),
          ),
          SizedBox(
            height: 232,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: products.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => ProductCard(
                product: products[index],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
