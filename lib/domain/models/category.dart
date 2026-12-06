class Category {
  final String id;
  final String name;
  final String slug;
  final String iconName;
  final String colorHex;
  final int productCount;

  const Category({
    required this.id,
    required this.name,
    required this.slug,
    required this.iconName,
    required this.colorHex,
    this.productCount = 0,
  });

  Category copyWith({
    String? id,
    String? name,
    String? slug,
    String? iconName,
    String? colorHex,
    int? productCount,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      iconName: iconName ?? this.iconName,
      colorHex: colorHex ?? this.colorHex,
      productCount: productCount ?? this.productCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'iconName': iconName,
      'colorHex': colorHex,
      'productCount': productCount,
    };
  }

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      iconName: json['iconName'] as String,
      colorHex: json['colorHex'] as String,
      productCount: (json['productCount'] as num?)?.toInt() ?? 0,
    );
  }
}
