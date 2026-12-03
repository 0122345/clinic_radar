import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../data/models/forecast.dart';
import '../../provider/district_provider.dart';
import '../../widget/neu_card.dart';

class RiskGrid extends StatefulWidget {
  const RiskGrid({super.key});

  @override
  State<RiskGrid> createState() => _RiskGridState();
}

class _RiskGridState extends State<RiskGrid> {
  String? _medicine;

  @override
  Widget build(BuildContext context) {
    final district = context.watch<DistrictProvider>();
    final medicines = district.medicineLabels;
    final shown = _medicine == null ? medicines.take(5).toList() : [_medicine!];
    final facilities = district.facilityNames
      ..sort((a, b) => _worst(district, a, shown).compareTo(_worst(district, b, shown)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            _chip('All', _medicine == null, () => setState(() => _medicine = null)),
            for (final m in medicines) _chip(m, _medicine == m, () => setState(() => _medicine = m)),
          ]),
        ),
        const SizedBox(height: 12),
        NeuCard(
          radius: 22,
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            Row(children: [
              const SizedBox(width: 104),
              for (final m in shown)
                Expanded(child: Text(m.split(' ').first, textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis, style: AppText.label.copyWith(fontSize: 10))),
            ]),
            for (final f in facilities)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(children: [
                  SizedBox(width: 104, child: Text(f, overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(fontSize: 12))),
                  for (final m in shown) Expanded(child: _Cell(district.cell(f, m))),
                ]),
              ),
          ]),
        ),
        const SizedBox(height: 10),
        Wrap(spacing: 12, children: [
          _legend(AppColors.okBg, '11+ days'),
          _legend(AppColors.lowBg, '1–10 days'),
          _legend(AppColors.out, 'Out'),
        ]),
      ],
    );
  }

  int _worst(DistrictProvider d, String facility, List<String> meds) => meds
      .map((m) => d.cell(facility, m)?.days ?? 999)
      .fold(999, (a, b) => a < b ? a : b);

  Widget _chip(String label, bool on, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(label: Text(label), selected: on, selectedColor: AppColors.okBg, onSelected: (_) => onTap()),
      );

  Widget _legend(Color color, String text) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(text, style: AppText.small.copyWith(fontSize: 12)),
      ]);
}

class _Cell extends StatelessWidget {
  const _Cell(this.forecast);

  final Forecast? forecast;

  @override
  Widget build(BuildContext context) {
    final f = forecast;
    final (bg, fg, label) = switch (f) {
      null => (const Color(0x0F12302A), AppColors.muted, '—'),
      _ when f.risk == Risk.out => (AppColors.out, Colors.white, 'Out'),
      _ when !f.enoughData => (const Color(0x0F12302A), AppColors.muted, '?'),
      _ when f.days <= 10 => (AppColors.lowBg, AppColors.lowFg, '${f.days}'),
      _ => (AppColors.okBg, AppColors.okFg, f.days >= 45 ? '45+' : '${f.days}'),
    };
    return Container(
      height: 34,
      margin: const EdgeInsets.symmetric(horizontal: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(9)),
      child: Text(label, style: AppText.label.copyWith(color: fg, letterSpacing: 0)),
    );
  }
}
