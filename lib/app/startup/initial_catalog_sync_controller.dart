
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/di/graphql_providers.dart';
import 'initial_sync_status.dart';

typedef CatalogSyncTask = Future<void> Function();

final initialCatalogSyncTaskProvider = Provider<CatalogSyncTask>((ref) {
  final repository = ref.watch(catalogSyncRepositoryProvider);

  return () async {
    // Descarga inicial para poblar rápidamente la base de datos.
    await repository.syncPage(limit: 50, offset: 0);

    // Esperamos a que termine el resto de la sincronización.
    // Si falla, el controlador podrá registrar el error.
    await repository.syncAll(pageSize: 50);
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

      state = InitialSyncStatus.completed;
    } catch (error) {
      _lastError = error.toString();
      state = InitialSyncStatus.failed;
    } finally {
      _running = false;
    }
  }

  Future<void> retry() async {
    if (_running || state != InitialSyncStatus.failed) {
      return;
    }

    await start();
  }
}
