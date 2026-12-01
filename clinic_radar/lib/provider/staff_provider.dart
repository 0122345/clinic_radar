import 'package:flutter/foundation.dart';

import '../data/api_client.dart';
import '../data/models/batch.dart';
import '../data/models/summaries.dart';
import '../data/models/transfer.dart';
import '../data/repositories/staff_repository.dart';

class StaffProvider extends ChangeNotifier {
  StaffProvider(this._repo);

  final StaffRepository _repo;

  StaffHome? home;
  List<Batch> batches = [];
  List<Transfer> transfers = [];
  bool loading = false;
  String? error;

  Transfer? get incoming =>
      transfers.where((t) => t.status == 'approved').firstOrNull;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repo.home(),
        _repo.batches(),
        _repo.incoming(),
      ]);
      home = results[0] as StaffHome;
      batches = results[1] as List<Batch>;
      transfers = results[2] as List<Transfer>;
    } on ApiException catch (e) {
      error = e.message;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<String?> receive(Transfer transfer, {String? problem}) async {
    try {
      await _repo.receive(transfer.id, problem: problem);
      await load();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
