import 'api_exceptions.dart';

String apiUserMessage(
  ApiException error, {
  String action = 'выполнить запрос',
}) {
  return switch (error) {
    NetworkException() =>
      'Нет связи с API. Запустите mock-server на :8080 '
          'и откройте приложение с http://localhost:5555 '
          '(с GitHub Pages браузер блокирует localhost).',
    CancelledException() => 'Запрос отменён',
    UnauthorizedException(:final message) =>
      message ?? 'Неверный логин или пароль',
    ForbiddenException(:final message) => message ?? 'Доступ запрещён (403)',
    NotFoundException() => 'Данные не найдены',
    ConflictException(:final message) => message,
    ValidationException(:final message, :final errors) =>
      errors.values.where((v) => v.isNotEmpty).firstOrNull ?? message,
    ServerException(:final message) =>
      message ?? 'Ошибка сервера, не удалось $action',
  };
}

String apiLoadErrorMessage(ApiException error, {String entity = 'данных'}) {
  return switch (error) {
    NetworkException() =>
      'Нет связи с API. Запустите server/mock-server.js на :8080.',
    ServerException(:final message) =>
      message ?? 'Ошибка сервера при загрузке $entity',
    UnauthorizedException(:final message) => message ?? 'Нет доступа (401)',
    ForbiddenException(:final message) => message ?? 'Доступ запрещён (403)',
    NotFoundException() => 'Данные не найдены',
    _ => 'Не удалось загрузить список: $error',
  };
}
