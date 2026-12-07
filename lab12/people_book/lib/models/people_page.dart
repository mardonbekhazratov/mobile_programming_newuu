import 'person.dart';

/// One response of randomuser.me: the people in `results` plus the seed and
/// page from `info`. There is no total, so nobody knows how many pages exist.
class PeoplePage {
  const PeoplePage({
    required this.people,
    required this.seed,
    required this.page,
  });

  final List<Person> people;
  final String seed;
  final int page;

  factory PeoplePage.fromJson(Map<String, dynamic> json) {
    final info = json['info'] as Map<String, dynamic>;
    return PeoplePage(
      people: [
        for (final p in json['results'] as List)
          Person.fromJson(p as Map<String, dynamic>),
      ],
      seed: info['seed'] as String,
      page: info['page'] as int,
    );
  }
}
