import '../api_client.dart';
import '../demo_data.dart';
import '../models/alert_item.dart';
import '../models/forecast.dart';
import '../models/summaries.dart';
import '../models/transfer.dart';

class DistrictRepository {
  DistrictRepository(this._api);

  final ApiClient _api;

  Future<T> _read<T>(Future<T> Function() live, T Function() demo) async {
    try {
      return await live();
    } on ApiException catch (error) {
      if (!error.offline) rethrow;
      return demo();
    }
  }

  Future<DistrictSummary> summary() => _read(
        () async => DistrictSummary.fromJson(await _api.get('/reports/district/')),
        () => const DistrictSummary(
          district: 'Gasabo',
          risks: {'healthy': 19, 'before_delivery': 4, 'out': 2},
          facilities: 6,
          counted: 4,
          late: ['Jabana HC', 'Gisozi HC'],
          transfersSuggested: 1,
        ),
      );

  Future<List<Forecast>> forecasts() => _read(
        () async => (await _api.list('/forecasts/')).map((r) => Forecast.fromJson(r)).toList(),
        () => DemoData.forecasts().map(Forecast.fromJson).toList(),
      );

  Future<List<AlertItem>> alerts() => _read(
        () async => (await _api.list('/alerts/')).map((r) => AlertItem.fromJson(r)).toList(),
        () => const [],
      );

  Future<List<Transfer>> proposals() => _read(
        () async {
          await _api.post('/transfers/generate/');
          final rows = await _api.list('/transfers/', query: {'status': 'proposed'});
          return rows.map((r) => Transfer.fromJson(r)).toList();
        },
        () => DemoData.transfers().map(Transfer.fromJson).toList(),
      );

  Future<void> approve(int id, int quantity) =>
      _api.post('/transfers/$id/approve/', {'quantity': quantity});

  Future<void> reject(int id, String reason) =>
      _api.post('/transfers/$id/reject/', {'reason': reason});

  Future<void> dismissAlert(int id, String reason) =>
      _api.post('/alerts/$id/dismiss/', {'reason': reason});

  Future<List<CountStatus>> countStatus() => _read(
        () async => (await _api.list('/reports/count-status/'))
            .map((r) => CountStatus.fromJson(r))
            .toList(),
        () => const [],
      );

  Future<MonthlyReport> monthly() => _read(
        () async => MonthlyReport.fromJson(await _api.get('/reports/monthly/')),
        () => const MonthlyReport(
          month: '2026-11',
          facilities: 6,
          stockoutDays: 142,
          byMedicine: [('Coartem', 38), ('Amoxicillin', 31), ('Metformin', 27)],
          transfersDone: 14,
          onTimePercent: 93,
          accuracyPercent: 78,
        ),
      );

  Future<String> monthlyCsv(String month) =>
      _api.text('/reports/monthly/', query: {'month': month, 'export': 'csv'});

  Future<Map<String, dynamic>> publicSettings() => _read(
        () async => Map<String, dynamic>.from(await _api.get('/public/settings/')),
        () => {'enabled': true, 'low_threshold_days': 14, 'hide_after_days': 45, 'medicines': []},
      );

  Future<Map<String, dynamic>> savePublicSettings(Map<String, dynamic> changes) async =>
      Map<String, dynamic>.from(await _api.patch('/public/settings/', changes));
}
