
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../network/api_health_checker.dart';
import 'connection_status.dart';

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  final ApiHealthChecker _health;

  static const _debounceDuration = Duration(milliseconds: 500);
  static const _verificationInterval = Duration(seconds: 30);

  ConnectivityService(this._health);

  Stream<ConnectionStatus> get connectionStatusStream {
    late StreamController<ConnectionStatus> controller;
    StreamSubscription<List<ConnectivityResult>>? networkChanges;
    Timer? debounceTimer;
    Timer? verificationTimer;

    ConnectionStatus? lastStatus;
    var checking = false;
    var checkAgain = false;
    var closed = false;

    void emit(ConnectionStatus status) {
      if (closed || controller.isClosed) return;

      if (lastStatus != status) {
        lastStatus = status;
        controller.add(status);
      }
    }

    Future<void> runCheck() async {
      if (closed) return;

      if (checking) {
        checkAgain = true;
        return;
      }

      checking = true;

      try {
        do {
          checkAgain = false;

          try {
            final status = await _checkStatus();
            emit(status);
          } catch (_) {
            // Conserva el último estado válido.
            // No convertir un fallo de comprobación en un
            // cambio artificial a offline.
          }
        } while (checkAgain && !closed);
      } finally {
        checking = false;

        // Cubre un evento que haya llegado justo al finalizar
        // la última comprobación.
        if (checkAgain && !closed) {
          unawaited(runCheck());
        }
      }
    }

    void scheduleCheck({bool debounce = true}) {
      if (closed) return;

      debounceTimer?.cancel();

      if (!debounce) {
        unawaited(runCheck());
        return;
      }

      debounceTimer = Timer(_debounceDuration, () {
        unawaited(runCheck());
      });
    }

    controller = StreamController<ConnectionStatus>(
      onListen: () {
        networkChanges = _connectivity.onConnectivityChanged.listen(
              (_) => scheduleCheck(),
          onError: (_) => scheduleCheck(),
        );

        verificationTimer = Timer.periodic(
          _verificationInterval,
              (_) => scheduleCheck(debounce: false),
        );

        scheduleCheck(debounce: false);
      },
      onCancel: () async {
        closed = true;
        debounceTimer?.cancel();
        verificationTimer?.cancel();
        await networkChanges?.cancel();
      },
    );

    return controller.stream;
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
