import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_data.dart';
import '../models/club_member.dart';
import '../models/club_member_query.dart';
import '../models/page_result.dart';
import 'club_member_repository.dart';
import 'json_list_store.dart';

class PersistentClubMemberRepository implements ClubMemberRepository {
  final JsonListStore _store;
  final List<ClubMember> _members;
  int _nextId;

  String? get migrationMessage => _store.lastMigrationMessage;

  PersistentClubMemberRepository(SharedPreferences prefs)
      : _store = JsonListStore(prefs, 'club_members_v1'),
        _members = [],
        _nextId = 1 {
    final rows =
        _store.loadOrSeed(seedClubMembers.map((m) => m.toJson()).toList());
    _members.addAll(rows.map(ClubMember.fromJson));
    _nextId = _maxId(_members) + 1;
  }

  @override
  Future<PageResult<ClubMember>> find(ClubMemberQuery q) async {
    await Future.delayed(const Duration(milliseconds: 250));

    var rows = _members.where((m) => q.includeDeleted || !m.isDeleted).toList();

    if (q.search.trim().isNotEmpty) {
      final needle = q.search.trim().toLowerCase();
      rows = rows
          .where(
            (m) =>
                m.firstName.toLowerCase().contains(needle) ||
                m.lastName.toLowerCase().contains(needle) ||
                m.email.toLowerCase().contains(needle) ||
                m.phone.toLowerCase().contains(needle) ||
                m.card.number.toLowerCase().contains(needle),
          )
          .toList();
    }

    if (q.cardStatus != null && q.cardStatus!.trim().isNotEmpty) {
      final status = q.cardStatus!.trim().toLowerCase();
      rows = rows.where((m) => m.card.status.toLowerCase() == status).toList();
    }

    rows.sort((a, b) {
      final result = switch (q.sortField) {
        'firstName' =>
          a.firstName.toLowerCase().compareTo(b.firstName.toLowerCase()),
        'email' => a.email.toLowerCase().compareTo(b.email.toLowerCase()),
        'cardStatus' => a.card.status.compareTo(b.card.status),
        _ => a.lastName.toLowerCase().compareTo(b.lastName.toLowerCase()),
      };
      return q.sortAscending ? result : -result;
    });

    final total = rows.length;
    final from = (q.page - 1) * q.size;
    final to = (from + q.size) > total ? total : (from + q.size);
    final items = from >= total ? <ClubMember>[] : rows.sublist(from, to);

    return PageResult(
      items: items,
      page: q.page,
      size: q.size,
      total: total,
    );
  }

  @override
  Future<List<ClubMember>> findAll({bool includeDeleted = false}) async {
    return _members
        .where((m) => includeDeleted || !m.isDeleted)
        .toList(growable: false);
  }

  @override
  Future<ClubMember?> findById(int id) async {
    await Future.delayed(const Duration(milliseconds: 120));
    for (final member in _members) {
      if (member.id == id) return member;
    }
    return null;
  }

  @override
  Future<bool> emailExists(String email, {int? excludingId}) async {
    final normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    for (final member in _members) {
      if (excludingId != null && member.id == excludingId) continue;
      if (member.email.trim().toLowerCase() == normalized) return true;
    }
    return false;
  }

  @override
  Future<ClubMember> create(ClubMember member) async {
    final created = ClubMember(
      id: _nextId++,
      firstName: member.firstName,
      lastName: member.lastName,
      email: member.email,
      phone: member.phone,
      card: member.card,
      deletedAt: member.deletedAt,
    );
    _members.add(created);
    await _persist();
    return created;
  }

  @override
  Future<ClubMember> update(ClubMember member) async {
    final i = _members.indexWhere((m) => m.id == member.id);
    if (i == -1) throw StateError('Участник ${member.id} не найден');
    _members[i] = member;
    await _persist();
    return member;
  }

  @override
  Future<void> softDelete(int id) async {
    final i = _members.indexWhere((m) => m.id == id);
    if (i == -1) throw StateError('Участник $id не найден');
    _members[i] = _members[i].copyWith(deletedAt: DateTime.now());
    await _persist();
  }

  @override
  Future<void> hardDelete(int id) async {
    _members.removeWhere((m) => m.id == id);
    await _persist();
  }

  @override
  Future<void> restore(int id) async {
    final i = _members.indexWhere((m) => m.id == id);
    if (i == -1) throw StateError('Участник $id не найден');
    _members[i] = _members[i].copyWith(clearDeletedAt: true);
    await _persist();
  }

  @override
  Future<int> deleteMany(List<int> ids) async {
    var count = 0;
    for (final id in ids) {
      final i = _members.indexWhere((m) => m.id == id && !m.isDeleted);
      if (i != -1) {
        _members[i] = _members[i].copyWith(deletedAt: DateTime.now());
        count++;
      }
    }
    if (count > 0) await _persist();
    return count;
  }

  Future<void> _persist() async {
    await _store.save(_members.map((m) => m.toJson()).toList());
  }

  static int _maxId(List<ClubMember> rows) {
    var max = 0;
    for (final row in rows) {
      if (row.id > max) max = row.id;
    }
    return max;
  }
}