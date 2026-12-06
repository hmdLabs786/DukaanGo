import 'package:flutter/material.dart';

/// Reusable quantity stepper supporting compact card mode and standard mode.
class QuantityStepper extends StatelessWidget {
  final int quantity;
  final int maxQuantity;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool compact;

  const QuantityStepper({
    super.key,
    required this.quantity,
    this.maxQuantity = 99,
    required this.onIncrement,
    required this.onDecrement,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canIncrement = quantity < maxQuantity;
    final height = compact ? 34.0 : 42.0;
    final iconSize = compact ? 16.0 : 20.0;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(compact ? 10 : 12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: quantity <= 1 ? Icons.delete_outline : Icons.remove,
            iconSize: iconSize,
            onTap: onDecrement,
            height: height,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 12),
            child: Text(
              '$quantity',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onPrimary,
                fontSize: compact ? 13 : 15,
              ),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            iconSize: iconSize,
            onTap: canIncrement ? onIncrement : null,
            height: height,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final double iconSize;
  final VoidCallback? onTap;
  final double height;

  const _StepperButton({
    required this.icon,
    required this.iconSize,
    required this.onTap,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: height,
        height: height,
        child: Icon(
          icon,
          size: iconSize,
          color: onTap != null ? onPrimary : onPrimary.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}
