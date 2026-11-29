import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pokedex/app/startup/initial_catalog_sync_controller.dart';
import 'package:pokedex/core/connectivity/connection_status.dart';
import 'package:pokedex/core/di/core_providers.dart';
import 'package:pokedex/app/startup/initial_sync_status.dart';
import 'package:pokedex/app/startup/startup_sync_gate.dart';

void main() {
  testWidgets('mantiene la interfaz visible si falla la sincronizacion', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serviceConnectionProvider.overrideWith(
            (ref) => Stream.value(ConnectionStatus.online),
          ),
          initialCatalogSyncTaskProvider.overrideWithValue(
            () async => throw Exception('PokeAPI no disponible'),
          ),
        ],
        child: StartupSyncGate(
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, child) {
                  final status = ref.watch(initialCatalogSyncProvider);

                  return Column(
                    children: [
                      const Text('Pokedex disponible'),
                      Text(status.name),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.text('Pokedex disponible'), findsOneWidget);

    expect(find.text(InitialSyncStatus.failed.name), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('sincroniza al recuperar la API y verifica periódicamente', (
    tester,
  ) async {
    final connection = StreamController<ConnectionStatus>();
    final firstSync = Completer<void>();
    var attempts = 0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          serviceConnectionProvider.overrideWith((ref) => connection.stream),
          initialCatalogSyncTaskProvider.overrideWithValue(() async {
            attempts++;
            if (attempts == 1) await firstSync.future;
          }),
        ],
        child: const StartupSyncGate(child: SizedBox.shrink()),
      ),
    );

    connection.add(ConnectionStatus.serviceUnavailable);
    await tester.pump();
    expect(attempts, 0);

    connection.add(ConnectionStatus.online);
    await tester.pump();
    expect(attempts, 1);

    connection.add(ConnectionStatus.offline);
    await tester.pump();
    connection.add(ConnectionStatus.online);
    await tester.pump();
    expect(attempts, 1);

    firstSync.complete();
    await tester.pump();
    await tester.pump(const Duration(minutes: 5));
    expect(attempts, 2);

    await tester.pumpWidget(const SizedBox.shrink());
    unawaited(connection.close());
  });
}
