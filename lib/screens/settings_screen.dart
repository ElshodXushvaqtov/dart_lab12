import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/people_cubit.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _pageSizes = [10, 20, 50];
  static const _nationalities = [
    'AU',
    'BR',
    'CA',
    'CH',
    'DE',
    'DK',
    'ES',
    'FI',
    'FR',
    'GB',
    'NL',
    'NO',
    'TR',
    'US',
  ];

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) => ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            SwitchListTile(
              title: const Text('Dark mode'),
              secondary: const Icon(Icons.dark_mode),
              value: settings.darkMode,
              onChanged: cubit.setDarkMode,
            ),
            const Divider(),
            const ListTile(
              leading: Icon(Icons.format_list_numbered),
              title: Text('People per page'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<int>(
                segments: [
                  for (final n in _pageSizes)
                    ButtonSegment(value: n, label: Text('$n')),
                ],
                selected: {settings.pageSize},
                onSelectionChanged: (s) => cubit.setPageSize(s.first),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.public),
              title: const Text('Nationalities'),
              subtitle: Text(
                settings.nationalities.isEmpty
                    ? 'None selected = all nationalities'
                    : settings.nationalities.join(', '),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final code in _nationalities)
                    FilterChip(
                      label: Text(code),
                      selected: settings.nationalities.contains(code),
                      onSelected: (_) => cubit.toggleNationality(code),
                    ),
                ],
              ),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.all(16),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset settings'),
                onPressed: () async {
                  final people = context.read<PeopleCubit>();
                  await cubit.reset();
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
