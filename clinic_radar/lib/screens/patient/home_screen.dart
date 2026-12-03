import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../provider/search_provider.dart';
import '../../provider/settings_provider.dart';
import '../../routes.dart';
import '../../widget/buttons.dart';
import '../../widget/neu_card.dart';
import '../../widget/section_header.dart';
import 'patient_nav.dart';
import 'radar_card.dart';
import 'watchlist_strip.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _quick = ['Coartem', 'ORS + Zinc', 'Amoxicillin', 'Insulin'];

  Future<void> _quickSearch(BuildContext context, String name) async {
    final nav = Navigator.of(context);
    await context.read<SearchProvider>().openByName(name);
    nav.pushNamed(Routes.results);
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final t = settings.t;
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const PatientNav(index: 0),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 120),
          children: [
            _Header(settings: settings),
            const SizedBox(height: 20),
            const _SearchBar(),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: AppColors.teal),
                const SizedBox(width: 8),
                Expanded(child: Text(t('near'), style: AppText.small)),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed(Routes.welcome),
                  child: Text(t('change'), style: AppText.label.copyWith(color: AppColors.teal)),
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final name in _quick)
                  ActionChip(
                    label: Text(name, style: AppText.label.copyWith(color: AppColors.ink, fontSize: 13)),
                    backgroundColor: AppColors.sage,
                    side: const BorderSide(color: Color(0x1A12302A)),
                    shape: const StadiumBorder(),
                    onPressed: () => _quickSearch(context, name),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const RadarCard(),
            const SizedBox(height: 22),
            SectionHeader(
              t('watchlist'),
              action: t('manage'),
              onAction: () => Navigator.of(context).pushNamed(Routes.alerts),
            ),
            const SizedBox(height: 8),
            const WatchlistStrip(),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.settings});

  final SettingsProvider settings;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(settings.t('hello'), style: AppText.small.copyWith(fontSize: 14)),
              const SizedBox(height: 4),
              Text(settings.t('findMedicine'), style: AppText.hero),
            ],
          ),
        ),
        NeuCard(
          radius: 22,
          depth: 5,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          onTap: settings.cycleLanguage,
          child: Text(settings.language.toUpperCase(), style: AppText.label.copyWith(color: AppColors.ink)),
        ),
        const SizedBox(width: 10),
        RoundIconButton(
          icon: Icons.notifications_none_rounded,
          label: 'Alerts',
          badge: true,
          onTap: () => Navigator.of(context).pushNamed(Routes.alerts),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    final t = context.watch<SettingsProvider>().t;
    return Semantics(
      button: true,
      label: t('searchHint'),
      child: GestureDetector(
        onTap: () => Navigator.of(context).pushNamed(Routes.search),
        child: NeuCard(
          inset: true,
          radius: 20,
          padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.muted),
              const SizedBox(width: 12),
              Expanded(child: Text(t('searchHint'), style: AppText.small.copyWith(fontSize: 16))),
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(14)),
                child: const Icon(Icons.mic_none_rounded, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
