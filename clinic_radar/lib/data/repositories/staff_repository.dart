import '../api_client.dart';
import '../demo_data.dart';
import '../models/batch.dart';
import '../models/forecast.dart';
import '../models/medicine.dart';
import '../models/stock_count.dart';
import '../models/summaries.dart';
import '../models/transfer.dart';

class StaffRepository {
  StaffRepository(this._api);

  final ApiClient _api;

  Future<T> _read<T>(Future<T> Function() live, T Function() demo) async {
    try {
      return await live();
    } on ApiException catch (error) {
      if (!error.offline) rethrow;
      return demo();
    }
  }

  Future<StaffHome> home() => _read(
        () async => StaffHome.fromJson(await _api.get('/reports/staff-home/')),
        () => StaffHome.fromJson(DemoData.staffHome()),
      );

  Future<List<Forecast>> myForecasts() => _read(
        () async => (await _api.list('/forecasts/mine/')).map((r) => Forecast.fromJson(r)).toList(),
        () => DemoData.forecasts().take(5).map(Forecast.fromJson).toList(),
      );

  Future<List<Medicine>> medicines() => _read(
        () async => (await _api.list('/medicines/')).map((r) => Medicine.fromJson(r)).toList(),
        () => DemoData.medicines.map(Medicine.fromJson).toList(),
      );

  Future<List<Batch>> batches() => _read(
        () async => (await _api.list('/batches/')).map((r) => Batch.fromJson(r)).toList(),
        () => DemoData.batches().map(Batch.fromJson).toList(),
      );

  Future<List<Transfer>> incoming() => _read(
        () async => (await _api.list('/transfers/')).map((r) => Transfer.fromJson(r)).toList(),
        () => DemoData.transfers().map((r) => Transfer.fromJson({...r, 'status': 'approved'})).toList(),
      );

  Future<void> submitCount(StockCount count) => _api.post('/counts/', count.toJson());

  Future<void> receive(int transferId, {String? problem}) =>
      _api.post('/transfers/$transferId/receive/', {'problem': ?problem});
}
