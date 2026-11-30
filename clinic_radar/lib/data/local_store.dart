import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'models/medicine.dart';
import 'models/stock_count.dart';

class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const _lang = 'lang';
  static const _onboarded = 'onboarded';
  static const _token = 'token';
  static const _user = 'user';
  static const _signedInAt = 'signed_in_at';
  static const _watchlist = 'watchlist';
  static const _queue = 'pending_counts';
  static const _syncedAt = 'synced_at';

  static Future<LocalStore> open() async =>
      LocalStore(await SharedPreferences.getInstance());

  String get language => _prefs.getString(_lang) ?? 'rw';
  Future<void> setLanguage(String code) => _prefs.setString(_lang, code);

  bool get onboarded => _prefs.getBool(_onboarded) ?? false;
  Future<void> setOnboarded() => _prefs.setBool(_onboarded, true);

  String? get token => _prefs.getString(_token);
  Map<String, dynamic>? get user {
    final raw = _prefs.getString(_user);
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  DateTime? get signedInAt => DateTime.tryParse(_prefs.getString(_signedInAt) ?? '');

  Future<void> saveSession(String token, Map<String, dynamic> user) async {
    await _prefs.setString(_token, token);
    await _prefs.setString(_user, jsonEncode(user));
    await _prefs.setString(_signedInAt, DateTime.now().toIso8601String());
  }

  Future<void> clearSession() async {
    await _prefs.remove(_token);
    await _prefs.remove(_user);
    await _prefs.remove(_signedInAt);
  }

  List<Medicine> get watchlist {
    try {
      final raw = _prefs.getStringList(_watchlist) ?? const [];
      return raw.map((row) => Medicine.fromJson(jsonDecode(row))).toList();
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  Future<void> setWatchlist(List<Medicine> items) => _prefs.setStringList(
        _watchlist,
        items.map((m) => jsonEncode(m.toJson())).toList(),
      );

  List<StockCount> get pendingCounts {
    final raw = _prefs.getStringList(_queue) ?? const [];
    return raw.map((row) => StockCount.fromJson(jsonDecode(row))).toList();
  }

  Future<void> setPendingCounts(List<StockCount> counts) => _prefs.setStringList(
        _queue,
        counts.map((count) => jsonEncode(count.toJson())).toList(),
      );

  DateTime? get syncedAt => DateTime.tryParse(_prefs.getString(_syncedAt) ?? '');
  Future<void> markSynced() =>
      _prefs.setString(_syncedAt, DateTime.now().toIso8601String());
}
