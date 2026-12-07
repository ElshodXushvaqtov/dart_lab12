import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/people_api.dart';
import 'people_state.dart';

export 'people_state.dart';

class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api) : super(const PeopleLoading());

  final PeopleApi _api;

  String _seed = 'lab12';
  int _request = 0;

  Future<void> load({String? seed, bool showSpinner = true}) async {
    final id = ++_request;
    final useSeed = seed ?? _seed;
    if (showSpinner) emit(const PeopleLoading());
    try {
      final page = await _api.getPeople(seed: useSeed);
      if (isClosed || id != _request) return;
      _seed = page.seed;
      emit(PeopleLoaded(page.people, seed: page.seed, page: page.page));
    } on ApiException catch (e) {
      if (!isClosed && id == _request) emit(PeopleError(e.message));
    }
  }

  Future<void> refresh() => load(
    seed: DateTime.now().millisecondsSinceEpoch.toString(),
    showSpinner: false,
  );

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
