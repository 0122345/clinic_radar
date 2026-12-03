import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/strings.dart';
import '../../core/theme.dart';
import '../../provider/settings_provider.dart';
import '../../routes.dart';
import '../../widget/buttons.dart';
import '../../widget/choice_tile.dart';
import '../../widget/info_note.dart';
import '../../widget/radar_logo.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late String _lang = context.read<SettingsProvider>().language;

  void _pick(String code) {
    setState(() => _lang = code);
    context.read<SettingsProvider>().setLanguage(code);
  }

  Future<void> _continue({required bool allowLocation}) async {
    final nav = Navigator.of(context);
    await context.read<SettingsProvider>().finishOnboarding(allowLocation: allowLocation);
    nav.pushReplacementNamed(allowLocation ? Routes.home : Routes.search);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.watch<SettingsProvider>().t;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          children: [
            const Center(child: RadarLogo()),
            const SizedBox(height: 18),
            Text.rich(
              TextSpan(children: [
                const TextSpan(text: 'Stock-out '),
                TextSpan(text: 'Radar', style: AppText.title.copyWith(color: AppColors.teal)),
              ]),
              textAlign: TextAlign.center,
              style: AppText.title.copyWith(fontSize: 30),
            ),
            const SizedBox(height: 10),
            Text(t('tagline'), textAlign: TextAlign.center, style: AppText.small.copyWith(fontSize: 15)),
            const SizedBox(height: 28),
            Text(t('chooseLang'), style: AppText.label),
            const SizedBox(height: 10),
            for (final entry in languages.entries) ...[
              ChoiceTile(
                title: entry.value,
                selected: _lang == entry.key,
                onTap: () => _pick(entry.key),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 8),
            InfoNote(icon: Icons.location_on_outlined, text: t('privacy')),
            const SizedBox(height: 28),
            PrimaryButton(label: t('allowLocation'), onPressed: () => _continue(allowLocation: true)),
            const SizedBox(height: 12),
            SoftButton(label: t('chooseSector'), onPressed: () => _continue(allowLocation: false)),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed(Routes.signIn),
              child: Text(t('staffSignIn'), style: AppText.label.copyWith(color: AppColors.teal, fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}
