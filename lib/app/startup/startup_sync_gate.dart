import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/connectivity/connection_status.dart';
import '../../core/di/core_providers.dart';
import '../../core/sync/sync_policy.dart';
import 'initial_catalog_sync_controller.dart';
import 'initial_sync_status.dart';

class StartupSyncGate extends ConsumerStatefulWidget {
  final Widget child;

  const StartupSyncGate({super.key, required this.child});

  @override
  ConsumerState<StartupSyncGate> createState() => _StartupSyncGateState();
}

class _StartupSyncGateState extends ConsumerState<StartupSyncGate> {
  Timer? _retry;
  Timer? _verification;
  int _attempts = 0;

  bool get _online =>
      ref.read(serviceConnectionProvider).asData?.value ==
      ConnectionStatus.online;

  @override
  void initState() {
    super.initState();
    ref.listenManual(serviceConnectionProvider, (previous, next) {
      if (previous?.asData?.value == next.asData?.value) return;
      _retry?.cancel();
      _attempts = 0;
      if (next.asData?.value == ConnectionStatus.online) {
        scheduleMicrotask(_sync);
      }
    }, fireImmediately: true);

    ref.listenManual(initialCatalogSyncProvider, (_, status) {
      _retry?.cancel();
      // El backoff exponencial por solicitud vive en SyncCoordinator; aquí solo
      // se reintenta la recuperación completa tras una pausa fija (RNF-RES-06).
      if (status == InitialSyncStatus.failed && _online && _attempts < 3) {
        _attempts++;
        _retry = Timer(SyncPolicy.recoveryDelay, _sync);
      } else if (status == InitialSyncStatus.completed) {
        _attempts = 0;
      }
    });

    _verification = Timer.periodic(SyncPolicy.verificationInterval, (_) => _sync());
  }

  void _sync() {
    if (!mounted || !_online) return;
    unawaited(ref.read(initialCatalogSyncProvider.notifier).start());
  }

  @override
  void dispose() {
    _retry?.cancel();
    _verification?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
