import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/services/timetable_store.dart';

/// Keeps the timetable choices and caches in memory.
class FakeTimetableStore implements TimetableStore {
  FakeTimetableStore({this.catalog, this.lessons});

  /// The selections by matriculation number.
  final selections = <String, TimetableSelection>{};

  /// That of the sample student.
  TimetableSelection get selection =>
      selections['123456'] ?? const TimetableSelection();
  ({List<TimetableCourse> courses, DateTime savedAt})? catalog;
  List<Lesson>? lessons;
  String? student;

  @override
  Future<TimetableSelection> loadSelection(String student) async =>
      selections[student] ?? const TimetableSelection();

  @override
  Future<void> saveSelection(
    String student,
    TimetableSelection selection,
  ) async => selections[student] = selection;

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
  Future<String?> loadStudent() async => student;

  @override
  Future<void> saveStudent(String student) async => this.student = student;

  @override
  Future<void> forgetStudent() async {
    student = null;
    lessons = null;
  }
}
