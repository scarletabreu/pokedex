import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/coming_soon_view.dart';
import '../../../../core/widgets/pokedex_scaffold.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PokedexScaffold(
      title: 'Favoritos',
      body: ComingSoonView(
        title: 'Mis Pokémon favoritos',
        message: 'Aquí aparecerán los Pokémon que marques como favoritos.',
      ),
    );
  }
}
