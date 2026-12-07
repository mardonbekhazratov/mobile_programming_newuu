# Lab 12 – People Book: randomuser.me, shared_preferences and SQLite

```
lib/
  main.dart                  prefs + database opened before runApp, providers, theme
  models/   person.dart      fromJson (nested JSON) + toMap/fromMap (flat row)
            people_page.dart results + info → people, seed, page
  data/     people_api.dart  GET only, every failure → ApiException
            settings_store.dart   the only class that touches shared_preferences
            favourites_db.dart    the only class that touches SQLite (version 2)
  cubit/    people_*  settings_*  favourites_*  (Cubit + state per file pair)
  screens/  people, details, favourites, settings
  widgets/  person_tile, avatar, favourite_button, note_dialog, message_view
test/       18 tests, no network and no phone (fixtures/people.json = a real response)
```

## Part 1 – Setup

- **`peek.dart` twice:** both runs print `200`, `3`, `Douglas: int`, `Ibralina: int`, `ایلیا: int` and
  `{seed: lab12, results: 3, page: 1, version: 1.4}`: the same three people.
  **Without `seed`:** every run gives new people (`Estela, Aiden, Alfredo`, then `Zachary, Sacha, ستایش`),
  and `info.seed` becomes a random value (`40735b20265afaf3`, `97eb1027819cb687`).
  The seed makes the generator repeatable. Paging needs it: page 2 only continues page 1 if both use the same
  seed. Without a seed, "page 2" is just another random set. Tests need it too: a fixed seed gives the same
  data every time.
- **In `people.json`:**
  - nested two levels deep: `location.street` (`{"number": 3167, "name": "W 6th St"}`), also
    `location.coordinates` and `location.timezone`;
  - a number sent as a string: `location.coordinates.latitude` (`"87.3217"`) and `longitude`;
  - a unique id: `login.uuid` (`42f5dc11-3943-49d6-8f79-581949b5c22f`). `id.value` can't be used: it is
    a national id number, and the Iranian person has `"id": {"name": "", "value": null}`.
- **`results=20&nat=us,gb,nl`, `runtimeType` of `postcode`:** `int` for US (`34228`), `String` for GB
  (`"FX0 8YS"`) and NL (`"7265 FM"`). In a 200-person sample, CA and NO also send a `String` (NO keeps
  leading zeros), and every other nationality sends an `int`.
- **`gender=female` with a seed:** ignored. `seed=lab12&results=10&gender=female` returns the same
  people as without the filter, men included (`Douglas/male, Ibralina/female, ایلیا/male, Kenan/male, …`).
  Without a seed the filter works (all female). `nat` *is* respected with a seed (`seed=lab12&nat=gb` → all GB).
- **No `total` in `info`:** the app can't know how many pages exist. The generator never runs out, so there
  is no last page. The button can't say "40 of 120" and is never disabled. It says how many are shown
  (`Load more (40 shown)`) and stays below the list.

## Part 2 – Models and API

- **`coordinates.latitude as double`:** it throws at run time:
  `type 'String' is not a subtype of type 'double' in type cast`. The value is a `String`, and a cast
  doesn't convert anything. The right call is `double.parse(value as String)`. I use
  `double.parse(value.toString())`, which also accepts a number, in case one country sends one (like `postcode`).
- **Ignoring `login.password` and its hashes:** every key the model reads can break it (renamed, `null`, a
  different type), so reading less leaves less to break. Unused data also shouldn't sit in memory, in a
  database row or in a crash report, least of all passwords and hashes. With `inc` they aren't even downloaded.
- **T6:** `_get` turns `TimeoutException` (10 s), `http.ClientException` (no connection), a non-200 status,
  a body that isn't JSON (`FormatException`) and a body with an `error` key into an `ApiException`.
  `getPeople` also catches the `FormatException` from `DateTime.parse` / `double.parse`.

## Part 3 – Cubit

- **Retry keeps the seed, pull to refresh changes it:** Retry means "the same request failed, try again".
  The user expects the list they were looking at, and later pages still have to match the earlier ones. Pull to
  refresh means "show me something new". With the same seed randomuser.me would return exactly the same people,
  so the refresh would look broken. A new seed gives new people. The app saves that seed, so a restart shows
  the new list and not the old one.
- **Why Lab 11 needed a second request for details and this lab doesn't:** DummyJSON is a resource server.
  Every product is stored under a stable id with its own endpoint, `/products/{id}`, which returns the current,
  complete record. randomuser.me generates people on the fly. Nothing is stored, and there is no endpoint
  for one person (no way to ask for a `uuid`). The list response already contains every field, so the
  `Person` is simply passed to the details screen.
- **`loadMore` when the network fails:** the previous list comes back (as in the sample) and the button can be
  pressed again. A request counter in `PeopleCubit` drops responses that belong to an older `load()`, so a slow
  page 2 can't be appended to a list that was replaced in the meantime.

