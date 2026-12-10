import 'package:dio/dio.dart';

sealed class ApiException implements Exception {
  const ApiException();

  @override
  String toString() => switch (this) {
        NetworkException() => 'NetworkException',
        CancelledException() => 'CancelledException',
        UnauthorizedException(:final message) => message == null
            ? 'UnauthorizedException'
            : 'UnauthorizedException: $message',
        ForbiddenException(:final message) => message == null
            ? 'ForbiddenException'
            : 'ForbiddenException: $message',
        NotFoundException() => 'NotFoundException',
        ConflictException(:final message) => 'ConflictException: $message',
        ValidationException(:final message, :final errors) =>
          'ValidationException: $message ($errors)',
        ServerException(:final message) =>
          message == null ? 'ServerException' : 'ServerException: $message',
      };
}

class NetworkException extends ApiException {
  const NetworkException();
}

class CancelledException extends ApiException {
  const CancelledException();
}

class UnauthorizedException extends ApiException {
  final String? message;

  const UnauthorizedException([this.message]);
}

class ForbiddenException extends ApiException {
  final String? message;

  const ForbiddenException([this.message]);
}

class NotFoundException extends ApiException {
  const NotFoundException();
}

class ConflictException extends ApiException {
  final String message;

  const ConflictException(this.message);
}

class ValidationException extends ApiException {
  final String message;
  final Map<String, String> errors;

  const ValidationException({
    required this.message,
    required this.errors,
  });
}

class ServerException extends ApiException {
  final String? message;

  const ServerException([this.message]);
}

Map<String, dynamic>? _bodyMap(dynamic body) {
  if (body == null) return null;
  if (body is Map<String, dynamic>) return body;
  if (body is Map) {
    return body.map((key, value) => MapEntry(key.toString(), value));
  }
  return null;
}

String _messageFromBody(Map<String, dynamic>? map) {
  if (map == null) return '';
  final message = map['message'];
  if (message is String && message.isNotEmpty) return message;
  final error = map['error'];
  if (error is String && error.isNotEmpty) return error;
  return '';
}

Map<String, String> _errorsFromBody(Map<String, dynamic>? map) {
  if (map == null) return const {};
  final raw = map['errors'];
  if (raw is! Map) return const {};
  final result = <String, String>{};
  raw.forEach((key, value) {
    if (value == null) return;
    result[key.toString()] = value.toString();
  });
  return result;
}

ApiException mapHttpError(int status, dynamic body) {
  final map = _bodyMap(body);
  final message = _messageFromBody(map);

  return switch (status) {
    401 => UnauthorizedException(
        message.isNotEmpty ? message : null,
      ),
    403 => ForbiddenException(
        message.isNotEmpty ? message : null,
      ),
    404 => const NotFoundException(),
    409 => ConflictException(
        message.isNotEmpty ? message : 'Конфликт данных',
      ),
    422 => ValidationException(
        message: message.isNotEmpty ? message : 'Ошибка валидации',
        errors: _errorsFromBody(map),
      ),
    >= 500 => ServerException(message.isNotEmpty ? message : null),
    _ => ServerException(
        message.isNotEmpty ? message : 'Ошибка HTTP $status',
      ),
  };
}

ApiException mapDioError(DioException e) {
  final inner = e.error;
  if (inner is ApiException) {
    return inner;
  }

  if (e.type == DioExceptionType.badResponse) {
    final response = e.response;
    if (response != null) {
      return mapHttpError(response.statusCode ?? 500, response.data);
    }
  }

  return switch (e.type) {
    DioExceptionType.cancel => const CancelledException(),
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError =>
      const NetworkException(),
    DioExceptionType.badCertificate ||
    DioExceptionType.badResponse ||
    DioExceptionType.unknown ||
    DioExceptionType.transformTimeout =>
      const NetworkException(),
  };
}

Future<T> guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on DioException catch (e) {
    throw mapDioError(e);
  }
}