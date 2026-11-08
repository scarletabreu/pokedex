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

  Future<void> syncPokemonDetail({required int id}) async {
    final detail = await remote.fetchDetail(id: id);

    if (detail == null) {
      throw StateError('No se encontró el Pokémon con ID $id.');
    }

    await local.savePokemonDetail(detail);
  }

  Future<void> syncAll({
    int pageSize = 50,
    bool restart = false,
  }) async {
    int currentOffset = restart
        ? 0
        : await local.getNextCatalogOffset(pageSize: pageSize);

    try {
      // Ya existe una última página incompleta.
      if (currentOffset == -1) {
        await _markCompleted();
        return;
      }

      while (true) {
        final fetchedCount = await syncPage(
          limit: pageSize,
          offset: currentOffset,
        );

        // Una página incompleta significa que llegamos al final.
        if (fetchedCount < pageSize) {
          await _markCompleted();
          break;
        }

        currentOffset += pageSize;

        await syncMetadataDao.save(
          SyncMetadataCompanion.insert(
            resourceKey: 'catalog_sync',
            status: 'syncing',
            lastAttemptAt: drift.Value(DateTime.now()),
          ),
        );
      }
    } catch (e) {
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

  Future<void> _markCompleted() async {
    await syncMetadataDao.save(
      SyncMetadataCompanion.insert(
        resourceKey: 'catalog_sync',
        status: 'completed',
        lastSuccessAt: drift.Value(DateTime.now()),
        lastError: const drift.Value(null),
        failureCount: const drift.Value(0),
      ),
    );
  }
}
