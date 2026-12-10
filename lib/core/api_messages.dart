import 'api_exceptions.dart';

String apiLoadErrorMessage(ApiException error, {String entity = 'данных'}) {
  return switch (error) {
    NetworkException() =>
      'Нет связи с API. Запустите server/mock-server.js на :8080.',
    ServerException(:final message) =>
      message ?? 'Ошибка сервера при загрузке $entity',
    UnauthorizedException() => 'Нет доступа (401)',
    ForbiddenException() => 'Доступ запрещён (403)',
    NotFoundException() => 'Данные не найдены',
    _ => 'Не удалось загрузить список: $error',
  };
}
