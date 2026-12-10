import '../models/designer.dart';
import '../models/designer_query.dart';
import '../models/page_result.dart';

abstract interface class DesignerRepository {
  Future<PageResult<Designer>> find(DesignerQuery query);

  Future<List<Designer>> findAll({bool includeDeleted = false});

  Future<Designer?> findById(int id);

  Future<bool> emailExists(String email, {int? excludingId});

  Future<Designer> create(Designer designer);

  Future<Designer> update(Designer designer);

  Future<void> softDelete(int id);

  Future<void> hardDelete(int id);

  Future<void> restore(int id);

  Future<int> deleteMany(List<int> ids);
}
