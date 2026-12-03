import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../provider/district_provider.dart';
import '../../widget/async_body.dart';
import '../../widget/buttons.dart';
import '../../widget/neu_card.dart';

class MonthlyView extends StatelessWidget {
  const MonthlyView({super.key});

  Future<void> _export(BuildContext context, String month) async {
    try {
      final csv = await context.read<DistrictProvider>().exportCsv(month);
      await Clipboard.setData(ClipboardData(text: csv));
      if (context.mounted) showMessage(context, 'CSV copied. Paste it into a spreadsheet.');
    } on StateError catch (e) {
      if (context.mounted) showMessage(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final district = context.watch<DistrictProvider>();
    final report = district.report;
    if (report == null) {
      return AsyncBody(loading: district.loading, empty: true, child: const SizedBox());
    }
    final max = report.byMedicine.fold<int>(1, (a, b) => b.$2 > a ? b.$2 : a);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${report.month} · ${report.facilities} facilities', style: AppText.small),
        const SizedBox(height: 12),
        NeuCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Stock-out days', style: AppText.label),
            Text('${report.stockoutDays}', style: AppText.number.copyWith(fontSize: 40)),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          _Metric('${report.onTimePercent ?? '—'}%', 'reports on time'),
          _Metric('${report.transfersDone}', 'transfers done'),
          _Metric('${report.accuracyPercent ?? '—'}%', 'forecasts within ±3 d'),
        ]),
        const SizedBox(height: 22),
        Text('Most stock-out days', style: AppText.heading),
        const SizedBox(height: 10),
        for (var i = 0; i < report.byMedicine.length; i++)
          _Bar(name: report.byMedicine[i].$1, value: report.byMedicine[i].$2, share: report.byMedicine[i].$2 / max, top: i == 0),
        const SizedBox(height: 18),
        SoftButton(label: 'Export CSV', icon: Icons.download_rounded, onPressed: () => _export(context, report.month)),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: AppText.number.copyWith(fontSize: 22)),
        Text(label, style: AppText.small.copyWith(fontSize: 12)),
      ]),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.name, required this.value, required this.share, required this.top});

  final String name;
  final int value;
  final double share;
  final bool top;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        SizedBox(width: 96, child: Text(name, style: AppText.body.copyWith(fontSize: 13))),
        Expanded(
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: share.clamp(0.04, 1),
            child: Container(
              height: 14,
              decoration: BoxDecoration(
                color: top ? AppColors.out : AppColors.teal,
                borderRadius: BorderRadius.circular(7),
              ),
            ),
          ),
        ),
        SizedBox(width: 36, child: Text('$value', textAlign: TextAlign.right, style: AppText.label)),
      ]),
    );
  }
}
