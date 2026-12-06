import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/providers/auth_provider.dart';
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
          builder: (context, state) => const PlaceholderScreen(
            title: 'DukaanGo',
            subtitle: 'Initializing...',
          ),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (context, state) => const PlaceholderScreen(
            title: 'Welcome to DukaanGo',
          ),
        ),
        GoRoute(
          path: AppRoutes.auth,
          builder: (context, state) => const PlaceholderScreen(
            title: 'Sign In',
          ),
        ),
        GoRoute(
          path: AppRoutes.profileSetup,
          builder: (context, state) => const PlaceholderScreen(
            title: 'Profile Setup',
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
                  builder: (context, state) => const PlaceholderScreen(
                    title: 'Home',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.categories,
                  builder: (context, state) => const PlaceholderScreen(
                    title: 'Categories',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.cart,
                  builder: (context, state) => const PlaceholderScreen(
                    title: 'Cart',
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: AppRoutes.orders,
                  builder: (context, state) => const PlaceholderScreen(
                    title: 'Orders',
                  ),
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
            return PlaceholderScreen(
              title: 'Product Detail',
              subtitle: 'Product ID: $id',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.checkout,
          builder: (context, state) => const PlaceholderScreen(
            title: 'Checkout',
          ),
        ),
        GoRoute(
          path: AppRoutes.orderConfirmation,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return PlaceholderScreen(
              title: 'Order Confirmed',
              subtitle: 'Order ID: $id',
            );
          },
        ),
        GoRoute(
          path: AppRoutes.orderDetail,
          builder: (context, state) {
            final id = state.pathParameters['id'] ?? '';
            return PlaceholderScreen(
              title: 'Order Tracking',
              subtitle: 'Order ID: $id',
            );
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
