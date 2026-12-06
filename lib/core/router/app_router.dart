import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/providers/auth_provider.dart';
import '../../presentation/screens/cart/cart_screen.dart';
import '../../presentation/screens/catalog/categories_screen.dart';
import '../../presentation/screens/catalog/product_detail_screen.dart';
import '../../presentation/screens/checkout/checkout_screen.dart';
import '../../presentation/screens/checkout/order_confirmation_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/notifications/notifications_screen.dart';
import '../../presentation/screens/onboarding/auth_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/onboarding/profile_setup_screen.dart';
import '../../presentation/screens/onboarding/splash_screen.dart';
import '../../presentation/screens/orders/order_detail_screen.dart';
import '../../presentation/screens/orders/orders_screen.dart';
import '../../presentation/screens/profile/preferences_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/profile/saved_addresses_screen.dart';
import '../../presentation/screens/profile/wishlist_screen.dart';
import '../../presentation/screens/shell/main_shell_screen.dart';
import 'app_routes.dart';

Page<void> buildSmoothTransitionPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.03),
            end: Offset.zero,
          ).animate(curved),
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1.0).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

class AppRouter {
  final AuthProvider authProvider;
  final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
  late final GoRouter router;

  AppRouter(this.authProvider) {
    router = GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: AppRoutes.splash,
      refreshListenable: authProvider,
      redirect: _handleRedirect,
      routes: [
        GoRoute(
          path: AppRoutes.splash,
          pageBuilder: (context, state) => buildSmoothTransitionPage(
            key: state.pageKey,
            child: const SplashScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          pageBuilder: (context, state) => buildSmoothTransitionPage(
            key: state.pageKey,
            child: const OnboardingScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.auth,
          pageBuilder: (context, state) => buildSmoothTransitionPage(
            key: state.pageKey,
            child: const AuthScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.profileSetup,
          pageBuilder: (context, state) => buildSmoothTransitionPage(
            key: state.pageKey,
            child: const ProfileSetupScreen(),
          ),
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
                  builder: (context, state) => const ProfileScreen(),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.productDetail,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return buildSmoothTransitionPage(
              key: state.pageKey,
              child: ProductDetailScreen(productId: id),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.checkout,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) => buildSmoothTransitionPage(
            key: state.pageKey,
            child: const CheckoutScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.orderConfirmation,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return buildSmoothTransitionPage(
              key: state.pageKey,
              child: OrderConfirmationScreen(orderId: id),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.orderDetail,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return buildSmoothTransitionPage(
              key: state.pageKey,
              child: OrderDetailScreen(orderId: id),
            );
          },
        ),
        GoRoute(
          path: AppRoutes.addresses,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) => buildSmoothTransitionPage(
            key: state.pageKey,
            child: const SavedAddressesScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.wishlist,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) => buildSmoothTransitionPage(
            key: state.pageKey,
            child: const WishlistScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.preferences,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) => buildSmoothTransitionPage(
            key: state.pageKey,
            child: const PreferencesScreen(),
          ),
        ),
        GoRoute(
          path: AppRoutes.notifications,
          parentNavigatorKey: rootNavigatorKey,
          pageBuilder: (context, state) => buildSmoothTransitionPage(
            key: state.pageKey,
            child: const NotificationsScreen(),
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
