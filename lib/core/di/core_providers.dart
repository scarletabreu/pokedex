import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../connectivity/connectivity_service.dart';
import '../connectivity/connection_status.dart';
import '../network/api_health_checker.dart';
import 'graphql_providers.dart';

final connectivityServiceProvider = Provider((ref) {
  return ConnectivityService(
    ApiHealthChecker(ref.watch(graphQLClientProvider)),
  );
});

final serviceConnectionProvider = StreamProvider<ConnectionStatus>((ref) {
  return ref.watch(connectivityServiceProvider).connectionStatusStream;
});
