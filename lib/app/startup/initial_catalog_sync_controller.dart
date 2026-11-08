import 'dart:async'; // Necesario para unawaited
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/graphql_providers.dart';
import 'initial_sync_status.dart';

// Cambiado de Future<int> a Future<void>
typedef CatalogSyncTask = Future<void> Function();

final initialCatalogSyncTaskProvider = Provider<CatalogSyncTask>((ref) {
  final repository = ref.watch(catalogSyncRepositoryProvider);

  return () async {
    // 1. Sincronizamos la primera página rápido para poblar la UI al instante
    await repository.syncPage(limit: 50, offset: 0);

    // 2. Disparamos el resto en segundo plano sin detener el flujo de la app
    unawaited(repository.syncAll(pageSize: 50));
  };
});

final initialCatalogSyncProvider =
NotifierProvider<InitialCatalogSyncController, InitialSyncStatus>(
  InitialCatalogSyncController.new,
);

class InitialCatalogSyncController extends Notifier<InitialSyncStatus> {
  bool _running = false;
  String? _lastError;

  String? get lastError => _lastError;

  @override
  InitialSyncStatus build() {
    return InitialSyncStatus.idle;
  }

  Future<void> start() async {
    if (_running || state == InitialSyncStatus.completed) {
      return;
    }

    _running = true;
    _lastError = null;
    state = InitialSyncStatus.syncing;

    try {
      final sync = ref.read(initialCatalogSyncTaskProvider);

      await sync();

      // State pasa a completed apenas termina el primer syncPage(50, 0), destrabando la pantalla de carga.
      state = InitialSyncStatus.completed;
    } catch (error) {
      _lastError = error.toString();
      state = InitialSyncStatus.failed;
    } finally {
      _running = false;
    }
  }

  Future<void> retry() async {
    if (state != InitialSyncStatus.failed) {
      return;
    }

    await start();
  }
}