import 'package:flutter/material.dart';

import '../../widget/controls.dart';
import '../../widget/section_header.dart';
import 'count_status_view.dart';
import 'monthly_view.dart';
import 'public_view_settings.dart';

class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key});

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  int _view = 0;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        const ScreenTitle('Reports'),
        const SizedBox(height: 14),
        SegmentedChoice(
          options: const {0: 'Counts', 1: 'Monthly', 2: 'Public view'},
          value: _view,
          onChanged: (v) => setState(() => _view = v),
        ),
        const SizedBox(height: 18),
        switch (_view) {
          0 => const CountStatusView(),
          1 => const MonthlyView(),
          _ => const PublicViewSettings(),
        },
      ],
    );
  }
}
