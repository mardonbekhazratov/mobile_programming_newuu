import 'dart:convert';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/cubit/people_cubit.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/data/settings_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  late SettingsStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'seed': 'lab12'});
    store = SettingsStore(await SharedPreferences.getInstance());
  });

  blocTest<PeopleCubit, PeopleState>(
    'load emits loading, then loaded',
    build: () => PeopleCubit(fakeApi(fixture()), store),
    act: (cubit) => cubit.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleLoaded>()],
  );

  blocTest<PeopleCubit, PeopleState>(
    'load emits loading, then error when the server fails',
    build: () => PeopleCubit(fakeApi('Internal error', status: 500), store),
    act: (cubit) => cubit.load(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleError>()],
  );

  final requests = <Uri>[];
  blocTest<PeopleCubit, PeopleState>(
    'loadMore asks for the next page of the same seed and appends it',
    setUp: requests.clear,
    build: () => PeopleCubit(
      PeopleApi(
        client: MockClient((request) async {
          requests.add(request.url);
          // The fixture is page 1; answer with the page that was asked for.
          final json = jsonDecode(fixture()) as Map<String, dynamic>;
          (json['info'] as Map<String, dynamic>)['page'] = int.parse(
            request.url.queryParameters['page']!,
          );
          return http.Response(
            jsonEncode(json),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      ),
      store,
    ),
    seed: () => const PeopleLoaded([], seed: 'lab12', page: 1),
    act: (cubit) => cubit.loadMore(),
    expect: () => [
      isA<PeopleLoaded>().having((s) => s.loadingMore, 'loadingMore', true),
      isA<PeopleLoaded>()
          .having((s) => s.people.length, 'people', 3)
          .having((s) => s.page, 'page', 2)
          .having((s) => s.loadingMore, 'loadingMore', false),
    ],
    verify: (_) {
      expect(requests.single.queryParameters['seed'], 'lab12');
      expect(requests.single.queryParameters['page'], '2');
    },
  );

  blocTest<PeopleCubit, PeopleState>(
    'refresh saves a new seed and loads with it',
    setUp: requests.clear,
    build: () =>
        PeopleCubit(fakeApi(fixture(), onRequest: requests.add), store),
    act: (cubit) => cubit.refresh(),
    expect: () => [isA<PeopleLoading>(), isA<PeopleLoaded>()],
    verify: (_) {
      expect(store.seed, isNot('lab12'));
      expect(requests.single.queryParameters['seed'], store.seed);
    },
  );
}
