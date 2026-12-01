import 'package:flutter/foundation.dart';

import '../core/strings.dart';
import '../data/local_store.dart';

class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._store)
      : _language = _store.language,
        _onboarded = _store.onboarded;

  final LocalStore _store;
  String _language;
  bool _onboarded;
  bool locationAllowed = false;

  String get language => _language;
  bool get onboarded => _onboarded;

  String t(String key) => tr(_language, key);

  Future<void> setLanguage(String code) async {
    _language = code;
    notifyListeners();
    await _store.setLanguage(code);
  }

  void cycleLanguage() {
    final codes = languages.keys.toList();
    setLanguage(codes[(codes.indexOf(_language) + 1) % codes.length]);
  }

  Future<void> finishOnboarding({required bool allowLocation}) async {
    locationAllowed = allowLocation;
    _onboarded = true;
    notifyListeners();
    await _store.setOnboarded();
  }
}
