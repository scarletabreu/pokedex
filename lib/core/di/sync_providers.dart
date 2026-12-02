import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../sync/sync_coordinator.dart';

final syncCoordinatorProvider = Provider<SyncCoordinator>((ref) {
  final coordinator = SyncCoordinator();
  ref.onDispose(coordinator.dispose);
  return coordinator;
});
