/// Application-wide constants for DukaanGo by Sitely Digital Studio.
class AppConstants {
  AppConstants._();

  static const String appName = 'DukaanGo';
  static const String studioName = 'Sitely Digital Studio';
  static const String appTagline = 'Fresh Pakistani Groceries & Daily Essentials';
  static const String defaultCurrency = 'PKR';
  static const String currencySymbol = 'Rs.';

  // Delivery & Pricing
  static const double standardDeliveryFee = 149.0;
  static const double freeDeliveryThreshold = 2000.0;

  // Demo Promo Codes
  static const Map<String, PromoRule> promoCodes = {
    'WELCOME200': PromoRule(
      code: 'WELCOME200',
      description: 'Rs. 200 off on orders above Rs. 1,200',
      minOrderAmount: 1200.0,
      discountAmount: 200.0,
      isPercentage: false,
    ),
    'FRESH10': PromoRule(
      code: 'FRESH10',
      description: '10% off up to Rs. 300',
      minOrderAmount: 500.0,
      discountAmount: 10.0,
      isPercentage: true,
      maxDiscountAmount: 300.0,
    ),
  };

  // Curated Pakistani Cities & Areas
  static const Map<String, List<String>> pakistanCitiesAndAreas = {
    'Karachi': [
      'Gulshan-e-Iqbal',
      'DHA',
      'Clifton',
      'PECHS',
      'Nazimabad',
    ],
    'Lahore': [
      'Gulberg',
      'DHA',
      'Johar Town',
    ],
    'Islamabad': [
      'F-7',
      'F-10',
      'G-11',
    ],
  };

  static List<String> get supportedCities =>
      pakistanCitiesAndAreas.keys.toList();

  static List<String> areasForCity(String city) =>
      pakistanCitiesAndAreas[city] ?? const [];
}

class PromoRule {
  final String code;
  final String description;
  final double minOrderAmount;
  final double discountAmount;
  final bool isPercentage;
  final double? maxDiscountAmount;

  const PromoRule({
    required this.code,
    required this.description,
    required this.minOrderAmount,
    required this.discountAmount,
    required this.isPercentage,
    this.maxDiscountAmount,
  });

  double calculateDiscount(double subtotal) {
    if (subtotal < minOrderAmount) return 0.0;
    if (!isPercentage) return discountAmount;
    final rawDiscount = subtotal * (discountAmount / 100.0);
    if (maxDiscountAmount != null && rawDiscount > maxDiscountAmount!) {
      return maxDiscountAmount!;
    }
    return rawDiscount;
  }
}
