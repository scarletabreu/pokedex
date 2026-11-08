import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../connectivity/connectivity_service.dart';
import '../connectivity/connection_status.dart';

final connectivityServiceProvider = Provider((ref) => ConnectivityService());

final connectionStatusProvider = StreamProvider<ConnectionStatus>((ref) {
  return ref.watch(connectivityServiceProvider).connectionStatusStream;
});
