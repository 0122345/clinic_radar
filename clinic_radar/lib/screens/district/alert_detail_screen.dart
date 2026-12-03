import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/alert_item.dart';
import '../../provider/district_provider.dart';
import '../../routes.dart';
import '../../widget/async_body.dart';
import '../../widget/buttons.dart';
import '../../widget/neu_card.dart';
import '../../widget/status_pill.dart';

class AlertDetailScreen extends StatelessWidget {
  const AlertDetailScreen({super.key, required this.alert});

  final AlertItem alert;

  Future<void> _dismiss(BuildContext context) async {
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Dismiss with a reason'),
        content: TextField(controller: reason, decoration: const InputDecoration(hintText: 'Why is no action needed?')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Dismiss alert')),
        ],
      ),
    );
    if (ok != true || reason.text.trim().isEmpty || !context.mounted) return;
    final nav = Navigator.of(context);
    final error = await context.read<DistrictProvider>().dismiss(alert, reason.text.trim());
    reason.dispose();
    if (!context.mounted) return;
    if (error != null) return showMessage(context, error);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final district = context.watch<DistrictProvider>();
    final forecast = district.forecasts
        .where((f) => f.facilityId == alert.facilityId && f.medicineId == alert.medicineId)
        .firstOrNull;
    final proposal = district.proposals
        .where((p) => p.toName == alert.facilityName && p.medicineLabel == alert.medicineLabel)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(alert.medicineLabel, style: AppText.title),
          Text('${alert.facilityName} · alert sent ${shortDate(alert.sentAt)}', style: AppText.small),
          const SizedBox(height: 18),
          NeuCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Pill(label: alert.title, bg: AppColors.lowBg, fg: AppColors.lowFg),
              const SizedBox(height: 10),
              Text(forecast?.lowDate == null ? alert.message : '~${shortDate(forecast!.lowDate)}', style: AppText.number),
              if (forecast?.lowDate != null)
                Text('Likely ${shortDate(forecast!.lowDate)}–${shortDate(forecast.highDate)}'
                    '${forecast.lowConfidence ? ' · low confidence' : ''}', style: AppText.small),
              if (forecast != null) ...[
                const SizedBox(height: 10),
                Text('On hand ${shortDate(forecast.countedOn)}: ${forecast.onHand}', style: AppText.body),
                Text('Monthly use ~${forecast.monthlyUse ?? '—'}. Periods that ended empty are left out because they hide real demand.',
                    style: AppText.small),
              ],
            ]),
          ),
          const SizedBox(height: 22),
          Text('What you can do', style: AppText.heading),
          const SizedBox(height: 10),
          if (proposal != null)
            NeuCard(
              radius: 20,
              depth: 5,
              padding: const EdgeInsets.all(16),
              onTap: () => Navigator.of(context).pushNamed(Routes.transfer, arguments: proposal),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Move ${proposal.quantity} from ${proposal.fromName}', style: AppText.body),
                subtitle: Text('Passes all rules · ${proposal.distanceKm} km', style: AppText.small),
                trailing: const Pill(label: 'Suggested', bg: AppColors.okBg, fg: AppColors.okFg),
              ),
            )
          else
            Text('No centre can spare enough. Consider an emergency requisition from the district pharmacy.',
                style: AppText.small),
          const SizedBox(height: 20),
          SoftButton(label: 'Dismiss with a reason', onPressed: () => _dismiss(context)),
        ],
      ),
    );
  }
}
