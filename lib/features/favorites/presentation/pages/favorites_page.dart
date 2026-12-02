import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/pokedex_scaffold.dart';
import '../../../pokemon/presentation/providers/pokemon_providers.dart';
import '../../../pokemon/presentation/widgets/pokemon_card.dart';
import '../../di/favorites_dependencies.dart';

class FavoritesPage extends ConsumerWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(favoriteIdsProvider);
    final catalog = ref.watch(pokemonCatalogProvider);
    const loading = Center(child: CircularProgressIndicator());
    const error = Center(child: Text('No se pudieron cargar los favoritos.'));

    return PokedexScaffold(
      title: 'Favoritos',
      body: ids.when(
        loading: () => loading,
        error: (_, _) => error,
        data: (ids) => catalog.when(
          loading: () => loading,
          error: (_, _) => error,
          data: (catalog) {
            final favorites = catalog
                .where((pokemon) => ids.contains(pokemon.id))
                .toList();
            if (favorites.isEmpty) {
              return Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Marca un Pokémon con el corazón para guardarlo aquí.',
                        textAlign: TextAlign.center,
                      ),
                      TextButton(
                        onPressed: () => context.goNamed('catalog'),
                        child: const Text('Volver al catálogo'),
                      ),
                    ],
                  ),
                ),
              );
            }
            return LayoutBuilder(
              builder: (context, constraints) => GridView.builder(
                padding: const EdgeInsets.all(14),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount:
                      (constraints.maxWidth /
                              MediaQuery.textScalerOf(context).scale(160))
                          .floor()
                          .clamp(1, 6),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.74,
                ),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final pokemon = favorites[index];
                  return PokemonCard(
                    key: ValueKey(pokemon.id),
                    pokemon: pokemon,
                    onTap: () => context.pushNamed(
                      'pokemon-detail',
                      pathParameters: {'id': pokemon.id.toString()},
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
