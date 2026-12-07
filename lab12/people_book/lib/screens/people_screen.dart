import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/people_cubit.dart';
import '../widgets/message_view.dart';
import '../widgets/person_tile.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PeopleCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('People'),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(context).push(FavouritesScreen.route()),
            child: const Text('Favourites'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(SettingsScreen.route()),
            child: const Text('Settings'),
          ),
        ],
      ),
      body: BlocBuilder<PeopleCubit, PeopleState>(
        builder: (context, state) => switch (state) {
          PeopleLoading() => const Center(child: CircularProgressIndicator()),
          PeopleError(:final message) => MessageView(
            icon: Icons.cloud_off,
            text: message,
            onRetry: cubit.load,
          ),
          PeopleLoaded(:final people, :final loadingMore) => RefreshIndicator(
            onRefresh: cubit.refresh,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: people.length + 1,
              itemBuilder: (_, i) => i < people.length
                  ? PersonTile(people[i])
                  : Padding(
                      padding: const EdgeInsets.all(12),
                      child: Center(
                        child: loadingMore
                            ? const CircularProgressIndicator()
                            : TextButton(
                                onPressed: cubit.loadMore,
                                child: Text(
                                  'Load more (${people.length} shown)',
                                ),
                              ),
                      ),
                    ),
            ),
          ),
        },
      ),
    );
  }
}
