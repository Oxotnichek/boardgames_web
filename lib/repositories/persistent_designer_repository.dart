import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../models/designer.dart';
import '../models/designer_query.dart';
import '../models/page_result.dart';
import 'designer_repository.dart';
import 'json_list_store.dart';

class PersistentDesignerRepository implements DesignerRepository {
  final JsonListStore _store;
  final List<Designer> _designers;
  int _nextId;

  String? get migrationMessage => _store.lastMigrationMessage;

  PersistentDesignerRepository(SharedPreferences prefs)
      : _store = JsonListStore(prefs, 'designers_v1'),
        _designers = [],
        _nextId = 1 {
    final rows =
        _store.loadOrSeed(seedDesigners.map((d) => d.toJson()).toList());
    _designers.addAll(rows.map(Designer.fromJson));
    _nextId = _maxId(_designers) + 1;
  }

  @override
  Future<PageResult<Designer>> find(DesignerQuery q) async {
    await Future.delayed(const Duration(milliseconds: 250));

    var rows =
        _designers.where((d) => q.includeDeleted || !d.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows
          .where(
            (d) =>
                d.firstName.toLowerCase().contains(needle) ||
                d.lastName.toLowerCase().contains(needle) ||
                d.email.toLowerCase().contains(needle) ||
                d.bio.toLowerCase().contains(needle),
          )
          .toList();
    }

    if (q.country != null && q.country!.trim().isNotEmpty) {
      final country = q.country!.trim().toLowerCase();
      rows = rows.where((d) => d.country.toLowerCase() == country).toList();
    }

    rows.sort((a, b) {
      final result = switch (q.sortField) {
        'firstName' =>
          a.firstName.toLowerCase().compareTo(b.firstName.toLowerCase()),
        'country' => a.country.toLowerCase().compareTo(b.country.toLowerCase()),
        'email' => a.email.toLowerCase().compareTo(b.email.toLowerCase()),
        _ => a.lastName.toLowerCase().compareTo(b.lastName.toLowerCase()),
      };
      return q.sortAscending ? result : -result;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <Designer>[] : rows.sublist(from, to);

    return PageResult(
      items: items,
      page: q.page,
      size: q.size,
      total: total,
    );
  }

  @override
  Future<List<Designer>> findAll({bool includeDeleted = false}) async {
    return _designers
        .where((d) => includeDeleted || !d.isDeleted)
        .toList(growable: false);
  }

  @override
  Future<Designer?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 120));
    for (final designer in _designers) {
      if (designer.id == id) return designer;
    }
    return null;
  }

  @override
  Future<bool> emailExists(String email, {int? excludingId}) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    for (final designer in _designers) {
      if (excludingId != null && designer.id == excludingId) continue;
      if (designer.email.trim().toLowerCase() == normalized) return true;
    }
    return false;
  }

  @override
  Future<Designer> create(Designer designer) async {
    final created = Designer(
      id: _nextId++,
      firstName: designer.firstName,
      lastName: designer.lastName,
      country: designer.country,
      email: designer.email,
      bio: designer.bio,
      deletedAt: designer.deletedAt,
    );
    _designers.add(created);
    await _persist();
    return created;
  }

  @override
  Future<Designer> update(Designer designer) async {
    final i = _designers.indexWhere((d) => d.id == designer.id);
    if (i == -1) throw StateError('Дизайнер ${designer.id} не найден');
    _designers[i] = designer;
    await _persist();
    return designer;
  }

  @override
  Future<void> softDelete(int id) async {
    final i = _designers.indexWhere((d) => d.id == id);
    if (i == -1) throw StateError('Дизайнер $id не найден');
    _designers[i] = _designers[i].copyWith(deletedAt: DateTime.now());
    await _persist();
  }

  @override
  Future<void> hardDelete(int id) async {
    _designers.removeWhere((d) => d.id == id);
    await _persist();
  }

  @override
  Future<void> restore(int id) async {
    final i = _designers.indexWhere((d) => d.id == id);
    if (i == -1) throw StateError('Дизайнер $id не найден');
    _designers[i] = _designers[i].copyWith(clearDeletedAt: true);
    await _persist();
  }

  @override
  Future<int> deleteMany(List<int> ids) async {
    var count = 0;
    for (final id in ids) {
      final i = _designers.indexWhere((d) => d.id == id && !d.isDeleted);
      if (i != -1) {
        _designers[i] = _designers[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    if (count > 0) await _persist();
    return count;
  }

  Future<void> _persist() async {
    await _store.save(_designers.map((d) => d.toJson()).toList());
  }

  static int _maxId(List<Designer> rows) {
    var max = 0;
    for (final row in rows) {
      if (row.id > max) max = row.id;
    }
    return max;
  }
}