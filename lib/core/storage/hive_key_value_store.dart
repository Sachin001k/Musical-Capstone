import 'package:hive_ce_flutter/hive_flutter.dart';

import 'key_value_store.dart';

/// Hive-backed implementation of [KeyValueStore]. One box per concern.
class HiveKeyValueStore implements KeyValueStore {
  HiveKeyValueStore(this._box);

  final Box<String> _box;

  static Future<void> initialise() => Hive.initFlutter();

  static Future<HiveKeyValueStore> open(String name) async =>
      HiveKeyValueStore(await Hive.openBox<String>(name));

  @override
  String? read(String key) => _box.get(key);

  @override
  Future<void> write(String key, String value) => _box.put(key, value);

  @override
  Future<void> delete(String key) => _box.delete(key);

  @override
  Iterable<String> get keys => _box.keys.cast<String>();
}
