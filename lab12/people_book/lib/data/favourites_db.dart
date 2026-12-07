import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/person.dart';

/// The only class that touches SQLite. Every value goes in through `?`.
class FavouritesDb {
  FavouritesDb(this._db);
  final Database _db;

  static const _table = 'favourites';

  /// Version 1: the table without `note`. Version 2: `note` added (T19).
  static const version = 2;

  static Future<FavouritesDb> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final f = factory ?? databaseFactory;
    final db = await f.openDatabase(
      path ?? join(await f.getDatabasesPath(), 'people_book.db'),
      options: OpenDatabaseOptions(
        version: version,
        // A new install: the file does not exist yet, create the newest table.
        onCreate: (db, version) => db.execute('''
          CREATE TABLE $_table (
            uuid       TEXT PRIMARY KEY,
            first_name TEXT NOT NULL,
            last_name  TEXT NOT NULL,
            email      TEXT NOT NULL,
            phone      TEXT NOT NULL,
            city       TEXT NOT NULL,
            country    TEXT NOT NULL,
            postcode   TEXT NOT NULL,
            nat        TEXT NOT NULL,
            age        INTEGER NOT NULL,
            thumbnail  TEXT NOT NULL,
            picture    TEXT NOT NULL,
            birthday   TEXT NOT NULL,
            latitude   REAL NOT NULL,
            longitude  REAL NOT NULL,
            id_value   TEXT,
            saved_at   INTEGER NOT NULL,
            note       TEXT
          )'''),
        // An existing install: bring the old file up to date, keep its rows.
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('ALTER TABLE $_table ADD COLUMN note TEXT');
          }
        },
      ),
    );
    return FavouritesDb(db);
  }

  /// Saving the same person twice replaces the row. [savedAt] lets a test
  /// control the order.
  Future<void> add(Person person, {DateTime? savedAt}) => _db.insert(_table, {
    ...person.toMap(),
    'saved_at': (savedAt ?? DateTime.now()).millisecondsSinceEpoch,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  /// Newest first.
  Future<List<Person>> all() async {
    final rows = await _db.query(_table, orderBy: 'saved_at DESC');
    return rows.map(Person.fromMap).toList();
  }

  /// First or last name contains [text], newest first.
  Future<List<Person>> search(String text) async {
    final pattern = '%$text%';
    final rows = await _db.query(
      _table,
      where: 'first_name LIKE ? OR last_name LIKE ?',
      whereArgs: [pattern, pattern],
      orderBy: 'saved_at DESC',
    );
    return rows.map(Person.fromMap).toList();
  }

  Future<bool> isFavourite(String uuid) async {
    final rows = await _db.query(
      _table,
      columns: ['uuid'],
      where: 'uuid = ?',
      whereArgs: [uuid],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<int> count() async =>
      Sqflite.firstIntValue(
        await _db.rawQuery('SELECT COUNT(*) FROM $_table'),
      ) ??
      0;

  Future<void> updateNote(String uuid, String? note) =>
      _db.update(_table, {'note': note}, where: 'uuid = ?', whereArgs: [uuid]);

  Future<void> remove(String uuid) =>
      _db.delete(_table, where: 'uuid = ?', whereArgs: [uuid]);

  Future<void> close() => _db.close();
}
