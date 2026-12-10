import '../models/club_member.dart';
import '../models/club_member_query.dart';
import '../models/page_result.dart';

abstract interface class ClubMemberRepository {
  Future<PageResult<ClubMember>> find(ClubMemberQuery query);

  Future<List<ClubMember>> findAll({bool includeDeleted = false});

  Future<ClubMember?> findById(int id);

  Future<bool> emailExists(String email, {int? excludingId});

  Future<ClubMember> create(ClubMember member);

  Future<ClubMember> update(ClubMember member);

  Future<void> softDelete(int id);

  Future<void> hardDelete(int id);

  Future<void> restore(int id);

  Future<int> deleteMany(List<int> ids);
}
