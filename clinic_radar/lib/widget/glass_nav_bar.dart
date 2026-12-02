import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/theme.dart';

typedef NavItem = ({IconData icon, String label});

class GlassNavBar extends StatelessWidget {
  const GlassNavBar({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(18, 0, 18, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(33),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            height: 66,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: AppColors.glass,
              borderRadius: BorderRadius.circular(33),
              border: Border.all(color: const Color(0xCCFFFFFF)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (var i = 0; i < items.length; i++)
                  _NavButton(item: items[i], active: i == index, onTap: () => onTap(i)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.active, required this.onTap});

  final NavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.teal : AppColors.muted;
    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 52,
          padding: EdgeInsets.symmetric(horizontal: active ? 18 : 15),
          decoration: BoxDecoration(
            color: active ? AppColors.teal.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            children: [
              Icon(item.icon, size: 22, color: color),
              if (active) ...[
                const SizedBox(width: 8),
                Text(item.label, style: AppText.label.copyWith(color: color, fontSize: 13)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
