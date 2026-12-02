import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/pokemon/di/pokemon_dependencies.dart';
import '../../core/errors/exception_mapper.dart';
import 'initial_sync_status.dart';
import 'package:flutter/foundation.dart';

typedef CatalogSyncTask = Future<void> Function();

final initialCatalogSyncTaskProvider = Provider<CatalogSyncTask>((ref) {
  final refreshCatalog = ref.watch(resyncPokemonCatalogUseCaseProvider);

  return () async {
    await refreshCatalog();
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
    if (_running) {
      return;
    }

    _running = true;
    _lastError = null;
    state = InitialSyncStatus.syncing;

    debugPrint('');
    debugPrint('========== INITIAL CATALOG SYNC ==========');
    debugPrint('[CATALOG SYNC] Iniciando resincronización...');

    try {
      final sync = ref.read(initialCatalogSyncTaskProvider);

      debugPrint('[CATALOG SYNC] Ejecutando tarea...');
      await sync();

      debugPrint('[CATALOG SYNC] Sincronización completada.');
      state = InitialSyncStatus.completed;
    } catch (error, stackTrace) {
      _lastError = ExceptionMapper.map(error).message;

      debugPrint('[CATALOG SYNC] ERROR: $error');
      debugPrint('[CATALOG SYNC] Tipo: ${error.runtimeType}');
      debugPrint('[CATALOG SYNC] STACKTRACE:');
      debugPrintStack(stackTrace: stackTrace);

      state = InitialSyncStatus.failed;
    } finally {
      _running = false;
      debugPrint('[CATALOG SYNC] Finalizado.');
      debugPrint('==========================================');
      debugPrint('');
    }
  }

  Future<void> retry() async {
    if (_running || state != InitialSyncStatus.failed) {
      return;
    }

    await start();
  }
}
