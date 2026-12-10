import 'package:dio/dio.dart';

import '../core/api_exceptions.dart';
import '../core/api_response.dart';
import '../core/retry.dart';
import '../models/board_game.dart';
import '../models/board_game_query.dart';
import '../models/json_helpers.dart';
import '../models/page_result.dart';
import 'board_game_repository.dart';

class ApiBoardGameRepository implements BoardGameRepository {
  ApiBoardGameRepository(this._dio);

  final Dio _dio;
  CancelToken? _pendingFindToken;

  void cancelPendingFind() {
    _pendingFindToken?.cancel();
    _pendingFindToken = null;
  }

  @override
  Future<PageResult<BoardGame>> find(
    BoardGameQuery query, {
    CancelToken? cancelToken,
  }) {
    final token = cancelToken ?? CancelToken();
    if (cancelToken == null) {
      _pendingFindToken?.cancel();
      _pendingFindToken = token;
    }
    return withRetry(
      () => guard(() async {
        try {
          final response = await _dio.get<Map<String, dynamic>>(
            '/games',
            queryParameters: query.toQueryParameters(),
            cancelToken: token,
          );
          return parsePageResult(response.data, BoardGame.fromJson);
        } finally {
          if (identical(_pendingFindToken, token)) {
            _pendingFindToken = null;
          }
        }
      }),
    );
  }

  @override
  Future<List<BoardGame>> findAll({bool includeDeleted = false}) {
    return withRetry(
      () => guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/games',
          queryParameters: {
            'page': '1',
            'size': '500',
            if (includeDeleted) 'includeDeleted': '1',
          },
        );
        return parsePageResult(response.data, BoardGame.fromJson).items;
      }),
    );
  }

  @override
  Future<BoardGame?> findById(int id) async {
    try {
      return await guard(() async {
        final response = await _dio.get<Map<String, dynamic>>('/games/$id');
        return BoardGame.fromJson(jsonMap(response.data));
      });
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<bool> skuExists(String sku, {int? excludingId}) {
    return guard(() async {
      final response = await _dio.get<dynamic>(
        '/games/sku-exists',
        queryParameters: {
          'sku': sku.trim(),
          if (excludingId != null) 'excludingId': '$excludingId',
        },
      );
      return parseExistsFlag(response.data);
    });
  }

  @override
  Future<int> countByPublisher(int publisherId) {
    return guard(() async {
      final response = await _dio.get<dynamic>(
        '/publishers/$publisherId/games-count',
      );
      return parseCountValue(response.data);
    });
  }

  @override
  Future<BoardGame> create(BoardGame game) {
    return guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/games',
        data: writeEntityBody(game.toJson(), isCreate: true),
      );
      return BoardGame.fromJson(jsonMap(response.data));
    });
  }

  @override
  Future<BoardGame> update(BoardGame game) {
    return guard(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        '/games/${game.id}',
        data: writeEntityBody(game.toJson(), isCreate: false),
      );
      return BoardGame.fromJson(jsonMap(response.data));
    });
  }

  @override
  Future<void> softDelete(int id) {
    return guard(() async {
      await _dio.delete<void>('/games/$id');
    });
  }

  @override
  Future<void> hardDelete(int id) {
    return guard(() async {
      await _dio.delete<void>(
        '/games/$id',
        queryParameters: const {'hard': 'true'},
      );
    });
  }

  @override
  Future<void> restore(int id) {
    return guard(() async {
      await _dio.post<void>('/games/$id/restore');
    });
  }

  @override
  Future<int> deleteMany(List<int> ids) {
    return guard(() async {
      final response = await _dio.post<dynamic>(
        '/games/bulk-delete',
        data: {'ids': ids},
      );
      return parseDeleteCount(response.data);
    });
  }
}
