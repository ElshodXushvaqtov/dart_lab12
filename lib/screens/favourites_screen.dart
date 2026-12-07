import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.select<FavouritesCubit, int>(
      (c) => switch (c.state) {
        FavouritesLoaded s => s.count,
        _ => 0,
      },
    );
    return Scaffold(
      appBar: AppBar(title: Text('Favourites ($count)')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search by first or last name',
                border: OutlineInputBorder(),
              ),
              onChanged: context.read<FavouritesCubit>().search,
            ),
          ),
          const Text(
            'Swipe left to delete · long-press to write a note',
            style: TextStyle(fontSize: 12),
          ),
          Expanded(
            child: BlocBuilder<FavouritesCubit, FavouritesState>(
              builder: (context, state) => switch (state) {
                FavouritesLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                FavouritesError(:final message) => Center(
                  child: Text(message, textAlign: TextAlign.center),
                ),
                FavouritesLoaded(:final people, :final query) =>
                  people.isEmpty
                      ? Center(
                          child: Text(
                            query.isEmpty
                                ? 'No favourites yet. Tap a star to add one.'
                                : 'No favourites match "$query".',
                          ),
                        )
                      : ListView.builder(
                          itemCount: people.length,
                          itemBuilder: (context, i) =>
                              _FavouriteRow(person: people[i]),
                        ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FavouriteRow extends StatelessWidget {
  const _FavouriteRow({required this.person});

  final Person person;

  Future<void> _editNote(BuildContext context) async {
    final cubit = context.read<FavouritesCubit>();
    final controller = TextEditingController(text: person.note ?? '');
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Note for ${person.firstName}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 120,
          decoration: const InputDecoration(hintText: 'A short note'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (note != null) await cubit.updateNote(person.uuid, note);
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(person.uuid),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        context.read<FavouritesCubit>().remove(person.uuid);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${person.fullName} removed')));
      },
      child: PersonTile(
        person: person,
        showNote: true,
        onLongPress: () => _editNote(context),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DetailsScreen(person: person),
          ),
        ),
      ),
    );
  }
}
