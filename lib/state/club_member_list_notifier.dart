import 'package:flutter/foundation.dart';

import '../core/api_exceptions.dart';
import '../core/api_messages.dart';
import '../models/club_member.dart';
import '../models/club_member_query.dart';
import '../models/page_result.dart';
import '../repositories/club_member_repository.dart';
import 'load_status.dart';

class ClubMemberListNotifier extends ChangeNotifier {
  ClubMemberListNotifier(this._repository);

  final ClubMemberRepository _repository;

  ClubMemberQuery _query = const ClubMemberQuery();
  PageResult<ClubMember> _result = PageResult.empty();
  LoadStatus _status = LoadStatus.idle;
  String? _error;
  final Set<int> _selected = {};

  ClubMemberQuery get query => _query;
  PageResult<ClubMember> get result => _result;
  LoadStatus get status => _status;
  String? get error => _error;
  Set<int> get selected => Set.unmodifiable(_selected);
  bool get hasSelection => _selected.isNotEmpty;

  Future<void> load() async {
    _status = LoadStatus.loading;
    _error = null;
    notifyListeners();

    try {
      _result = await _repository.find(_query);
      _status = LoadStatus.success;
    } on CancelledException {
      return;
    } on ApiException catch (e) {
      _error = apiLoadErrorMessage(e, entity: 'участников');
      _status = LoadStatus.error;
    } catch (e) {
      _error = 'Не удалось загрузить список: $e';
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> applyQuery(ClubMemberQuery next) async {
    _query = next;
    _selected.clear();
    await load();
  }

  void toggleSelection(int id) {
    if (_selected.contains(id)) {
      _selected.remove(id);
    } else {
      _selected.add(id);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selected.clear();
    notifyListeners();
  }

  Future<void> deleteSelected() async {
    await _repository.deleteMany(_selected.toList());
    _selected.clear();
    await load();
  }

  Future<void> softDelete(int id) async {
    await _repository.softDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> hardDelete(int id) async {
    await _repository.hardDelete(id);
    _selected.remove(id);
    await load();
  }

  Future<void> restore(int id) async {
    await _repository.restore(id);
    await load();
  }

  Future<void> simulateError() async {
    _status = LoadStatus.loading;
    _error = null;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));
    _error = 'Симулированная ошибка загрузки участников';
    _status = LoadStatus.error;
    notifyListeners();
  }
}
