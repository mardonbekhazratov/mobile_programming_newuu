import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:people_book/data/favourites_db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'helpers.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  group('favourites table', () {
    late FavouritesDb db;

    setUp(() async {
      db = await FavouritesDb.open(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
    });
    tearDown(() => db.close());

    test(
      'all() is newest first, and saving a person again keeps one row',
      () async {
        final amelia = samplePerson('a', first: 'Amelia');
        final lucas = samplePerson('b', first: 'Lucas');

        await db.add(amelia, savedAt: DateTime(2026, 12, 1));
        await db.add(lucas, savedAt: DateTime(2026, 12, 2));
        expect((await db.all()).map((p) => p.firstName), ['Lucas', 'Amelia']);

        await db.add(amelia, savedAt: DateTime(2026, 12, 3));
        expect(await db.count(), 2);
        expect((await db.all()).map((p) => p.firstName), ['Amelia', 'Lucas']);
      },
    );

    test('after remove, isFavourite is false', () async {
      await db.add(samplePerson('a'));
      expect(await db.isFavourite('a'), isTrue);

      await db.remove('a');

      expect(await db.isFavourite('a'), isFalse);
      expect(await db.count(), 0);
    });

    test(
      "search matches first or last name, and O'Brien is just data",
      () async {
        await db.add(samplePerson('a', first: 'Amelia', last: 'Clarke'));
        await db.add(samplePerson('b', first: 'Sean', last: "O'Brien"));
        await db.add(samplePerson('c', first: 'Noah', last: 'Walker'));

        expect((await db.search('cla')).map((p) => p.uuid), ['a']);
        expect((await db.search('no')).map((p) => p.uuid), ['c']);
        expect((await db.search("O'Brien")).map((p) => p.uuid), ['b']);
        expect(await db.search('zzz'), isEmpty);
      },
    );

    test(
      'a person comes back whole, and a note can be set and cleared',
      () async {
        final amelia = samplePerson('a');
        await db.add(amelia);

        await db.updateNote('a', 'Met at the conference');
        final saved = (await db.all()).single;
        expect(saved.note, 'Met at the conference');
        expect(saved.birthday, amelia.birthday);
        expect(saved.latitude, amelia.latitude);
        expect(saved.idValue, amelia.idValue);

        await db.updateNote('a', null);
        expect((await db.all()).single.note, isNull);
      },
    );
  });

  test(
    'a version 1 file keeps its rows when version 2 adds the note',
    () async {
      final dir = await Directory.systemTemp.createTemp('people_book_test');
      addTearDown(() => dir.delete(recursive: true));
      final path = join(dir.path, 'people_book.db');

      // What a phone that installed the version 1 app has on disk.
      final v1 = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => db.execute('''
          CREATE TABLE favourites (
            uuid TEXT PRIMARY KEY, first_name TEXT NOT NULL,
            last_name TEXT NOT NULL, email TEXT NOT NULL, phone TEXT NOT NULL,
            city TEXT NOT NULL, country TEXT NOT NULL, postcode TEXT NOT NULL,
            nat TEXT NOT NULL, age INTEGER NOT NULL, thumbnail TEXT NOT NULL,
            picture TEXT NOT NULL, birthday TEXT NOT NULL,
            latitude REAL NOT NULL, longitude REAL NOT NULL, id_value TEXT,
            saved_at INTEGER NOT NULL
          )'''),
        ),
      );
      final row = samplePerson('old').toMap()..remove('note');
      await v1.insert('favourites', {...row, 'saved_at': 1});
      await v1.close();

      final db = await FavouritesDb.open(
        factory: databaseFactoryFfi,
        path: path,
      );
      addTearDown(db.close);

      expect((await db.all()).single.uuid, 'old');
      await db.updateNote('old', 'Still here after the upgrade');
      expect((await db.all()).single.note, 'Still here after the upgrade');
    },
  );
}
