import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../provider/auth_provider.dart';
import '../../provider/district_provider.dart';
import '../../routes.dart';
import '../../widget/async_body.dart';
import '../../widget/neu_card.dart';
import '../../widget/section_header.dart';
import 'risk_grid.dart';

class DistrictScreen extends StatelessWidget {
  const DistrictScreen({super.key, required this.onTransfers, required this.onReports});

  final VoidCallback onTransfers;
  final VoidCallback onReports;

  Future<void> _signOut(BuildContext context) async {
    final nav = Navigator.of(context);
    await context.read<AuthProvider>().signOut();
    nav.pushNamedAndRemoveUntil(Routes.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final district = context.watch<DistrictProvider>();
    final summary = district.summary;
    return AsyncBody(
      loading: district.loading,
      error: district.error,
      onRetry: district.load,
      empty: summary == null,
      child: RefreshIndicator(
        color: AppColors.teal,
        onRefresh: district.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          children: [
            ScreenTitle(
              '${summary?.district ?? ''} District',
              subtitle: 'From the latest counts',
              trailing: IconButton(
                tooltip: 'Sign out',
                icon: const Icon(Icons.logout_rounded),
                onPressed: () => _signOut(context),
              ),
            ),
            const SizedBox(height: 18),
            if (summary != null)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.25,
                children: [
                  _Kpi('${summary.risks['out'] ?? 0}', 'Out of stock now', AppColors.outFg),
                  _Kpi('${summary.risks['before_delivery'] ?? 0}', 'Out before next delivery', AppColors.lowFg),
                  _Kpi('${summary.counted}/${summary.facilities}', 'Counted this month', AppColors.ink,
                      note: summary.late.isEmpty ? null : '${summary.late.length} late', onTap: onReports),
                  _Kpi('${summary.transfersSuggested}', 'Transfers suggested', AppColors.teal,
                      note: 'Review now', onTap: onTransfers),
                ],
              ),
            const SizedBox(height: 24),
            const SectionHeader('Days of stock left'),
            Text('Most at risk first', style: AppText.small),
            const SizedBox(height: 12),
            const RiskGrid(),
          ],
        ),
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi(this.value, this.label, this.color, {this.note, this.onTap});

  final String value;
  final String label;
  final Color color;
  final String? note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return NeuCard(
      radius: 22,
      depth: 6,
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(value, style: AppText.number.copyWith(color: color)),
          Text(label, style: AppText.small.copyWith(fontSize: 12)),
          if (note != null) Text(note!, style: AppText.label.copyWith(color: AppColors.teal, fontSize: 11)),
        ],
      ),
    );
  }
}
