final _emailRegExp = RegExp(
  r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
);

final _phoneRegExp = RegExp(r'^\+?[0-9][0-9\s\-()]{6,18}[0-9]$');

String? requiredText(String? value, {String fieldName = 'Поле'}) {
  if (value == null || value.trim().isEmpty) {
    return '$fieldName обязательно для заполнения';
  }
  return null;
}

String? maxLength(String? value, int max, {String fieldName = 'Поле'}) {
  if (value == null || value.isEmpty) return null;
  if (value.length > max) {
    return '$fieldName: не более $max символов';
  }
  return null;
}

String? minLength(String? value, int min, {String fieldName = 'Поле'}) {
  if (value == null || value.isEmpty) return null;
  if (value.length < min) {
    return '$fieldName: не менее $min символов';
  }
  return null;
}

String? intInRange(
  String? value,
  int min,
  int max, {
  String fieldName = 'Значение',
}) {
  if (value == null || value.trim().isEmpty) return null;
  final parsed = int.tryParse(value.trim());
  if (parsed == null) {
    return '$fieldName должно быть целым числом';
  }
  if (parsed < min || parsed > max) {
    return '$fieldName: допустимый диапазон $min–$max';
  }
  return null;
}

String? positiveInt(String? value, {String fieldName = 'Значение'}) {
  if (value == null || value.trim().isEmpty) return null;
  final parsed = int.tryParse(value.trim());
  if (parsed == null) {
    return '$fieldName должно быть целым числом';
  }
  if (parsed <= 0) {
    return '$fieldName должно быть больше нуля';
  }
  return null;
}

String? positiveNumber(String? value, {String fieldName = 'Значение'}) {
  if (value == null || value.trim().isEmpty) return null;
  final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
  if (parsed == null) {
    return '$fieldName должно быть числом';
  }
  if (parsed <= 0) {
    return '$fieldName должно быть больше нуля';
  }
  return null;
}

String? emailFormat(String? value, {String fieldName = 'E-mail'}) {
  if (value == null || value.trim().isEmpty) {
    return '$fieldName обязателен';
  }
  if (!_emailRegExp.hasMatch(value.trim())) {
    return 'Некорректный формат $fieldName';
  }
  return null;
}

String? yearInRange(
  String? value, {
  int min = 1900,
  int max = 2100,
  String fieldName = 'Год',
}) {
  return intInRange(value, min, max, fieldName: fieldName);
}

String? skuFormat(String? value, {String fieldName = 'Артикул'}) {
  final requiredError = requiredText(value, fieldName: fieldName);
  if (requiredError != null) return requiredError;
  return maxLength(value, 32, fieldName: fieldName);
}

String? phoneFormat(String? value, {String fieldName = 'Телефон'}) {
  if (value == null || value.trim().isEmpty) {
    return '$fieldName обязателен';
  }
  if (!_phoneRegExp.hasMatch(value.trim())) {
    return 'Некорректный формат $fieldName';
  }
  return null;
}

String? phoneOptional(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  return phoneFormat(value);
}

String? chainValidators(String? value, List<String? Function(String?)> checks) {
  for (final check in checks) {
    final err = check(value);
    if (err != null) return err;
  }
  return null;
}
