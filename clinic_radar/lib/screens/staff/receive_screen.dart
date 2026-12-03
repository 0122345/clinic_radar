import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/transfer.dart';
import '../../provider/staff_provider.dart';
import '../../widget/async_body.dart';
import '../../widget/buttons.dart';
import '../../widget/neu_card.dart';

class ReceiveScreen extends StatefulWidget {
  const ReceiveScreen({super.key, required this.transfer});

  final Transfer transfer;

  @override
  State<ReceiveScreen> createState() => _ReceiveScreenState();
}

class _ReceiveScreenState extends State<ReceiveScreen> {
  bool _intact = true;
  bool _busy = false;

  Future<void> _confirm({String? problem}) async {
    setState(() => _busy = true);
    final nav = Navigator.of(context);
    final error = await context.read<StaffProvider>().receive(widget.transfer, problem: problem);
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) return showMessage(context, error);
    showMessage(context, problem == null ? 'Transfer received.' : 'Problem reported to the district.');
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.transfer;
    return Scaffold(
      appBar: AppBar(title: Text('Incoming transfer', style: AppText.heading)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text('From ${t.fromName} · approved by the district pharmacy', style: AppText.small),
          const SizedBox(height: 18),
          _Step(label: 'Approved', value: shortDate(t.decidedAt), done: true),
          const _Step(label: 'Sent', value: 'On the supply run', done: true),
          const _Step(label: 'Received', value: 'Waiting for you', done: false),
          const SizedBox(height: 18),
          NeuCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.medicineLabel, style: AppText.heading),
              if (t.batchNo != null)
                Text('Batch ${t.batchNo} · expires ${t.batchExpiry == null ? '—' : monthYear(t.batchExpiry!)}',
                    style: AppText.small),
              const SizedBox(height: 12),
              Text('Sent: ${grouped(t.quantity)}', style: AppText.number.copyWith(fontSize: 24)),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _intact,
                activeColor: AppColors.teal,
                onChanged: (v) => setState(() => _intact = v ?? false),
                title: Text('Packaging intact and batch matches', style: AppText.body.copyWith(fontSize: 14)),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Text(
            'Confirming adds ${t.quantity} to your stock and closes the transfer. '
            "${t.fromName}'s stock goes down by the same amount.",
            style: AppText.small,
          ),
          const SizedBox(height: 20),
          PrimaryButton(label: 'Confirm received', busy: _busy, onPressed: _intact ? _confirm : null),
          const SizedBox(height: 12),
          SoftButton(
            label: 'Report a problem',
            color: AppColors.outFg,
            onPressed: () => _confirm(problem: 'Packaging damaged or batch does not match'),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.value, required this.done});

  final String label;
  final String value;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
            color: done ? AppColors.teal : AppColors.muted),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: AppText.body)),
        Text(value, style: AppText.small),
      ]),
    );
  }
}
