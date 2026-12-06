class ProductUnitOption {
  final String id;
  final String label;
  final double price;
  final double? originalPrice;

  const ProductUnitOption({
    required this.id,
    required this.label,
    required this.price,
    this.originalPrice,
  });

  bool get hasDiscount => originalPrice != null && originalPrice! > price;

  int get discountPercentage {
    if (!hasDiscount) return 0;
    return (((originalPrice! - price) / originalPrice!) * 100).round();
  }

  ProductUnitOption copyWith({
    String? id,
    String? label,
    double? price,
    double? originalPrice,
  }) {
    return ProductUnitOption(
      id: id ?? this.id,
      label: label ?? this.label,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'label': label,
      'price': price,
      'originalPrice': originalPrice,
    };
  }

  factory ProductUnitOption.fromJson(Map<String, dynamic> json) {
    return ProductUnitOption(
      id: json['id'] as String,
      label: json['label'] as String,
      price: (json['price'] as num).toDouble(),
      originalPrice: (json['originalPrice'] as num?)?.toDouble(),
    );
  }
}

class Product {
  final String id;
  final String name;
  final String brand;
  final String categoryId;
  final String description;
  final String imageUrl;
  final List<ProductUnitOption> unitOptions;
  final bool inStock;
  final int stockCount;
  final double rating;
  final int reviewCount;
  final bool isFeatured;
  final bool isBestSeller;
  final bool isRecentlyAdded;
  final List<String> tags;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.categoryId,
    required this.description,
    required this.imageUrl,
    required this.unitOptions,
    this.inStock = true,
    this.stockCount = 25,
    this.rating = 4.5,
    this.reviewCount = 0,
    this.isFeatured = false,
    this.isBestSeller = false,
    this.isRecentlyAdded = false,
    this.tags = const [],
  });

  ProductUnitOption get defaultUnit => unitOptions.first;
  double get basePrice => defaultUnit.price;
  bool get hasDiscount => defaultUnit.hasDiscount;
  int get discountPercentage => defaultUnit.discountPercentage;

  Product copyWith({
    String? id,
    String? name,
    String? brand,
    String? categoryId,
    String? description,
    String? imageUrl,
    List<ProductUnitOption>? unitOptions,
    bool? inStock,
    int? stockCount,
    double? rating,
    int? reviewCount,
    bool? isFeatured,
    bool? isBestSeller,
    bool? isRecentlyAdded,
    List<String>? tags,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      categoryId: categoryId ?? this.categoryId,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      unitOptions: unitOptions ?? this.unitOptions,
      inStock: inStock ?? this.inStock,
      stockCount: stockCount ?? this.stockCount,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isFeatured: isFeatured ?? this.isFeatured,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      isRecentlyAdded: isRecentlyAdded ?? this.isRecentlyAdded,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'brand': brand,
      'categoryId': categoryId,
      'description': description,
      'imageUrl': imageUrl,
      'unitOptions': unitOptions.map((u) => u.toJson()).toList(),
      'inStock': inStock,
      'stockCount': stockCount,
      'rating': rating,
      'reviewCount': reviewCount,
      'isFeatured': isFeatured,
      'isBestSeller': isBestSeller,
      'isRecentlyAdded': isRecentlyAdded,
      'tags': tags,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      brand: json['brand'] as String,
      categoryId: json['categoryId'] as String,
      description: json['description'] as String,
      imageUrl: json['imageUrl'] as String,
      unitOptions: (json['unitOptions'] as List<dynamic>)
          .map((e) => ProductUnitOption.fromJson(e as Map<String, dynamic>))
          .toList(),
      inStock: json['inStock'] as bool? ?? true,
      stockCount: (json['stockCount'] as num?)?.toInt() ?? 25,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.5,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      isFeatured: json['isFeatured'] as bool? ?? false,
      isBestSeller: json['isBestSeller'] as bool? ?? false,
      isRecentlyAdded: json['isRecentlyAdded'] as bool? ?? false,
      tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? const [],
    );
  }
}
