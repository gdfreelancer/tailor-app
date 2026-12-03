import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PreferencesService {
  static const _storage = FlutterSecureStorage();
  static const _settingsKey = 'tailor_app_preferences_v1';

  Future<Map<String, dynamic>> readAll() async {
    final raw = await _storage.read(key: _settingsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<void> saveAll(Map<String, dynamic> values) async {
    final current = await readAll();
    current.addAll(values);
    await _storage.write(key: _settingsKey, value: jsonEncode(current));
  }

  Future<T?> read<T>(String key) async {
    final values = await readAll();
    final value = values[key];
    return value is T ? value : null;
  }

  Future<bool> isSetupComplete() async =>
      (await read<bool>('setupComplete')) ?? false;

  Future<void> completeSetup() => saveAll({'setupComplete': true});

  Future<void> resetSetup() async {
    final values = await readAll();
    values.remove('setupComplete');
    await _storage.write(key: _settingsKey, value: jsonEncode(values));
  }
}
