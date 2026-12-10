import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'config.dart';

Dio buildDio({
  String? Function()? tokenProvider,
  Future<bool> Function()? onUnauthorizedRefresh,
  VoidCallback? onRefreshFailed,
  VoidCallback? onConnectionLost,
  VoidCallback? onConnectionRestored,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: const {'Content-Type': 'application/json'},
      validateStatus: (status) =>
          status != null && status >= 200 && status < 300,
    ),
  );

  Future<bool>? refreshInFlight;

  Future<bool> refreshOnce() {
    if (onUnauthorizedRefresh == null) {
      return Future.value(false);
    }
    return refreshInFlight ??= onUnauthorizedRefresh().whenComplete(() {
      refreshInFlight = null;
    });
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = tokenProvider?.call();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onResponse: (response, handler) {
        onConnectionRestored?.call();
        if (kDebugMode) {
          debugPrint(
            '[API] ${response.requestOptions.method} '
            '${response.requestOptions.uri} -> ${response.statusCode}',
          );
        }
        handler.next(response);
      },
      onError: (error, handler) async {
        if (kDebugMode) {
          final status = error.response?.statusCode;
          debugPrint(
            '[API] error: ${error.requestOptions.method} '
            '${error.requestOptions.uri} -> ${status ?? error.type}',
          );
        }

        if (error.type == DioExceptionType.connectionError ||
            error.type == DioExceptionType.connectionTimeout ||
            error.type == DioExceptionType.receiveTimeout ||
            error.type == DioExceptionType.sendTimeout) {
          onConnectionLost?.call();
        }

        final status = error.response?.statusCode;
        final path = error.requestOptions.path;
        final alreadyRetried =
            error.requestOptions.extra['_authRetried'] == true;

        if (status == 401 &&
            !alreadyRetried &&
            !path.contains('/auth/') &&
            onUnauthorizedRefresh != null) {
          final ok = await refreshOnce();
          if (ok) {
            final token = tokenProvider?.call();
            final request = error.requestOptions;
            request.extra['_authRetried'] = true;
            if (token != null && token.isNotEmpty) {
              request.headers['Authorization'] = 'Bearer $token';
            }
            try {
              final response = await dio.fetch<dynamic>(request);
              handler.resolve(response);
              return;
            } catch (e) {
              if (e is DioException) {
                handler.next(e);
                return;
              }
              handler.next(error);
              return;
            }
          }
          onRefreshFailed?.call();
        }

        handler.next(error);
      },
    ),
  );

  return dio;
}
