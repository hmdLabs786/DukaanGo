import 'package:flutter/material.dart';

/// Custom botanical leaf & cutlery emblem for DukaanGo.
class DukaanGoLogo extends StatelessWidget {
  final double size;
  final Color color;

  const DukaanGoLogo({
    super.key,
    this.size = 64,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _DukaanGoLogoPainter(color: color),
    );
  }
}

class _DukaanGoLogoPainter extends CustomPainter {
  final Color color;

  _DukaanGoLogoPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Left botanical leaf
    final leftLeaf = Path()
      ..moveTo(w * 0.48, h * 0.86)
      ..cubicTo(w * 0.14, h * 0.72, w * 0.08, h * 0.34, w * 0.24, h * 0.14)
      ..cubicTo(w * 0.36, h * 0.28, w * 0.44, h * 0.54, w * 0.48, h * 0.86)
      ..close();
    canvas.drawPath(leftLeaf, fillPaint);

    // Right botanical leaf
    final rightLeaf = Path()
      ..moveTo(w * 0.52, h * 0.86)
      ..cubicTo(w * 0.86, h * 0.72, w * 0.92, h * 0.34, w * 0.76, h * 0.14)
      ..cubicTo(w * 0.64, h * 0.28, w * 0.56, h * 0.54, w * 0.52, h * 0.86)
      ..close();
    canvas.drawPath(rightLeaf, fillPaint);

    // Center minimalist spoon & fork stem
    final stemPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round;

    // Fork on left-center
    canvas.drawLine(
      Offset(w * 0.41, h * 0.42),
      Offset(w * 0.41, h * 0.78),
      stemPaint,
    );
    canvas.drawLine(
      Offset(w * 0.36, h * 0.24),
      Offset(w * 0.36, h * 0.38),
      stemPaint..strokeWidth = w * 0.04,
    );
    canvas.drawLine(
      Offset(w * 0.41, h * 0.22),
      Offset(w * 0.41, h * 0.42),
      stemPaint,
    );
    canvas.drawLine(
      Offset(w * 0.46, h * 0.24),
      Offset(w * 0.46, h * 0.38),
      stemPaint,
    );

    // Spoon on right-center
    canvas.drawLine(
      Offset(w * 0.59, h * 0.40),
      Offset(w * 0.59, h * 0.78),
      stemPaint..strokeWidth = w * 0.065,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.59, h * 0.29),
        width: w * 0.14,
        height: h * 0.20,
      ),
      fillPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DukaanGoLogoPainter oldDelegate) =>
      oldDelegate.color != color;
}
