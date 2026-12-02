import 'package:flutter/material.dart';

import '../core/colors.dart';

class NeuCard extends StatelessWidget {
  const NeuCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 26,
    this.depth = 8,
    this.inset = false,
    this.color = AppColors.sage,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double depth;
  final bool inset;
  final Color color;
  final VoidCallback? onTap;

  List<BoxShadow> get _raised => [
        BoxShadow(
          color: AppColors.shadowDark,
          offset: Offset(depth, depth),
          blurRadius: depth * 2.2,
        ),
        BoxShadow(
          color: AppColors.shadowLight,
          offset: Offset(-depth, -depth),
          blurRadius: depth * 2.2,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final shape = BorderRadius.circular(radius);
    final box = inset
        ? _InsetBox(radius: radius, color: color, padding: padding, child: child)
        : Container(
            padding: padding,
            decoration: BoxDecoration(
              color: color,
              borderRadius: shape,
              boxShadow: _raised,
            ),
            child: child,
          );
    if (onTap == null) return box;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(borderRadius: shape, onTap: onTap, child: box),
    );
  }
}

class _InsetBox extends StatelessWidget {
  const _InsetBox({
    required this.radius,
    required this.color,
    required this.padding,
    required this.child,
  });

  final double radius;
  final Color color;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: const Color(0x14000000)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(color, AppColors.shadowDark, 0.4)!,
            Color.lerp(color, Colors.white, 0.35)!,
          ],
        ),
      ),
      child: child,
    );
  }
}
