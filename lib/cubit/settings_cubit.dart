import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/settings_store.dart';
import 'settings_state.dart';

export 'settings_state.dart';

class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(SettingsStore store) : _store = store, super(_fromStore(store));

  final SettingsStore _store;

  static Settings _fromStore(SettingsStore s) => Settings(
    darkMode: s.darkMode,
    pageSize: s.pageSize,
    nationalities: s.nationalities,
  );

  Future<void> setDarkMode(bool value) async {
    await _store.setDarkMode(value);
    emit(state.copyWith(darkMode: value));
  }

  Future<void> setPageSize(int value) async {
    await _store.setPageSize(value);
    emit(state.copyWith(pageSize: value));
  }

  Future<void> toggleNationality(String code) async {
    final next = [...state.nationalities];
    if (!next.remove(code)) next.add(code);
    next.sort();
    await _store.setNationalities(next);
    emit(state.copyWith(nationalities: next));
  }

  Future<void> reset() async {
    await _store.reset();
    emit(_fromStore(_store));
  }
}
