import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:people_book/models/people_page.dart';
import 'package:people_book/models/person.dart';

import 'helpers.dart';

void main() {
  test('the fixture gives three people with a String postcode and double '
      'coordinates', () {
    final page = PeoplePage.fromJson(
      jsonDecode(fixture()) as Map<String, dynamic>,
    );

    expect(page.people, hasLength(3));
    expect(page.seed, 'lab12');
    expect(page.page, 1);

    final douglas = page.people.first;
    expect(douglas.uuid, '42f5dc11-3943-49d6-8f79-581949b5c22f');
    expect(douglas.fullName, 'Douglas Cruz');
    expect(douglas.postcode, '20672'); // sent as the number 20672
    expect(douglas.latitude, 87.3217); // sent as the string "87.3217"
    expect(douglas.longitude, -113.9607);
    expect(douglas.birthday, DateTime.utc(1974, 12, 25, 11, 12, 23, 781));
    expect(douglas.idValue, '240-62-2170');
    for (final p in page.people) {
      expect(p.postcode, isA<String>());
      expect(p.latitude, isA<double>());
    }
    // The Iranian person in the fixture sends "id": {"name": "", "value": null}.
    expect(page.people.last.idValue, isNull);
  });

  test('a number postcode and a null id.value do not crash', () {
    final person = Person.fromJson({
      'name': {'title': 'Mr', 'first': 'Lucas', 'last': 'Bernard'},
      'location': {
        'city': 'Lyon',
        'country': 'France',
        'postcode': 12345,
        'coordinates': {'latitude': '-69.8246', 'longitude': '45.5'},
      },
      'email': 'lucas.bernard@example.com',
      'login': {'uuid': 'abc-123'},
      'dob': {'date': '1990-03-04T05:06:07.000Z', 'age': 36},
      'phone': '04-12-34-56-78',
      'id': {'name': '', 'value': null},
      'picture': {
        'large': 'large.jpg',
        'medium': 'med.jpg',
        'thumbnail': 't.jpg',
      },
      'nat': 'FR',
    });

    expect(person.postcode, '12345');
    expect(person.idValue, isNull);
    expect(person.latitude, -69.8246);
    expect(person.picture, 'large.jpg');
  });

  test('toMap and fromMap give the same person back', () {
    final person = samplePerson('uuid-1');

    final row = person.toMap();
    final back = Person.fromMap(row);

    expect(row['birthday'], '1991-05-17T08:30:00.000Z');
    expect(back.toMap(), row);
  });
}
