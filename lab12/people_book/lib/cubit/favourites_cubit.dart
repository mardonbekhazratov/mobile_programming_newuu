import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';
import 'favourites_state.dart';

export 'favourites_state.dart';

/// Every change goes to the database, then the state is read back from it.
class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());
  final FavouritesDb _db;

  String _query = '';

  Future<void> load() async {
    final all = await _db.all();
    final shown = _query.isEmpty ? all : await _db.search(_query);
    final count = await _db.count();
    if (isClosed) return;
    emit(
      FavouritesLoaded(
        people: shown,
        uuids: {for (final p in all) p.uuid},
        notes: {
          for (final p in all)
            if (p.note case final String note) p.uuid: note,
        },
        count: count,
        query: _query,
      ),
    );
  }

  /// Star or unstar: the whole person is saved, not only the uuid.
  Future<void> toggle(Person person) async {
    if (await _db.isFavourite(person.uuid)) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    if (state case final FavouritesLoaded current) emit(current.without(uuid));
    await _db.remove(uuid);
    await load();
  }

  Future<void> search(String text) async {
    _query = text.trim();
    await load();
  }

  /// An empty note removes it.
  Future<void> updateNote(String uuid, String note) async {
    final text = note.trim();
    await _db.updateNote(uuid, text.isEmpty ? null : text);
    await load();
  }
}
