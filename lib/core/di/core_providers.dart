import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../connectivity/connectivity_service.dart';
import '../connectivity/connection_status.dart';
import '../network/api_health_checker.dart';
import 'graphql_providers.dart';
import 'database_providers.dart';

final connectivityServiceProvider = Provider((ref) {
  return ConnectivityService(
    ApiHealthChecker(ref.watch(graphQLClientProvider)),
  );
});

final serviceConnectionProvider = StreamProvider<ConnectionStatus>((ref) {
  return ref.watch(connectivityServiceProvider).connectionStatusStream;
});

final syncActivityProvider = StreamProvider<bool>((ref) {
  return ref.watch(catalogSyncRepositoryProvider).watchSyncActivity();
});

final connectionStatusProvider = Provider<AsyncValue<ConnectionStatus>>((ref) {
  final connection = ref.watch(serviceConnectionProvider);
  final syncing = ref.watch(syncActivityProvider).asData?.value ?? false;
  return connection.whenData((status) {
    if (status == ConnectionStatus.online && syncing) {
      return ConnectionStatus.syncing;
    }
    return status;
  });
});

final lastCatalogSyncProvider = StreamProvider<DateTime?>((ref) {
  return ref
      .watch(syncMetadataDaoProvider)
      .watch('catalog_sync')
      .map((metadata) => metadata?.lastSuccessAt)
      .distinct();
});
