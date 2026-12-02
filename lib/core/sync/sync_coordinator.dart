import 'dart:async';

import 'package:flutter/foundation.dart';

import '../errors/app_failure.dart';
import '../errors/exception_mapper.dart';
import 'retry_policy.dart';
import 'sync_policy.dart';

/// Fase de una operación de sincronización.
///
/// Inactiva → Sincronizando → Completada | Fallida → EsperandoReintento.
enum SyncPhase { idle, syncing, completed, failed, waitingRetry }

class SyncEvent {
  const SyncEvent({
    required this.key,
    required this.phase,
    this.attempt = 0,
    this.maxAttempts = 0,
    this.failure,
    this.nextDelay,
  });

  final String key;
  final SyncPhase phase;
  final int attempt;
  final int maxAttempts;
  final AppFailure? failure;
  final Duration? nextDelay;
}

/// Ejecuta tareas de sincronización con:
/// * exclusión de duplicados por clave (RNF-RES-03): una segunda llamada con la
///   misma clave comparte el `Future` en curso;
/// * reintentos con backoff exponencial (RNF-RES-02) registrados en consola
///   (PA-08);
/// * traducción de errores a [AppFailure] (RNF-CAL-03).
class SyncCoordinator {
  SyncCoordinator({RetryPolicy retry = SyncPolicy.retry}) : _defaultRetry = retry;

  final RetryPolicy _defaultRetry;
  final _inFlight = <String, Future<Object?>>{};
  final _events = StreamController<SyncEvent>.broadcast();

  Stream<SyncEvent> get events => _events.stream;

  bool isRunning(String key) => _inFlight.containsKey(key);

  /// Ejecuta [task] bajo [key]. Si ya hay una en curso, devuelve esa misma.
  Future<T> run<T>(String key, Future<T> Function() task, {RetryPolicy? retry}) {
    final pending = _inFlight[key];
    if (pending != null) return pending as Future<T>;

    final future = _execute<T>(key, task, retry ?? _defaultRetry);
    _inFlight[key] = future;
    return future.whenComplete(() => _inFlight.remove(key));
  }

  Future<T> _execute<T>(
    String key,
    Future<T> Function() task,
    RetryPolicy policy,
  ) async {
    var attempt = 0;
    while (true) {
      attempt++;
      _emit(SyncEvent(
        key: key,
        phase: SyncPhase.syncing,
        attempt: attempt,
        maxAttempts: policy.maxAttempts,
      ));

      try {
        final result = await task();
        _emit(SyncEvent(key: key, phase: SyncPhase.completed, attempt: attempt));
        return result;
      } catch (error) {
        final failure = ExceptionMapper.map(error);
        _emit(SyncEvent(
          key: key,
          phase: SyncPhase.failed,
          attempt: attempt,
          maxAttempts: policy.maxAttempts,
          failure: failure,
        ));

        if (!policy.shouldRetry(failure, attempt)) {
          debugPrint(
            '[SYNC][$key] intento $attempt/${policy.maxAttempts} falló '
            '(${failure.runtimeType}); sin más reintentos.',
          );
          throw failure;
        }

        final delay = policy.delayFor(attempt, failure);
        debugPrint(
          '[SYNC][$key] intento $attempt/${policy.maxAttempts} falló '
          '(${failure.runtimeType}); backoff: reintento en '
          '${(delay.inMilliseconds / 1000).toStringAsFixed(1)} s.',
        );
        _emit(SyncEvent(
          key: key,
          phase: SyncPhase.waitingRetry,
          attempt: attempt,
          maxAttempts: policy.maxAttempts,
          failure: failure,
          nextDelay: delay,
        ));
        await Future<void>.delayed(delay);
      }
    }
  }

  void _emit(SyncEvent event) {
    if (!_events.isClosed) _events.add(event);
  }

  void dispose() => _events.close();
}
