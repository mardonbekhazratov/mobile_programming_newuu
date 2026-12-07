import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/people_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class PeopleApi {
  PeopleApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const _host = 'randomuser.me';
  static const _fields = 'name,location,email,login,dob,phone,id,picture,nat';

  static const _unreadable = 'The server sent data the app could not read.';

  Future<PeoplePage> getPeople({
    required String seed,
    int page = 1,
    int results = 20,
    List<String> nats = const [],
  }) async {
    final uri = Uri.https(_host, '/api/1.4/', {
      'seed': seed,
      'page': '$page',
      'results': '$results',
      'inc': _fields,
      if (nats.isNotEmpty) 'nat': nats.join(','),
    });
    final json = await _get(uri);
    try {
      return PeoplePage.fromJson(json);
    } on FormatException {
      // DateTime.parse or double.parse got something that is not a date or
      // a number.
      throw const ApiException(_unreadable);
    }
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiException(
        'The server is taking too long to answer. Please try again.',
      );
    } on http.ClientException {
      throw const ApiException(
        'No internet connection. Check your network and try again.',
      );
    }
    if (response.statusCode != 200) {
      throw ApiException('Server answered ${response.statusCode}');
    }
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } on FormatException {
      throw const ApiException(_unreadable);
    }
    if (json['error'] case final String message) {
      throw ApiException(message);
    }
    return json;
  }
}
