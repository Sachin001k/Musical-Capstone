import 'dart:convert';

/// Tiny storage abstraction (Dependency Inversion): features depend on this
/// interface, not on Hive. Tests use [InMemoryKeyValueStore].
abstract interface class KeyValueStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Iterable<String> get keys;
}

/// JSON helpers so callers never repeat encode/decode boilerplate.
extension JsonKeyValueStore on KeyValueStore {
  Map<String, dynamic>? readJson(String key) {
    final raw = read(key);
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  List<dynamic>? readJsonList(String key) {
    final raw = read(key);
    return raw == null ? null : jsonDecode(raw) as List<dynamic>;
  }

  Future<void> writeJson(String key, Object value) =>
      write(key, jsonEncode(value));
}

class InMemoryKeyValueStore implements KeyValueStore {
  final _data = <String, String>{};

  @override
  String? read(String key) => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Iterable<String> get keys => _data.keys;
}
