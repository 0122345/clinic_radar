import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'data/api_client.dart';
import 'data/local_store.dart';
import 'data/repositories/district_repository.dart';
import 'data/repositories/public_repository.dart';
import 'data/repositories/staff_repository.dart';
import 'provider/auth_provider.dart';
import 'provider/count_provider.dart';
import 'provider/district_provider.dart';
import 'provider/search_provider.dart';
import 'provider/settings_provider.dart';
import 'provider/staff_provider.dart';
import 'provider/watchlist_provider.dart';
import 'routes.dart';

class ClinicRadarApp extends StatefulWidget {
  const ClinicRadarApp({super.key, required this.store});

  final LocalStore store;

  @override
  State<ClinicRadarApp> createState() => _ClinicRadarAppState();
}

class _ClinicRadarAppState extends State<ClinicRadarApp> {
  final _api = ApiClient();
  late final _publicRepo = PublicRepository(_api);
  late final _staffRepo = StaffRepository(_api);
  late final _districtRepo = DistrictRepository(_api);

  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return MultiProvider(
      providers: [
        Provider.value(value: _publicRepo),
        ChangeNotifierProvider(create: (_) => SettingsProvider(store)),
        ChangeNotifierProvider(create: (_) => AuthProvider(_api, store)),
        ChangeNotifierProvider(create: (_) => SearchProvider(_publicRepo)),
        ChangeNotifierProvider(create: (_) => WatchlistProvider(store, _publicRepo)),
        ChangeNotifierProvider(create: (_) => StaffProvider(_staffRepo)),
        ChangeNotifierProvider(create: (_) => CountProvider(_staffRepo, store)),
        ChangeNotifierProvider(create: (_) => DistrictProvider(_districtRepo)),
      ],
      child: MaterialApp(
        title: 'Stock-out Radar',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: Routes.gate,
        onGenerateRoute: Routes.build,
      ),
    );
  }
}
