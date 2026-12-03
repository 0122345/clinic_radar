import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models/public_status.dart';
import '../../widget/info_note.dart';
import '../../widget/status_pill.dart';

class StatusLegend extends StatelessWidget {
  const StatusLegend({super.key});

  static const _rows = [
    (PublicStatus.available, 'Likely available', 'Enough stock at the last count'),
    (PublicStatus.low, 'Running low — call first', 'May run out before the next delivery'),
    (PublicStatus.out, 'Not available', 'Out at the last count — try another centre'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('What the status means', style: AppText.label),
        const SizedBox(height: 10),
        for (final (status, title, text) in _rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                StatusTile(status),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppText.body.copyWith(fontSize: 14)),
                      Text(text, style: AppText.small.copyWith(fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        const InfoNote(
          icon: Icons.event_available_outlined,
          text: 'Every status shows the date of the last count. Stock can change, so call ahead for long trips.',
        ),
      ],
    );
  }
}
