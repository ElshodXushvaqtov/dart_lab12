import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite/sqflite.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';
import 'favourites_state.dart';

export 'favourites_state.dart';

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());

  final FavouritesDb _db;
  String _query = '';

  Future<void> load() async {
    try {
      final all = await _db.all();
      final shown = _query.isEmpty ? all : await _db.search(_query);
      final count = await _db.count();
      if (isClosed) return;
      emit(
        FavouritesLoaded(
          people: shown,
          uuids: all.map((p) => p.uuid).toSet(),
          count: count,
          query: _query,
        ),
      );
    } on DatabaseException catch (e) {
      if (!isClosed) emit(FavouritesError('Could not read favourites: $e'));
    }
  }

  bool isFavourite(String uuid) => switch (state) {
    FavouritesLoaded s => s.uuids.contains(uuid),
    _ => false,
  };

  Future<void> toggle(Person person) async {
    if (isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> search(String text) async {
    _query = text.trim();
    await load();
  }

  Future<void> remove(String uuid) async {
    final current = state;
    if (current is FavouritesLoaded) emit(current.without(uuid));
    await _db.remove(uuid);
    await load();
  }

  Future<void> updateNote(String uuid, String? note) async {
    await _db.updateNote(uuid, note);
    await load();
  }
}
