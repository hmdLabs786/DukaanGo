import 'address.dart';

enum OrderStatus {
  placed(
    title: 'Order Placed',
    description: 'We have received your order.',
    stepIndex: 0,
  ),
  confirmed(
    title: 'Confirmed',
    description: 'Your order is confirmed by the store.',
    stepIndex: 1,
  ),
  packing(
    title: 'Packing',
    description: 'Fresh items are being packed carefully.',
    stepIndex: 2,
  ),
  outForDelivery(
    title: 'Out for Delivery',
    description: 'Rider is on the way to your address.',
    stepIndex: 3,
  ),
  delivered(
    title: 'Delivered',
    description: 'Order delivered. Thank you for shopping!',
    stepIndex: 4,
  ),
  cancelled(
    title: 'Cancelled',
    description: 'This order has been cancelled.',
    stepIndex: -1,
  );

  final String title;
  final String description;
  final int stepIndex;

  const OrderStatus({
    required this.title,
    required this.description,
    required this.stepIndex,
  });

  static OrderStatus fromName(String name) {
    return OrderStatus.values.firstWhere(
      (e) => e.name == name,
      orElse: () => OrderStatus.placed,
    );
  }
}

class OrderItem {
  final String productId;
  final String productName;
  final String unitLabel;
  final double unitPrice;
  final int quantity;
  final String imageUrl;

  const OrderItem({
    required this.productId,
    required this.productName,
    required this.unitLabel,
    required this.unitPrice,
    required this.quantity,
    required this.imageUrl,
  });

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'unitLabel': unitLabel,
      'unitPrice': unitPrice,
      'quantity': quantity,
      'imageUrl': imageUrl,
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      unitLabel: json['unitLabel'] as String,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
      imageUrl: json['imageUrl'] as String,
    );
  }
}

class Order {
  final String id;
  final String referenceCode;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryFee;
  final double discountAmount;
  final String? promoCode;
  final double totalAmount;
  final Address deliveryAddress;
  final String customerName;
  final String customerPhone;
  final String deliveryInstructions;
  final String paymentMethod;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<OrderStatus, DateTime> statusTimeline;

  const Order({
    required this.id,
    required this.referenceCode,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    this.discountAmount = 0.0,
    this.promoCode,
    required this.totalAmount,
    required this.deliveryAddress,
    required this.customerName,
    required this.customerPhone,
    this.deliveryInstructions = '',
    this.paymentMethod = 'Cash on Delivery (COD)',
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.statusTimeline,
  });

  bool get canCancel =>
      status == OrderStatus.placed || status == OrderStatus.confirmed;

  Order copyWith({
    String? id,
    String? referenceCode,
    List<OrderItem>? items,
    double? subtotal,
    double? deliveryFee,
    double? discountAmount,
    String? promoCode,
    double? totalAmount,
    Address? deliveryAddress,
    String? customerName,
    String? customerPhone,
    String? deliveryInstructions,
    String? paymentMethod,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<OrderStatus, DateTime>? statusTimeline,
  }) {
    return Order(
      id: id ?? this.id,
      referenceCode: referenceCode ?? this.referenceCode,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      discountAmount: discountAmount ?? this.discountAmount,
      promoCode: promoCode ?? this.promoCode,
      totalAmount: totalAmount ?? this.totalAmount,
      deliveryAddress: deliveryAddress ?? this.deliveryAddress,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      deliveryInstructions: deliveryInstructions ?? this.deliveryInstructions,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      statusTimeline: statusTimeline ?? this.statusTimeline,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'referenceCode': referenceCode,
      'items': items.map((e) => e.toJson()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'discountAmount': discountAmount,
      'promoCode': promoCode,
      'totalAmount': totalAmount,
      'deliveryAddress': deliveryAddress.toJson(),
      'customerName': customerName,
      'customerPhone': customerPhone,
      'deliveryInstructions': deliveryInstructions,
      'paymentMethod': paymentMethod,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'statusTimeline': statusTimeline.map(
        (key, value) => MapEntry(key.name, value.toIso8601String()),
      ),
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    final rawTimeline =
        json['statusTimeline'] as Map<String, dynamic>? ?? const {};
    return Order(
      id: json['id'] as String,
      referenceCode: json['referenceCode'] as String,
      items: (json['items'] as List<dynamic>)
          .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      promoCode: json['promoCode'] as String?,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      deliveryAddress: Address.fromJson(
        json['deliveryAddress'] as Map<String, dynamic>,
      ),
      customerName: json['customerName'] as String,
      customerPhone: json['customerPhone'] as String,
      deliveryInstructions: json['deliveryInstructions'] as String? ?? '',
      paymentMethod:
          json['paymentMethod'] as String? ?? 'Cash on Delivery (COD)',
      status: OrderStatus.fromName(json['status'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      statusTimeline: rawTimeline.map(
        (key, value) => MapEntry(
          OrderStatus.fromName(key),
          DateTime.parse(value as String),
        ),
      ),
    );
  }
}
