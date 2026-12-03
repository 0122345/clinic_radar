import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../provider/auth_provider.dart';
import '../../provider/count_provider.dart';
import '../../provider/staff_provider.dart';
import '../../routes.dart';
import '../../widget/async_body.dart';
import '../../widget/buttons.dart';
import '../../widget/info_note.dart';
import '../../widget/neu_card.dart';
import '../../widget/section_header.dart';
import 'stock_glance.dart';

class StaffHomeScreen extends StatelessWidget {
  const StaffHomeScreen({super.key, required this.onCount, required this.onBatches});

  final VoidCallback onCount;
  final VoidCallback onBatches;

  @override
  Widget build(BuildContext context) {
    final staff = context.watch<StaffProvider>();
    final count = context.watch<CountProvider>();
    final user = context.watch<AuthProvider>().user;
    final home = staff.home;
    return AsyncBody(
      loading: staff.loading,
      error: staff.error,
      onRetry: staff.load,
      empty: home == null,
      child: RefreshIndicator(
        color: AppColors.teal,
        onRefresh: staff.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          children: [
            Text('Mwaramutse, ${user?.firstName ?? ''}', style: AppText.title),
            Text('${home?.facility ?? ''} · Synced ${ago(count.syncedAt)}', style: AppText.small),
            const SizedBox(height: 18),
            _CountProgress(counted: home?.counted ?? 0, total: home?.total ?? 0, onCount: onCount),
            const SizedBox(height: 22),
            const SectionHeader('Needs you'),
            if (staff.incoming != null)
              _Task(
                icon: Icons.local_shipping_outlined,
                title: 'Transfer on its way',
                text: '${staff.incoming!.quantity} ${staff.incoming!.medicineLabel} from ${staff.incoming!.fromName}. Confirm when it arrives.',
                onTap: () => Navigator.of(context).pushNamed(Routes.receive, arguments: staff.incoming),
              ),
            if (home != null && home.expiring.isNotEmpty)
              _Task(
                icon: Icons.event_busy_outlined,
                title: '${home.expiring.length} batches expire within 60 days',
                text: '${home.expiring.join(' and ')}. Use these first.',
                onTap: onBatches,
              ),
            const SizedBox(height: 14),
            if (home != null) StockGlance(risks: home.risks),
            const SizedBox(height: 14),
            InfoNote(
              icon: Icons.local_shipping_outlined,
              text: 'Next delivery from the district pharmacy: about ${shortDate(home?.nextDelivery)}',
            ),
            const SizedBox(height: 10),
            const InfoNote(icon: Icons.wifi_off_rounded, text: "Changes save on this phone first and send when you're online."),
          ],
        ),
      ),
    );
  }
}

class _CountProgress extends StatelessWidget {
  const _CountProgress({required this.counted, required this.total, required this.onCount});

  final int counted;
  final int total;
  final VoidCallback onCount;

  @override
  Widget build(BuildContext context) {
    final share = total == 0 ? 0.0 : counted / total;
    return NeuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text('$counted of $total', style: AppText.number)),
            const Icon(Icons.fact_check_outlined, color: AppColors.teal),
          ]),
          Text(share >= 1 ? 'This month\'s count is done' : 'Finish this month\'s count', style: AppText.body),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: share,
              minHeight: 10,
              color: AppColors.teal,
              backgroundColor: AppColors.okBg,
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(label: share >= 1 ? 'Review count' : 'Continue counting', onPressed: onCount),
        ],
      ),
    );
  }
}

class _Task extends StatelessWidget {
  const _Task({required this.icon, required this.title, required this.text, required this.onTap});

  final IconData icon;
  final String title;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: NeuCard(
        radius: 20,
        depth: 5,
        padding: const EdgeInsets.all(16),
        onTap: onTap,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.lowBg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.lowFg, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppText.body),
            Text(text, style: AppText.small),
          ])),
        ]),
      ),
    );
  }
}
