import 'package:flutter/material.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../widget/neu_card.dart';

class StockGlance extends StatelessWidget {
  const StockGlance({super.key, required this.risks});

  final Map<String, int> risks;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      ('${risks['healthy'] ?? 0}', 'Healthy', AppColors.okBg, AppColors.okFg),
      ('${risks['before_delivery'] ?? 0}', 'Before delivery', AppColors.lowBg, AppColors.lowFg),
      ('${risks['out'] ?? 0}', 'Out', AppColors.outBg, AppColors.outFg),
    ];
    return NeuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your stock at a glance', style: AppText.heading),
          Text('from the last count', style: AppText.small),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final (value, label, bg, fg) in tiles)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
                    child: Column(children: [
                      Text(value, style: AppText.number.copyWith(color: fg, fontSize: 26)),
                      Text(label, textAlign: TextAlign.center, style: AppText.label.copyWith(color: fg, fontSize: 11)),
                    ]),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
