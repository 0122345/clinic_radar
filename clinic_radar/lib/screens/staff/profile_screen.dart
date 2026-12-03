import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/format.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../provider/auth_provider.dart';
import '../../provider/count_provider.dart';
import '../../provider/settings_provider.dart';
import '../../routes.dart';
import '../../widget/buttons.dart';
import '../../widget/neu_card.dart';
import '../../widget/section_header.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final nav = Navigator.of(context);
    await context.read<AuthProvider>().signOut();
    nav.pushNamedAndRemoveUntil(Routes.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final settings = context.watch<SettingsProvider>();
    final count = context.watch<CountProvider>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      children: [
        ScreenTitle(user?.name ?? '', subtitle: '${user?.facilityName ?? user?.district ?? ''} · ${user?.phone ?? ''}'),
        const SizedBox(height: 20),
        NeuCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Language', style: AppText.label),
            const SizedBox(height: 8),
            Wrap(spacing: 8, children: [
              for (final entry in languages.entries)
                ChoiceChip(
                  label: Text(entry.value),
                  selected: settings.language == entry.key,
                  selectedColor: AppColors.okBg,
                  onSelected: (_) => settings.setLanguage(entry.key),
                ),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        NeuCard(
          child: Row(children: [
            const Icon(Icons.sync_rounded, color: AppColors.teal),
            const SizedBox(width: 12),
            Expanded(child: Text(
              'Last synced ${ago(count.syncedAt)} · ${count.pending.length} waiting',
              style: AppText.small,
            )),
            TextButton(onPressed: count.sync, child: const Text('Sync now')),
          ]),
        ),
        const SizedBox(height: 24),
        SoftButton(label: 'Sign out', color: AppColors.outFg, onPressed: () => _signOut(context)),
      ],
    );
  }
}
