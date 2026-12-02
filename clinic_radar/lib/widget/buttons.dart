import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/theme.dart';
import 'neu_card.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 54,
      decoration: BoxDecoration(
        color: enabled ? AppColors.teal : AppColors.disabled,
        borderRadius: BorderRadius.circular(18),
        boxShadow: enabled
            ? const [BoxShadow(color: Color(0x590B6E5F), offset: Offset(0, 10), blurRadius: 22)]
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: enabled ? onPressed : null,
          child: Center(child: busy ? _spinner : _label(enabled)),
        ),
      ),
    );
  }

  Widget get _spinner => const SizedBox.square(
        dimension: 22,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
      );

  Widget _label(bool enabled) {
    final color = enabled ? Colors.white : const Color(0xFF344A44);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 20, color: color), const SizedBox(width: 8)],
        Text(label, style: AppText.body.copyWith(color: color, fontSize: 16)),
      ],
    );
  }
}

class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 50,
    this.color = AppColors.ink,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return NeuCard(
      radius: 18,
      depth: 5,
      padding: EdgeInsets.zero,
      onTap: onPressed,
      child: SizedBox(
        height: height,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 18, color: color), const SizedBox(width: 8)],
            Flexible(child: Text(label, style: AppText.body.copyWith(color: color))),
          ],
        ),
      ),
    );
  }
}

class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: NeuCard(
        radius: 22,
        depth: 5,
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: SizedBox.square(
          dimension: 44,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.ink),
              if (badge) const Positioned(top: 9, right: 10, child: _Dot()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: AppColors.dot,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.sage, width: 2),
      ),
    );
  }
}
