import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/local_cart_repository.dart';
import 'data/repositories/local_catalog_repository.dart';
import 'data/repositories/local_notification_repository.dart';
import 'data/repositories/local_order_repository.dart';
import 'data/repositories/local_user_repository.dart';
import 'data/services/local_storage_service.dart';
import 'data/services/order_simulation_service.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/cart_provider.dart';
import 'presentation/providers/catalog_provider.dart';
import 'presentation/providers/notification_provider.dart';
import 'presentation/providers/order_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final storageService = LocalStorageService(prefs);
  final simulationService = OrderSimulationService();

  final userRepository = LocalUserRepository(storageService);
  final catalogRepository = LocalCatalogRepository();
  final cartRepository = LocalCartRepository(storageService);
  final orderRepository = LocalOrderRepository(storageService);
  final notificationRepository = LocalNotificationRepository(storageService);

  final authProvider = AuthProvider(userRepository);
  final catalogProvider = CatalogProvider(catalogRepository);
  final cartProvider = CartProvider(cartRepository);
  final notificationProvider = NotificationProvider(notificationRepository);
  final orderProvider = OrderProvider(orderRepository, simulationService);

  // Initialize persisted state
  await Future.wait([
    authProvider.init(),
    catalogProvider.loadCatalog(),
    cartProvider.loadCart(),
    notificationProvider.loadNotifications(),
  ]);
  await orderProvider.loadOrders(notificationProvider: notificationProvider);

  final appRouter = AppRouter(authProvider);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider.value(value: catalogProvider),
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider.value(value: notificationProvider),
        ChangeNotifierProvider.value(value: orderProvider),
      ],
      child: DukaanGoApp(appRouter: appRouter),
    ),
  );
}

class DukaanGoApp extends StatelessWidget {
  final AppRouter appRouter;

  const DukaanGoApp({super.key, required this.appRouter});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<AuthProvider>().isDarkMode;

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: appRouter.router,
    );
  }
}
