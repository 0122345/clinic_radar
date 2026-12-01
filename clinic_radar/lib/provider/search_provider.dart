import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/config.dart';
import '../data/api_client.dart';
import '../data/models/facility_status.dart';
import '../data/models/medicine.dart';
import '../data/repositories/public_repository.dart';

class SearchProvider extends ChangeNotifier {
  SearchProvider(this._repo);

  final PublicRepository _repo;
  Timer? _debounce;

  String query = '';
  List<Medicine> results = [];
  Medicine? selected;
  List<FacilityStatus> centres = [];
  bool loading = false;
  String? error;

  bool get demo => _repo.usingDemo;

  void type(String value) {
    query = value;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _search(value));
    notifyListeners();
  }

  Future<void> _search(String value) async {
    if (value.trim().isEmpty) {
      results = [];
      notifyListeners();
      return;
    }
    await _guard(() async => results = await _repo.search(value.trim()));
  }

  Future<void> open(Medicine medicine) async {
    selected = medicine;
    centres = [];
    await _guard(() async => centres = await _repo.availability(
          medicine.id,
          AppConfig.defaultLat,
          AppConfig.defaultLng,
        ));
  }

  Future<void> openByName(String name) async {
    await _guard(() async => results = await _repo.search(name));
    if (results.isNotEmpty) await open(results.first);
  }

  Future<void> _guard(Future<void> Function() task) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await task();
    } on ApiException catch (e) {
      error = e.message;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void clear() {
    query = '';
    results = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
