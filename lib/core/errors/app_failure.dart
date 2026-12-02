/// Fallos del dominio de la aplicación (RNF-CAL-03).
///
/// Los errores de infraestructura (red, HTTP, GraphQL, parseo) se traducen a
/// estos tipos mediante `ExceptionMapper`, de modo que ninguna capa superior
/// dependa de excepciones de librerías externas ni muestre `toString()`.
sealed class AppFailure implements Exception {
  const AppFailure({this.cause});

  /// Excepción original, solo para diagnóstico (logs).
  final Object? cause;

  /// Mensaje apto para el usuario, en español.
  String get message;

  /// Si tiene sentido reintentar automáticamente la operación.
  bool get isRetryable;

  /// Espera mínima exigida por el servidor antes de reintentar (p. ej. 429).
  Duration? get retryAfter => null;

  @override
  String toString() => '$runtimeType: $message (cause: $cause)';
}

/// Sin conectividad: el socket no pudo abrirse o se cortó la conexión.
final class NetworkFailure extends AppFailure {
  const NetworkFailure({super.cause});

  @override
  String get message => 'Sin conexión con el servidor.';

  @override
  bool get isRetryable => true;
}

/// La solicitud superó el timeout configurado en `SyncPolicy`.
final class TimeoutFailure extends AppFailure {
  const TimeoutFailure({this.after, super.cause});

  final Duration? after;

  @override
  String get message => 'El servidor tardó demasiado en responder.';

  @override
  bool get isRetryable => true;
}

/// HTTP 429: límite de tasa alcanzado.
final class RateLimitFailure extends AppFailure {
  const RateLimitFailure({this.retryAfterHint, super.cause});

  final Duration? retryAfterHint;

  @override
  Duration? get retryAfter => retryAfterHint;

  @override
  String get message =>
      'Demasiadas solicitudes a la API. Se reintentará en unos momentos.';

  @override
  bool get isRetryable => true;
}

/// Error HTTP 5xx u otro estado inesperado del servidor.
final class ServerFailure extends AppFailure {
  const ServerFailure({this.statusCode, this.simulated = false, super.cause});

  final int? statusCode;

  /// `true` cuando proviene de `ApiFailureSimulator` (PA-08).
  final bool simulated;

  @override
  String get message => 'El servicio no está disponible en este momento.';

  @override
  bool get isRetryable => statusCode == null || statusCode! >= 500;
}

/// La API respondió con errores GraphQL.
///
/// Si [partial] es `true` llegó `data` junto con `errors`: la respuesta está
/// incompleta y **no debe persistirse**, pero un reintento puede resolverla.
final class GraphQLFailure extends AppFailure {
  const GraphQLFailure({
    required this.messages,
    this.partial = false,
    super.cause,
  });

  final List<String> messages;
  final bool partial;

  @override
  String get message => partial
      ? 'La API devolvió una respuesta incompleta.'
      : 'La API rechazó la consulta.';

  @override
  bool get isRetryable => partial;
}

/// El recurso solicitado no existe.
final class NotFoundFailure extends AppFailure {
  const NotFoundFailure(this.resource, {super.cause});

  final String resource;

  @override
  String get message => 'No se encontró $resource.';

  @override
  bool get isRetryable => false;
}

/// La respuesta no tiene la forma esperada.
final class DataFailure extends AppFailure {
  const DataFailure(this.detail, {super.cause});

  final String detail;

  @override
  String get message => 'La respuesta del servidor no es válida.';

  @override
  bool get isRetryable => false;
}

/// Cualquier otro error no clasificado.
final class UnknownFailure extends AppFailure {
  const UnknownFailure({super.cause});

  @override
  String get message => 'Ocurrió un error inesperado.';

  @override
  bool get isRetryable => false;
}
