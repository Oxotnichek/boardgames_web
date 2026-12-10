import '../models/board_game.dart';
import '../models/board_game_query.dart';
import '../models/page_result.dart';

abstract interface class BoardGameRepository {
  Future<PageResult<BoardGame>> find(BoardGameQuery query);

  Future<BoardGame?> findById(int id);

  Future<BoardGame> create(BoardGame game);

  Future<BoardGame> update(BoardGame game);

  Future<void> softDelete(int id);

  Future<void> hardDelete(int id);

  Future<void> restore(int id);

  Future<int> deleteMany(List<int> ids);
}
