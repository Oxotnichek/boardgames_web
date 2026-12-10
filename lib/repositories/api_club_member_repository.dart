import 'package:dio/dio.dart';

import '../core/api_exceptions.dart';
import '../core/api_response.dart';
import '../core/retry.dart';
import '../models/club_member.dart';
import '../models/club_member_query.dart';
import '../models/json_helpers.dart';
import '../models/page_result.dart';
import 'club_member_repository.dart';

class ApiClubMemberRepository implements ClubMemberRepository {
  ApiClubMemberRepository(this._dio);

  final Dio _dio;

  @override
  Future<PageResult<ClubMember>> find(ClubMemberQuery query) {
    return withRetry(
      () => guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/members',
          queryParameters: query.toQueryParameters(),
        );
        return parsePageResult(response.data, ClubMember.fromJson);
      }),
    );
  }

  @override
  Future<List<ClubMember>> findAll({bool includeDeleted = false}) {
    return withRetry(
      () => guard(() async {
        final response = await _dio.get<Map<String, dynamic>>(
          '/members',
          queryParameters: {
            'page': '1',
            'size': '500',
            if (includeDeleted) 'includeDeleted': '1',
          },
        );
        return parsePageResult(response.data, ClubMember.fromJson).items;
      }),
    );
  }

  @override
  Future<ClubMember?> findById(int id) async {
    try {
      return await guard(() async {
        final response = await _dio.get<Map<String, dynamic>>('/members/$id');
        return ClubMember.fromJson(jsonMap(response.data));
      });
    } on NotFoundException {
      return null;
    }
  }

  @override
  Future<bool> emailExists(String email, {int? excludingId}) {
    return guard(() async {
      final response = await _dio.get<dynamic>(
        '/members/email-exists',
        queryParameters: {
          'email': email.trim(),
          if (excludingId != null) 'excludingId': '$excludingId',
        },
      );
      return parseExistsFlag(response.data);
    });
  }

  @override
  Future<ClubMember> create(ClubMember member) {
    return guard(() async {
      final response = await _dio.post<Map<String, dynamic>>(
        '/members',
        data: writeEntityBody(member.toJson(), isCreate: true),
      );
      return ClubMember.fromJson(jsonMap(response.data));
    });
  }

  @override
  Future<ClubMember> update(ClubMember member) {
    return guard(() async {
      final response = await _dio.put<Map<String, dynamic>>(
        '/members/${member.id}',
        data: writeEntityBody(member.toJson(), isCreate: false),
      );
      return ClubMember.fromJson(jsonMap(response.data));
    });
  }

  @override
  Future<void> softDelete(int id) {
    return guard(() async {
      await _dio.delete<void>('/members/$id');
    });
  }

  @override
  Future<void> hardDelete(int id) {
    return guard(() async {
      await _dio.delete<void>(
        '/members/$id',
        queryParameters: const {'hard': 'true'},
      );
    });
  }

  @override
  Future<void> restore(int id) {
    return guard(() async {
      await _dio.post<void>('/members/$id/restore');
    });
  }

  @override
  Future<int> deleteMany(List<int> ids) {
    return guard(() async {
      final response = await _dio.post<dynamic>(
        '/members/bulk-delete',
        data: {'ids': ids},
      );
      return parseDeleteCount(response.data);
    });
  }
}
