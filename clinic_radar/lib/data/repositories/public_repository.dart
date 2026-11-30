import '../api_client.dart';
import '../demo_data.dart';
import '../models/facility_status.dart';
import '../models/medicine.dart';

class PublicRepository {
  PublicRepository(this._api);

  final ApiClient _api;
  bool usingDemo = false;

  Future<T> _read<T>(Future<T> Function() live, T Function() demo) async {
    try {
      final result = await live();
      usingDemo = false;
      return result;
    } on ApiException catch (error) {
      if (!error.offline) rethrow;
      usingDemo = true;
      return demo();
    }
  }

  Future<List<Medicine>> search(String query) => _read(
        () async => (await _api.get('/public/medicines/', query: {'q': query}) as List)
            .map((row) => Medicine.fromJson(row))
            .toList(),
        () => DemoData.medicines
            .where((m) => '${m['label']}'.toLowerCase().contains(query.toLowerCase()))
            .map(Medicine.fromJson)
            .toList(),
      );

  Future<List<FacilityStatus>> availability(int medicineId, double lat, double lng) =>
      _read(
        () async => (await _api.get(
          '/public/medicines/$medicineId/availability/',
          query: {'lat': '$lat', 'lng': '$lng'},
        ) as List)
            .map((row) => FacilityStatus.fromJson(row))
            .toList(),
        () => DemoData.availability(medicineId).map(FacilityStatus.fromJson).toList(),
      );

  Future<FacilityDetail> facility(int id) => _read(
        () async => FacilityDetail.fromJson(await _api.get('/public/facilities/$id/')),
        () => FacilityDetail.fromJson(DemoData.facility(id)),
      );

  Future<void> subscribe({
    required String phone,
    required int medicineId,
    required List<int> facilityIds,
    required String channel,
    required bool earlyWarning,
  }) =>
      _api.post('/public/subscriptions/', {
        'phone': phone,
        'medicine': medicineId,
        'facilities': facilityIds,
        'channel': channel,
        'early_warning': earlyWarning,
        'consent': true,
      });
}
