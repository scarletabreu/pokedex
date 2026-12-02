import 'dart:async';

import 'package:drift/drift.dart' as drift;

import '../../../../core/errors/app_failure.dart';
import '../../../../core/errors/exception_mapper.dart';
import '../../../../core/sync/sync_coordinator.dart';
import '../datasources/pokemon_local_datasource.dart';
import '../datasources/pokemon_remote_datasource.dart';
import '../../../../core/database/daos/sync_metadata_dao.dart';
import '../../../../core/database/app_database.dart'; // Para SyncMetadataCompanion
import '../datasources/pokemon_supplement_remote_datasource.dart';

class CatalogSyncRepository {
  final PokemonRemoteDataSource remote;
  final PokemonLocalDataSource local;
  final SyncMetadataDao syncMetadataDao;
  final PokemonSupplementRemoteDataSource supplementRemote;
  final SyncCoordinator coordinator;

  Future<void>? _catalogSync;
  final _pages = <(int, int), Future<int>>{};
  final _details = <int, Future<void>>{};
  final _activity = StreamController<bool>.broadcast();
  int? _verificationOffset;
  int? _verificationPageSize;

  CatalogSyncRepository({
    required this.remote,
    required this.local,
    required this.syncMetadataDao,
    required this.supplementRemote,
    required this.coordinator,
  });

  bool get _isSyncing => _catalogSync != null || _details.isNotEmpty;

  Stream<bool> watchSyncActivity() {
    return Stream<bool>.multi((listener) {
      listener.add(_isSyncing);
      final subscription = _activity.stream.listen(listener.add);
      listener.onCancel = subscription.cancel;
    }).distinct();
  }

  void _notifyActivity() => _activity.add(_isSyncing);

  Future<int> syncPage({required int limit, required int offset}) {
    final key = (limit, offset);
    return _pages.putIfAbsent(
      key,
      () => _syncPage(limit: limit, offset: offset).whenComplete(() {
        _pages.remove(key);
      }),
    );
  }

  Future<int> _syncPage({required int limit, required int offset}) async {
    // Reintentos con backoff por página (RNF-RES-02).
    final pokemons = await coordinator.run(
      'catalog_page:$limit:$offset',
      () => remote.fetchCatalog(limit: limit, offset: offset),
    );

    await local.saveCatalogPage(
      pokemons: pokemons,
      limit: limit,
      offset: offset,
    );

    return pokemons.length;
  }

  Future<void> syncPokemonDetail({required int id}) {
    final pending = _details[id];
    if (pending != null) return pending;

    final sync = _syncDetail(id).whenComplete(() {
      _details.remove(id);
      _notifyActivity();
    });
    _details[id] = sync;
    _notifyActivity();
    return sync;
  }

  Future<void> _syncDetail(int id) async {
    final key = 'detail:$id';
    try {
      final detail = await coordinator.run(
        'detail_fetch:$id',
        () => remote.fetchDetail(id: id),
      );

      if (detail == null) {
        throw NotFoundFailure('el Pokémon con ID $id');
      }

      final speciesId = detail.catalog?.speciesId;

      if (speciesId == null || speciesId <= 0) {
        throw DataFailure(
          'No se pudo determinar la especie del Pokémon ${detail.name}.',
        );
      }

      final supplement = await coordinator.run(
        'supplement:$id',
        () => supplementRemote.fetchSupplement(
          pokemonId: detail.id,
          speciesId: speciesId,
        ),
      );

      await local.savePokemonDetail(detail.withSupplement(supplement));
    } catch (error) {
      final failure = ExceptionMapper.map(error);
      await syncMetadataDao.registerFailure(key, failure.toString());
      throw failure;
    }
  }

  Future<void> syncAll({int pageSize = 50, bool restart = false}) {
    final pending = _catalogSync;
    if (pending != null) return pending;

    final sync = _syncAll(pageSize, restart).whenComplete(() {
      _catalogSync = null;
      _notifyActivity();
    });
    _catalogSync = sync;
    _notifyActivity();
    return sync;
  }

  Future<void> _syncAll(int pageSize, bool restart) async {
    try {
      var currentOffset = restart
          ? (_verificationPageSize == pageSize ? _verificationOffset ?? 0 : 0)
          : await local.getNextCatalogOffset(pageSize: pageSize);
      if (restart) {
        _verificationPageSize = pageSize;
        _verificationOffset = currentOffset;
      }

      // Ya existe una última página incompleta.
      if (currentOffset == -1) {
        await _markCompleted();
        return;
      }

      await syncMetadataDao.save(
        SyncMetadataCompanion.insert(
          resourceKey: 'catalog_sync',
          status: 'syncing',
          lastAttemptAt: drift.Value(DateTime.now()),
          lastError: const drift.Value(null),
        ),
      );

      while (true) {
        final fetchedCount = await syncPage(
          limit: pageSize,
          offset: currentOffset,
        );

        // Una página incompleta significa que llegamos al final.
        if (fetchedCount < pageSize) {
          await _markCompleted();
          if (restart) _verificationOffset = null;
          break;
        }

        currentOffset += pageSize;
        if (restart) _verificationOffset = currentOffset;
      }
    } catch (error) {
      final failure = ExceptionMapper.map(error);
      await syncMetadataDao.registerFailure('catalog_sync', failure.toString());
      throw failure;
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
