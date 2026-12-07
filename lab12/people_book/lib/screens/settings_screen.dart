import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Route<void> route() =>
      MaterialPageRoute(builder: (_) => const SettingsScreen());

  /// The nationalities API version 1.4 knows.
  static const _codes = [
    'AU', 'BR', 'CA', 'CH', 'DE', 'DK', 'ES', 'FI', 'FR', 'GB', 'IE', //
    'IN', 'IR', 'MX', 'NL', 'NO', 'NZ', 'RS', 'TR', 'UA', 'US',
  ];

  static const _pageSizes = [10, 20, 50];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) => ListView(
          children: [
            SwitchListTile(
              title: const Text('Dark mode'),
              value: settings.darkMode,
              onChanged: cubit.setDarkMode,
            ),
            const Divider(),
            ListTile(
              title: const Text('People per page'),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SegmentedButton<int>(
                  segments: [
                    for (final n in _pageSizes)
                      ButtonSegment(value: n, label: Text('$n')),
                  ],
                  selected: {settings.pageSize},
                  onSelectionChanged: (s) => cubit.setPageSize(s.single),
                ),
              ),
            ),
            const Divider(),
            ListTile(
              title: const Text('Nationalities'),
              subtitle: Text(
                settings.nationalities.isEmpty
                    ? 'All. Pick some to see only those.'
                    : settings.nationalities.join(', '),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final code in _codes)
                    FilterChip(
                      label: Text(code),
                      selected: settings.nationalities.contains(code),
                      onSelected: (_) => cubit.toggleNationality(code),
                    ),
                ],
              ),
            ),
            const Divider(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset settings'),
                onPressed: () async {
                  final people = context.read<PeopleCubit>();
                  await cubit.reset();
                  // Reset also forgets the seed, so reload even when page size
                  // and nationalities were already the defaults. If the
                  // listener in main.dart reloads too, the older request is
                  // dropped by PeopleCubit.
                  await people.load();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
