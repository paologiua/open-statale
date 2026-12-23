import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/services/timetable_store.dart';

/// Keeps the timetable choices and caches in memory.
class FakeTimetableStore implements TimetableStore {
  FakeTimetableStore({
    this.selection = const TimetableSelection(),
    this.catalog,
    this.lessons,
  });

  TimetableSelection selection;
  ({List<TimetableCourse> courses, DateTime savedAt})? catalog;
  List<Lesson>? lessons;

  @override
  Future<TimetableSelection> loadSelection() async => selection;

  @override
  Future<void> saveSelection(TimetableSelection selection) async =>
      this.selection = selection;

  @override
  Future<({List<TimetableCourse> courses, DateTime savedAt})?>
  loadCatalog() async => catalog;

  @override
  Future<void> saveCatalog(List<TimetableCourse> courses) async =>
      catalog = (courses: courses, savedAt: DateTime.now());

  @override
  Future<List<Lesson>?> loadLessons() async => lessons;

  @override
  Future<void> saveLessons(List<Lesson> lessons) async =>
      this.lessons = lessons;

  @override
  Future<void> clearLessons() async => lessons = null;
}
