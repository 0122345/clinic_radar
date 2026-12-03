import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/api_client.dart';
import '../../data/models/facility_status.dart';
import '../../data/models/public_status.dart';
import '../../data/repositories/public_repository.dart';
import '../../provider/search_provider.dart';
import '../../widget/async_body.dart';
import '../../widget/buttons.dart';
import '../../widget/neu_card.dart';
import '../../widget/status_pill.dart';

class FacilityScreen extends StatefulWidget {
  const FacilityScreen({super.key, required this.facilityId});

  final int facilityId;

  @override
  State<FacilityScreen> createState() => _FacilityScreenState();
}

class _FacilityScreenState extends State<FacilityScreen> {
  FacilityDetail? _detail;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final detail = await context.read<PublicRepository>().facility(widget.facilityId);
      if (mounted) setState(() => _detail = detail);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _call(String phone) async {
    final ok = await launchUrl(Uri(scheme: 'tel', path: phone));
    if (!ok && mounted) showMessage(context, 'Could not start a call to $phone');
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    final selected = context.watch<SearchProvider>().selected;
    final focus = detail?.medicines.where((m) => m.medicineId == selected?.id).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text('Health centre', style: AppText.label)),
      body: AsyncBody(
        loading: _loading,
        error: _error,
        onRetry: _load,
        empty: detail == null,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            if (detail != null) ...[
              Text(detail.name, style: AppText.title),
              Text('Open until ${detail.closesAt ?? '—'}', style: AppText.small),
              const SizedBox(height: 18),
              if (focus != null) _FocusCard(row: focus),
              const SizedBox(height: 14),
              if (detail.phone.isNotEmpty)
                PrimaryButton(
                  label: 'Call the pharmacy',
                  icon: Icons.call_outlined,
                  onPressed: () => _call(detail.phone),
                ),
              const SizedBox(height: 22),
              Text('Other medicines here', style: AppText.heading),
              const SizedBox(height: 8),
              for (final row in detail.medicines.where((m) => m != focus)) _MedicineRow(row: row),
            ],
          ],
        ),
      ),
    );
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({required this.row});

  final FacilityStatus row;

  @override
  Widget build(BuildContext context) {
    final advice = switch (row.status) {
      PublicStatus.low => 'It may run out before the next delivery. Call before you go.',
      PublicStatus.out => 'Out at the last count. Try another centre.',
      PublicStatus.stale => 'No recent count. Call to check.',
      PublicStatus.available => 'Enough stock at the last count.',
    };
    return NeuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(row.medicineLabel, style: AppText.heading),
          const SizedBox(height: 8),
          StatusPill(row.status),
          const SizedBox(height: 10),
          Text('$advice Counted ${shortDate(row.countedOn)}.', style: AppText.small),
        ],
      ),
    );
  }
}

class _MedicineRow extends StatelessWidget {
  const _MedicineRow({required this.row});

  final FacilityStatus row;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x1412302A))),
      ),
      child: Row(
        children: [
          Expanded(child: Text(row.medicineLabel, style: AppText.body.copyWith(fontSize: 14))),
          StatusPill(row.status),
        ],
      ),
    );
  }
}
