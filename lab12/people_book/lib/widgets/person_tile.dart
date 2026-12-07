import 'package:material_ui/material_ui.dart';

import '../models/person.dart';
import '../screens/details_screen.dart';
import 'avatar.dart';
import 'favourite_button.dart';

class PersonTile extends StatelessWidget {
  const PersonTile(this.person, {super.key});
  final Person person;

  @override
  Widget build(BuildContext context) {
    final place = '${person.city}, ${person.country} · ${person.nat}';
    final note = person.note;
    return ListTile(
      leading: Avatar(person.thumbnail),
      title: Text(person.fullName),
      subtitle: Text(note == null ? place : '$place\n$note'),
      isThreeLine: note != null,
      trailing: FavouriteButton(person),
      onTap: () => Navigator.of(context).push(DetailsScreen.route(person)),
    );
  }
}
