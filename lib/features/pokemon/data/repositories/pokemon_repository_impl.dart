import '../../domain/entities/pokemon.dart';
import '../../domain/repositories/pokemon_repository.dart';

import '../datasources/pokemon_local_datasource.dart';
import '../mappers/pokemon_mapper.dart';
import 'catalog_sync_repository.dart';

class PokemonRepositoryImpl implements PokemonRepository {
  final PokemonLocalDataSource local;
  final CatalogSyncRepository catalogSync;

  PokemonRepositoryImpl({required this.local, required this.catalogSync});

  /// Observa el catálogo almacenado en SQLite.
  @override
  Stream<List<Pokemon>> watchLocalCatalog() {
    return local.watchCatalog().map(
      (records) => records.map(PokemonMapper.fromLocal).toList(growable: false),
    );
  }

  @override
  Future<void> resyncCatalog() {
    return catalogSync.syncAll(
      pageSize: 50,
      restart: true,
    );
  }

  @override
  Stream<Pokemon?> watchById(int id) {
    return local.watchDetailById(id).map((record) {
      if (record == null) return null;

      return PokemonMapper.fromDetail(record);
    });
  }

  @override
  Future<void> refreshPokemonDetail(int id) {
    return catalogSync.syncPokemonDetail(id: id);
  }

  /// Actualiza una página del catálogo desde PokeAPI.
  Future<int> refreshCatalogPage({required int limit, required int offset}) {
    return catalogSync.syncPage(limit: limit, offset: offset);
  }

  @override
  Future<void> refreshCatalog() {
    return catalogSync.syncAll(pageSize: 50);
  }
}
