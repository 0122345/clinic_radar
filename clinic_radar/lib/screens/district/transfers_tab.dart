import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../provider/district_provider.dart';
import '../../routes.dart';
import '../../widget/async_body.dart';
import '../../widget/neu_card.dart';
import '../../widget/section_header.dart';

class TransfersTab extends StatelessWidget {
  const TransfersTab({super.key});

  @override
  Widget build(BuildContext context) {
    final district = context.watch<DistrictProvider>();
    return RefreshIndicator(
      color: AppColors.teal,
      onRefresh: district.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          const ScreenTitle('Suggested transfers', subtitle: 'From surplus to centres at risk. You decide.'),
          const SizedBox(height: 16),
          AsyncBody(
            loading: district.loading,
            empty: district.proposals.isEmpty,
            emptyText: 'No transfer qualifies right now. Pull down to check again.',
            child: Column(children: [
              for (final t in district.proposals)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: NeuCard(
                    radius: 20,
                    depth: 5,
                    padding: const EdgeInsets.all(16),
                    onTap: () => Navigator.of(context).pushNamed(Routes.transfer, arguments: t),
                    child: Row(children: [
                      const Icon(Icons.swap_horiz_rounded, color: AppColors.teal),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${t.quantity} ${t.medicineLabel}', style: AppText.body),
                        Text('${t.fromName} → ${t.toName} · ${t.distanceKm} km', style: AppText.small.copyWith(fontSize: 12)),
                      ])),
                      const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                    ]),
                  ),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}
