import 'package:flutter/material.dart';

import '../core/colors.dart';
import '../core/theme.dart';
import 'neu_card.dart';

class NeuToggle extends StatelessWidget {
  const NeuToggle({super.key, required this.value, required this.onChanged, required this.label});

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: label,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 56,
          height: 32,
          padding: const EdgeInsets.all(3),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          decoration: BoxDecoration(
            color: value ? AppColors.teal : AppColors.disabled,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const CircleAvatar(radius: 13, backgroundColor: Colors.white),
        ),
      ),
    );
  }
}

class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return NeuCard(
      inset: true,
      radius: 16,
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          for (final entry in options.entries)
            Expanded(child: _Segment(
              label: entry.value,
              active: entry.key == value,
              onTap: () => onChanged(entry.key),
            )),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: active
              ? const [BoxShadow(color: Color(0x1F12302A), offset: Offset(0, 4), blurRadius: 10)]
              : null,
        ),
        child: Text(label, style: AppText.label.copyWith(
          fontSize: 13,
          color: active ? AppColors.teal : AppColors.muted,
        )),
      ),
    );
  }
}

class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.unit,
    required this.onChanged,
    this.step = 50,
    this.min = 0,
    this.max = 100000,
  });

  final int value;
  final String unit;
  final ValueChanged<int> onChanged;
  final int step;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    return NeuCard(
      inset: true,
      radius: 20,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          _StepButton(icon: Icons.remove_rounded, label: 'Less', onTap: () => onChanged((value - step).clamp(min, max))),
          Expanded(
            child: Column(
              children: [
                Text('$value', style: AppText.number),
                Text(unit, style: AppText.small),
              ],
            ),
          ),
          _StepButton(icon: Icons.add_rounded, label: 'More', onTap: () => onChanged((value + step).clamp(min, max))),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: NeuCard(
        radius: 16,
        depth: 4,
        padding: EdgeInsets.zero,
        onTap: onTap,
        child: SizedBox.square(dimension: 48, child: Icon(icon, color: AppColors.ink)),
      ),
    );
  }
}
