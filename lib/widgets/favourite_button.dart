import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

class FavouriteButton extends StatelessWidget {
  const FavouriteButton({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final isFavourite = context.select<FavouritesCubit, bool>(
      (cubit) => switch (cubit.state) {
        FavouritesLoaded s => s.uuids.contains(person.uuid),
        _ => false,
      },
    );
    return IconButton(
      tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
      icon: Icon(isFavourite ? Icons.star : Icons.star_border),
      color: isFavourite ? Colors.amber : null,
      onPressed: () => context.read<FavouritesCubit>().toggle(person),
    );
  }
}
