import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

/// The only class that touches shared_preferences. Typed getters with a
/// default for keys that were never written, async setters.
class SettingsStore {
  SettingsStore(this._prefs);
  final SharedPreferences _prefs;

  static const _kDarkMode = 'dark_mode';
  static const _kPageSize = 'page_size';
  static const _kNationalities = 'nationalities';
  static const _kSeed = 'seed';

  bool get darkMode => _prefs.getBool(_kDarkMode) ?? false;
  Future<void> setDarkMode(bool value) => _prefs.setBool(_kDarkMode, value);

  int get pageSize => _prefs.getInt(_kPageSize) ?? 20;
  Future<void> setPageSize(int value) => _prefs.setInt(_kPageSize, value);

  /// Nationality codes such as `GB`. Empty means all nationalities.
  List<String> get nationalities =>
      _prefs.getStringList(_kNationalities) ?? const [];
  Future<void> setNationalities(List<String> value) =>
      _prefs.setStringList(_kNationalities, value);

  /// The seed of the list on screen. The first read creates and saves one,
  /// so the same people come back after a restart.
  String get seed {
    final saved = _prefs.getString(_kSeed);
    if (saved != null) return saved;
    final created = DateTime.now().millisecondsSinceEpoch.toString();
    // The value in memory changes at once; the disk write can finish later.
    unawaited(_prefs.setString(_kSeed, created));
    return created;
  }

  Future<void> setSeed(String value) => _prefs.setString(_kSeed, value);

  /// Removes the four keys, so every getter returns its default again.
  Future<void> reset() async {
    for (final key in const [_kDarkMode, _kPageSize, _kNationalities, _kSeed]) {
      await _prefs.remove(key);
    }
  }
}
