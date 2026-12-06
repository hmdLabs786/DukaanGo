import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../domain/repositories/catalog_repository.dart';
import '../../providers/catalog_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_views.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    final initialQuery = context.read<CatalogProvider>().searchQuery;
    _searchController = TextEditingController(text: initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _sortLabel(ProductSortOption option) {
    switch (option) {
      case ProductSortOption.featured:
        return 'Featured';
      case ProductSortOption.priceLowToHigh:
        return 'Price: Low to High';
      case ProductSortOption.priceHighToLow:
        return 'Price: High to Low';
      case ProductSortOption.rating:
        return 'Highest Rated';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catalog = context.watch<CatalogProvider>();

    final hasActiveFilters = catalog.selectedCategoryId != null ||
        catalog.searchQuery.isNotEmpty ||
        catalog.inStockOnly ||
        catalog.sortOption != ProductSortOption.featured;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Groceries'),
        actions: [
          if (hasActiveFilters)
            TextButton(
              onPressed: () {
                _searchController.clear();
                catalog.clearFilters();
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: catalog.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Search mangoes, milk, atta, tea...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          catalog.setSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Category FilterChip Bar
          SizedBox(
            height: 42,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: catalog.selectedCategoryId == null,
                    onSelected: (_) => catalog.setCategoryFilter(null),
                  ),
                ),
                ...catalog.categories.map((cat) {
                  final selected = catalog.selectedCategoryId == cat.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat.name),
                      selected: selected,
                      onSelected: (_) => catalog.setCategoryFilter(
                        selected ? null : cat.id,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // Compact Filter Toolbar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('In Stock Only'),
                  selected: catalog.inStockOnly,
                  onSelected: catalog.setInStockOnly,
                ),
                const Spacer(),
                PopupMenuButton<ProductSortOption>(
                  initialValue: catalog.sortOption,
                  onSelected: catalog.setSortOption,
                  itemBuilder: (context) => ProductSortOption.values
                      .map(
                        (opt) => PopupMenuItem(
                          value: opt,
                          child: Text(_sortLabel(opt)),
                        ),
                      )
                      .toList(),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: theme.colorScheme.outline),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.sort_rounded, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          _sortLabel(catalog.sortOption),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Product Grid
          Expanded(
            child: catalog.isLoading && catalog.allProducts.isEmpty
                ? const LoadingStateView(message: 'Loading catalog...')
                : catalog.errorMessage != null && catalog.allProducts.isEmpty
                    ? ErrorStateView(
                        message: catalog.errorMessage!,
                        onRetry: catalog.loadCatalog,
                      )
                    : catalog.filteredProducts.isEmpty
                        ? EmptyStateView(
                            icon: Icons.search_off_rounded,
                            title: 'No matching groceries',
                            subtitle:
                                'Try adjusting your search or resetting active filters.',
                            actionLabel: 'Reset Filters',
                            onAction: () {
                              _searchController.clear();
                              catalog.clearFilters();
                            },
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
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  8,
                                  16,
                                  24,
                                ),
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: crossAxisCount,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  childAspectRatio: 0.64,
                                ),
                                itemCount: catalog.filteredProducts.length,
                                itemBuilder: (context, index) {
                                  return ProductCard(
                                    product: catalog.filteredProducts[index],
                                    width: null,
                                  );
                                },
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
