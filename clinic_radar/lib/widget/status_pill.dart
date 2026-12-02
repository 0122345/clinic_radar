import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/colors.dart';
import '../core/theme.dart';
import '../data/models/public_status.dart';
import '../provider/settings_provider.dart';

typedef Tone = ({Color bg, Color fg, IconData icon});

Tone toneOf(PublicStatus status) => switch (status) {
      PublicStatus.available => (bg: AppColors.okBg, fg: AppColors.okFg, icon: Icons.check_rounded),
      PublicStatus.low => (bg: AppColors.lowBg, fg: AppColors.lowFg, icon: Icons.phone_in_talk_rounded),
      PublicStatus.out => (bg: AppColors.outBg, fg: AppColors.outFg, icon: Icons.close_rounded),
      PublicStatus.stale => (bg: const Color(0x1212302A), fg: AppColors.ink, icon: Icons.schedule_rounded),
    };

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    required this.bg,
    required this.fg,
    this.icon,
  });

  final String label;
  final Color bg;
  final Color fg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 13, color: fg), const SizedBox(width: 5)],
          Text(label, style: AppText.label.copyWith(color: fg, letterSpacing: 0)),
        ],
      ),
    );
  }
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key, this.label});

  final PublicStatus status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tone = toneOf(status);
    final text = label ?? context.watch<SettingsProvider>().t(status.key);
    return Pill(label: text, bg: tone.bg, fg: tone.fg, icon: tone.icon);
  }
}

class StatusTile extends StatelessWidget {
  const StatusTile(this.status, {super.key, this.size = 32});

  final PublicStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = toneOf(status);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(size / 3.2)),
      child: Icon(tone.icon, size: size / 2, color: tone.fg),
    );
  }
}
