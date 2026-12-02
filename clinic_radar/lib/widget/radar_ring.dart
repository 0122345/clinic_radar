import 'dart:math';

import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/theme.dart';

class RadarRing extends StatelessWidget {
  const RadarRing({
    super.key,
    required this.healthy,
    required this.low,
    required this.out,
    required this.centre,
    required this.caption,
  });

  final int healthy;
  final int low;
  final int out;
  final String centre;
  final String caption;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, t, _) => SizedBox.square(
        dimension: 104,
        child: CustomPaint(
          painter: _RingPainter([healthy, low, out], t),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(centre, style: AppText.number.copyWith(fontSize: 26)),
              Text(caption, style: AppText.label.copyWith(fontSize: 11, letterSpacing: 0)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.values, this.progress);

  final List<int> values;
  final double progress;
  static const _colors = [AppColors.ok, AppColors.low, AppColors.out];

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 40);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..color = AppColors.okBg;
    canvas.drawArc(rect, 0, 2 * pi, false, base);
    final total = values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return;
    var start = -pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = 2 * pi * values[i] / total * progress;
      if (sweep > 0.12) {
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..color = _colors[i];
        canvas.drawArc(rect, start + 0.05, sweep - 0.1, false, paint);
      }
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.values != values;
}
