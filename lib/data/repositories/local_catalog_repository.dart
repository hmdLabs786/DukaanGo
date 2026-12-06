import '../../domain/models/models.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../sample_data/sample_catalog_data.dart';

class LocalCatalogRepository implements CatalogRepository {
  static const Duration _simulatedLatency = Duration(milliseconds: 250);

  @override
  Future<List<Category>> getCategories() async {
    await Future.delayed(_simulatedLatency);
    return SampleCatalogData.categories;
  }

  @override
  Future<List<PromoBanner>> getPromoBanners() async {
    await Future.delayed(_simulatedLatency);
    return SampleCatalogData.promoBanners;
  }

  @override
  Future<List<Product>> getAllProducts() async {
    await Future.delayed(_simulatedLatency);
    return SampleCatalogData.products;
  }

  @override
  Future<List<Product>> getFeaturedProducts() async {
    await Future.delayed(_simulatedLatency);
    return SampleCatalogData.products.where((p) => p.isFeatured).toList();
  }

  @override
  Future<List<Product>> getBestSellerProducts() async {
    await Future.delayed(_simulatedLatency);
    return SampleCatalogData.products.where((p) => p.isBestSeller).toList();
  }

  @override
  Future<List<Product>> getRecentlyAddedProducts() async {
    await Future.delayed(_simulatedLatency);
    return SampleCatalogData.products.where((p) => p.isRecentlyAdded).toList();
  }

  @override
  Future<Product?> getProductById(String id) async {
    await Future.delayed(_simulatedLatency);
    try {
      return SampleCatalogData.products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Product>> searchAndFilter({
    String? categoryId,
    String? query,
    bool inStockOnly = false,
    double? minPrice,
    double? maxPrice,
    ProductSortOption sortBy = ProductSortOption.featured,
  }) async {
    await Future.delayed(_simulatedLatency);
    var results = SampleCatalogData.products.where((product) {
      if (categoryId != null &&
          categoryId.isNotEmpty &&
          product.categoryId != categoryId) {
        return false;
      }
      if (inStockOnly && !product.inStock) {
        return false;
      }
      if (minPrice != null && product.basePrice < minPrice) {
        return false;
      }
      if (maxPrice != null && product.basePrice > maxPrice) {
        return false;
      }
      if (query != null && query.trim().isNotEmpty) {
        final q = query.trim().toLowerCase();
        final matchesName = product.name.toLowerCase().contains(q);
        final matchesBrand = product.brand.toLowerCase().contains(q);
        final matchesTag =
            product.tags.any((tag) => tag.toLowerCase().contains(q));
        if (!matchesName && !matchesBrand && !matchesTag) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (sortBy) {
      case ProductSortOption.featured:
        results.sort((a, b) {
          final featCompare = (b.isFeatured ? 1 : 0) - (a.isFeatured ? 1 : 0);
          if (featCompare != 0) return featCompare;
          return b.rating.compareTo(a.rating);
        });
      case ProductSortOption.priceLowToHigh:
        results.sort((a, b) => a.basePrice.compareTo(b.basePrice));
      case ProductSortOption.priceHighToLow:
        results.sort((a, b) => b.basePrice.compareTo(a.basePrice));
      case ProductSortOption.rating:
        results.sort((a, b) => b.rating.compareTo(a.rating));
    }

    return results;
  }
}
