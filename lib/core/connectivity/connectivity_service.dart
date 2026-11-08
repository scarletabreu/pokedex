import 'package:connectivity_plus/connectivity_plus.dart';
import 'connection_status.dart';
import '../network/api_health_checker.dart';

class ConnectivityService {
  Stream<ConnectionStatus> get connectionStatusStream async* {
    final connectivity = Connectivity();

    await for (final result in connectivity.onConnectivityChanged) {
      if (result == ConnectivityResult.none) {
        yield ConnectionStatus.offline;
      } else {
        final hasInternet = await ApiHealthChecker.checkInternetAccess();
        yield hasInternet ? ConnectionStatus.online : ConnectionStatus.offline;
      }
    }
  }
}
