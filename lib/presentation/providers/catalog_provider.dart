import 'package:flutter/foundation.dart' hide Category;

import '../../domain/models/models.dart';
import '../../domain/repositories/catalog_repository.dart';

class CatalogProvider extends ChangeNotifier {
  final CatalogRepository _catalogRepository;

  CatalogProvider(this._catalogRepository);

  bool _isLoading = false;
  String? _errorMessage;
  List<Category> _categories = [];
  List<PromoBanner> _promoBanners = [];
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];

  String? _selectedCategoryId;
  String _searchQuery = '';
  ProductSortOption _sortOption = ProductSortOption.featured;
  bool _inStockOnly = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Category> get categories => List.unmodifiable(_categories);
  List<PromoBanner> get promoBanners => List.unmodifiable(_promoBanners);
  List<Product> get allProducts => List.unmodifiable(_allProducts);
  List<Product> get filteredProducts => List.unmodifiable(_filteredProducts);

  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;
  ProductSortOption get sortOption => _sortOption;
  bool get inStockOnly => _inStockOnly;

  List<Product> get featuredProducts =>
      _allProducts.where((p) => p.isFeatured).toList();

  List<Product> get bestSellerProducts =>
      _allProducts.where((p) => p.isBestSeller).toList();

  List<Product> get recentlyAddedProducts =>
      _allProducts.where((p) => p.isRecentlyAdded).toList();

  Future<void> loadCatalog() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _catalogRepository.getCategories(),
        _catalogRepository.getPromoBanners(),
        _catalogRepository.getAllProducts(),
      ]);
      _categories = results[0] as List<Category>;
      _promoBanners = results[1] as List<PromoBanner>;
      _allProducts = results[2] as List<Product>;
      await _applyFilters();
    } catch (_) {
      _errorMessage = 'Failed to load grocery catalog.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Product? getProductById(String id) {
    try {
      return _allProducts.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> setCategoryFilter(String? categoryId) async {
    _selectedCategoryId = categoryId;
    await _applyFilters();
    notifyListeners();
  }

  Future<void> setSearchQuery(String query) async {
    _searchQuery = query;
    await _applyFilters();
    notifyListeners();
  }

  Future<void> setSortOption(ProductSortOption option) async {
    _sortOption = option;
    await _applyFilters();
    notifyListeners();
  }

  Future<void> setInStockOnly(bool value) async {
    _inStockOnly = value;
    await _applyFilters();
    notifyListeners();
  }

  Future<void> clearFilters() async {
    _selectedCategoryId = null;
    _searchQuery = '';
    _sortOption = ProductSortOption.featured;
    _inStockOnly = false;
    await _applyFilters();
    notifyListeners();
  }

  Future<void> _applyFilters() async {
    _filteredProducts = await _catalogRepository.searchAndFilter(
      categoryId: _selectedCategoryId,
      query: _searchQuery,
      inStockOnly: _inStockOnly,
      sortBy: _sortOption,
    );
  }
}
