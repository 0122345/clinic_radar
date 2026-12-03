import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/batch.dart';
import '../../provider/staff_provider.dart';
import '../../widget/async_body.dart';
import '../../widget/controls.dart';
import '../../widget/info_note.dart';
import '../../widget/neu_card.dart';
import '../../widget/section_header.dart';
import '../../widget/status_pill.dart';

class BatchesScreen extends StatefulWidget {
  const BatchesScreen({super.key});

  @override
  State<BatchesScreen> createState() => _BatchesScreenState();
}

class _BatchesScreenState extends State<BatchesScreen> {
  bool _soonOnly = true;

  @override
  Widget build(BuildContext context) {
    final staff = context.watch<StaffProvider>();
    final soon = staff.batches.where((b) => b.expiringSoon).toList();
    final shown = _soonOnly ? soon : staff.batches;
    final risky = staff.batches.where((b) => b.atRisk > 0).firstOrNull;
    return AsyncBody(
      loading: staff.loading,
      error: staff.error,
      onRetry: staff.load,
      empty: staff.batches.isEmpty,
      emptyText: 'No batches recorded yet.',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          ScreenTitle('Batches & expiry', subtitle: '${staff.home?.facility ?? ''} · sorted by expiry'),
          const SizedBox(height: 14),
          if (risky != null)
            InfoNote(
              icon: Icons.warning_amber_rounded,
              title: '${risky.atRisk} ${risky.medicineLabel} may expire unused',
              text: "You'll use about ${risky.willUse} of ${risky.quantity} before ${monthYear(risky.expiresOn)}. "
                  'The district pharmacist has been told and may move them.',
            ),
          const SizedBox(height: 14),
          SegmentedChoice(
            options: {true: 'Expiring soon · ${soon.length}', false: 'All batches · ${staff.batches.length}'},
            value: _soonOnly,
            onChanged: (v) => setState(() => _soonOnly = v),
          ),
          const SizedBox(height: 14),
          for (final batch in shown) ...[_BatchCard(batch: batch), const SizedBox(height: 12)],
        ],
      ),
    );
  }
}

class _BatchCard extends StatelessWidget {
  const _BatchCard({required this.batch});

  final Batch batch;

  @override
  Widget build(BuildContext context) {
    final all = batch.atRisk == 0;
    return NeuCard(
      radius: 22,
      depth: 6,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(child: Text(batch.medicineLabel, style: AppText.body)),
            Pill(
              label: '${monthYear(batch.expiresOn)} · ${batch.daysToExpiry} days',
              bg: batch.daysToExpiry < 60 ? AppColors.lowBg : AppColors.okBg,
              fg: batch.daysToExpiry < 60 ? AppColors.lowFg : AppColors.okFg,
            ),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            _Fact('Batch', batch.batchNo),
            _Fact('Quantity', grouped(batch.quantity)),
            _Fact('Will be used', all ? 'All' : '~${batch.willUse ?? '—'}'),
          ]),
          if (all) ...[
            const SizedBox(height: 10),
            Text('Dispense this batch first', style: AppText.label.copyWith(color: AppColors.teal)),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppText.label.copyWith(fontSize: 11)),
        Text(value, style: AppText.body.copyWith(fontSize: 14)),
      ]),
    );
  }
}
