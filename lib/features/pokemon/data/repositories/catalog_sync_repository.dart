import 'package:drift/drift.dart' as drift;
import '../datasources/pokemon_local_datasource.dart';
import '../datasources/pokemon_remote_datasource.dart';
import '../../../../core/database/daos/sync_metadata_dao.dart';
import '../../../../core/database/app_database.dart'; // Para SyncMetadataCompanion

class CatalogSyncRepository {
  final PokemonRemoteDataSource remote;
  final PokemonLocalDataSource local;
  final SyncMetadataDao syncMetadataDao;

  const CatalogSyncRepository({
    required this.remote,
    required this.local,
    required this.syncMetadataDao,
  });

  Future<int> syncPage({required int limit, required int offset}) async {
    final pokemons = await remote.fetchCatalog(limit: limit, offset: offset);

    await local.saveCatalogPage(
      pokemons: pokemons,
      limit: limit,
      offset: offset,
    );

    return pokemons.length;
  }

  Future<void> syncAll({int pageSize = 50}) async {
    // Averiguamos por dónde nos quedamos basándonos en la BD local.
    // Necesitarás crear este método en PokemonLocalDataSource (ej: un COUNT(*) a tu tabla).
    int currentOffset = await local.getSavedPokemonsCount();
    bool hasMore = true;

    while (hasMore) {
      try {
        final fetchedCount = await syncPage(limit: pageSize, offset: currentOffset);

        if (fetchedCount < pageSize) {
          hasMore = false;
          // Marcamos éxito rotundo en la metadata
          await syncMetadataDao.save(
            SyncMetadataCompanion.insert(
              resourceKey: 'catalog_sync',
              status: 'completed',
              lastSuccessAt: drift.Value(DateTime.now()),
              lastError: const drift.Value(null),
              failureCount: const drift.Value(0),
            ),
          );
        } else {
          currentOffset += pageSize;
          // Vamos actualizando la fecha de intento mientras avanza
          await syncMetadataDao.save(
            SyncMetadataCompanion.insert(
              resourceKey: 'catalog_sync',
              status: 'syncing',
              lastAttemptAt: drift.Value(DateTime.now()),
            ),
          );
        }
      } catch (e) {
        hasMore = false;
        // Guardamos el error para cuando implementes el "Retry Policy" en la Fase 2
        await syncMetadataDao.save(
          SyncMetadataCompanion.insert(
            resourceKey: 'catalog_sync',
            status: 'failed',
            lastError: drift.Value(e.toString()),
            lastAttemptAt: drift.Value(DateTime.now()),
          ),
        );
        rethrow;
      }
    }
  }
}