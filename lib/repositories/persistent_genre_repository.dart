import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../models/genre.dart';
import '../models/genre_query.dart';
import '../models/page_result.dart';
import 'genre_repository.dart';
import 'json_list_store.dart';

class PersistentGenreRepository implements GenreRepository {
  final JsonListStore _store;
  final List<Genre> _genres;
  int _nextId;

  String? get migrationMessage => _store.lastMigrationMessage;

  PersistentGenreRepository(SharedPreferences prefs)
      : _store = JsonListStore(prefs, 'genres_v1'),
        _genres = [],
        _nextId = 1 {
    final rows = _store.loadOrSeed(seedGenres.map((g) => g.toJson()).toList());
    _genres.addAll(rows.map(Genre.fromJson));
    _nextId = _maxId(_genres) + 1;
  }

  @override
  Future<PageResult<Genre>> find(GenreQuery q) async {
    await Future.delayed(const Duration(milliseconds: 250));

    var rows = _genres.where((g) => q.includeDeleted || !g.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows
          .where(
            (g) =>
                g.name.toLowerCase().contains(needle) ||
                g.description.toLowerCase().contains(needle),
          )
          .toList();
    }

    rows.sort((a, b) {
      final result = switch (q.sortField) {
        'description' =>
          a.description.toLowerCase().compareTo(b.description.toLowerCase()),
        _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      };
      return q.sortAscending ? result : -result;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <Genre>[] : rows.sublist(from, to);

    return PageResult(
      items: items,
      page: q.page,
      size: q.size,
      total: total,
    );
  }

  @override
  Future<List<Genre>> findAll({bool includeDeleted = false}) async {
    return _genres
        .where((g) => includeDeleted || !g.isDeleted)
        .toList(growable: false);
  }

  @override
  Future<Genre?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 120));
    for (final genre in _genres) {
      if (genre.id == id) return genre;
    }
    return null;
  }

  @override
  Future<Genre> create(Genre genre) async {
    final created = Genre(
      id: _nextId++,
      name: genre.name,
      description: genre.description,
      deletedAt: genre.deletedAt,
    );
    _genres.add(created);
    await _persist();
    return created;
  }

  @override
  Future<Genre> update(Genre genre) async {
    final i = _genres.indexWhere((g) => g.id == genre.id);
    if (i == -1) throw StateError('Жанр ${genre.id} не найден');
    _genres[i] = genre;
    await _persist();
    return genre;
  }

  @override
  Future<void> softDelete(int id) async {
    final i = _genres.indexWhere((g) => g.id == id);
    if (i == -1) throw StateError('Жанр $id не найден');
    _genres[i] = _genres[i].copyWith(deletedAt: DateTime.now());
    await _persist();
  }

  @override
  Future<void> hardDelete(int id) async {
    _genres.removeWhere((g) => g.id == id);
    await _persist();
  }

  @override
  Future<void> restore(int id) async {
    final i = _genres.indexWhere((g) => g.id == id);
    if (i == -1) throw StateError('Жанр $id не найден');
    _genres[i] = _genres[i].copyWith(clearDeletedAt: true);
    await _persist();
  }

  @override
  Future<int> deleteMany(List<int> ids) async {
    var count = 0;
    for (final id in ids) {
      final i = _genres.indexWhere((g) => g.id == id && !g.isDeleted);
      if (i != -1) {
        _genres[i] = _genres[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    if (count > 0) await _persist();
    return count;
  }

  Future<void> _persist() async {
    await _store.save(_genres.map((g) => g.toJson()).toList());
  }

  static int _maxId(List<Genre> rows) {
    var max = 0;
    for (final row in rows) {
      if (row.id > max) max = row.id;
    }
    return max;
  }
}