import 'dart:async';
import 'dart:io';

import 'package:graphql/client.dart';
import 'package:http/http.dart' as http;

import 'app_failure.dart';

/// Traduce excepciones de infraestructura a [AppFailure] (RNF-CAL-03).
abstract final class ExceptionMapper {
  static AppFailure map(Object error) {
    if (error is AppFailure) return error;
    if (error is TimeoutException) {
      return TimeoutFailure(after: error.duration, cause: error);
    }
    if (error is SocketException || error is http.ClientException) {
      return NetworkFailure(cause: error);
    }
    if (error is OperationException) return _fromOperation(error);
    if (error is FormatException || error is TypeError) {
      return DataFailure(error.toString(), cause: error);
    }
    return UnknownFailure(cause: error);
  }

  /// Clasifica un [QueryResult] con excepción. [QueryResult.data] no nulo junto
  /// con errores GraphQL se considera una respuesta parcial.
  static AppFailure fromResult(QueryResult<Object?> result) {
    final exception = result.exception;
    if (exception == null) return const UnknownFailure();
    return _fromOperation(exception, hasData: result.data != null);
  }

  static AppFailure _fromOperation(
    OperationException exception, {
    bool hasData = false,
  }) {
    final link = exception.linkException;

    if (link is HttpLinkServerException) {
      final status = link.response.statusCode;
      if (status == 429) {
        return RateLimitFailure(
          retryAfterHint: _parseRetryAfter(link.response.headers['retry-after']),
          cause: exception,
        );
      }
      return ServerFailure(statusCode: status, cause: exception);
    }

    if (link != null) {
      final original = link is ServerException ? link.originalException : null;
      if (original is TimeoutException) {
        return TimeoutFailure(after: original.duration, cause: exception);
      }
      if (link is NetworkException ||
          original is SocketException ||
          original is http.ClientException) {
        return NetworkFailure(cause: exception);
      }
      if (link is ServerException) {
        return ServerFailure(cause: exception);
      }
      return UnknownFailure(cause: exception);
    }

    if (exception.graphqlErrors.isNotEmpty) {
      return GraphQLFailure(
        messages: [for (final e in exception.graphqlErrors) e.message],
        partial: hasData,
        cause: exception,
      );
    }
    return UnknownFailure(cause: exception);
  }

  /// `Retry-After` puede venir en segundos o como fecha HTTP.
  static Duration? _parseRetryAfter(String? value) {
    if (value == null) return null;
    final seconds = int.tryParse(value.trim());
    if (seconds != null) return Duration(seconds: seconds);
    try {
      final date = HttpDate.parse(value);
      final diff = date.difference(DateTime.now());
      return diff.isNegative ? Duration.zero : diff;
    } on FormatException {
      return null;
    }
  }

  /// Parseo público del header para datasources REST.
  static Duration? parseRetryAfter(String? value) => _parseRetryAfter(value);
}
