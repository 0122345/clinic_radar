import 'package:flutter/material.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../widget/neu_card.dart';
import '../../widget/radar_ring.dart';

class RadarCard extends StatelessWidget {
  const RadarCard({super.key, this.healthy = 22, this.low = 5, this.out = 3, this.centres = 6});

  final int healthy;
  final int low;
  final int out;
  final int centres;

  @override
  Widget build(BuildContext context) {
    return NeuCard(
      child: Row(
        children: [
          RadarRing(healthy: healthy, low: low, out: out, centre: '$centres', caption: 'centres'),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Radar near you', style: AppText.label),
                const SizedBox(height: 6),
                Text('Most essentials in stock this week', style: AppText.body),
                const SizedBox(height: 8),
                _Legend(color: AppColors.ok, text: '$healthy in stock'),
                _Legend(color: AppColors.low, text: '$low running low'),
                _Legend(color: AppColors.out, text: '$out out'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 6),
          Text(text, style: AppText.small.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
