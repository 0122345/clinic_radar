import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../data/models/public_status.dart';
import '../../provider/district_provider.dart';
import '../../widget/async_body.dart';
import '../../widget/controls.dart';
import '../../widget/neu_card.dart';
import '../../widget/status_pill.dart';

class PublicViewSettings extends StatelessWidget {
  const PublicViewSettings({super.key});

  Future<void> _save(BuildContext context, Map<String, dynamic> changes) async {
    final error = await context.read<DistrictProvider>().updatePublic(changes);
    if (error != null && context.mounted) showMessage(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<DistrictProvider>().publicSettings;
    final enabled = settings['enabled'] as bool? ?? false;
    final low = settings['low_threshold_days'] as int? ?? 14;
    final hide = settings['hide_after_days'] as int? ?? 45;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NeuCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text('Show availability to the public', style: AppText.body)),
              NeuToggle(
                value: enabled,
                label: 'Show availability to the public',
                onChanged: (v) => _save(context, {'enabled': v}),
              ),
            ]),
            const SizedBox(height: 6),
            Text(enabled ? 'On · approved by the district health office' : 'Off · patients see nothing for this district',
                style: AppText.small),
            const SizedBox(height: 10),
            Text('Patients see status words and the count date only, never quantities or staff names.',
                style: AppText.small),
          ]),
        ),
        const SizedBox(height: 18),
        Text('"Running low" starts at', style: AppText.label),
        const SizedBox(height: 8),
        SegmentedChoice(
          options: const {7: '7 days', 14: '14 days', 21: '21 days'},
          value: low,
          onChanged: (v) => _save(context, {'low_threshold_days': v}),
        ),
        const SizedBox(height: 18),
        Text('Hide old data after', style: AppText.label),
        const SizedBox(height: 8),
        SegmentedChoice(
          options: const {30: '30 days', 45: '45 days', 60: '60 days'},
          value: hide,
          onChanged: (v) => _save(context, {'hide_after_days': v}),
        ),
        const SizedBox(height: 22),
        Text('Patient preview', style: AppText.heading),
        const SizedBox(height: 10),
        NeuCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Kimironko Health Centre', style: AppText.body),
            const SizedBox(height: 8),
            const StatusPill(PublicStatus.low),
            const SizedBox(height: 6),
            Text('Amoxicillin 250 mg · counted recently', style: AppText.small),
          ]),
        ),
      ],
    );
  }
}
