import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/app_routes.dart';
import '../../../domain/models/models.dart';
import '../../providers/auth_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/notification_provider.dart';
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

  Color _parseHex(String hex) {
    final clean = hex.replaceFirst('#', '');
    return Color(int.parse('FF$clean', radix: 16));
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
                      color: isSelected
                          ? Theme.of(sheetContext).colorScheme.primary
                          : null,
                    ),
                    title: Text('${addr.label} • ${addr.area}'),
                    subtitle: Text(addr.formattedSummary, maxLines: 1, overflow: TextOverflow.ellipsis),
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
      body: SafeArea(
        child: catalog.isLoading && catalog.allProducts.isEmpty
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
                        // Top Header
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: InkWell(
                                    onTap: () => _showAddressPicker(context),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: theme
                                                  .colorScheme.primaryContainer,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Icon(
                                              Icons.location_on,
                                              size: 20,
                                              color: theme.colorScheme
                                                  .onPrimaryContainer,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Delivering to',
                                                  style: theme
                                                      .textTheme.labelSmall,
                                                ),
                                                Row(
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        activeAddress != null
                                                            ? '${activeAddress.label} • ${activeAddress.area}, ${activeAddress.city}'
                                                            : 'Select Address',
                                                        style: theme.textTheme
                                                            .titleSmall
                                                            ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                      ),
                                                    ),
                                                    const Icon(
                                                      Icons
                                                          .keyboard_arrow_down_rounded,
                                                      size: 18,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      context.push(AppRoutes.notifications),
                                  icon: Badge(
                                    isLabelVisible: unreadCount > 0,
                                    label: Text('$unreadCount'),
                                    child: const Icon(
                                      Icons.notifications_outlined,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Search Bar
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                            child: InkWell(
                              onTap: () => context.go(AppRoutes.categories),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                height: 48,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: theme.colorScheme.outline,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.search,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Search mangoes, milk, atta, tea...',
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Promo Banner Carousel
                        if (catalog.promoBanners.isNotEmpty)
                          SliverToBoxAdapter(
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 156,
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
                                        startColor:
                                            _parseHex(banner.gradientStartHex),
                                        endColor:
                                            _parseHex(banner.gradientEndHex),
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
                                              duration:
                                                  const Duration(seconds: 2),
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
                                              ? theme.colorScheme.primary
                                              : theme.colorScheme.outline,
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

                        // Categories Strip
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
                            child: SectionHeader(
                              title: 'Shop by Category',
                              actionLabel: 'See All',
                              onAction: () {
                                catalog.clearFilters();
                                context.go(AppRoutes.categories);
                              },
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(
                          child: SizedBox(
                            height: 100,
                            child: ListView.separated(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              scrollDirection: Axis.horizontal,
                              itemCount: catalog.categories.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 12),
                              itemBuilder: (context, index) {
                                final cat = catalog.categories[index];
                                final tint =
                                    ProductImage.colorForCategory(cat.id);
                                return InkWell(
                                  onTap: () {
                                    catalog.setCategoryFilter(cat.id);
                                    context.go(AppRoutes.categories);
                                  },
                                  borderRadius: BorderRadius.circular(14),
                                  child: SizedBox(
                                    width: 76,
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 56,
                                          height: 56,
                                          decoration: BoxDecoration(
                                            color: tint.withValues(alpha: 0.12),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                          child: Icon(
                                            ProductImage.iconForCategory(
                                              cat.id,
                                            ),
                                            color: tint,
                                            size: 26,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          cat.name,
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                            color: theme.colorScheme.onSurface,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          maxLines: 2,
                                          textAlign: TextAlign.center,
                                          overflow: TextOverflow.ellipsis,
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
                          title: 'Featured Essentials',
                          products: catalog.featuredProducts,
                          onSeeAll: () => context.go(AppRoutes.categories),
                        ),
                        _ProductShelf(
                          title: 'Best Sellers in Pakistan',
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
      ),
    );
  }
}

class _PromoBannerCard extends StatelessWidget {
  final PromoBanner banner;
  final Color startColor;
  final Color endColor;
  final VoidCallback onCopyCode;
  final VoidCallback onTapCta;

  const _PromoBannerCard({
    required this.banner,
    required this.startColor,
    required this.endColor,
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
        gradient: LinearGradient(
          colors: [startColor, endColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              banner.badgeText,
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 10,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            banner.title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            banner.subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            children: [
              InkWell(
                onTap: onCopyCode,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        banner.promoCode,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: startColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.copy_rounded, size: 13, color: startColor),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onTapCta,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Shop Now'),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_rounded, size: 16),
                  ],
                ),
              ),
            ],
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
              actionLabel: 'See All',
              onAction: onSeeAll,
            ),
          ),
          SizedBox(
            height: 268,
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
