import 'package:flutter/material.dart';

/// Displays a product image from [imageUrl] with a smooth fade-in and
/// a clean category-tinted icon fallback if offline or on network error.
class ProductImage extends StatelessWidget {
  final String imageUrl;
  final String categoryId;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.imageUrl,
    required this.categoryId,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.fit = BoxFit.cover,
  });

  static IconData iconForCategory(String categoryId) {
    switch (categoryId) {
      case 'cat_fruits':
        return Icons.apple;
      case 'cat_vegetables':
        return Icons.eco;
      case 'cat_dairy':
        return Icons.egg_alt;
      case 'cat_bakery':
        return Icons.bakery_dining;
      case 'cat_tea':
        return Icons.local_cafe;
      case 'cat_pantry':
        return Icons.rice_bowl;
      case 'cat_snacks':
        return Icons.cookie;
      case 'cat_household':
        return Icons.cleaning_services;
      default:
        return Icons.shopping_bag_outlined;
    }
  }

  static Color colorForCategory(String categoryId) {
    switch (categoryId) {
      case 'cat_fruits':
        return const Color(0xFF16A34A);
      case 'cat_vegetables':
        return const Color(0xFF15803D);
      case 'cat_dairy':
        return const Color(0xFF0284C7);
      case 'cat_bakery':
        return const Color(0xFFD97706);
      case 'cat_tea':
        return const Color(0xFF92400E);
      case 'cat_pantry':
        return const Color(0xFFB45309);
      case 'cat_snacks':
        return const Color(0xFFDB2777);
      case 'cat_household':
        return const Color(0xFF475569);
      default:
        return const Color(0xFF16A34A);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tint = colorForCategory(categoryId);
    final icon = iconForCategory(categoryId);

    Widget fallback() {
      return Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.12),
          borderRadius: borderRadius,
        ),
        child: Center(
          child: Icon(
            icon,
            color: tint,
            size: (height != null && height! < 70) ? 26 : 36,
          ),
        ),
      );
    }

    if (imageUrl.isEmpty) return fallback();

    return ClipRRect(
      borderRadius: borderRadius,
      child: Image.network(
        imageUrl,
        width: width,
        height: height,
        cacheWidth: 320,
        cacheHeight: 320,
        fit: fit,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded) return child;
          return AnimatedOpacity(
            opacity: frame == null ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            child: child,
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: tint.withValues(alpha: 0.08),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: tint.withValues(alpha: 0.6),
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => fallback(),
      ),
    );
  }
}
