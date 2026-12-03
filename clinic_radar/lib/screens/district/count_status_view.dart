import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/colors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/summaries.dart';
import '../../provider/district_provider.dart';
import '../../widget/async_body.dart';
import '../../widget/neu_card.dart';
import '../../widget/status_pill.dart';

class CountStatusView extends StatelessWidget {
  const CountStatusView({super.key});

  @override
  Widget build(BuildContext context) {
    final rows = context.watch<DistrictProvider>().countStatus;
    final counted = rows.where((r) => r.status == 'counted').length;
    final progress = rows.where((r) => r.status == 'in_progress').length;
    final open = rows.where((r) => r.status != 'counted').toList();
    return AsyncBody(
      loading: context.watch<DistrictProvider>().loading,
      empty: rows.isEmpty,
      emptyText: 'No facilities to report on yet.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            _Stat('$counted', 'Counted', AppColors.okFg),
            _Stat('$progress', 'In progress', AppColors.lowFg),
            _Stat('${rows.length - counted - progress}', 'Not started', AppColors.outFg),
          ]),
          const SizedBox(height: 18),
          Text('Not finished yet', style: AppText.heading),
          const SizedBox(height: 10),
          for (final row in open) _Row(row: row),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label, this.color);

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Text(value, style: AppText.number.copyWith(color: color)),
        Text(label, style: AppText.small.copyWith(fontSize: 12)),
      ]),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.row});

  final CountStatus row;

  @override
  Widget build(BuildContext context) {
    final started = row.status == 'in_progress';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: NeuCard(
        radius: 18,
        depth: 4,
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(row.name, style: AppText.body.copyWith(fontSize: 14)),
            Text('Last sync ${ago(row.lastSync)} · ${row.counted} of ${row.total}',
                style: AppText.small.copyWith(fontSize: 12)),
          ])),
          Pill(
            label: started ? 'In progress' : 'Not started',
            bg: started ? AppColors.lowBg : AppColors.outBg,
            fg: started ? AppColors.lowFg : AppColors.outFg,
          ),
          if (row.phone.isNotEmpty)
            IconButton(
              tooltip: 'Call ${row.name}',
              icon: const Icon(Icons.call_outlined, color: AppColors.teal),
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: row.phone)),
            ),
        ]),
      ),
    );
  }
}
