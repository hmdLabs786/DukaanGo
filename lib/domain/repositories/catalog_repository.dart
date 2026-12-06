import '../models/models.dart';

enum ProductSortOption {
  featured,
  priceLowToHigh,
  priceHighToLow,
  rating,
}

abstract class CatalogRepository {
  Future<List<Category>> getCategories();
  Future<List<PromoBanner>> getPromoBanners();
  Future<List<Product>> getAllProducts();
  Future<List<Product>> getFeaturedProducts();
  Future<List<Product>> getBestSellerProducts();
  Future<List<Product>> getRecentlyAddedProducts();
  Future<Product?> getProductById(String id);
  Future<List<Product>> searchAndFilter({
    String? categoryId,
    String? query,
    bool inStockOnly = false,
    double? minPrice,
    double? maxPrice,
    ProductSortOption sortBy = ProductSortOption.featured,
  });
}
