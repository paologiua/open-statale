import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

/// Keeps on the device which page of www.unimi.it each course was matched
/// to, so it is looked for only once. Replaceable in tests.
abstract interface class CourseMatchStore {
  /// The URL of the page matched to [key], null if none.
  Future<String?> load(String key);
  Future<void> save(String key, String url);
  Future<void> remove(String key);
}

class HiveCourseMatchStore implements CourseMatchStore {
  const HiveCourseMatchStore();

  static const _box = 'course_matches';

  Future<Box<dynamic>> _open() => Hive.openBox(_box);

  @override
  Future<String?> load(String key) async {
    final value = (await _open()).get(key);
    return value is String ? value : null;
  }

  @override
  Future<void> save(String key, String url) async =>
      (await _open()).put(key, url);

  @override
  Future<void> remove(String key) async => (await _open()).delete(key);
}

// Declared by hand like favoriteLibrariesStoreProvider.
final courseMatchStoreProvider = Provider<CourseMatchStore>(
  (ref) => const HiveCourseMatchStore(),
);
