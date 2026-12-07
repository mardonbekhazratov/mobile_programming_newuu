import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('an empty store gives the defaults', () async {
    final store = SettingsStore(await SharedPreferences.getInstance());

    expect(store.darkMode, isFalse);
    expect(store.pageSize, 20);
    expect(store.nationalities, isEmpty);
  });

  test('a second store reads back what the first one saved', () async {
    final first = SettingsStore(await SharedPreferences.getInstance());
    await first.setPageSize(50);
    await first.setNationalities(['GB', 'NL', 'US']);
    await first.setDarkMode(true);

    final second = SettingsStore(await SharedPreferences.getInstance());

    expect(second.pageSize, 50);
    expect(second.nationalities, ['GB', 'NL', 'US']);
    expect(second.darkMode, isTrue);
  });

  test('the seed is created once, and reset removes the four keys', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = SettingsStore(prefs);

    final seed = store.seed;
    expect(prefs.getString('seed'), seed);
    expect(store.seed, seed);

    await store.setPageSize(10);
    await store.reset();

    expect(prefs.getKeys(), isEmpty);
    expect(store.pageSize, 20);
  });
}
