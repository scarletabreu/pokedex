import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/pokemon.dart';
import '../../domain/entities/pokemon_type.dart';
import '../../../favorites/presentation/providers/favorites_providers.dart';
import 'pokemon_filters_notifier.dart';
import '../../di/pokemon_dependencies.dart';

/// Catálogo observado desde la base de datos local.
final pokemonCatalogProvider = StreamProvider.autoDispose<List<Pokemon>>((ref) {
  final watchCatalog = ref.watch(watchPokemonCatalogUseCaseProvider);

  return watchCatalog();
});

/// Catálogo filtrado utilizando los datos locales.
final filteredPokemonCatalogProvider = Provider<AsyncValue<List<Pokemon>>>((
  ref,
) {
  final catalog = ref.watch(pokemonCatalogProvider);
  final filters = ref.watch(pokemonFiltersProvider);

  final favorites = filters.favoritesOnly
      ? ref.watch(favoriteIdsProvider)
      : null;
  if (favorites != null && !favorites.hasValue) {
    return favorites.when(
      data: (_) => const AsyncLoading(),
      error: (error, stack) => AsyncError(error, stack),
      loading: () => const AsyncLoading(),
    );
  }

  final tokens = normalizePokemonSearch(filters.searchQuery)
      .split(' ')
      .where((word) => word.isNotEmpty)
      .toList();
  return catalog.whenData((pokemons) {
    return pokemons
        .where((pokemon) {
          if (filters.favoritesOnly &&
              !favorites!.requireValue.contains(pokemon.id)) {
            return false;
          }
          if (filters.formFilter == PokemonFormFilter.base &&
              !pokemon.isDefault) {
            return false;
          }
          if (filters.formFilter == PokemonFormFilter.variants &&
              pokemon.isDefault) {
            return false;
          }
          if (filters.generationId != null &&
              pokemon.speciesInfo?.generationId != filters.generationId) {
            return false;
          }
          final types = pokemon.types.map((type) => type.name).toSet();
          if (!types.containsAll(filters.selectedTypes)) return false;
          if (tokens.isEmpty) return true;

          final search = normalizePokemonSearch(
            [
              pokemon.name,
              for (final type in types) ...[
                type,
                pokemonTypeNamesEs[type] ?? '',
              ],
            ].join(' '),
          );
          return tokens.every((token) {
            final number = int.tryParse(token);
            return number == null
                ? search.contains(token)
                : number == pokemon.id ||
                      normalizePokemonSearch(pokemon.name)
                          .split(' ')
                          .contains(token);
          });
        })
        .toList(growable: false);
  });
});

String normalizePokemonSearch(String query) {
  const accents = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
    '♀': ' f ',
    '♂': ' m ',
  };
  var normalized = query.toLowerCase();
  for (final entry in accents.entries) {
    normalized = normalized.replaceAll(entry.key, entry.value);
  }
  return normalized.replaceAll(RegExp(r'[^a-z0-9]+'), ' ').trim();
}

/// Catálogo local ordenado según los filtros activos.

int? _statValue(Pokemon pokemon, PokemonStatSort sort) {
  final stats = {
    for (final stat in pokemon.stats)
      stat.name: stat.baseValue,
  };

  if (sort == PokemonStatSort.total) {
    const requiredStats = [
      'hp',
      'attack',
      'defense',
      'special-attack',
      'special-defense',
      'speed',
    ];

    if (!requiredStats.every(stats.containsKey)) return null;

    return requiredStats.fold<int>(
      0,
          (total, name) => total + stats[name]!,
    );
  }

  const statNames = {
    PokemonStatSort.hp: 'hp',
    PokemonStatSort.attack: 'attack',
    PokemonStatSort.defense: 'defense',
    PokemonStatSort.specialAttack: 'special-attack',
    PokemonStatSort.specialDefense: 'special-defense',
    PokemonStatSort.speed: 'speed',
  };

  final name = statNames[sort];

  return name == null ? null : stats[name];
}

final sortedPokemonCatalogProvider =
Provider<AsyncValue<List<Pokemon>>>((ref) {
  final filtered = ref.watch(filteredPokemonCatalogProvider);
  final filters = ref.watch(pokemonFiltersProvider);

  return filtered.whenData((pokemons) {
    final sorted = [...pokemons];

    switch (filters.sortOrder) {
      case PokemonSortOrder.numberAscending:
        sorted.sort((a, b) => a.id.compareTo(b.id));

      case PokemonSortOrder.numberDescending:
        sorted.sort((a, b) => b.id.compareTo(a.id));

      case PokemonSortOrder.nameAscending:
        sorted.sort((a, b) => a.name.compareTo(b.name));

      case PokemonSortOrder.nameDescending:
        sorted.sort((a, b) => b.name.compareTo(a.name));

      case PokemonSortOrder.stat:
        sorted.sort((a, b) {
          final aValue = _statValue(a, filters.statSort);
          final bValue = _statValue(b, filters.statSort);

          // Los datos desconocidos siempre quedan al final.
          if (aValue == null && bValue == null) {
            return a.id.compareTo(b.id);
          }
          if (aValue == null) return 1;
          if (bValue == null) return -1;

          final comparison = aValue.compareTo(bValue);

          if (comparison == 0) {
            return a.id.compareTo(b.id);
          }

          return filters.statDescending
              ? -comparison
              : comparison;
        });
    }

    return List.unmodifiable(sorted);
  });
});


/// Detalle de un Pokémon observado desde la base de datos local.
final pokemonDetailProvider = StreamProvider.autoDispose.family<Pokemon?, int>((
  ref,
  id,
) {
  final watchDetail = ref.watch(watchPokemonDetailUseCaseProvider);

  return watchDetail(id);
});
