import '../network/api_failure_simulator.dart';
import 'retry_policy.dart';

/// Valores de sincronización documentados en un único lugar (RNF-RES-01/02).
abstract final class SyncPolicy {
  /// Timeouts explícitos por tipo de solicitud remota.
  static const catalogRequestTimeout = Duration(seconds: 15);
  static const detailRequestTimeout = Duration(seconds: 30);
  static const supplementRequestTimeout = Duration(seconds: 20);
  static const healthCheckTimeout = Duration(seconds: 5);

  static const catalogPageSize = 50;

  /// Verificación periódica del catálogo contra la API (OF-19 / PA-16).
  static const verificationInterval = Duration(minutes: 5);

  /// Espera antes de un reintento de recuperación tras agotar los intentos.
  static const recoveryDelay = Duration(seconds: 30);

  /// Política de reintentos de las solicitudes remotas.
  /// Esperas nominales: 2 s, 4 s, 8 s (4 intentos en total).
  static const retry = RetryPolicy(
    maxAttempts: 4,
    baseDelay: Duration(seconds: 2),
    maxDelay: Duration(seconds: 30),
  );

  /// Atajo para documentación/diagnóstico.
  static bool get apiOutageSimulated => ApiFailureSimulator.enabled.value;
}
