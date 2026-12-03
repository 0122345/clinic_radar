import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/models/facility_status.dart';
import '../../data/models/public_status.dart';
import '../../provider/search_provider.dart';
import '../../routes.dart';
import '../../widget/async_body.dart';
import '../../widget/buttons.dart';
import '../../widget/neu_card.dart';
import '../../widget/status_pill.dart';
import 'consent_sheet.dart';
import 'patient_nav.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key});

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _hasItOnly = false;

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchProvider>();
    final medicine = search.selected;
    final rows = search.centres.where((r) => !_hasItOnly || r.status.findable).toList();
    final findable = search.centres.where((r) => r.status.findable).length;
    final missing = search.centres.where((r) => r.status == PublicStatus.out).toList();
    return Scaffold(
      extendBody: true,
      appBar: AppBar(title: Text(medicine?.label ?? 'Who has it', style: AppText.heading)),
      bottomNavigationBar: const PatientNav(index: 1),
      body: AsyncBody(
        loading: search.loading,
        error: search.error,
        empty: medicine == null || search.centres.isEmpty,
        emptyText: 'Search a medicine to see which centres have it.',
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
          children: [
            Wrap(spacing: 8, children: [
              FilterChip(
                label: const Text('Has it now'),
                selected: _hasItOnly,
                selectedColor: AppColors.okBg,
                onSelected: (v) => setState(() => _hasItOnly = v),
              ),
            ]),
            const SizedBox(height: 12),
            Text('$findable of ${search.centres.length} centres have it', style: AppText.heading),
            Text('Sorted by distance', style: AppText.small),
            if (search.demo) Text('Showing sample data — server unreachable', style: AppText.label),
            const SizedBox(height: 12),
            for (final row in rows) ...[_CentreCard(row: row), const SizedBox(height: 12)],
            for (final row in missing)
              Text('${row.facilityName}: not available at the ${shortDate(row.countedOn)} count',
                  style: AppText.small),
            const SizedBox(height: 16),
            if (medicine != null)
              SoftButton(
                label: 'Tell me when back',
                icon: Icons.notifications_active_outlined,
                color: AppColors.teal,
                onPressed: () => showConsentSheet(context, medicine, search.centres),
              ),
          ],
        ),
      ),
    );
  }
}

class _CentreCard extends StatelessWidget {
  const _CentreCard({required this.row});

  final FacilityStatus row;

  @override
  Widget build(BuildContext context) {
    final meta = [
      if (row.distanceKm != null) '${row.minutesAway} min · ${row.distanceKm} km',
      'Counted ${shortDate(row.countedOn)}',
    ].join(' · ');
    return NeuCard(
      radius: 22,
      depth: 6,
      padding: const EdgeInsets.all(16),
      onTap: () => Navigator.of(context).pushNamed(Routes.facility, arguments: row.facilityId),
      child: Row(
        children: [
          StatusTile(row.status, size: 44),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.facilityName, style: AppText.body),
                Text(meta, style: AppText.small.copyWith(fontSize: 12)),
                const SizedBox(height: 6),
                StatusPill(row.status),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
  }
}
