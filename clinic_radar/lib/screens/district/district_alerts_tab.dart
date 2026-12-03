import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../provider/district_provider.dart';
import '../../routes.dart';
import '../../widget/async_body.dart';
import '../../widget/neu_card.dart';
import '../../widget/section_header.dart';

class DistrictAlertsTab extends StatelessWidget {
  const DistrictAlertsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final district = context.watch<DistrictProvider>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        const ScreenTitle('Alerts', subtitle: 'Sent when a centre will run out before its delivery'),
        const SizedBox(height: 16),
        AsyncBody(
          loading: district.loading,
          empty: district.alerts.isEmpty,
          emptyText: 'No open alerts. Every centre should last until its next delivery.',
          child: Column(children: [
            for (final alert in district.alerts)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NeuCard(
                  radius: 20,
                  depth: 5,
                  padding: const EdgeInsets.all(16),
                  onTap: () => Navigator.of(context).pushNamed(Routes.alertDetail, arguments: alert),
                  child: Row(children: [
                    Icon(
                      alert.kind == 'out' ? Icons.error_outline_rounded : Icons.schedule_rounded,
                      color: alert.kind == 'out' ? AppColors.outFg : AppColors.lowFg,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(alert.medicineLabel, style: AppText.body),
                      Text('${alert.facilityName} · ${alert.title} · ${shortDate(alert.sentAt)}',
                          style: AppText.small.copyWith(fontSize: 12)),
                    ])),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                  ]),
                ),
              ),
          ]),
        ),
      ],
    );
  }
}
