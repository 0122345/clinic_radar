import 'package:flutter/foundation.dart';

import '../data/api_client.dart';
import '../data/local_store.dart';
import '../data/models/medicine.dart';
import '../data/repositories/public_repository.dart';

class WatchlistProvider extends ChangeNotifier {
  WatchlistProvider(this._store, this._repo) : _items = _store.watchlist;

  final LocalStore _store;
  final PublicRepository _repo;
  List<Medicine> _items;
  bool busy = false;

  List<Medicine> get items => List.unmodifiable(_items);
  bool watches(int id) => _items.any((m) => m.id == id);

  Future<void> toggle(Medicine medicine) async {
    _items = watches(medicine.id)
        ? _items.where((m) => m.id != medicine.id).toList()
        : [..._items, medicine];
    notifyListeners();
    await _store.setWatchlist(_items);
  }

  Future<String?> subscribe({
    required String phone,
    required Medicine medicine,
    required List<int> facilityIds,
    String channel = 'sms',
    bool earlyWarning = true,
  }) async {
    busy = true;
    notifyListeners();
    try {
      await _repo.subscribe(
        phone: phone,
        medicineId: medicine.id,
        facilityIds: facilityIds,
        channel: channel,
        earlyWarning: earlyWarning,
      );
      if (!watches(medicine.id)) await toggle(medicine);
      return null;
    } on ApiException catch (e) {
      return e.offline ? 'You are offline. Try again when connected.' : e.message;
    } finally {
      busy = false;
      notifyListeners();
    }
  }
}
