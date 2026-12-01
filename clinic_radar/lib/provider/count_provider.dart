import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/config.dart';
import '../data/api_client.dart';
import '../data/local_store.dart';
import '../data/models/forecast.dart';
import '../data/models/medicine.dart';
import '../data/models/stock_count.dart';
import '../data/repositories/staff_repository.dart';

enum CountIssue { roseWithoutDelivery, aboveUsual }

class CountProvider extends ChangeNotifier {
  CountProvider(this._repo, this._store) : pending = _store.pendingCounts {
    _timer = Timer.periodic(AppConfig.syncEvery, (_) => sync());
  }

  final StaffRepository _repo;
  final LocalStore _store;
  late final Timer _timer;

  List<Medicine> medicines = [];
  Map<int, Forecast> forecasts = {};
  List<StockCount> pending;
  final List<StockCount> conflicts = [];
  final Set<int> done = {};
  bool loading = false;
  bool syncing = false;
  bool offline = false;

  DateTime? get syncedAt => _store.syncedAt;
  int get total => medicines.length;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    try {
      medicines = await _repo.medicines();
      final list = await _repo.myForecasts();
      forecasts = {for (final f in list) f.medicineId: f};
    } on ApiException catch (e) {
      debugPrint('Count data failed to load: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
    unawaited(sync());
  }

  CountIssue? check(int medicineId, int onHand, int received) {
    final last = forecasts[medicineId];
    if (last == null) return null;
    if (onHand > last.onHand && received == 0) return CountIssue.roseWithoutDelivery;
    final usual = last.monthlyUse;
    if (usual != null && usual > 0 && onHand > usual * 3) return CountIssue.aboveUsual;
    return null;
  }

  Future<void> save(StockCount count) async {
    pending = [...pending.where((c) => c.medicineId != count.medicineId), count];
    done.add(count.medicineId);
    notifyListeners();
    await _store.setPendingCounts(pending);
    await sync();
  }

  Future<void> sync() async {
    if (syncing || pending.isEmpty) return;
    syncing = true;
    notifyListeners();
    final left = <StockCount>[];
    for (final count in pending) {
      try {
        await _repo.submitCount(count);
        offline = false;
      } on ApiException catch (e) {
        if (e.offline) {
          offline = true;
          left.add(count);
        } else {
          conflicts.add(count);
        }
      }
    }
    pending = left;
    await _store.setPendingCounts(pending);
    if (left.isEmpty) await _store.markSynced();
    syncing = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
