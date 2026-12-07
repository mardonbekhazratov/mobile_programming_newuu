import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/favourites_cubit.dart';
import '../models/person.dart';

/// A star that is filled when [person] is a favourite. Rebuilds only when
/// that one answer changes.
class FavouriteButton extends StatelessWidget {
  const FavouriteButton(this.person, {super.key});
  final Person person;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FavouritesCubit, FavouritesState, bool>(
      selector: (state) =>
          state is FavouritesLoaded && state.isFavourite(person.uuid),
      builder: (context, isFavourite) => IconButton(
        icon: Icon(isFavourite ? Icons.star : Icons.star_border),
        color: isFavourite ? Colors.amber.shade700 : null,
        tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
        onPressed: () => context.read<FavouritesCubit>().toggle(person),
      ),
    );
  }
}
