import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../models/board_game.dart';
import '../models/board_game_query.dart';
import '../models/page_result.dart';
import 'board_game_repository.dart';
import 'json_list_store.dart';

class PersistentBoardGameRepository implements BoardGameRepository {
  final JsonListStore _store;
  final List<BoardGame> _games;
  int _nextId;

  String? get migrationMessage => _store.lastMigrationMessage;

  PersistentBoardGameRepository(SharedPreferences prefs)
      : _store = JsonListStore(prefs, 'board_games_v1'),
        _games = [],
        _nextId = 1 {
    final rows =
        _store.loadOrSeed(seedBoardGames.map((g) => g.toJson()).toList());
    _games.addAll(rows.map(BoardGame.fromJson));
    _nextId = _maxId(_games) + 1;
  }

  @override
  Future<PageResult<BoardGame>> find(
    BoardGameQuery q, {
    CancelToken? cancelToken,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));

    var rows = _games.where((g) => q.includeDeleted || !g.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows
          .where(
            (g) =>
                g.title.toLowerCase().contains(needle) ||
                g.sku.toLowerCase().contains(needle),
          )
          .toList();
    }

    if (q.genreId != null) {
      rows = rows.where((g) => g.genreIds.contains(q.genreId)).toList();
    }
    if (q.publisherId != null) {
      rows = rows.where((g) => g.publisherId == q.publisherId).toList();
    }
    if (q.designerId != null) {
      rows = rows.where((g) => g.designerIds.contains(q.designerId)).toList();
    }
    if (q.yearFrom != null) {
      rows = rows.where((g) => g.year >= q.yearFrom!).toList();
    }
    if (q.yearTo != null) {
      rows = rows.where((g) => g.year <= q.yearTo!).toList();
    }

    rows.sort((a, b) {
      final result = switch (q.sortField) {
        'year' => a.year.compareTo(b.year),
        'playTimeMinutes' => a.playTimeMinutes.compareTo(b.playTimeMinutes),
        'complexity' => a.complexity.compareTo(b.complexity),
        'stockAvailable' => a.stockAvailable.compareTo(b.stockAvailable),
        _ => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      };
      return q.sortAscending ? result : -result;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <BoardGame>[] : rows.sublist(from, to);

    return PageResult(
      items: items,
      page: q.page,
      size: q.size,
      total: total,
    );
  }

  @override
  Future<List<BoardGame>> findAll({bool includeDeleted = false}) async {
    return _games
        .where((g) => includeDeleted || !g.isDeleted)
        .toList(growable: false);
  }

  @override
  Future<BoardGame?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 120));
    for (final game in _games) {
      if (game.id == id) return game;
    }
    return null;
  }

  @override
  Future<bool> skuExists(String sku, {int? excludingId}) async {
    final normalized = sku.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    for (final game in _games) {
      if (excludingId != null && game.id == excludingId) continue;
      if (game.sku.trim().toLowerCase() == normalized) return true;
    }
    return false;
  }

  @override
  Future<int> countByPublisher(int publisherId) async {
    return _games
        .where((g) => !g.isDeleted && g.publisherId == publisherId)
        .length;
  }

  @override
  Future<BoardGame> create(BoardGame game) async {
    final created = BoardGame(
      id: _nextId++,
      title: game.title,
      sku: game.sku,
      year: game.year,
      minPlayers: game.minPlayers,
      maxPlayers: game.maxPlayers,
      playTimeMinutes: game.playTimeMinutes,
      ageFrom: game.ageFrom,
      complexity: game.complexity,
      publisherId: game.publisherId,
      genreIds: List<int>.from(game.genreIds),
      designerIds: List<int>.from(game.designerIds),
      stockTotal: game.stockTotal,
      stockAvailable: game.stockAvailable,
      deletedAt: game.deletedAt,
    );
    _games.add(created);
    await _persist();
    return created;
  }

  @override
  Future<BoardGame> update(BoardGame game) async {
    final i = _games.indexWhere((g) => g.id == game.id);
    if (i == -1) throw StateError('Игра ${game.id} не найдена');
    _games[i] = game;
    await _persist();
    return game;
  }

  @override
  Future<void> softDelete(int id) async {
    final i = _games.indexWhere((g) => g.id == id);
    if (i == -1) throw StateError('Игра $id не найдена');
    _games[i] = _games[i].copyWith(deletedAt: DateTime.now());
    await _persist();
  }

  @override
  Future<void> hardDelete(int id) async {
    _games.removeWhere((g) => g.id == id);
    await _persist();
  }

  @override
  Future<void> restore(int id) async {
    final i = _games.indexWhere((g) => g.id == id);
    if (i == -1) throw StateError('Игра $id не найдена');
    _games[i] = _games[i].copyWith(clearDeletedAt: true);
    await _persist();
  }

  @override
  Future<int> deleteMany(List<int> ids) async {
    var count = 0;
    for (final id in ids) {
      final i = _games.indexWhere((g) => g.id == id && !g.isDeleted);
      if (i != -1) {
        _games[i] = _games[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    if (count > 0) await _persist();
    return count;
  }

  Future<void> _persist() async {
    await _store.save(_games.map((g) => g.toJson()).toList());
  }

  static int _maxId(List<BoardGame> games) {
    var max = 0;
    for (final game in games) {
      if (game.id > max) max = game.id;
    }
    return max;
  }
}