import 'package:material_ui/material_ui.dart';

import '../core/api_exceptions.dart';

void showApiSaveError(BuildContext context, Object error) {
  final message = switch (error) {
    ConflictException(:final message) => message,
    ApiException() => error.toString(),
    _ => 'Ошибка сохранения: $error',
  };
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}

String? mergeFieldError(String field, Map<String, String> serverErrors) {
  final value = serverErrors[field];
  if (value == null || value.isEmpty) return null;
  return value;
}