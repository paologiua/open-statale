import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:open_statale/models/timetable.dart';

/// Keeps on the device the courses the student added to or hid from the
/// timetable, and the last catalog and lessons downloaded. Replaceable in
/// tests.
abstract interface class TimetableStore {
  Future<TimetableSelection> loadSelection();
  Future<void> saveSelection(TimetableSelection selection);

  /// The catalog of courses and when it was saved, null if never saved.
  Future<({List<TimetableCourse> courses, DateTime savedAt})?> loadCatalog();
  Future<void> saveCatalog(List<TimetableCourse> courses);

  /// The last lessons downloaded, null if none.
  Future<List<Lesson>?> loadLessons();
  Future<void> saveLessons(List<Lesson> lessons);
  Future<void> clearLessons();
}

class HiveTimetableStore implements TimetableStore {
  const HiveTimetableStore();

  static const _box = 'app_data';
  static const _selectionKey = 'timetable_selection';
  static const _catalogKey = 'timetable_catalog';
  static const _lessonsKey = 'timetable_lessons';

  Future<Box<dynamic>> _open() => Hive.openBox(_box);

  @override
  Future<TimetableSelection> loadSelection() async {
    final value = (await _open()).get(_selectionKey);
    if (value is! Map) return const TimetableSelection();
    final extra = value['extra'];
    final hidden = value['hidden'];
    return TimetableSelection(
      extra: [
        if (extra is List)
          for (final c in extra)
            if (c is Map) TimetableCourse.fromJson(c.cast<String, Object?>()),
      ],
      hidden: {
        if (hidden is List)
          for (final id in hidden)
            if (id is String) id,
      },
    );
  }

  @override
  Future<void> saveSelection(TimetableSelection selection) async =>
      (await _open()).put(_selectionKey, {
        'extra': [for (final c in selection.extra) c.toJson()],
        'hidden': selection.hidden.toList()..sort(),
      });

  @override
  Future<({List<TimetableCourse> courses, DateTime savedAt})?>
  loadCatalog() async {
    final value = (await _open()).get(_catalogKey);
    if (value is! Map) return null;
    final courses = value['courses'];
    final savedAt = value['savedAt'];
    if (courses is! List || savedAt is! int) return null;
    return (
      courses: [
        for (final c in courses)
          if (c is Map) TimetableCourse.fromJson(c.cast<String, Object?>()),
      ],
      savedAt: DateTime.fromMillisecondsSinceEpoch(savedAt),
    );
  }

  @override
  Future<void> saveCatalog(List<TimetableCourse> courses) async =>
      (await _open()).put(_catalogKey, {
        'courses': [for (final c in courses) c.toJson()],
        'savedAt': DateTime.now().millisecondsSinceEpoch,
      });

  @override
  Future<List<Lesson>?> loadLessons() async {
    final value = (await _open()).get(_lessonsKey);
    if (value is! List) return null;
    return [
      for (final l in value)
        if (l is Map) Lesson.fromJson(l.cast<String, Object?>()),
    ];
  }

  @override
  Future<void> saveLessons(List<Lesson> lessons) async =>
      (await _open()).put(_lessonsKey, [for (final l in lessons) l.toJson()]);

  @override
  Future<void> clearLessons() async => (await _open()).delete(_lessonsKey);
}

// Declared by hand like favoriteLibrariesStoreProvider.
final timetableStoreProvider = Provider<TimetableStore>(
  (ref) => const HiveTimetableStore(),
);
