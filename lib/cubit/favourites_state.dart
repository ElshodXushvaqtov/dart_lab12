import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesError extends FavouritesState {
  const FavouritesError(this.message);
  final String message;
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.uuids,
    required this.count,
    this.query = '',
  });

  final List<Person> people;

  final Set<String> uuids;

  final int count;

  final String query;

  FavouritesLoaded without(String uuid) => FavouritesLoaded(
    people: people.where((p) => p.uuid != uuid).toList(),
    uuids: {...uuids}..remove(uuid),
    count: count - 1,
    query: query,
  );
}
