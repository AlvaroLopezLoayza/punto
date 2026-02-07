import 'package:flutter/material.dart';
import '../../../../core/theme/colors.dart';

/// Decorative flower widget for background.
class FlowerDecoration extends StatelessWidget {
  final double size;
  final double opacity;

  const FlowerDecoration({
    super.key,
    this.size = 100,
    this.opacity = 0.3,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _FlowerPainter(),
        ),
      ),
    );
  }
}

class _FlowerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final petalSize = size.width * 0.3;

    // Draw petals
    final petalPaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 6; i++) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(i * 3.14159 / 3);

      final petalPath = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(
          petalSize * 0.5,
          -petalSize * 0.3,
          0,
          -petalSize,
        )
        ..quadraticBezierTo(
          -petalSize * 0.5,
          -petalSize * 0.3,
          0,
          0,
        );

      canvas.drawPath(petalPath, petalPaint);
      canvas.restore();
    }

    // Draw center
    final centerPaint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, size.width * 0.12, centerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Small flower icon for UI elements.
class SmallFlowerIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const SmallFlowerIcon({
    super.key,
    this.size = 24,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.local_florist,
      size: size,
      color: color ?? AppColors.secondary,
    );
  }
}

/// Animated flower that sways gently.
class SwayingFlower extends StatefulWidget {
  final double size;

  const SwayingFlower({super.key, this.size = 60});

  @override
  State<SwayingFlower> createState() => _SwayingFlowerState();
}

class _SwayingFlowerState extends State<SwayingFlower>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _animation.value,
          child: child,
        );
      },
      child: Icon(
        Icons.local_florist,
        size: widget.size,
        color: AppColors.secondary,
      ),
    );
  }
}
