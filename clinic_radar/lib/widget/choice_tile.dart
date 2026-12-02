import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/theme.dart';
import 'neu_card.dart';

class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.body.copyWith(fontSize: 16)),
              if (subtitle != null) Text(subtitle!, style: AppText.small),
            ],
          ),
        ),
        _Radio(selected: selected),
      ],
    );
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 160),
        child: selected
            ? GestureDetector(
                key: const ValueKey(true),
                onTap: onTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.teal, width: 2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x1F12302A), offset: Offset(0, 8), blurRadius: 20),
                    ],
                  ),
                  child: content,
                ),
              )
            : NeuCard(
                key: const ValueKey(false),
                radius: 18,
                depth: 5,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                onTap: onTap,
                child: content,
              ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.teal : AppColors.sage,
        border: selected ? null : Border.all(color: AppColors.disabled, width: 2),
      ),
      child: selected
          ? const Center(child: CircleAvatar(radius: 5, backgroundColor: Colors.white))
          : null,
    );
  }
}
