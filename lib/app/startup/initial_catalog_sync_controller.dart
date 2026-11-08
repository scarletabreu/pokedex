import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/pokemon/di/pokemon_dependencies.dart';
import 'initial_sync_status.dart';

typedef CatalogSyncTask = Future<void> Function();

final initialCatalogSyncTaskProvider = Provider<CatalogSyncTask>((ref) {
  final refreshCatalog = ref.watch(refreshPokemonCatalogUseCaseProvider);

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
