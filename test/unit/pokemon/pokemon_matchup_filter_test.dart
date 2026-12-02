import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/core/database/app_database.dart' show AppDatabase;
import 'package:pokedex/core/di/database_providers.dart';
import 'package:pokedex/features/favorites/di/favorites_dependencies.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_matchup.dart';
import 'package:pokedex/features/pokemon/domain/entities/pokemon_type.dart';
import 'package:pokedex/features/pokemon/presentation/providers/pokemon_filters_notifier.dart';
import 'package:pokedex/features/pokemon/presentation/providers/pokemon_providers.dart';

void main() {
  test('combina tipos defensivos para debilidad, resistencia e inmunidad', () {
    final chart = defendingTypeMatchups(['fire', 'flying']);
    expect(chart['rock'], 4);
    expect(chart['water'], 2);
    expect(chart['grass'], 0.25);
    expect(chart['fighting'], 0.5);
    expect(chart['ground'], 0);
  });

  test(
    'combina búsqueda, variantes, varios tipos y favoritos locales',
    () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          pokemonCatalogProvider.overrideWith(
            (ref) => Stream.value(const [
              Pokemon(
                id: 6,
                name: 'charizard',
                types: [
                  PokemonType(name: 'fire'),
                  PokemonType(name: 'flying'),
                ],
              ),
              Pokemon(
                id: 10034,
                name: 'charizard-mega-x',
                isDefault: false,
                types: [
                  PokemonType(name: 'fire'),
                  PokemonType(name: 'dragon'),
                ],
              ),
            ]),
          ),
          favoriteIdsProvider.overrideWith((ref) => Stream.value({10034})),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        filteredPokemonCatalogProvider,
        (_, _) {},
      );
      addTearDown(subscription.close);
      final notifier = container.read(pokemonFiltersProvider.notifier);
      notifier.setSearchQuery('#010034 dragón');
      notifier.toggleType('fire');
      notifier.toggleType('dragon');
      notifier.setFavoritesOnly(true);
      notifier.setFormFilter(PokemonFormFilter.variants);

      await container.read(favoriteIdsProvider.future);
      await container.read(pokemonCatalogProvider.future);
      expect(
        container
            .read(filteredPokemonCatalogProvider)
            .requireValue
            .map((pokemon) => pokemon.id),
        [10034],
      );

      notifier.resetFilters();
      expect(
        container.read(pokemonFiltersProvider).searchQuery,
        '#010034 dragón',
      );
      expect(container.read(pokemonFiltersProvider).activeFilterCount, 0);
    },
  );
}
