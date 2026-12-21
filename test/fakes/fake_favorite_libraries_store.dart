import 'package:open_statale/services/favorite_libraries_store.dart';

/// Keeps the starred libraries in memory.
class FakeFavoriteLibrariesStore implements FavoriteLibrariesStore {
  FakeFavoriteLibrariesStore([Set<int> ids = const {}]) : saved = {...ids};

  Set<int> saved;

  @override
  Future<Set<int>> load() async => {...saved};

  @override
  Future<void> save(Set<int> ids) async => saved = {...ids};
}
