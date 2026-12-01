import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'key_value_store.dart';

/// Names of the local boxes. Each feature owns one box (single responsibility).
enum StoreName { settings, catalog, downloads, favourites, outbox, playback }

/// Overridden in main.dart with the opened Hive boxes; in tests with
/// in-memory stores.
final storesProvider = Provider<Map<StoreName, KeyValueStore>>(
  (ref) =>
      throw UnimplementedError('storesProvider must be overridden in main()'),
);

final storeProvider = Provider.family<KeyValueStore, StoreName>(
  (ref, name) => ref.watch(storesProvider)[name]!,
);
