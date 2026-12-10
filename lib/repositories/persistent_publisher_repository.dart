import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../models/page_result.dart';
import '../models/publisher.dart';
import '../models/publisher_query.dart';
import 'json_list_store.dart';
import 'publisher_repository.dart';

class PersistentPublisherRepository implements PublisherRepository {
  final JsonListStore _store;
  final List<Publisher> _publishers;
  int _nextId;

  String? get migrationMessage => _store.lastMigrationMessage;

  PersistentPublisherRepository(SharedPreferences prefs)
      : _store = JsonListStore(prefs, 'publishers_v1'),
        _publishers = [],
        _nextId = 1 {
    final rows =
        _store.loadOrSeed(seedPublishers.map((p) => p.toJson()).toList());
    _publishers.addAll(rows.map(Publisher.fromJson));
    _nextId = _maxId(_publishers) + 1;
  }

  @override
  Future<PageResult<Publisher>> find(PublisherQuery q) async {
    await Future.delayed(const Duration(milliseconds: 250));

    var rows =
        _publishers.where((p) => q.includeDeleted || !p.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows
          .where(
            (p) =>
                p.name.toLowerCase().contains(needle) ||
                p.country.toLowerCase().contains(needle),
          )
          .toList();
    }

    if (q.country != null && q.country!.trim().isNotEmpty) {
      final country = q.country!.trim().toLowerCase();
      rows = rows.where((p) => p.country.toLowerCase() == country).toList();
    }
    if (q.foundedFrom != null) {
      rows = rows.where((p) => p.foundedYear >= q.foundedFrom!).toList();
    }
    if (q.foundedTo != null) {
      rows = rows.where((p) => p.foundedYear <= q.foundedTo!).toList();
    }

    rows.sort((a, b) {
      final result = switch (q.sortField) {
        'country' => a.country.toLowerCase().compareTo(b.country.toLowerCase()),
        'foundedYear' => a.foundedYear.compareTo(b.foundedYear),
        'city' => a.city.toLowerCase().compareTo(b.city.toLowerCase()),
        _ => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      };
      return q.sortAscending ? result : -result;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <Publisher>[] : rows.sublist(from, to);

    return PageResult(
      items: items,
      page: q.page,
      size: q.size,
      total: total,
    );
  }

  @override
  Future<List<Publisher>> findAll({bool includeDeleted = false}) async {
    return _publishers
        .where((p) => includeDeleted || !p.isDeleted)
        .toList(growable: false);
  }

  @override
  Future<Publisher?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 120));
    for (final publisher in _publishers) {
      if (publisher.id == id) return publisher;
    }
    return null;
  }

  @override
  Future<Publisher> create(Publisher publisher) async {
    final created = Publisher(
      id: _nextId++,
      name: publisher.name,
      country: publisher.country,
      foundedYear: publisher.foundedYear,
      city: publisher.city,
      website: publisher.website,
      deletedAt: publisher.deletedAt,
    );
    _publishers.add(created);
    await _persist();
    return created;
  }

  @override
  Future<Publisher> update(Publisher publisher) async {
    final i = _publishers.indexWhere((p) => p.id == publisher.id);
    if (i == -1) throw StateError('Издательство ${publisher.id} не найдено');
    _publishers[i] = publisher;
    await _persist();
    return publisher;
  }

  @override
  Future<void> softDelete(int id) async {
    final i = _publishers.indexWhere((p) => p.id == id);
    if (i == -1) throw StateError('Издательство $id не найдено');
    _publishers[i] = _publishers[i].copyWith(deletedAt: DateTime.now());
    await _persist();
  }

  @override
  Future<void> hardDelete(int id) async {
    _publishers.removeWhere((p) => p.id == id);
    await _persist();
  }

  @override
  Future<void> restore(int id) async {
    final i = _publishers.indexWhere((p) => p.id == id);
    if (i == -1) throw StateError('Издательство $id не найдено');
    _publishers[i] = _publishers[i].copyWith(clearDeletedAt: true);
    await _persist();
  }

  @override
  Future<int> deleteMany(List<int> ids) async {
    var count = 0;
    for (final id in ids) {
      final i = _publishers.indexWhere((p) => p.id == id && !p.isDeleted);
      if (i != -1) {
        _publishers[i] = _publishers[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    if (count > 0) await _persist();
    return count;
  }

  Future<void> _persist() async {
    await _store.save(_publishers.map((p) => p.toJson()).toList());
  }

  static int _maxId(List<Publisher> rows) {
    var max = 0;
    for (final row in rows) {
      if (row.id > max) max = row.id;
    }
    return max;
  }
}