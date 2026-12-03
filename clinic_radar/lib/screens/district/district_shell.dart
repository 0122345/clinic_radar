import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/district_provider.dart';
import '../../widget/glass_nav_bar.dart';
import 'district_alerts_tab.dart';
import 'district_screen.dart';
import 'reports_tab.dart';
import 'transfers_tab.dart';

class DistrictShell extends StatefulWidget {
  const DistrictShell({super.key});

  @override
  State<DistrictShell> createState() => _DistrictShellState();
}

class _DistrictShellState extends State<DistrictShell> {
  int _tab = 0;

  static const _items = <NavItem>[
    (icon: Icons.dashboard_outlined, label: 'District'),
    (icon: Icons.notifications_none_rounded, label: 'Alerts'),
    (icon: Icons.swap_horiz_rounded, label: 'Transfers'),
    (icon: Icons.bar_chart_rounded, label: 'Reports'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final district = context.read<DistrictProvider>();
      district.load();
      district.loadReports();
    });
  }

  void _go(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: GlassNavBar(items: _items, index: _tab, onTap: _go),
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _tab,
          children: [
            DistrictScreen(onTransfers: () => _go(2), onReports: () => _go(3)),
            const DistrictAlertsTab(),
            const TransfersTab(),
            const ReportsTab(),
          ],
        ),
      ),
    );
  }
}
