import 'package:dio/dio.dart';

import '../models/board_game.dart';
import '../models/board_game_query.dart';
import '../models/page_result.dart';

abstract interface class BoardGameRepository {
  Future<PageResult<BoardGame>> find(
    BoardGameQuery query, {
    CancelToken? cancelToken,
  });

  Future<List<BoardGame>> findAll({bool includeDeleted = false});

  Future<BoardGame?> findById(int id);

  Future<bool> skuExists(String sku, {int? excludingId});

  Future<int> countByPublisher(int publisherId);

  Future<BoardGame> create(BoardGame game);

  Future<BoardGame> update(BoardGame game);

  Future<void> softDelete(int id);

  Future<void> hardDelete(int id);

  Future<void> restore(int id);

  Future<int> deleteMany(List<int> ids);
}
