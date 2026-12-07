import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/favourites_cubit.dart';
import '../widgets/message_view.dart';
import '../widgets/person_tile.dart';

/// Reads only the database, so it works in airplane mode.
class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const FavouritesScreen());

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  late final FavouritesCubit _cubit = context.read<FavouritesCubit>();
  late final _search = TextEditingController(
    text: switch (_cubit.state) {
      FavouritesLoaded(:final query) => query,
      FavouritesLoading() => '',
    },
  );

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    _cubit.search('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocSelector<FavouritesCubit, FavouritesState, int?>(
          selector: (s) => s is FavouritesLoaded ? s.count : null,
          builder: (_, count) =>
              Text(count == null ? 'Favourites' : 'Favourites ($count)'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: ListenableBuilder(
              listenable: _search,
              builder: (_, _) => TextField(
                controller: _search,
                onChanged: _cubit.search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search by first or last name',
                  prefixIcon: const Icon(Icons.search),
                  border: const OutlineInputBorder(),
                  suffixIcon: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: 'Clear',
                          onPressed: _clear,
                        ),
                ),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) => switch (state) {
                FavouritesLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                FavouritesLoaded(:final people, :final query)
                    when people.isEmpty =>
                  MessageView(
                    icon: Icons.star_border,
                    text: query.isEmpty
                        ? 'No favourites yet.\nTap the star next to a person to keep them here.'
                        : 'No favourite matches "$query".',
                  ),
                FavouritesLoaded(:final people) => ListView.builder(
                  itemCount: people.length,
                  itemBuilder: (context, i) {
                    final person = people[i];
                    return Dismissible(
                      key: ValueKey(person.uuid),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Theme.of(context).colorScheme.error,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Icon(
                          Icons.delete_outline,
                          color: Theme.of(context).colorScheme.onError,
                        ),
                      ),
                      onDismissed: (_) {
                        _cubit.remove(person.uuid);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text('${person.fullName} removed'),
                            ),
                          );
                      },
                      child: PersonTile(person),
                    );
                  },
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}
