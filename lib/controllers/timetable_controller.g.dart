// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timetable_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Every teaching with a timetable this academic year, from the device when
/// it was downloaded less than [catalogMaxAge] ago.

@ProviderFor(TimetableCatalog)
final timetableCatalogProvider = TimetableCatalogProvider._();

/// Every teaching with a timetable this academic year, from the device when
/// it was downloaded less than [catalogMaxAge] ago.
final class TimetableCatalogProvider
    extends $AsyncNotifierProvider<TimetableCatalog, List<TimetableCourse>> {
  /// Every teaching with a timetable this academic year, from the device when
  /// it was downloaded less than [catalogMaxAge] ago.
  TimetableCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timetableCatalogProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timetableCatalogHash();

  @$internal
  @override
  TimetableCatalog create() => TimetableCatalog();
}

String _$timetableCatalogHash() => r'01af441ba97f20e0ddf9a280bf79841721d8ba48';

/// Every teaching with a timetable this academic year, from the device when
/// it was downloaded less than [catalogMaxAge] ago.

abstract class _$TimetableCatalog
    extends $AsyncNotifier<List<TimetableCourse>> {
  FutureOr<List<TimetableCourse>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref
            as $Ref<AsyncValue<List<TimetableCourse>>, List<TimetableCourse>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<
                AsyncValue<List<TimetableCourse>>,
                List<TimetableCourse>
              >,
              AsyncValue<List<TimetableCourse>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The exams of the study plan not passed yet, matched to their courses.

@ProviderFor(planTimetable)
final planTimetableProvider = PlanTimetableProvider._();

/// The exams of the study plan not passed yet, matched to their courses.

final class PlanTimetableProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlanTimetable>,
          PlanTimetable,
          FutureOr<PlanTimetable>
        >
    with $FutureModifier<PlanTimetable>, $FutureProvider<PlanTimetable> {
  /// The exams of the study plan not passed yet, matched to their courses.
  PlanTimetableProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'planTimetableProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$planTimetableHash();

  @$internal
  @override
  $FutureProviderElement<PlanTimetable> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PlanTimetable> create(Ref ref) {
    return planTimetable(ref);
  }
}

String _$planTimetableHash() => r'c4f4460c86042222400d538606e211dbdf288bd7';

/// The courses the student added to or hid from the timetable. They stay on
/// the device after a logout, each student's apart: another one who logs in
/// has their own.

@ProviderFor(TimetableCourses)
final timetableCoursesProvider = TimetableCoursesProvider._();

/// The courses the student added to or hid from the timetable. They stay on
/// the device after a logout, each student's apart: another one who logs in
/// has their own.
final class TimetableCoursesProvider
    extends $AsyncNotifierProvider<TimetableCourses, TimetableSelection> {
  /// The courses the student added to or hid from the timetable. They stay on
  /// the device after a logout, each student's apart: another one who logs in
  /// has their own.
  TimetableCoursesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timetableCoursesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timetableCoursesHash();

  @$internal
  @override
  TimetableCourses create() => TimetableCourses();
}

String _$timetableCoursesHash() => r'22c9a4e76a7d7ac1ff6a49d8531d702067754d0e';

/// The courses the student added to or hid from the timetable. They stay on
/// the device after a logout, each student's apart: another one who logs in
/// has their own.

abstract class _$TimetableCourses extends $AsyncNotifier<TimetableSelection> {
  FutureOr<TimetableSelection> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<TimetableSelection>, TimetableSelection>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<TimetableSelection>, TimetableSelection>,
              AsyncValue<TimetableSelection>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The lessons of the courses shown in the timetable, by start. When they
/// can't be downloaded, the last ones downloaded.

@ProviderFor(lessons)
final lessonsProvider = LessonsProvider._();

/// The lessons of the courses shown in the timetable, by start. When they
/// can't be downloaded, the last ones downloaded.

final class LessonsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Lesson>>,
          List<Lesson>,
          FutureOr<List<Lesson>>
        >
    with $FutureModifier<List<Lesson>>, $FutureProvider<List<Lesson>> {
  /// The lessons of the courses shown in the timetable, by start. When they
  /// can't be downloaded, the last ones downloaded.
  LessonsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'lessonsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$lessonsHash();

  @$internal
  @override
  $FutureProviderElement<List<Lesson>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Lesson>> create(Ref ref) {
    return lessons(ref);
  }
}

String _$lessonsHash() => r'9dcb3e9b25ca049f74e1afc72a387523d3133b5b';

/// The last lessons downloaded, at once: what to expect while [lessons]
/// loads. Empty if there are none.

@ProviderFor(savedLessons)
final savedLessonsProvider = SavedLessonsProvider._();

/// The last lessons downloaded, at once: what to expect while [lessons]
/// loads. Empty if there are none.

final class SavedLessonsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Lesson>>,
          List<Lesson>,
          FutureOr<List<Lesson>>
        >
    with $FutureModifier<List<Lesson>>, $FutureProvider<List<Lesson>> {
  /// The last lessons downloaded, at once: what to expect while [lessons]
  /// loads. Empty if there are none.
  SavedLessonsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedLessonsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedLessonsHash();

  @$internal
  @override
  $FutureProviderElement<List<Lesson>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Lesson>> create(Ref ref) {
    return savedLessons(ref);
  }
}

String _$savedLessonsHash() => r'edf377cf2e041b47a09302729d7b3bffd4ef26b7';
