import 'package:flutter/material.dart';

/// Pip the fox — drawn in Flutter since the original mascot asset was not bundled.
class FoxMascot extends StatelessWidget {
  const FoxMascot({super.key, this.size = 120});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _FoxPainter(),
      ),
    );
  }
}

class _FoxPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 120;

    void drawCircle(Offset c, double r, Color color) {
      canvas.drawCircle(c, r * scale, Paint()..color = color);
    }

    // Tail
    drawCircle(center + Offset(38 * scale, 18 * scale), 16 * scale, const Color(0xFFFF8C42));
    drawCircle(center + Offset(48 * scale, 28 * scale), 12 * scale, const Color(0xFFFFB366));

    // Body
    drawCircle(center + Offset(0, 22 * scale), 28 * scale, const Color(0xFFFF8C42));

    // Head
    drawCircle(center + Offset(0, -8 * scale), 32 * scale, const Color(0xFFFF8C42));

    // Ears
    final earPaint = Paint()..color = const Color(0xFFFF8C42);
    canvas.drawPath(
      Path()
        ..moveTo(center.dx - 22 * scale, center.dy - 30 * scale)
        ..lineTo(center.dx - 10 * scale, center.dy - 8 * scale)
        ..lineTo(center.dx - 28 * scale, center.dy - 8 * scale)
        ..close(),
      earPaint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(center.dx + 22 * scale, center.dy - 30 * scale)
        ..lineTo(center.dx + 10 * scale, center.dy - 8 * scale)
        ..lineTo(center.dx + 28 * scale, center.dy - 8 * scale)
        ..close(),
      earPaint,
    );

    // Inner ears
    final innerEar = Paint()..color = const Color(0xFFFFB366);
    canvas.drawCircle(center + Offset(-16 * scale, -22 * scale), 6 * scale, innerEar);
    canvas.drawCircle(center + Offset(16 * scale, -22 * scale), 6 * scale, innerEar);

    // White muzzle
    drawCircle(center + Offset(0, 2 * scale), 18 * scale, const Color(0xFFFFF5E6));

    // Eyes
    drawCircle(center + Offset(-12 * scale, -12 * scale), 5 * scale, Colors.white);
    drawCircle(center + Offset(12 * scale, -12 * scale), 5 * scale, Colors.white);
    drawCircle(center + Offset(-12 * scale, -12 * scale), 2.5 * scale, const Color(0xFF2D3A52));
    drawCircle(center + Offset(12 * scale, -12 * scale), 2.5 * scale, const Color(0xFF2D3A52));

    // Nose
    drawCircle(center + Offset(0, 4 * scale), 4 * scale, const Color(0xFF2D3A52));

    // Waving paw
    drawCircle(center + Offset(-30 * scale, 8 * scale), 10 * scale, const Color(0xFFFF8C42));
    drawCircle(center + Offset(-38 * scale, -2 * scale), 8 * scale, const Color(0xFFFFF5E6));

    // Explorer scarf
    final scarf = Paint()..color = const Color(0xFF3B7DD8);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + Offset(0, 18 * scale),
          width: 36 * scale,
          height: 10 * scale,
        ),
        Radius.circular(5 * scale),
      ),
      scarf,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
