import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/avatar.dart';
import '../widgets/favourite_button.dart';
import '../widgets/note_dialog.dart';

/// Everything comes from the [Person] that the list already has, so this
/// screen sends no request and needs no Cubit of its own.
class DetailsScreen extends StatelessWidget {
  const DetailsScreen(this.person, {super.key});
  final Person person;

  static Route<void> route(Person person) =>
      MaterialPageRoute(builder: (_) => DetailsScreen(person));

  @override
  Widget build(BuildContext context) {
    final p = person;
    final text = Theme.of(context).textTheme;
    final birthday = MaterialLocalizations.of(context)
        .formatFullDate(p.birthday);
    return Scaffold(
      appBar: AppBar(title: Text(p.fullName), actions: [FavouriteButton(p)]),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        children: [
          Center(child: Avatar(p.picture, size: 160)),
          const SizedBox(height: 16),
          Text(
            p.fullName,
            style: text.headlineSmall,
            textAlign: TextAlign.center,
          ),
          Text(
            '${p.nat} · ${p.age} years old',
            style: text.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          _NoteTile(p),
          _Row(Icons.email_outlined, 'Email', p.email),
          _Row(Icons.phone_outlined, 'Phone', p.phone),
          _Row(
            Icons.home_outlined,
            'Address',
            '${p.city}, ${p.postcode}\n${p.country}',
          ),
          _Row(Icons.cake_outlined, 'Birthday', '$birthday · age ${p.age}'),
          _Row(
            Icons.place_outlined,
            'Coordinates',
            '${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)}',
          ),
          if (p.idValue case final String id)
            _Row(Icons.badge_outlined, 'ID', id),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) =>
      ListTile(leading: Icon(icon), title: Text(value), subtitle: Text(label));
}

/// Shown only for favourites: the note saved in the database.
class _NoteTile extends StatelessWidget {
  const _NoteTile(this.person);
  final Person person;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FavouritesCubit, FavouritesState>(
      builder: (context, state) {
        if (state is! FavouritesLoaded || !state.isFavourite(person.uuid)) {
          return const SizedBox.shrink();
        }
        final note = state.notes[person.uuid];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.sticky_note_2_outlined),
            title: Text(note ?? 'No note yet'),
            subtitle: const Text('Note'),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () async {
              final cubit = context.read<FavouritesCubit>();
              final text = await showNoteDialog(context, initial: note);
              if (text != null) await cubit.updateNote(person.uuid, text);
            },
          ),
        );
      },
    );
  }
}
