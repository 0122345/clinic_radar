import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/count_provider.dart';
import '../../provider/staff_provider.dart';
import '../../widget/glass_nav_bar.dart';
import 'batches_screen.dart';
import 'count_screen.dart';
import 'profile_screen.dart';
import 'staff_home_screen.dart';

class StaffShell extends StatefulWidget {
  const StaffShell({super.key});

  @override
  State<StaffShell> createState() => _StaffShellState();
}

class _StaffShellState extends State<StaffShell> {
  int _tab = 0;

  static const _items = <NavItem>[
    (icon: Icons.home_outlined, label: 'Home'),
    (icon: Icons.fact_check_outlined, label: 'Count'),
    (icon: Icons.inventory_2_outlined, label: 'Batches'),
    (icon: Icons.person_outline_rounded, label: 'Profile'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StaffProvider>().load();
      context.read<CountProvider>().load();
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
            StaffHomeScreen(onCount: () => _go(1), onBatches: () => _go(2)),
            const CountScreen(),
            const BatchesScreen(),
            const ProfileScreen(),
          ],
        ),
      ),
    );
  }
}
