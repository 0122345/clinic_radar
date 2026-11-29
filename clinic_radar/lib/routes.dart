import 'package:flutter/material.dart';

import 'data/models/alert_item.dart';
import 'data/models/transfer.dart';
import 'screens/district/alert_detail_screen.dart';
import 'screens/district/district_shell.dart';
import 'screens/district/transfer_screen.dart';
import 'screens/gate_screen.dart';
import 'screens/patient/alerts_screen.dart';
import 'screens/patient/facility_screen.dart';
import 'screens/patient/home_screen.dart';
import 'screens/patient/results_screen.dart';
import 'screens/patient/search_screen.dart';
import 'screens/patient/welcome_screen.dart';
import 'screens/staff/receive_screen.dart';
import 'screens/staff/sign_in_screen.dart';
import 'screens/staff/staff_shell.dart';

abstract final class Routes {
  static const gate = '/';
  static const welcome = '/welcome';
  static const home = '/home';
  static const search = '/search';
  static const results = '/results';
  static const facility = '/facility';
  static const alerts = '/alerts';
  static const signIn = '/sign-in';
  static const staff = '/staff';
  static const receive = '/staff/receive';
  static const district = '/district';
  static const alertDetail = '/district/alert';
  static const transfer = '/district/transfer';

  static Route<dynamic> build(RouteSettings settings) {
    final args = settings.arguments;
    final Widget page = switch (settings.name) {
      welcome => const WelcomeScreen(),
      home => const HomeScreen(),
      search => const SearchScreen(),
      results => const ResultsScreen(),
      facility => FacilityScreen(facilityId: args as int),
      alerts => const AlertsScreen(),
      signIn => const SignInScreen(),
      staff => const StaffShell(),
      receive => ReceiveScreen(transfer: args as Transfer),
      district => const DistrictShell(),
      alertDetail => AlertDetailScreen(alert: args as AlertItem),
      transfer => TransferScreen(transfer: args as Transfer),
      _ => const GateScreen(),
    };
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
