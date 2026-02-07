
import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart';

void main() {
  final size = 1024;
  final image = Image(width: size, height: size);

  // Center coordinates as int
  final int cx = size ~/ 2;
  final int cy = size ~/ 2;
  final int radius = size ~/ 2;
  
  // Fill background - White Circle
  fillCircle(image, x: cx, y: cy, radius: radius, color: ColorRgba8(255, 255, 255, 255));

  // Colors
  final petalColor = ColorRgba8(255, 213, 79, 255); // Amber 300
  final centerColor = ColorRgba8(109, 76, 65, 255); // Brown 600
  final asteriskColor = ColorRgba8(255, 255, 255, 255); // White

  // Dimensions
  final centerRadius = (radius * 0.45).toInt();
  final petalLength = (radius - centerRadius);
  final petalCount = 12;
  final petalDist = centerRadius + (petalLength * 0.4);
  final petalRadius = (size * 0.12).toInt();

  // Draw Petals
  for (int i = 0; i < petalCount; i++) {
    final angle = (i * 2 * math.pi) / petalCount;
    final int px = (cx + (petalDist * math.cos(angle))).toInt();
    final int py = (cy + (petalDist * math.sin(angle))).toInt();
    
    fillCircle(image, x: px, y: py, radius: petalRadius, color: petalColor);
    
    final int pxInner = (cx + ((centerRadius * 1.1) * math.cos(angle))).toInt();
    final int pyInner = (cy + ((centerRadius * 1.1) * math.sin(angle))).toInt();
    fillCircle(image, x: pxInner, y: pyInner, radius: (petalRadius * 0.9).toInt(), color: petalColor);
  }

  // Draw Center
  fillCircle(image, x: cx, y: cy, radius: centerRadius, color: centerColor);

  // Draw Asterisk
  final asteriskRadius = (centerRadius * 0.6).toInt();
  final strokeWidth = (size * 0.08).toInt();

  for (int i = 0; i < 3; i++) {
      final angle = (i * math.pi) / 3;
      final lineAngle = angle + (math.pi / 2);

      final int dx = (asteriskRadius * math.cos(lineAngle)).toInt();
      final int dy = (asteriskRadius * math.sin(lineAngle)).toInt();

      drawLine(image, 
        x1: cx - dx, y1: cy - dy, 
        x2: cx + dx, y2: cy + dy, 
        color: asteriskColor, 
        thickness: strokeWidth,
        antialias: true
      );
  }

  // Save
  File('assets/icon/icon.png').writeAsBytesSync(encodePng(image));
  // ignore: avoid_print
  print('Icon generated successfully!');
}
