import 'dart:math';

import 'package:flutter/material.dart';

import '../core/colors.dart';

class RadarLogo extends StatelessWidget {
  const RadarLogo({super.key, this.size = 104, this.round = false});

  final double size;
  final bool round;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Stock-out Radar logo',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(round ? size / 2 : size * 0.25),
          boxShadow: const [
            BoxShadow(color: Color(0x520B6E5F), offset: Offset(0, 14), blurRadius: 30),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(round ? size / 2 : size * 0.25),
          child: CustomPaint(painter: _LogoPainter()),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 120;
    canvas.scale(s);
    const c = Offset(60, 60);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 120, 120), Paint()..color = AppColors.teal);
    final sweep = Path()
      ..moveTo(60, 60)
      ..arcTo(Rect.fromCircle(center: c, radius: 48), -pi / 4, -pi / 3.3, false)
      ..close();
    canvas.drawPath(sweep, Paint()..color = Colors.white.withValues(alpha: 0.16));
    for (final (r, a) in [(48.0, 0.3), (32.0, 0.55), (16.0, 0.85)]) {
      canvas.drawCircle(c, r, _stroke(Colors.white.withValues(alpha: a)));
    }
    canvas.drawLine(c, const Offset(93.94, 26.06), _stroke(Colors.white)..strokeCap = StrokeCap.round);
    canvas.drawCircle(c, 6.5, Paint()..color = Colors.white);
    _capsule(canvas);
  }

  Paint _stroke(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;

  void _capsule(Canvas canvas) {
    canvas.save();
    canvas.translate(86, 80);
    canvas.rotate(-pi / 4);
    final outer = RRect.fromRectAndRadius(const Rect.fromLTWH(-24, -14, 48, 28), const Radius.circular(14));
    canvas.drawRRect(outer, Paint()..color = AppColors.teal);
    final left = RRect.fromRectAndCorners(
      const Rect.fromLTWH(-20, -10, 20, 20),
      topLeft: const Radius.circular(10),
      bottomLeft: const Radius.circular(10),
    );
    final right = RRect.fromRectAndCorners(
      const Rect.fromLTWH(0, -10, 20, 20),
      topRight: const Radius.circular(10),
      bottomRight: const Radius.circular(10),
    );
    canvas.drawRRect(left, Paint()..color = Colors.white);
    canvas.drawRRect(right, Paint()..color = AppColors.amber);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
