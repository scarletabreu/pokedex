import 'package:flutter/foundation.dart';

import '../errors/app_failure.dart';

/// Simula la indisponibilidad de la API con la red activa (PA-08).
///
/// Dos formas de activarlo:
/// * Al arrancar: `flutter run --dart-define=SIMULATE_API_DOWN=true`.
/// * En ejecución (solo debug): `ApiFailureSimulator.enabled.value = true;`,
///   por ejemplo desde un interruptor en Ajustes.
///
/// Con la simulación activa, el health check falla (indicador "Servicio no
/// disponible") y toda solicitud remota lanza [ServerFailure] 503; los datos
/// locales no se tocan y el backoff se ve en consola.
abstract final class ApiFailureSimulator {
  static final enabled = ValueNotifier<bool>(
    const bool.fromEnvironment('SIMULATE_API_DOWN'),
  );

  static void throwIfEnabled() {
    if (enabled.value) {
      throw const ServerFailure(statusCode: 503, simulated: true);
    }
  }
}
