import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import '../data/settings_store.dart';
import 'people_state.dart';

export 'people_state.dart';

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, this._settings) : super(const PeopleLoading());

  final PeopleApi _api;
  final SettingsStore _settings;

  int _request = 0;

  Future<void> load({String? seed, bool showSpinner = true}) async {
    final id = ++_request;
    final useSeed = seed ?? _settings.seed;
    if (showSpinner) emit(const PeopleLoading());
    try {
      final page = await _api.getPeople(
        seed: useSeed,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed || id != _request) return;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed && id == _request) emit(PeopleError(e.message));
    }
  }

  Future<void> refresh() async {
    final seed = SettingsStore.newSeed();
    await _settings.setSeed(seed);
    await load(seed: seed, showSpinner: false);
  }

  Future<void> loadMore() async {
    final current = state;
    if (current is! PeopleLoaded || current.loadingMore) return;
    final id = _request;
    emit(
      PeopleLoaded(
        current.people,
        seed: current.seed,
        page: current.page,
        loadingMore: true,
      ),
    );
    try {
      final next = await _api.getPeople(
        seed: current.seed,
        page: current.page + 1,
        results: _settings.pageSize,
        nats: _settings.nationalities,
      );
      if (isClosed || id != _request) return;
      emit(
        PeopleLoaded(
          [...current.people, ...next.people],
          seed: current.seed,
          page: next.page,
        ),
      );
    } on ApiException {
      if (!isClosed && id == _request) {
        emit(
          PeopleLoaded(current.people, seed: current.seed, page: current.page),
        );
      }
    }
  }
}
