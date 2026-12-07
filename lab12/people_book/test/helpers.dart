import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';
import 'package:people_book/models/person.dart';

/// The saved response of `/api/1.4/?results=3&seed=lab12`.
String fixture() => File('test/fixtures/people.json').readAsStringSync();

/// A [PeopleApi] whose client answers every request with [body], and
/// reports each requested address to [onRequest]. No network involved.
PeopleApi fakeApi(
  String body, {
  int status = 200,
  void Function(Uri url)? onRequest,
}) => PeopleApi(
  client: MockClient((request) async {
    onRequest?.call(request.url);
    // utf-8, because the fixture has Persian names.
    return http.Response(
      body,
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  }),
);

/// A small person for database tests.
Person samplePerson(
  String uuid, {
  String first = 'Amelia',
  String last = 'Clarke',
  String nat = 'GB',
}) => Person(
  uuid: uuid,
  firstName: first,
  lastName: last,
  email: '$first.$last@example.com'.toLowerCase(),
  phone: '017684 12345',
  city: 'Leeds',
  country: 'United Kingdom',
  postcode: 'LS1 4AP',
  nat: nat,
  age: 34,
  thumbnail: 'https://randomuser.me/api/portraits/thumb/women/1.jpg',
  picture: 'https://randomuser.me/api/portraits/women/1.jpg',
  birthday: DateTime.utc(1991, 5, 17, 8, 30),
  latitude: -69.8246,
  longitude: 134.8719,
  idValue: 'NINO 12 34 56 A',
);
