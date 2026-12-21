import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Keeps the ids of the libraries the student starred, on the device.
/// Replaceable in tests.
abstract interface class FavoriteLibrariesStore {
  Future<Set<int>> load();
  Future<void> save(Set<int> ids);
}

class HiveFavoriteLibrariesStore implements FavoriteLibrariesStore {
  const HiveFavoriteLibrariesStore();

  static const _box = 'app_data';
  static const _key = 'favorite_libraries';

  @override
  Future<Set<int>> load() async {
    final value = (await Hive.openBox(_box)).get(_key);
    return {
      if (value is List)
        for (final id in value)
          if (id is int) id,
    };
  }

  @override
  Future<void> save(Set<int> ids) async =>
      (await Hive.openBox(_box)).put(_key, ids.toList()..sort());
}

// Declared by hand like recaptchaSolverProvider: no code generation needed.
final favoriteLibrariesStoreProvider = Provider<FavoriteLibrariesStore>(
  (ref) => const HiveFavoriteLibrariesStore(),
);
