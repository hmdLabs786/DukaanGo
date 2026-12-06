import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/cart/cart_screen.dart';
import '../../presentation/screens/catalog/categories_screen.dart';
import '../../presentation/screens/catalog/product_detail_screen.dart';
import '../../presentation/screens/checkout/checkout_screen.dart';
import '../../presentation/screens/checkout/order_confirmation_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/onboarding/auth_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/onboarding/profile_setup_screen.dart';
import '../../presentation/screens/onboarding/splash_screen.dart';
import '../../presentation/screens/orders/order_detail_screen.dart';
import '../../presentation/screens/orders/orders_screen.dart';
import '../../presentation/screens/placeholder_screen.dart';
import '../../presentation/screens/shell/main_shell_screen.dart';
import 'app_routes.dart';

class AppRouter {
  final AuthProvider authProvider;
  late final GoRouter router;

  AppRouter(this.authProvider) {
    router = GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: authProvider,
      redirect: _handleRedirect,
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          builder: (context, state) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => const OnboardingScreen(),
        ),
        GoRoute(
          path: AppRoutes.auth,
          builder: (context, state) => const AuthScreen(),
        ),
        GoRoute(
          path: AppRoutes.profileSetup,
          builder: (context, state) => const ProfileSetupScreen(),
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return MainShellScreen(navigationShell: navigationShell);
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.home,
                  builder: (context, state) => const HomeScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.categories,
                  builder: (context, state) => const CategoriesScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.cart,
                  builder: (context, state) => const CartScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.orders,
                  builder: (context, state) => const OrdersScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.profile,
                  builder: (context, state) => const PlaceholderScreen(
                    title: 'Profile',
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.productDetail,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return ProductDetailScreen(productId: id);
          },
        ),
        GoRoute(
          path: AppRoutes.checkout,
          builder: (context, state) => const CheckoutScreen(),
        ),
        GoRoute(
          path: AppRoutes.orderConfirmation,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return OrderConfirmationScreen(orderId: id);
          },
        ),
        GoRoute(
          path: AppRoutes.orderDetail,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return OrderDetailScreen(orderId: id);
          },
        ),
        GoRoute(
          path: AppRoutes.addresses,
          builder: (context, state) => const PlaceholderScreen(
            title: 'Saved Addresses',
          ),
        ),
        GoRoute(
          path: AppRoutes.wishlist,
          builder: (context, state) => const PlaceholderScreen(
            title: 'Wishlist',
          ),
        ),
        GoRoute(
          path: AppRoutes.preferences,
          builder: (context, state) => const PlaceholderScreen(
            title: 'Preferences',
          ),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          builder: (context, state) => const PlaceholderScreen(
            title: 'Notifications',
          ),
        ),
      ],
    );
  }

  String? _handleRedirect(BuildContext context, GoRouterState state) {
    final location = state.matchedLocation;

    if (!authProvider.isInitialized) {
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    }

    if (!authProvider.hasCompletedOnboarding) {
      return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
    }

    if (!authProvider.isAuthenticated) {
      final isAuthFlow = location == AppRoutes.auth ||
          location == AppRoutes.onboarding ||
          location == AppRoutes.profileSetup;
      return isAuthFlow ? null : AppRoutes.auth;
    }

    if (location == AppRoutes.splash ||
        location == AppRoutes.onboarding ||
        location == AppRoutes.auth) {
      return AppRoutes.home;
    }

    return null;
  }
}
