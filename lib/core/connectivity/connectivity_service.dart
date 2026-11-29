import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../network/api_health_checker.dart';
import 'connection_status.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final ApiHealthChecker _health;

  ConnectivityService(this._health);

  Stream<ConnectionStatus> get connectionStatusStream {
    late final StreamController<void> checks;
    late final Timer timer;
    late final StreamSubscription<List<ConnectivityResult>> networkChanges;

    checks = StreamController<void>(
      onListen: () {
        networkChanges = _connectivity.onConnectivityChanged.listen(
          (_) => checks.add(null),
          onError: (Object error, StackTrace stack) =>
              checks.addError(error, stack),
        );
        timer = Timer.periodic(
          const Duration(seconds: 30),
          (_) => checks.add(null),
        );
        checks.add(null);
      },
      onCancel: () {
        timer.cancel();
        return networkChanges.cancel();
      },
    );

    return checks.stream.asyncMap((_) => _checkStatus()).distinct();
  }

  Future<ConnectionStatus> _checkStatus() async {
    final results = await _connectivity.checkConnectivity();
    if (results.contains(ConnectivityResult.none)) {
      return ConnectionStatus.offline;
    }
    if (await _health.checkService()) {
      return ConnectionStatus.online;
    }
    return await _health.checkInternetAccess()
        ? ConnectionStatus.serviceUnavailable
        : ConnectionStatus.offline;
  }
}
