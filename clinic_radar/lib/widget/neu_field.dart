import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/colors.dart';
import '../core/theme.dart';
import 'neu_card.dart';

class NeuField extends StatelessWidget {
  const NeuField({
    super.key,
    required this.label,
    required this.controller,
    this.prefix,
    this.obscure = false,
    this.keyboard = TextInputType.text,
    this.digitsOnly = false,
    this.maxLength,
    this.validator,
    this.onChanged,
    this.compact = false,
  });

  final String label;
  final TextEditingController controller;
  final String? prefix;
  final bool obscure;
  final TextInputType keyboard;
  final bool digitsOnly;
  final int? maxLength;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboard,
      validator: validator,
      onChanged: onChanged,
      inputFormatters: [
        if (digitsOnly) FilteringTextInputFormatter.digitsOnly,
        if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      ],
      style: AppText.body.copyWith(
        fontSize: obscure ? 18 : 16,
        letterSpacing: obscure ? 6 : 0,
      ),
      decoration: InputDecoration(
        border: InputBorder.none,
        isDense: true,
        semanticCounterText: label,
        errorStyle: AppText.label.copyWith(color: AppColors.outFg),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label),
        const SizedBox(height: 6),
        NeuCard(
          inset: true,
          radius: 16,
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: compact ? 10 : 16),
          child: Row(
            children: [
              if (prefix != null) ...[
                Text(prefix!, style: AppText.body.copyWith(fontSize: 16)),
                Container(
                  width: 1,
                  height: 22,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  color: const Color(0x2E12302A),
                ),
              ],
              Expanded(child: field),
            ],
          ),
        ),
      ],
    );
  }
}
