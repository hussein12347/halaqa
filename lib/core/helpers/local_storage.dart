import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Low-level local storage API.
///
/// This class contains only reusable storage operations. Keep app-specific
/// methods such as getTeachersList() in LocalStorageHelper.
class LocalStorage {
  LocalStorage._();

  static Future<SharedPreferences> get _prefs async =>
      SharedPreferences.getInstance();

  // -------------------------------------------------------------------------
  // Primitive values
  // -------------------------------------------------------------------------

  static Future<void> saveString(String key, String value) async {
    final prefs = await _prefs;
    await prefs.setString(key, value);
  }

  static Future<String?> getString(String key) async {
    final prefs = await _prefs;
    return prefs.getString(key);
  }

  static Future<void> saveBool(String key, bool value) async {
    final prefs = await _prefs;
    await prefs.setBool(key, value);
  }

  static Future<bool?> getBool(String key) async {
    final prefs = await _prefs;
    return prefs.getBool(key);
  }

  static Future<void> saveInt(String key, int value) async {
    final prefs = await _prefs;
    await prefs.setInt(key, value);
  }

  static Future<int?> getInt(String key) async {
    final prefs = await _prefs;
    return prefs.getInt(key);
  }

  static Future<void> saveDouble(String key, double value) async {
    final prefs = await _prefs;
    await prefs.setDouble(key, value);
  }

  static Future<double?> getDouble(String key) async {
    final prefs = await _prefs;
    return prefs.getDouble(key);
  }

  static Future<void> saveStringList(String key, List<String> value) async {
    final prefs = await _prefs;
    await prefs.setStringList(key, value);
  }

  static Future<List<String>?> getStringList(String key) async {
    final prefs = await _prefs;
    return prefs.getStringList(key);
  }

  // -------------------------------------------------------------------------
  // JSON objects
  // -------------------------------------------------------------------------

  static Future<void> saveObject<T>({
    required String key,
    required T value,
    required Map<String, dynamic> Function(T value) toJson,
  }) async {
    final prefs = await _prefs;
    await prefs.setString(key, jsonEncode(toJson(value)));
  }

  static Future<T?> getObject<T>({
    required String key,
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    final prefs = await _prefs;
    final storedValue = prefs.getString(key);

    if (storedValue == null || storedValue.isEmpty) return null;

    final decodedValue = jsonDecode(storedValue);
    if (decodedValue is! Map) {
      throw FormatException('Stored data for "$key" is not a JSON object.');
    }

    return fromJson(Map<String, dynamic>.from(decodedValue));
  }

  // -------------------------------------------------------------------------
  // JSON lists
  // -------------------------------------------------------------------------

  static Future<void> saveList<T>({
    required String key,
    required List<T> values,
    required Map<String, dynamic> Function(T value) toJson,
  }) async {
    final prefs = await _prefs;
    final jsonList = values.map(toJson).toList();
    await prefs.setString(key, jsonEncode(jsonList));
  }

  static Future<List<T>> getList<T>({
    required String key,
    required T Function(Map<String, dynamic> json) fromJson,
  }) async {
    final prefs = await _prefs;
    final storedValue = prefs.getString(key);

    if (storedValue == null || storedValue.isEmpty) return <T>[];

    final decodedValue = jsonDecode(storedValue);
    if (decodedValue is! List) {
      throw FormatException('Stored data for "$key" is not a JSON list.');
    }

    return decodedValue.map<T>((item) {
      if (item is! Map) {
        throw FormatException('An item in "$key" is not a JSON object.');
      }
      return fromJson(Map<String, dynamic>.from(item));
    }).toList();
  }

  // -------------------------------------------------------------------------
  // General operations
  // -------------------------------------------------------------------------

  static Future<bool> containsKey(String key) async {
    final prefs = await _prefs;
    return prefs.containsKey(key);
  }

  static Future<void> remove(String key) async {
    final prefs = await _prefs;
    await prefs.remove(key);
  }

  static Future<void> clear() async {
    final prefs = await _prefs;
    await prefs.clear();
  }
}
