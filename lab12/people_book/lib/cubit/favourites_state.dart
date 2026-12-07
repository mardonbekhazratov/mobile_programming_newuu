import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded({
    required this.people,
    required this.uuids,
    required this.notes,
    required this.count,
    this.query = '',
  });

  /// The favourites screen list: newest first, filtered by [query].
  final List<Person> people;

  /// Every favourite, whatever the search, for the star buttons.
  final Set<String> uuids;

  /// uuid → note, for favourites that have one.
  final Map<String, String> notes;

  /// `SELECT COUNT(*)`: all favourites, not only the ones shown.
  final int count;
  final String query;

  bool isFavourite(String uuid) => uuids.contains(uuid);

  /// The same state with one person gone. Emitted at once on a swipe, so the
  /// dismissed row leaves the list before the database answers.
  FavouritesLoaded without(String uuid) => FavouritesLoaded(
    people: [
      for (final p in people)
        if (p.uuid != uuid) p,
    ],
    uuids: {...uuids}..remove(uuid),
    notes: {...notes}..remove(uuid),
    count: uuids.contains(uuid) ? count - 1 : count,
    query: query,
  );
}
