/// Named route constants and paths for GoRouter.
class AppRoutes {
  AppRoutes._();

  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String auth = '/auth';
  static const String profileSetup = '/profile-setup';

  // Primary Bottom Navigation Tabs
  static const String home = '/home';
  static const String categories = '/categories';
  static const String cart = '/cart';
  static const String orders = '/orders';
  static const String profile = '/profile';

  // Detail & Sub-routes
  static const String productDetail = '/product/:id';
  static const String checkout = '/checkout';
  static const String orderConfirmation = '/order-confirmation/:id';
  static const String orderDetail = '/order/:id';
  static const String addresses = '/addresses';
  static const String wishlist = '/wishlist';
  static const String preferences = '/preferences';
  static const String notifications = '/notifications';

  static String productDetailPath(String id) => '/product/$id';
  static String orderConfirmationPath(String id) => '/order-confirmation/$id';
  static String orderDetailPath(String id) => '/order/$id';
}
