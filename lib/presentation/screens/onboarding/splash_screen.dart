import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/dukaango_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrapAndNavigate();
  }

  Future<void> _bootstrapAndNavigate() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isInitialized) {
      await auth.init();
    }
    await Future.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;

    if (!auth.hasCompletedOnboarding) {
      context.go(AppRoutes.onboarding);
    } else if (!auth.isAuthenticated) {
      context.go(AppRoutes.auth);
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          // Subtle botanical background pattern
          Positioned(
            top: -30,
            right: -30,
            child: Transform.rotate(
              angle: -0.4,
              child: const Icon(
                Icons.eco_rounded,
                size: 180,
                color: AppColors.primaryLight,
              ),
            ),
          ),
          Positioned(
            bottom: 40,
            left: -40,
            child: Transform.rotate(
              angle: 0.3,
              child: Icon(
                Icons.eco_rounded,
                size: 160,
                color: AppColors.primaryLight.withValues(alpha: 0.65),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    const Spacer(),
                    const DukaanGoLogo(size: 88, color: Colors.white),
                    const SizedBox(height: 18),
                    Text(
                      AppConstants.appName,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppConstants.appTagline,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),
                    Text(
                      'By ${AppConstants.studioName}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
