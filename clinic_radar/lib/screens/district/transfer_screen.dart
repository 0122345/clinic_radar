import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../data/models/transfer.dart';
import '../../provider/district_provider.dart';
import '../../widget/async_body.dart';
import '../../widget/buttons.dart';
import '../../widget/controls.dart';
import '../../widget/neu_card.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({super.key, required this.transfer});

  final Transfer transfer;

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  late int _quantity = widget.transfer.quantity;
  bool _busy = false;

  Future<void> _decide(Future<String?> Function(DistrictProvider) action, String done) async {
    setState(() => _busy = true);
    final nav = Navigator.of(context);
    final error = await action(context.read<DistrictProvider>());
    if (!mounted) return;
    setState(() => _busy = false);
    if (error != null) return showMessage(context, error);
    showMessage(context, done);
    nav.pop();
  }

  Future<void> _reject() async {
    const reason = 'Not practical on the current supply run';
    await _decide((d) => d.reject(widget.transfer, reason), 'Proposal dismissed.');
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.transfer;
    return Scaffold(
      appBar: AppBar(title: Text('Suggested transfer', style: AppText.heading)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(t.medicineLabel, style: AppText.small),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _Side(label: 'From · surplus', name: t.fromName)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: Icon(Icons.arrow_forward_rounded, color: AppColors.teal),
            ),
            Expanded(child: _Side(label: 'To · runs out soon', name: t.toName)),
          ]),
          const SizedBox(height: 18),
          Text('Quantity to move', style: AppText.label),
          const SizedBox(height: 8),
          QuantityStepper(
            value: _quantity,
            unit: 'suggested ${t.suggested}',
            min: 1,
            max: t.suggested * 2,
            onChanged: (v) => setState(() => _quantity = v),
          ),
          const SizedBox(height: 10),
          Text('${t.distanceKm} km · ~${t.minutes} min by moto', style: AppText.small),
          const SizedBox(height: 20),
          Text('Why this makes sense', style: AppText.heading),
          const SizedBox(height: 8),
          for (final reason in t.reasons)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.check_rounded, size: 18, color: AppColors.okFg),
                const SizedBox(width: 10),
                Expanded(child: Text(reason, style: AppText.small.copyWith(color: AppColors.ink))),
              ]),
            ),
          const SizedBox(height: 24),
          Row(children: [
            SizedBox(width: 110, child: SoftButton(label: 'Dismiss', onPressed: _busy ? null : _reject)),
            const SizedBox(width: 10),
            Expanded(child: PrimaryButton(
              label: 'Approve & notify both',
              busy: _busy,
              onPressed: () => _decide((d) => d.approve(t, _quantity), 'Approved. Both centres were told.'),
            )),
          ]),
        ],
      ),
    );
  }
}

class _Side extends StatelessWidget {
  const _Side({required this.label, required this.name});

  final String label;
  final String name;

  @override
  Widget build(BuildContext context) {
    return NeuCard(
      radius: 20,
      depth: 5,
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppText.label.copyWith(fontSize: 11)),
        const SizedBox(height: 4),
        Text(name, style: AppText.body.copyWith(fontSize: 14)),
      ]),
    );
  }
}
