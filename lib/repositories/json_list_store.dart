import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/json_helpers.dart';

class JsonListStore {
  final SharedPreferences prefs;
  final String key;

  String? lastMigrationMessage;

  JsonListStore(this.prefs, this.key);

  List<Map<String, dynamic>> loadOrSeed(List<Map<String, dynamic>> seed) {
    lastMigrationMessage = null;
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) {
      return List<Map<String, dynamic>>.from(seed);
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw const FormatException('expected JSON array');
      }
      return decoded
          .map((row) => jsonMap(row))
          .toList(growable: true);
    } catch (_) {
      lastMigrationMessage =
          'Формат сохранённых данных изменился. Локальный каталог сброшен к начальным данным.';
      return List<Map<String, dynamic>>.from(seed);
    }
  }

  Future<void> save(List<Map<String, dynamic>> rows) async {
    await prefs.setString(key, jsonEncode(rows));
  }
}