import 'dart:math';

import '../errors/app_failure.dart';

/// Reintentos con backoff exponencial y límite de intentos (RNF-RES-02).
///
/// La espera antes del reintento `n` (1, 2, 3…) es
/// `min(maxDelay, baseDelay * 2^(n-1))`, con jitter proporcional para evitar
/// que varios clientes reintenten a la vez. Si el servidor indica `Retry-After`
/// (429) y es mayor, se respeta (acotado por [maxRetryAfter]).
class RetryPolicy {
  const RetryPolicy({
    this.maxAttempts = 4,
    this.baseDelay = const Duration(seconds: 2),
    this.maxDelay = const Duration(seconds: 30),
    this.maxRetryAfter = const Duration(seconds: 60),
    this.jitter = 0.2,
  }) : assert(maxAttempts >= 1);

  /// Intentos totales, incluido el primero.
  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxDelay;
  final Duration maxRetryAfter;

  /// Fracción de variación aleatoria (0 = determinista).
  final double jitter;

  static final _random = Random();

  /// Sin reintentos: un único intento.
  static const none = RetryPolicy(maxAttempts: 1);

  bool shouldRetry(AppFailure failure, int attempt) =>
      failure.isRetryable && attempt < maxAttempts;

  /// Espera previa al reintento número [retryNumber] (empieza en 1).



  Duration delayFor(int retryNumber, AppFailure failure) {
    final exponential = baseDelay * pow(2, retryNumber - 1).toInt();

    var delay = exponential > maxDelay
        ? maxDelay
        : exponential;

    // El jitter afecta al backoff, no al Retry-After del servidor.
    if (jitter > 0) {
      final factor =
          1 + (_random.nextDouble() * 2 - 1) * jitter;

      delay = Duration(
        microseconds: (
            delay.inMicroseconds * factor
        ).round(),
      );

      if (delay > maxDelay) delay = maxDelay;
    }

    final hint = failure.retryAfter;

    if (hint != null && hint > delay) {
      delay = hint > maxRetryAfter
          ? maxRetryAfter
          : hint;
    }

    return delay;
  }



}
