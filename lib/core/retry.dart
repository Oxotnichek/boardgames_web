import 'api_exceptions.dart';

bool _isRetryable(ApiException error) {
  return error is NetworkException || error is ServerException;
}

Future<T> withRetry<T>(
  Future<T> Function() action, {
  int maxAttempts = 3,
}) async {
  const delays = [
    Duration(milliseconds: 300),
    Duration(milliseconds: 600),
    Duration(milliseconds: 1200),
  ];

  Object? lastError;
  final attempts = maxAttempts < 1 ? 1 : maxAttempts;

  for (var attempt = 0; attempt < attempts; attempt++) {
    try {
      return await action();
    } on ApiException catch (e) {
      lastError = e;
      if (!_isRetryable(e) || attempt >= attempts - 1) {
        rethrow;
      }
      await Future<void>.delayed(delays[attempt.clamp(0, delays.length - 1)]);
    }
  }

  throw lastError ?? const NetworkException();
}
