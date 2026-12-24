import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Keeps whether the app asks who is there, on the device. Replaceable in
/// tests.
abstract interface class AppLockStore {
  /// Null when it was never decided.
  Future<bool?> load();
  Future<void> save(bool enabled);
}

class HiveAppLockStore implements AppLockStore {
  const HiveAppLockStore();

  static const _box = 'app_data';
  static const _key = 'app_lock';

  @override
  Future<bool?> load() async => (await Hive.openBox(_box)).get(_key) as bool?;

  @override
  Future<void> save(bool enabled) async =>
      (await Hive.openBox(_box)).put(_key, enabled);
}

// Declared by hand like themeModeStoreProvider.
final appLockStoreProvider = Provider<AppLockStore>(
  (ref) => const HiveAppLockStore(),
);
