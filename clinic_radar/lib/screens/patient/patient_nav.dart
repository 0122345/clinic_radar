import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/settings_provider.dart';
import '../../routes.dart';
import '../../widget/glass_nav_bar.dart';

class PatientNav extends StatelessWidget {
  const PatientNav({super.key, required this.index});

  final int index;

  static const _targets = [Routes.home, Routes.results, Routes.alerts, Routes.signIn];

  @override
  Widget build(BuildContext context) {
    final t = context.watch<SettingsProvider>().t;
    return GlassNavBar(
      index: index,
      items: [
        (icon: Icons.search_rounded, label: t('search')),
        (icon: Icons.map_outlined, label: 'Map'),
        (icon: Icons.notifications_none_rounded, label: t('alerts')),
        (icon: Icons.person_outline_rounded, label: 'Staff'),
      ],
      onTap: (i) {
        if (i == index) return;
        final route = _targets[i];
        if (i == 0) {
          Navigator.of(context).popUntil((r) => r.isFirst);
        } else {
          Navigator.of(context).pushNamed(route);
        }
      },
    );
  }
}
