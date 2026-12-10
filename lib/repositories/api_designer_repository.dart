import 'package:dio/dio.dart';

import '../core/api_exceptions.dart';
import '../core/api_response.dart';
import '../core/catalog_cache.dart';
import '../core/retry.dart';
import '../models/designer.dart';
import '../models/designer_query.dart';
import '../models/json_helpers.dart';
import '../models/page_result.dart';
import 'designer_repository.dart';

class ApiDesignerRepository implements DesignerRepository {
  ApiDesignerRepository(this._dio);

  final Dio _dio;

  @override
  Future<PageResult<Designer>> find(DesignerQuery query) {
    return withRetry(
      () => guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/designers',
          queryParameters: query.toQueryParameters(),
        );
        return parsePageResult(response.data, Designer.fromJson);
      }),
    );
  }

  Future<List<Designer>> _loadAll({required bool includeDeleted}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/designers',
      queryParameters: {
        'page': '1',
        'size': '500',
        if (includeDeleted) 'includeDeleted': '1',
      },
    );
    return parsePageResult(response.data, Designer.fromJson).items;
  }

  @override
  Future<List<Designer>> findAll({bool includeDeleted = false}) {
    return withRetry(
      () => guard(
        () => catalogCache.getOrLoadDesigners(
          () => _loadAll(includeDeleted: includeDeleted),
          includeDeleted: includeDeleted,
        ),
      ),
    );
  }

  @override
  Future<Designer?> findById(int id) async {
    try {
      return await guard(() async {
        final response = await _dio.get<Map<String, dynamic>>('/designers/$id');
        return Designer.fromJson(jsonMap(response.data));
      });
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<bool> emailExists(String email, {int? excludingId}) {
    return guard(() async {
      final response = await _dio.get<dynamic>(
        '/designers/email-exists',
        queryParameters: {
          'email': email.trim(),
          if (excludingId != null) 'excludingId': '$excludingId',
        },
      );
      return parseExistsFlag(response.data);
    });
  }

  @override
  Future<Designer> create(Designer designer) {
    return guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/designers',
        data: writeEntityBody(designer.toJson(), isCreate: true),
      );
      catalogCache.invalidate();
      return Designer.fromJson(jsonMap(response.data));
    });
  }

  @override
  Future<Designer> update(Designer designer) {
    return guard(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        '/designers/${designer.id}',
        data: writeEntityBody(designer.toJson(), isCreate: false),
      );
      catalogCache.invalidate();
      return Designer.fromJson(jsonMap(response.data));
    });
  }

  @override
  Future<void> softDelete(int id) {
    return guard(() async {
      await _dio.delete<void>('/designers/$id');
      catalogCache.invalidate();
    });
  }

  @override
  Future<void> hardDelete(int id) {
    return guard(() async {
      await _dio.delete<void>(
        '/designers/$id',
        queryParameters: const {'hard': 'true'},
      );
      catalogCache.invalidate();
    });
  }

  @override
  Future<void> restore(int id) {
    return guard(() async {
      await _dio.post<void>('/designers/$id/restore');
      catalogCache.invalidate();
    });
  }

  @override
  Future<int> deleteMany(List<int> ids) {
    return guard(() async {
      final response = await _dio.post<dynamic>(
        '/designers/bulk-delete',
        data: {'ids': ids},
      );
      catalogCache.invalidate();
      return parseDeleteCount(response.data);
    });
  }
}
