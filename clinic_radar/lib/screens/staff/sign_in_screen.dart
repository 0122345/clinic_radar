import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/colors.dart';
import '../../core/theme.dart';
import '../../provider/auth_provider.dart';
import '../../routes.dart';
import '../../widget/buttons.dart';
import '../../widget/info_note.dart';
import '../../widget/neu_card.dart';
import '../../widget/neu_field.dart';
import '../../widget/radar_logo.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _pin = TextEditingController();
  final _code = TextEditingController();

  @override
  void dispose() {
    for (final c in [_phone, _pin, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(AuthProvider auth) async {
    if (!_form.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final ok = auth.otpPhone == null
        ? await auth.signIn(_phone.text, _pin.text)
        : await auth.verify(_code.text);
    if (ok && auth.signedIn) {
      nav.pushNamedAndRemoveUntil(auth.user!.isDistrict ? Routes.district : Routes.staff, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final otp = auth.otpPhone != null;
    return Scaffold(
      appBar: AppBar(),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            Row(children: [
              const RadarLogo(size: 56, round: true),
              const SizedBox(width: 14),
              Text.rich(TextSpan(children: [
                TextSpan(text: 'Stock-out Radar\n', style: AppText.heading.copyWith(fontSize: 20)),
                TextSpan(text: 'Staff', style: AppText.small),
              ])),
            ]),
            const SizedBox(height: 22),
            Text(otp ? 'Enter the SMS code' : 'Sign in', style: AppText.title),
            const SizedBox(height: 6),
            Text(
              otp
                  ? 'We sent a 6-digit code to ${auth.otpPhone}.'
                  : "For health centre store managers and district pharmacy staff. Patients don't need an account.",
              style: AppText.small,
            ),
            const SizedBox(height: 20),
            NeuCard(
              padding: const EdgeInsets.all(20),
              child: Column(children: otp ? _otpFields() : _loginFields()),
            ),
            if (auth.error != null) ...[
              const SizedBox(height: 12),
              Text(auth.error!, style: AppText.small.copyWith(color: AppColors.outFg)),
            ],
            const SizedBox(height: 20),
            PrimaryButton(label: otp ? 'Verify' : 'Sign in', busy: auth.busy, onPressed: () => _submit(auth)),
            if (otp) TextButton(onPressed: auth.cancelOtp, child: const Text('Use another number')),
            const SizedBox(height: 20),
            const InfoNote(
              icon: Icons.lock_outline_rounded,
              text: 'District roles also enter a 6-digit code we send by SMS.',
            ),
            const SizedBox(height: 10),
            const InfoNote(icon: Icons.wifi_off_rounded, text: 'Works offline for up to 7 days after your first sign-in.'),
            const SizedBox(height: 20),
            Text('Forgot your PIN? Ask your district pharmacy admin to reset it.',
                textAlign: TextAlign.center, style: AppText.small),
          ],
        ),
      ),
    );
  }

  List<Widget> _loginFields() => [
        NeuField(
          label: 'Phone number',
          controller: _phone,
          prefix: '+250',
          keyboard: TextInputType.phone,
          digitsOnly: true,
          maxLength: 9,
          validator: (v) => (v ?? '').length == 9 ? null : 'Enter the 9 digits after +250',
        ),
        const SizedBox(height: 16),
        NeuField(
          label: 'PIN',
          controller: _pin,
          obscure: true,
          keyboard: TextInputType.number,
          digitsOnly: true,
          maxLength: 6,
          validator: (v) => (v ?? '').length >= 4 ? null : 'Enter your PIN',
        ),
      ];

  List<Widget> _otpFields() => [
        NeuField(
          label: 'SMS code',
          controller: _code,
          keyboard: TextInputType.number,
          digitsOnly: true,
          maxLength: 6,
          validator: (v) => (v ?? '').length == 6 ? null : 'The code has 6 digits',
        ),
      ];
}
