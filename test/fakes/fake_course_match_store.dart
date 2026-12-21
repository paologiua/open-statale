import 'package:open_statale/services/course_match_store.dart';

/// Keeps the matches in memory.
class FakeCourseMatchStore implements CourseMatchStore {
  FakeCourseMatchStore([Map<String, String>? matches])
    : matches = matches ?? {};

  final Map<String, String> matches;

  @override
  Future<String?> load(String key) async => matches[key];

  @override
  Future<void> save(String key, String url) async => matches[key] = url;

  @override
  Future<void> remove(String key) async => matches.remove(key);
}
