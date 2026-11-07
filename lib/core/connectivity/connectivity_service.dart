import 'package:connectivity_plus/connectivity_plus.dart';

import 'connection_status.dart';
import '../network/api_health_checker.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  Stream<ConnectionStatus> get connectionStatusStream async* {
    final initialResult = await _connectivity.checkConnectivity();

    yield await _resolveStatus(initialResult);

    await for (final result in _connectivity.onConnectivityChanged) {
      yield await _resolveStatus(result);
    }
  }

  Future<ConnectionStatus> _resolveStatus(
      List<ConnectivityResult> results,
      ) async {
    if (results.contains(ConnectivityResult.none)) {
      return ConnectionStatus.offline;
    }

    final hasInternet =
    await ApiHealthChecker.checkInternetAccess();

    return hasInternet
        ? ConnectionStatus.online
        : ConnectionStatus.offline;
  }
}