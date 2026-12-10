import 'package:dio/dio.dart';

import '../core/api_exceptions.dart';
import '../core/api_response.dart';
import '../core/catalog_cache.dart';
import '../core/retry.dart';
import '../models/json_helpers.dart';
import '../models/page_result.dart';
import '../models/publisher.dart';
import '../models/publisher_query.dart';
import 'publisher_repository.dart';

class ApiPublisherRepository implements PublisherRepository {
  ApiPublisherRepository(this._dio);

  final Dio _dio;

  @override
  Future<PageResult<Publisher>> find(PublisherQuery query) {
    return withRetry(
      () => guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/publishers',
          queryParameters: query.toQueryParameters(),
        );
        return parsePageResult(response.data, Publisher.fromJson);
      }),
    );
  }

  Future<List<Publisher>> _loadAll({required bool includeDeleted}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/publishers',
      queryParameters: {
        'page': '1',
        'size': '500',
        if (includeDeleted) 'includeDeleted': '1',
      },
    );
    return parsePageResult(response.data, Publisher.fromJson).items;
  }

  @override
  Future<List<Publisher>> findAll({bool includeDeleted = false}) {
    return withRetry(
      () => guard(
        () => catalogCache.getOrLoadPublishers(
          () => _loadAll(includeDeleted: includeDeleted),
          includeDeleted: includeDeleted,
        ),
      ),
    );
  }

  @override
  Future<Publisher?> findById(int id) async {
    try {
      return await guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/publishers/$id',
        );
        return Publisher.fromJson(jsonMap(response.data));
      });
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<Publisher> create(Publisher publisher) {
    return guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/publishers',
        data: writeEntityBody(publisher.toJson(), isCreate: true),
      );
      catalogCache.invalidate();
      return Publisher.fromJson(jsonMap(response.data));
    });
  }

  @override
  Future<Publisher> update(Publisher publisher) {
    return guard(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        '/publishers/${publisher.id}',
        data: writeEntityBody(publisher.toJson(), isCreate: false),
      );
      catalogCache.invalidate();
      return Publisher.fromJson(jsonMap(response.data));
    });
  }

  @override
  Future<void> softDelete(int id) {
    return guard(() async {
      await _dio.delete<void>('/publishers/$id');
      catalogCache.invalidate();
    });
  }

  @override
  Future<void> hardDelete(int id) {
    return guard(() async {
      await _dio.delete<void>(
        '/publishers/$id',
        queryParameters: const {'hard': 'true'},
      );
      catalogCache.invalidate();
    });
  }

  @override
  Future<void> restore(int id) {
    return guard(() async {
      await _dio.post<void>('/publishers/$id/restore');
      catalogCache.invalidate();
    });
  }

  @override
  Future<int> deleteMany(List<int> ids) {
    return guard(() async {
      final response = await _dio.post<dynamic>(
        '/publishers/bulk-delete',
        data: {'ids': ids},
      );
      catalogCache.invalidate();
      return parseDeleteCount(response.data);
    });
  }
}
