import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../data/models/medicine.dart';
import '../../provider/search_provider.dart';
import '../../provider/watchlist_provider.dart';
import '../../routes.dart';
import '../../widget/controls.dart';
import '../../widget/neu_card.dart';
import '../../widget/section_header.dart';
import 'consent_sheet.dart';
import 'patient_nav.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  String _channel = 'push';
  bool _early = true;

  @override
  Widget build(BuildContext context) {
    final watchlist = context.watch<WatchlistProvider>();
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const PatientNav(index: 2),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          children: [
            Text('Alerts', style: AppText.hero),
            const SizedBox(height: 16),
            NeuCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('How', style: AppText.label),
                  const SizedBox(height: 8),
                  SegmentedChoice(
                    options: const {'push': 'App', 'sms': 'SMS'},
                    value: _channel,
                    onChanged: (v) => setState(() => _channel = v),
                  ),
                  const SizedBox(height: 6),
                  Text(_channel == 'push' ? 'Notifications on this phone.' : 'A text message, even on a basic phone.',
                      style: AppText.small),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Early warning', style: AppText.body),
                      Text('Also tell me if it starts running low', style: AppText.small),
                    ])),
                    NeuToggle(value: _early, label: 'Early warning', onChanged: (v) => setState(() => _early = v)),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeader('Watching'),
            if (watchlist.items.isEmpty)
              Text('Search a medicine and tap "Tell me when back" to watch it.', style: AppText.small),
            for (final medicine in watchlist.items) _WatchRow(medicine: medicine),
          ],
        ),
      ),
    );
  }
}

class _WatchRow extends StatelessWidget {
  const _WatchRow({required this.medicine});

  final Medicine medicine;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: NeuCard(
        radius: 20,
        depth: 5,
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        onTap: () async {
          final nav = Navigator.of(context);
          final search = context.read<SearchProvider>();
          await search.open(medicine);
          if (!context.mounted) return;
          if (search.centres.isEmpty) return;
          nav.pushNamed(Routes.results);
        },
        child: Row(children: [
          const Icon(Icons.notifications_active_outlined, color: AppColors.teal),
          const SizedBox(width: 12),
          Expanded(child: Text(medicine.label, style: AppText.body)),
          IconButton(
            tooltip: 'Subscribe by SMS',
            icon: const Icon(Icons.sms_outlined),
            onPressed: () => showConsentSheet(context, medicine, context.read<SearchProvider>().centres),
          ),
          IconButton(
            tooltip: 'Stop watching',
            icon: const Icon(Icons.close_rounded),
            onPressed: () => context.read<WatchlistProvider>().toggle(medicine),
          ),
        ]),
      ),
    );
  }
}
