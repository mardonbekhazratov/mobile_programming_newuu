import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:people_book/data/people_api.dart';

import 'helpers.dart';

void main() {
  test('status 200 with an error key throws ApiException', () async {
    final api = fakeApi('{"error": "down"}');

    await expectLater(
      api.getPeople(seed: 'lab12'),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', 'down')),
    );
  });

  test('getPeople sends seed, page, results, inc and nat', () async {
    late Uri url;
    final api = fakeApi(fixture(), onRequest: (u) => url = u);

    final page = await api.getPeople(
      seed: 'lab12',
      page: 2,
      results: 50,
      nats: ['GB', 'NL'],
    );

    expect(page.people, hasLength(3));
    expect(url.host, 'randomuser.me');
    expect(url.path, '/api/1.4/');
    expect(url.queryParameters, {
      'seed': 'lab12',
      'page': '2',
      'results': '50',
      'inc': 'name,location,email,login,dob,phone,id,picture,nat',
      'nat': 'GB,NL',
    });
  });

  test(
    'no connection and a body that is not JSON end as ApiException',
    () async {
      final offline = PeopleApi(
        client: MockClient(
          (_) => throw http.ClientException('Failed host lookup'),
        ),
      );
      await expectLater(
        offline.getPeople(seed: 'lab12'),
        throwsA(isA<ApiException>()),
      );

      await expectLater(
        fakeApi('<html>502 Bad Gateway</html>').getPeople(seed: 'lab12'),
        throwsA(isA<ApiException>()),
      );
      await expectLater(
        fakeApi('Internal error', status: 500).getPeople(seed: 'lab12'),
        throwsA(isA<ApiException>()),
      );
    },
  );
}
