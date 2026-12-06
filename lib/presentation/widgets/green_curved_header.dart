import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Reusable emerald curved header with subtle botanical watermark icons.
class GreenCurvedHeader extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? height;

  const GreenCurvedHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 12, 16, 18),
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(28),
        ),
        child: Stack(
          children: [
            // Subtle botanical watermark icons
            Positioned(
              top: -12,
              right: -14,
              child: Transform.rotate(
                angle: -0.35,
                child: const Icon(
                  Icons.eco_rounded,
                  size: 110,
                  color: AppColors.primaryLight,
                ),
              ),
            ),
            Positioned(
              bottom: -18,
              left: -10,
              child: Transform.rotate(
                angle: 0.4,
                child: Icon(
                  Icons.local_grocery_store_rounded,
                  size: 84,
                  color: AppColors.primaryLight.withValues(alpha: 0.55),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: padding,
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Translucent circular icon button for [GreenCurvedHeader].
class HeaderCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final int badgeCount;

  const HeaderCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x26FFFFFF),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Badge(
              isLabelVisible: badgeCount > 0,
              label: Text('$badgeCount'),
              backgroundColor: AppColors.accent,
              child: Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
