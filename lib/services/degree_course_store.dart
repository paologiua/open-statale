import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Keeps on the device which degree course each code is of ("F94" →
/// "Informatica (Classe LM-18)"). Replaceable in tests.
abstract interface class DegreeCourseStore {
  /// The degree courses by code, empty if none were saved.
  Future<Map<String, String>> load();
  Future<void> save(Map<String, String> degrees);
}

class HiveDegreeCourseStore implements DegreeCourseStore {
  const HiveDegreeCourseStore();

  static const _box = 'degree_courses';
  static const _key = 'by_code';

  @override
  Future<Map<String, String>> load() async {
    final value = (await Hive.openBox<dynamic>(_box)).get(_key);
    return value is Map ? value.cast<String, String>() : const {};
  }

  @override
  Future<void> save(Map<String, String> degrees) async =>
      (await Hive.openBox<dynamic>(_box)).put(_key, degrees);
}

// Declared by hand like courseMatchStoreProvider.
final degreeCourseStoreProvider = Provider<DegreeCourseStore>(
  (ref) => const HiveDegreeCourseStore(),
);
