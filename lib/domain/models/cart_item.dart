import 'product.dart';

class CartItem {
  final String productId;
  final String productName;
  final String brand;
  final String imageUrl;
  final ProductUnitOption selectedUnit;
  final int quantity;

  const CartItem({
    required this.productId,
    required this.productName,
    required this.brand,
    required this.imageUrl,
    required this.selectedUnit,
    required this.quantity,
  });

  double get lineTotal => selectedUnit.price * quantity;

  CartItem copyWith({
    String? productId,
    String? productName,
    String? brand,
    String? imageUrl,
    ProductUnitOption? selectedUnit,
    int? quantity,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      brand: brand ?? this.brand,
      imageUrl: imageUrl ?? this.imageUrl,
      selectedUnit: selectedUnit ?? this.selectedUnit,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'brand': brand,
      'imageUrl': imageUrl,
      'selectedUnit': selectedUnit.toJson(),
      'quantity': quantity,
    };
  }

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      brand: json['brand'] as String,
      imageUrl: json['imageUrl'] as String,
      selectedUnit: ProductUnitOption.fromJson(
        json['selectedUnit'] as Map<String, dynamic>,
      ),
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}
