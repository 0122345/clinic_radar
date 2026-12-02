import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/theme.dart';

class InfoNote extends StatelessWidget {
  const InfoNote({
    super.key,
    required this.icon,
    required this.text,
    this.title,
    this.dark = false,
  });

  final IconData icon;
  final String text;
  final String? title;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? const Color(0xFFB9D3CB) : AppColors.muted;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? AppColors.ink : AppColors.glass,
        borderRadius: BorderRadius.circular(20),
        border: dark ? null : Border.all(color: const Color(0xD9FFFFFF)),
        boxShadow: const [
          BoxShadow(color: Color(0x1412302A), offset: Offset(0, 8), blurRadius: 22),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: dark ? AppColors.mint : AppColors.teal),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(title!, style: AppText.body.copyWith(
                    fontSize: 14,
                    color: dark ? Colors.white : AppColors.ink,
                  )),
                Text(text, style: AppText.small.copyWith(color: fg)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
