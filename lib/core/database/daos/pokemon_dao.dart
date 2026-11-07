import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/pokemons.dart';
import '../tables/pokemon_types.dart';
import '../tables/types.dart';
import '../tables/pokemon_images.dart'; // <-- Asegúrate de importar la tabla de imágenes
import '../tables/catalog_pages.dart';

part 'pokemon_dao.g.dart';

/// Representa un registro combinado del catálogo local.
class PokemonCatalogRecord {
  final PokemonRow pokemon;
  final String? imageUrl;
  final List<String> types;

  const PokemonCatalogRecord({
    required this.pokemon,
    this.imageUrl,
    required this.types,
  });
}

@DriftAccessor(tables: [Pokemons, PokemonTypes, Types, PokemonImages,CatalogPages])
class PokemonDao extends DatabaseAccessor<AppDatabase> with _$PokemonDaoMixin {
  PokemonDao(super.db);

  /// Observa todos los Pokémon locales.
  Stream<List<PokemonRow>> watchAll() {
    return (select(pokemons)..orderBy([(p) => OrderingTerm.asc(p.id)])).watch();
  }

  /// Observa un Pokémon por su ID.
  Stream<PokemonRow?> watchById(int id) {
    return (select(
      pokemons,
    )..where((p) => p.id.equals(id))).watchSingleOrNull();
  }

  /// Calcula el offset de la primera página que todavía no se ha descargado.
  /// Devuelve -1 cuando ya existe una última página incompleta.
  Future<int> getNextCatalogOffset({
    required int pageSize,
  }) async {
    if (pageSize <= 0) {
      throw ArgumentError.value(pageSize, 'pageSize');
    }

    final pages = await (select(catalogPages)
      ..where((page) => page.pageSize.equals(pageSize))
      ..orderBy([
            (page) => OrderingTerm.asc(page.offset),
      ]))
        .get();

    var expectedOffset = 0;

    for (final page in pages) {
      // Encontramos un hueco: esta es la primera página pendiente.
      if (page.offset != expectedOffset) {
        return expectedOffset;
      }

      // Una página incompleta indica el final del catálogo.
      if (page.returnedCount < pageSize) {
        return -1;
      }

      expectedOffset += pageSize;
    }

    return expectedOffset;
  }

  /// Obtiene un Pokémon sin suscripción reactiva.
  Future<PokemonRow?> getById(int id) {
    return (select(pokemons)..where((p) => p.id.equals(id))).getSingleOrNull();
  }

  /// Observa el catálogo junto con sus tipos e imágenes.
  Stream<List<PokemonCatalogRecord>> watchCatalog() {
    final query = select(pokemons).join([
      leftOuterJoin(
        pokemonTypes,
        pokemonTypes.pokemonId.equalsExp(pokemons.id),
      ),
      leftOuterJoin(types, types.id.equalsExp(pokemonTypes.typeId)),
      leftOuterJoin(
        pokemonImages,
        pokemonImages.pokemonId.equalsExp(pokemons.id),
      ), // <-- JOIN con imágenes
    ]);

    query.orderBy([
      OrderingTerm.asc(pokemons.id),
      OrderingTerm.asc(pokemonTypes.slot),
    ]);

    return query.watch().map((rows) {
      final pokemonById = <int, PokemonRow>{};
      final imageByPokemonId = <int, String?>{};
      final typesByPokemonId = <int, List<String>>{};

      for (final row in rows) {
        final pokemon = row.readTable(pokemons);
        final type = row.readTableOrNull(types);
        final image = row.readTableOrNull(pokemonImages);

        pokemonById[pokemon.id] = pokemon;

        // Guardamos la URL de la imagen si existe (asumiendo columna url o imageUrl en la tabla)
        if (image != null) {
          // Ajusta 'imageUrl' o 'url' según la columna real de tu tabla pokemon_images
          imageByPokemonId[pokemon.id] = image.remoteUrl;
        }

        final pokemonTypesList = typesByPokemonId.putIfAbsent(
          pokemon.id,
              () => [],
        );

        if (type != null && !pokemonTypesList.contains(type.name)) {
          pokemonTypesList.add(type.name);
        }
      }

      return [
        for (final pokemon in pokemonById.values)
          PokemonCatalogRecord(
            pokemon: pokemon,
            imageUrl: imageByPokemonId[pokemon.id],
            types: List.unmodifiable(typesByPokemonId[pokemon.id] ?? []),
          ),
      ];
    });
  }

  /// Inserta o actualiza un Pokémon.
  Future<void> upsertPokemon(PokemonsCompanion pokemon) async {
    await into(pokemons).insertOnConflictUpdate(pokemon);
  }

  /// Inserta o actualiza varios Pokémon dentro de una transacción.
  Future<void> upsertPokemons(List<PokemonsCompanion> records) async {
    await transaction(() async {
      await batch((batch) {
        batch.insertAllOnConflictUpdate(pokemons, records);
      });
    });
  }

  /// Busca Pokémon por nombre en SQLite.
  Future<List<PokemonRow>> searchByName(String search) {
    final escaped = search
        .trim()
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');

    return (select(pokemons)
      ..where((p) => p.name.like('%$escaped%', escapeChar: r'\'))
      ..orderBy([(p) => OrderingTerm.asc(p.id)]))
        .get();
  }

  Future<int> getSavedPokemonsCount() async {
    final countExp = pokemons.id.count();
    final query = selectOnly(pokemons)..addColumns([countExp]);
    final count = await query.map((row) => row.read(countExp)).getSingle();

    return count ?? 0;
  }

  Stream<List<PokemonRow>> watchSearchByName(String search) {
    final escaped = search
        .trim()
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');

    return (select(pokemons)
      ..where((p) => p.name.like('%$escaped%', escapeChar: r'\'))
      ..orderBy([(p) => OrderingTerm.asc(p.id)]))
        .watch();
  }
}