## Part 4 – shared_preferences

- **Belongs in shared_preferences or not:**
  - the theme: **yes**. One small `bool`, needed synchronously before the first frame.
  - a login token: **no**. Preferences are a plain, unencrypted file that backups can copy. Use
    `flutter_secure_storage` (Keychain / Keystore).
  - 500 favourite people: **no**. They are structured records that need sorting, searching and counting.
    Preferences have no queries, load every value into memory at start, and rewrite the whole file on each
    change. That's a job for SQLite.
  - the last seed: **yes**. One short string that brings the same list back after a restart.
- **A misspelled key in one getter only** (e.g. `'dark_mdoe'` in `darkMode`): the compiler says nothing, because
  a key is just a `String`. The setter writes `dark_mode`, the getter reads a key nobody writes, gets `null`
  and returns the default. Dark mode works while the app runs (the Cubit emits the new value), but after a
  restart it's back to light. The user sees the setting "forget" itself and gets no error.
- **The file in Device Explorer:** `/data/data/com.example.people_book/shared_prefs/FlutterSharedPreferences.xml`.
  It's an XML map, and the plugin prefixes each key with `flutter.`:
  `<boolean name="flutter.dark_mode" value="true" />`, `<int name="flutter.page_size" value="50" />`, the seed
  as a `<string>`, and the nationality list as one `<string>` holding a marker prefix plus the list.
  *TODO (emulator): open the file and paste the real lines here.*
- **Uninstall and reinstall:** the settings are gone. Uninstalling deletes the app's data directory, the
  `shared_prefs` folder and the database included. The app starts with the defaults (light theme, 20 per page,
  all nationalities) and creates a new seed. (Android Auto Backup can restore preferences on a reinstall, but only
  if a backup ran before. On an emulator it usually hasn't.)
- **T14:** the list reloads through a `BlocListener<SettingsCubit, Settings>` in `main.dart` whenever the page
  size or nationalities change (not for dark mode). Reset also reloads, because it forgets the seed.

## Part 5 – SQLite

- **T16, birthday column:** `TEXT`, as ISO 8601 in UTC (`'1974-12-25T11:12:23.781Z'`). It's readable in App
  Inspection, sorts correctly as text, works with SQLite's `date()` functions, and round-trips exactly with
  `toIso8601String()` / `DateTime.parse`. `latitude` and `longitude` are `REAL`. `id_value` is nullable `TEXT`.
- **`search` with the text interpolated, searching `O'Brien`:** the quote ends the SQL string, and the query
  fails before it runs:
  `SqliteException(1): while preparing statement, near "Brien": syntax error … SELECT * FROM favourites WHERE first_name LIKE '%O'Brien%' OR …`.
  Any user text becomes SQL code. `%' OR 1=1 --` would return every row, and worse statements are possible.
  With `whereArgs` the statement is prepared with `?` and the value is bound separately. SQLite treats it as
  data, never as SQL, so `O'Brien` simply matches (`[{uuid: 1, first_name: Sean, last_name: O'Brien}]`).
- **"no such column" after T16 on a phone that already had the database:** `onCreate` runs only when the file
  doesn't exist. The phone's file still has the version 1 table without the new columns, and the version number
  didn't change, so nothing touches it. Inserts fail with `table favourites has no column named birthday`,
  queries with `no such column: birthday`.
  Two fixes: (1) uninstall the app or clear its data, so `onCreate` runs again; (2) raise `version` and add the
  column in `onUpgrade` with `ALTER TABLE … ADD COLUMN`. Only (2) is acceptable for real users. (1) deletes
  every favourite, and you can't ask users to do it. T19 does it the right way.
- **Why the whole person and not only the uuid:** the API can't return one person by uuid. People are
  generated, there's no endpoint for one, and finding someone again would need the exact seed, page, page size
  and nationalities. A table of uuids would also be useless offline. The favourites screen has to draw name,
  city and picture without a network, so the row holds everything.
- **`SELECT nat, COUNT(*) FROM favourites GROUP BY nat` in App Inspection:**
  *TODO (emulator): run it in App Inspection → Database Inspector and paste the result here.*
- **T19:** `version` is 2. `onUpgrade` runs `ALTER TABLE favourites ADD COLUMN note TEXT` when `oldVersion < 2`, and
  `onCreate` already has the `note` column for new installs. `test/favourites_db_test.dart` builds a real version 1
  file, adds a row, opens it with `FavouritesDb.open()`: the row is still there and a note can be saved.
- **T18, airplane mode:** the favourites screen reads only SQLite. Names, search, notes and swipe to delete
  all work. The thumbnails can't load, and `errorBuilder` shows a person icon. The people list shows the
  "No internet connection" message with Retry.

## Tests (`flutter test`: 18 pass, no network, no phone)

| File | Tests |
|---|---|
| `models_test.dart` | fixture → 3 people, `String` postcode, `double` coordinates, `null` id; hand-written map with `postcode: 12345` and `id.value: null`; `toMap`/`fromMap` round trip |
| `api_test.dart` | 200 with `{"error": "down"}` → `ApiException`; query has seed/page/results/inc/nat; offline, HTML body and 500 → `ApiException` |
| `people_cubit_test.dart` | `load` → `[Loading, Loaded]`; server error → `[Loading, Error]`; `loadMore` asks for page 2 of the same seed and appends; `refresh` saves a new seed |
| `settings_store_test.dart` | empty store → defaults; a second store reads the saved values; the seed is created once and `reset` removes the four keys |
| `favourites_db_test.dart` | newest first + same person twice keeps `count()` at 2; `isFavourite` false after `remove`; `search` by first/last name incl. `O'Brien`; note set and cleared; version 1 file upgraded without losing rows |

## Checkpoint questions

1. **One person from the response to a favourites row and back after a restart without network:**
   - `data/people_api.dart`, `_get`: `http.Response` → `response.body` (`String`) → `jsonDecode` →
     `Map<String, dynamic>` (checked for an `error` key).
   - `models/people_page.dart`, `PeoplePage.fromJson`: `json['results']` (`List<dynamic>`) → each
     `Map<String, dynamic>` → `Person.fromJson` in `models/person.dart`, which flattens `name`, `location`,
     `coordinates`, `dob`, `picture` and `login` into one `Person` → `PeoplePage`.
   - `cubit/people_cubit.dart`, `load`: `PeoplePage` → `PeopleLoaded(List<Person>, seed, page)`, emitted;
     `screens/people_screen.dart` draws it as `PersonTile(Person)`.
   - Star: `widgets/favourite_button.dart` → `FavouritesCubit.toggle(Person)` (`cubit/favourites_cubit.dart`) →
     `FavouritesDb.add` (`data/favourites_db.dart`) → `Person.toMap()` → `Map<String, Object?>` + `saved_at` →
     `INSERT OR REPLACE` with `?` arguments → one row in table `favourites` in `people_book.db`.
   - Restart offline: `main.dart` awaits `FavouritesDb.open()` (version unchanged, so neither `onCreate` nor
     `onUpgrade` runs) → `FavouritesCubit.load` → `FavouritesDb.all()` → `List<Map<String, Object?>>` rows →
     `Person.fromMap` → `List<Person>` → `FavouritesLoaded(people, uuids, notes, count)` →
     `screens/favourites_screen.dart` → `PersonTile(Person)`. No request is made. Only the picture needs the
     network, and it falls back to an icon.
2. **Three places for data:**
   - **network (randomuser.me): fresh people.** They're generated on request and change with every seed. Saving
     every page on the phone would fill it with data nobody asked to keep, and preferences/SQLite can't create
     new people.
   - **shared_preferences: theme, page size, nationalities, seed.** A few small values needed synchronously before
     the first frame. They can't live on the server (read-only, and they're per device), and a SQLite table for
     four values would need an async open and a schema for no gain.
   - **SQLite: favourites (and their notes).** Structured records the user sorts, searches and counts, and which
     must survive offline. Preferences have no queries and load everything into memory. The API can't store
     anything and can't return a person by id.
