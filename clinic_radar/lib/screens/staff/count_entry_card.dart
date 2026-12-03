import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../data/models/forecast.dart';
import '../../data/models/medicine.dart';
import '../../data/models/stock_count.dart';
import '../../provider/count_provider.dart';
import '../../widget/buttons.dart';
import '../../widget/neu_card.dart';
import '../../widget/neu_field.dart';
import '../../widget/status_pill.dart';
import 'count_check_sheet.dart';

class CountEntryCard extends StatefulWidget {
  const CountEntryCard({super.key, required this.medicine, this.forecast});

  final Medicine medicine;
  final Forecast? forecast;

  @override
  State<CountEntryCard> createState() => _CountEntryCardState();
}

class _CountEntryCardState extends State<CountEntryCard> {
  final _onHand = TextEditingController();
  final _received = TextEditingController();
  final _lost = TextEditingController();
  bool _open = false;

  @override
  void dispose() {
    for (final c in [_onHand, _received, _lost]) {
      c.dispose();
    }
    super.dispose();
  }

  int _n(TextEditingController c) => int.tryParse(c.text) ?? 0;

  Future<void> _save() async {
    if (_onHand.text.isEmpty) return;
    final provider = context.read<CountProvider>();
    var count = StockCount(
      medicineId: widget.medicine.id,
      countedOn: DateTime.now(),
      onHand: _n(_onHand),
      received: _n(_received),
      lost: _n(_lost),
    );
    final issue = provider.check(count.medicineId, count.onHand, count.received);
    if (issue != null) {
      final answer = await showCountCheck(context, widget.medicine, widget.forecast!, count, issue);
      if (answer == null || answer.editAgain) return;
      if (answer.addReceived != null) {
        _received.text = '${answer.addReceived}';
        count = StockCount(
          medicineId: count.medicineId, countedOn: count.countedOn, onHand: count.onHand,
          received: answer.addReceived!, lost: count.lost,
        );
      }
      count = count.copyWith(confirmed: true, note: answer.note);
    }
    await provider.save(count);
    if (mounted) setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) {
    final done = context.watch<CountProvider>().done.contains(widget.medicine.id);
    final last = widget.forecast;
    final usual = last?.monthlyUse;
    return NeuCard(
      radius: 22,
      depth: 6,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(widget.medicine.label, style: AppText.body),
                Text(
                  'Last count ${last?.onHand ?? '—'}${usual == null ? '' : ' · usual use ~$usual/month'}',
                  style: AppText.small.copyWith(fontSize: 12),
                ),
              ])),
              if (done)
                const Pill(label: 'Done', bg: AppColors.okBg, fg: AppColors.okFg, icon: Icons.check_rounded)
              else
                Icon(_open ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: AppColors.muted),
            ]),
          ),
          if (_open) ...[
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: _field('On hand', _onHand)),
              const SizedBox(width: 8),
              Expanded(child: _field('Received', _received)),
              const SizedBox(width: 8),
              Expanded(child: _field('Expired / lost', _lost)),
            ]),
            const SizedBox(height: 14),
            SoftButton(label: 'Save', color: AppColors.teal, onPressed: _save),
          ],
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController c) => NeuField(
        label: label,
        controller: c,
        keyboard: TextInputType.number,
        digitsOnly: true,
        compact: true,
      );
}
