import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_store.dart';
import 'settings_state.dart';

export 'settings_state.dart';

/// Each change is written to the store first, then emitted.
class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store) : super(_read(_store));
  final SettingsStore _store;

  static Settings _read(SettingsStore store) => Settings(
    darkMode: store.darkMode,
    pageSize: store.pageSize,
    nationalities: store.nationalities,
  );

  Future<void> setDarkMode(bool value) async {
    await _store.setDarkMode(value);
    emit(state.copyWith(darkMode: value));
  }

  Future<void> setPageSize(int value) async {
    await _store.setPageSize(value);
    emit(state.copyWith(pageSize: value));
  }

  /// Adds or removes one code. The list is kept sorted, so the same choice
  /// always gives the same request.
  Future<void> toggleNationality(String code) async {
    final codes = {...state.nationalities};
    if (!codes.remove(code)) codes.add(code);
    final sorted = codes.toList()..sort();
    await _store.setNationalities(sorted);
    emit(state.copyWith(nationalities: sorted));
  }

  Future<void> reset() async {
    await _store.reset();
    emit(_read(_store));
  }
}
