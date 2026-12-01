import 'package:flutter/foundation.dart';

import '../data/api_client.dart';
import '../data/models/alert_item.dart';
import '../data/models/forecast.dart';
import '../data/models/summaries.dart';
import '../data/models/transfer.dart';
import '../data/repositories/district_repository.dart';

class DistrictProvider extends ChangeNotifier {
  DistrictProvider(this._repo);

  final DistrictRepository _repo;

  DistrictSummary? summary;
  List<Forecast> forecasts = [];
  List<AlertItem> alerts = [];
  List<Transfer> proposals = [];
  List<CountStatus> countStatus = [];
  MonthlyReport? report;
  Map<String, dynamic> publicSettings = {};
  bool loading = false;
  String? error;

  List<String> get facilityNames =>
      forecasts.map((f) => f.facilityName).toSet().toList();

  List<String> get medicineLabels =>
      forecasts.map((f) => f.medicineLabel).toSet().toList();

  Forecast? cell(String facility, String medicine) => forecasts
      .where((f) => f.facilityName == facility && f.medicineLabel == medicine)
      .firstOrNull;

  Future<void> load() => _guard(() async {
        final results = await Future.wait([
          _repo.summary(),
          _repo.forecasts(),
          _repo.alerts(),
          _repo.proposals(),
        ]);
        summary = results[0] as DistrictSummary;
        forecasts = results[1] as List<Forecast>;
        alerts = results[2] as List<AlertItem>;
        proposals = results[3] as List<Transfer>;
      });

  Future<void> loadReports() => _guard(() async {
        countStatus = await _repo.countStatus();
        report = await _repo.monthly();
        publicSettings = await _repo.publicSettings();
      });

  Future<String> exportCsv(String month) async {
    try {
      return await _repo.monthlyCsv(month);
    } on ApiException catch (e) {
      throw StateError(e.message);
    }
  }

  Future<String?> approve(Transfer transfer, int quantity) =>
      _act(() => _repo.approve(transfer.id, quantity), transfer);

  Future<String?> reject(Transfer transfer, String reason) =>
      _act(() => _repo.reject(transfer.id, reason), transfer);

  Future<String?> dismiss(AlertItem alert, String reason) async {
    try {
      await _repo.dismissAlert(alert.id, reason);
      alerts = alerts.where((a) => a.id != alert.id).toList();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> updatePublic(Map<String, dynamic> changes) async {
    final before = publicSettings;
    publicSettings = {...publicSettings, ...changes};
    notifyListeners();
    try {
      publicSettings = await _repo.savePublicSettings(changes);
      return null;
    } on ApiException catch (e) {
      publicSettings = before;
      return e.message;
    } finally {
      notifyListeners();
    }
  }

  Future<String?> _act(Future<void> Function() task, Transfer transfer) async {
    try {
      await task();
      proposals = proposals.where((p) => p.id != transfer.id).toList();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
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
}
