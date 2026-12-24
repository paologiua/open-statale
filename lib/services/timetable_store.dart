import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:open_statale/models/timetable.dart';

/// Keeps on the device the courses each student added to or hid from the
/// timetable, and the last catalog and lessons downloaded. Replaceable in
/// tests.
abstract interface class TimetableStore {
  /// The choices of the student with matriculation number [student].
  Future<TimetableSelection> loadSelection(String student);
  Future<void> saveSelection(String student, TimetableSelection selection);

  /// The catalog of courses and when it was saved, null if never saved.
  Future<({List<TimetableCourse> courses, DateTime savedAt})?> loadCatalog();
  Future<void> saveCatalog(List<TimetableCourse> courses);

  /// The last lessons downloaded, null if none.
  Future<List<Lesson>?> loadLessons();
  Future<void> saveLessons(List<Lesson> lessons);

  /// The matriculation number of the student logged in, null if not known.
  Future<String?> loadStudent();
  Future<void> saveStudent(String student);

  /// Forgets who is logged in and their lessons. The selections stay.
  Future<void> forgetStudent();
}

class HiveTimetableStore implements TimetableStore {
  const HiveTimetableStore();

  static const _box = 'app_data';

  /// Followed by the student. Alone it is the selection saved when there was
  /// one for the whole device.
  static const _selectionKey = 'timetable_selection';
  static const _catalogKey = 'timetable_catalog';
  static const _lessonsKey = 'timetable_lessons';
  static const _studentKey = 'timetable_student';

  Future<Box<dynamic>> _open() => Hive.openBox(_box);

  @override
  Future<TimetableSelection> loadSelection(String student) async {
    final box = await _open();
    final key = '${_selectionKey}_$student';
    final old = box.get(_selectionKey);
    if (old != null) {
      // It goes to the first student who opens the timetable.
      if (!box.containsKey(key)) await box.put(key, old);
      await box.delete(_selectionKey);
    }
    final value = box.get(key);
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
  Future<void> saveSelection(
    String student,
    TimetableSelection selection,
  ) async => (await _open()).put('${_selectionKey}_$student', {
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
  Future<String?> loadStudent() async {
    final value = (await _open()).get(_studentKey);
    return value is String && value.isNotEmpty ? value : null;
  }

  @override
  Future<void> saveStudent(String student) async =>
      (await _open()).put(_studentKey, student);

  @override
  Future<void> forgetStudent() async =>
      (await _open()).deleteAll([_studentKey, _lessonsKey]);
}

// Declared by hand like favoriteLibrariesStoreProvider.
final timetableStoreProvider = Provider<TimetableStore>(
  (ref) => const HiveTimetableStore(),
);