3. **`seed` and `page`:** the seed picks one fixed, endless sequence of generated people, and `page` (with
   `results`) picks which slice of it. Together they make paging work: page 2 continues page 1, and the same
   request always gives the same people. The app saves the seed so the list survives a restart, so Retry and
   Load more stay on the same list, and so the list only changes when the user asks for it (pull to refresh).
   The page size must not change between pages either, or the slices wouldn't line up. That's why a new
   page size reloads from page 1.
4. **`onCreate` / `onUpgrade`:** `onCreate` runs when the database file doesn't exist yet (first install, or after
   an uninstall or clearing data), once, with the current version. `onUpgrade` runs when the file exists and its
   stored version is lower than the `version` passed to `openDatabase` (an app update), with `oldVersion` and
   `newVersion`. Then the new version is stored. When the versions match, neither runs. If the "fix" for a
   schema change is to reinstall, the user loses everything stored on the phone: every favourite and note, and
   the settings too.
5. **Every value through `?`:** a bound value is never parsed as SQL. Interpolation breaks on the first quote
   (`O'Brien` → `near "Brien": syntax error`, the search crashes) and allows SQL injection (`%' OR 1=1 --` returns
   every row). **Preference keys as constants:** a key is only a string, so a typo isn't a compile error. A
   misspelled read always returns the default, and a misspelled write goes to a key nobody reads. With one
   `static const` per key, reads and writes share the same string, and a misspelled constant name fails
   to compile. The bug it prevents: a setting that seems to save but is back to its default after a restart.
