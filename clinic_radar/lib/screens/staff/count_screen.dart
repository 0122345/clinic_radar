import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../provider/count_provider.dart';
import '../../provider/staff_provider.dart';
import '../../widget/async_body.dart';
import '../../widget/buttons.dart';
import '../../widget/info_note.dart';
import '../../widget/section_header.dart';
import 'count_entry_card.dart';

class CountScreen extends StatelessWidget {
  const CountScreen({super.key});

  Future<void> _send(BuildContext context, CountProvider count) async {
    final staff = context.read<StaffProvider>();
    await count.sync();
    if (!context.mounted) return;
    showMessage(
      context,
      count.pending.isEmpty ? 'Count sent to the district.' : 'Saved on this phone. It sends when you reconnect.',
    );
    await staff.load();
  }

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CountProvider>();
    final facility = context.watch<StaffProvider>().home?.facility ?? '';
    final today = DateTime.now();
    return AsyncBody(
      loading: count.loading,
      empty: count.medicines.isEmpty,
      emptyText: 'No medicines to count yet.',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          ScreenTitle(
            'Monthly stock count',
            subtitle: '$facility · ${monthName(today)} · counted ${shortDate(today)}',
          ),
          const SizedBox(height: 14),
          if (count.offline || count.pending.isNotEmpty)
            InfoNote(
              icon: Icons.cloud_off_outlined,
              text: '${count.pending.length} saved on phone, sends when you reconnect',
            ),
          if (count.conflicts.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                '${count.conflicts.length} counts need review by the district pharmacist.',
                style: AppText.small.copyWith(color: AppColors.outFg),
              ),
            ),
          const SizedBox(height: 14),
          Text('${count.done.length} of ${count.total} counted', style: AppText.heading),
          const SizedBox(height: 12),
          for (final medicine in count.medicines) ...[
            CountEntryCard(medicine: medicine, forecast: count.forecasts[medicine.id]),
            const SizedBox(height: 14),
          ],
          PrimaryButton(
            label: 'Submit count',
            busy: count.syncing,
            onPressed: count.done.isEmpty ? null : () => _send(context, count),
          ),
        ],
      ),
    );
  }
}
