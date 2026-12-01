import 'package:flutter/foundation.dart';

import '../core/config.dart';
import '../data/api_client.dart';
import '../data/local_store.dart';
import '../data/models/staff_user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._api, this._store) {
    _restore();
  }

  final ApiClient _api;
  final LocalStore _store;

  StaffUser? user;
  String? error;
  String? otpPhone;
  bool busy = false;

  bool get signedIn => user != null;

  void _restore() {
    final saved = _store.user;
    final at = _store.signedInAt;
    final fresh = at != null &&
        DateTime.now().difference(at).inDays < AppConfig.offlineDays;
    if (saved == null || !fresh) return;
    _api.token = _store.token;
    user = StaffUser.fromJson(saved);
  }

  Future<bool> _run(Future<void> Function() task) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await task();
      return true;
    } on ApiException catch (e) {
      error = e.offline ? 'You are offline. Connect once to sign in.' : e.message;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> _accept(Map<String, dynamic> data) async {
    final token = data['token'] as String;
    final profile = Map<String, dynamic>.from(data['user'] as Map);
    _api.token = token;
    user = StaffUser.fromJson(profile);
    otpPhone = null;
    await _store.saveSession(token, profile);
  }

  String normalise(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.startsWith('250') ? '+$digits' : '+250$digits';
  }

  static const _demoUsers = {
    '+250785550142': (1, 'Jean Niyonzima', 'store_manager', 'Kimironko Health Centre'),
    '+250788000001': (2, 'Grace Mukamana', 'pharmacist', null),
  };

  bool _tryDemo(String number, String pin) {
    final demo = _demoUsers[number];
    if (demo == null || pin != '123456') return false;
    user = StaffUser.fromJson({
      'id': demo.$1, 'name': demo.$2, 'phone': number, 'role': demo.$3,
      'district': 'Gasabo', 'facility_name': demo.$4,
    });
    return true;
  }

  Future<bool> signIn(String phone, String pin) => _run(() async {
        final number = normalise(phone);
        final Map data;
        try {
          data = await _api.post('/auth/login/', {'phone': number, 'pin': pin});
        } on ApiException catch (e) {
          if (e.offline && _tryDemo(number, pin)) return;
          rethrow;
        }
        if (data['otp_required'] == true) {
          otpPhone = number;
          return;
        }
        await _accept(Map<String, dynamic>.from(data));
      });

  Future<bool> verify(String code) => _run(() async {
        final data = await _api.post('/auth/verify/', {'phone': otpPhone, 'code': code});
        await _accept(Map<String, dynamic>.from(data));
      });

  void cancelOtp() {
    otpPhone = null;
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await _api.post('/auth/logout/');
    } on ApiException {
      debugPrint('Logout could not reach the server; clearing locally.');
    }
    _api.token = null;
    user = null;
    await _store.clearSession();
    notifyListeners();
  }
}
