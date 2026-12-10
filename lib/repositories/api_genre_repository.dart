import 'package:dio/dio.dart';

import '../core/api_exceptions.dart';
import '../core/api_response.dart';
import '../core/catalog_cache.dart';
import '../core/retry.dart';
import '../models/genre.dart';
import '../models/genre_query.dart';
import '../models/json_helpers.dart';
import '../models/page_result.dart';
import 'genre_repository.dart';

class ApiGenreRepository implements GenreRepository {
  ApiGenreRepository(this._dio);

  final Dio _dio;

  @override
  Future<PageResult<Genre>> find(GenreQuery query) {
    return withRetry(
      () => guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/genres',
          queryParameters: query.toQueryParameters(),
        );
        return parsePageResult(response.data, Genre.fromJson);
      }),
    );
  }

  Future<List<Genre>> _loadAll({required bool includeDeleted}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/genres',
      queryParameters: {
        'page': '1',
        'size': '500',
        if (includeDeleted) 'includeDeleted': '1',
      },
    );
    return parsePageResult(response.data, Genre.fromJson).items;
  }

  @override
  Future<List<Genre>> findAll({bool includeDeleted = false}) {
    return withRetry(
      () => guard(
        () => catalogCache.getOrLoadGenres(
          () => _loadAll(includeDeleted: includeDeleted),
          includeDeleted: includeDeleted,
        ),
      ),
    );
  }

  @override
  Future<Genre?> findById(int id) async {
    try {
      return await guard(() async {
        final response = await _dio.get<Map<String, dynamic>>('/genres/$id');
        return Genre.fromJson(jsonMap(response.data));
      });
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<Genre> create(Genre genre) {
    return guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/genres',
        data: writeEntityBody(genre.toJson(), isCreate: true),
      );
      catalogCache.invalidate();
      return Genre.fromJson(jsonMap(response.data));
    });
  }

  @override
  Future<Genre> update(Genre genre) {
    return guard(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        '/genres/${genre.id}',
        data: writeEntityBody(genre.toJson(), isCreate: false),
      );
      catalogCache.invalidate();
      return Genre.fromJson(jsonMap(response.data));
    });
  }

  @override
  Future<void> softDelete(int id) {
    return guard(() async {
      await _dio.delete<void>('/genres/$id');
      catalogCache.invalidate();
    });
  }

  @override
  Future<void> hardDelete(int id) {
    return guard(() async {
      await _dio.delete<void>(
        '/genres/$id',
        queryParameters: const {'hard': 'true'},
      );
      catalogCache.invalidate();
    });
  }

  @override
  Future<void> restore(int id) {
    return guard(() async {
      await _dio.post<void>('/genres/$id/restore');
      catalogCache.invalidate();
    });
  }

  @override
  Future<int> deleteMany(List<int> ids) {
    return guard(() async {
      final response = await _dio.post<dynamic>(
        '/genres/bulk-delete',
        data: {'ids': ids},
      );
      catalogCache.invalidate();
      return parseDeleteCount(response.data);
    });
  }
}
