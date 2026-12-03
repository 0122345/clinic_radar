import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/auth_provider.dart';
import '../provider/settings_provider.dart';
import 'district/district_shell.dart';
import 'patient/home_screen.dart';
import 'patient/welcome_screen.dart';
import 'staff/staff_shell.dart';

class GateScreen extends StatelessWidget {
  const GateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final onboarded = context.watch<SettingsProvider>().onboarded;
    final user = auth.user;
    if (user != null) {
      return user.isDistrict ? const DistrictShell() : const StaffShell();
    }
    return onboarded ? const HomeScreen() : const WelcomeScreen();
  }
}
