import '../models/json_helpers.dart';
import '../models/page_result.dart';

PageResult<T> parsePageResult<T>(
  dynamic data,
  T Function(Map<String, dynamic>) fromJson,
) {
  final map = data is Map<String, dynamic> ? data : jsonMap(data);
  final itemsRaw = map['items'];
  final items = <T>[];
  if (itemsRaw is List) {
    for (final item in itemsRaw) {
      items.add(fromJson(jsonMap(item)));
    }
  }
  return PageResult(
    items: items,
    page: jsonInt(map['page'], fallback: 1),
    size: jsonInt(map['size'], fallback: 10),
    total: jsonInt(map['total']),
  );
}

Map<String, dynamic> writeEntityBody(
  Map<String, dynamic> json, {
  required bool isCreate,
}) {
  final copy = Map<String, dynamic>.from(json);
  if (isCreate) {
    copy.remove('id');
  }
  copy.remove('deletedAt');
  return copy;
}

int parseDeleteCount(dynamic data) {
  if (data is int) return data;
  if (data is Map) {
    final map = data.map((key, value) => MapEntry(key.toString(), value));
    return jsonInt(map['count'] ?? map['deleted'] ?? map['affected']);
  }
  return 0;
}

bool parseExistsFlag(dynamic data) {
  if (data is bool) return data;
  if (data is Map) {
    final map = data.map((key, value) => MapEntry(key.toString(), value));
    final exists = map['exists'];
    if (exists is bool) return exists;
    if (exists != null) return exists.toString() == 'true';
  }
  return false;
}

int parseCountValue(dynamic data) {
  if (data is int) return data;
  if (data is Map) {
    final map = data.map((key, value) => MapEntry(key.toString(), value));
    return jsonInt(map['count']);
  }
  return 0;
}
