import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';

class SunflowerAsteriskIcon extends StatelessWidget {
  final double size;
  final Color? petalColor;
  final Color? centerColor;
  final Color? asteriskColor;

  const SunflowerAsteriskIcon({
    super.key,
    this.size = 120,
    this.petalColor,
    this.centerColor,
    this.asteriskColor,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _SunflowerPainter(
        petalColor: petalColor ?? AppColors.primary,
        centerColor: centerColor ?? AppColors.secondary, // Darker center usually looks better for sunflower
        asteriskColor: asteriskColor ?? Colors.white,
      ),
    );
  }
}

class _SunflowerPainter extends CustomPainter {
  final Color petalColor;
  final Color centerColor;
  final Color asteriskColor;

  _SunflowerPainter({
    required this.petalColor,
    required this.centerColor,
    required this.asteriskColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    // Dimensions
    final centerRadius = radius * 0.45;
    final petalLength = radius - centerRadius;
    
    final paintPetal = Paint()
      ..color = petalColor
      ..style = PaintingStyle.fill;

    final paintCenter = Paint()
      ..color = centerColor
      ..style = PaintingStyle.fill;
    
    // Asterisk stroke
    final paintAsterisk = Paint()
      ..color = asteriskColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;

    // Draw Petals
    const int petalCount = 12;
    for (int i = 0; i < petalCount; i++) {
        final angle = (i * 2 * math.pi) / petalCount;
        
        canvas.save();
        canvas.translate(center.dx, center.dy);
        canvas.rotate(angle);
        
        // Draw petal as an oval offset from center
        final petalRect = Rect.fromCenter(
          center: Offset(0, -centerRadius - (petalLength * 0.4)),
          width: size.width * 0.25, // Petal width
          height: petalLength * 1.2, // Petal height
        );
        canvas.drawOval(petalRect, paintPetal);
        
        canvas.restore();
    }

    // Draw Center Circle
    canvas.drawCircle(center, centerRadius, paintCenter);

    // Draw Asterisk (*)
    final asteriskRadius = centerRadius * 0.6;
    // 3 lines crossing at 60 degrees
    for (int i = 0; i < 3; i++) {
      final angle = (i * math.pi) / 3; // 0, 60, 120 degrees
      // Line coordinates relative to center
      final dx = asteriskRadius * math.cos(angle - (math.pi / 2)); // Rotate -90 to start vertical if needed, but simple crossing is fine
      final dy = asteriskRadius * math.sin(angle - (math.pi / 2));
      
      canvas.drawLine(
        center - Offset(dx, dy),
        center + Offset(dx, dy),
        paintAsterisk,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
