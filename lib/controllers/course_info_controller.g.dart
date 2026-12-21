// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'course_info_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The academic years of the teaching catalog, by their last year, most
/// recent first. Kept once downloaded.

@ProviderFor(teachingYears)
final teachingYearsProvider = TeachingYearsProvider._();

/// The academic years of the teaching catalog, by their last year, most
/// recent first. Kept once downloaded.

final class TeachingYearsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<int>>,
          List<int>,
          FutureOr<List<int>>
        >
    with $FutureModifier<List<int>>, $FutureProvider<List<int>> {
  /// The academic years of the teaching catalog, by their last year, most
  /// recent first. Kept once downloaded.
  TeachingYearsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'teachingYearsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$teachingYearsHash();

  @$internal
  @override
  $FutureProviderElement<List<int>> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<List<int>> create(Ref ref) {
    return teachingYears(ref);
  }
}

String _$teachingYearsHash() => r'177892987f0895192949fb7126a1b0524b96a68f';

/// The page of [course] in the academic year ending [endYear], null if the
/// catalog of that year doesn't have it for sure. Kept once downloaded: only
/// the years the student opens are asked for. The page found is remembered
/// on the device, so the next time it is opened without searching.

@ProviderFor(courseInfo)
final courseInfoProvider = CourseInfoFamily._();

/// The page of [course] in the academic year ending [endYear], null if the
/// catalog of that year doesn't have it for sure. Kept once downloaded: only
/// the years the student opens are asked for. The page found is remembered
/// on the device, so the next time it is opened without searching.

final class CourseInfoProvider
    extends
        $FunctionalProvider<
          AsyncValue<CourseInfo?>,
          CourseInfo?,
          FutureOr<CourseInfo?>
        >
    with $FutureModifier<CourseInfo?>, $FutureProvider<CourseInfo?> {
  /// The page of [course] in the academic year ending [endYear], null if the
  /// catalog of that year doesn't have it for sure. Kept once downloaded: only
  /// the years the student opens are asked for. The page found is remembered
  /// on the device, so the next time it is opened without searching.
  CourseInfoProvider._({
    required CourseInfoFamily super.from,
    required (CourseRef, int) super.argument,
  }) : super(
         retry: null,
         name: r'courseInfoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$courseInfoHash();

  @override
  String toString() {
    return r'courseInfoProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<CourseInfo?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CourseInfo?> create(Ref ref) {
    final argument = this.argument as (CourseRef, int);
    return courseInfo(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is CourseInfoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$courseInfoHash() => r'0057db768ab4230cbf8101d0239dd53cf93a6610';

/// The page of [course] in the academic year ending [endYear], null if the
/// catalog of that year doesn't have it for sure. Kept once downloaded: only
/// the years the student opens are asked for. The page found is remembered
/// on the device, so the next time it is opened without searching.

final class CourseInfoFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<CourseInfo?>, (CourseRef, int)> {
  CourseInfoFamily._()
    : super(
        retry: null,
        name: r'courseInfoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The page of [course] in the academic year ending [endYear], null if the
  /// catalog of that year doesn't have it for sure. Kept once downloaded: only
  /// the years the student opens are asked for. The page found is remembered
  /// on the device, so the next time it is opened without searching.

  CourseInfoProvider call(CourseRef course, int endYear) =>
      CourseInfoProvider._(argument: (course, endYear), from: this);

  @override
  String toString() => r'courseInfoProvider';
}

/// The name of the degree course [course] comes from, when it isn't the
/// student's. Null unless both its code and its page in the year ending
/// [endYear] say so.

@ProviderFor(otherDegree)
final otherDegreeProvider = OtherDegreeFamily._();

/// The name of the degree course [course] comes from, when it isn't the
/// student's. Null unless both its code and its page in the year ending
/// [endYear] say so.

final class OtherDegreeProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// The name of the degree course [course] comes from, when it isn't the
  /// student's. Null unless both its code and its page in the year ending
  /// [endYear] say so.
  OtherDegreeProvider._({
    required OtherDegreeFamily super.from,
    required (CourseRef, int) super.argument,
  }) : super(
         retry: null,
         name: r'otherDegreeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$otherDegreeHash();

  @override
  String toString() {
    return r'otherDegreeProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    final argument = this.argument as (CourseRef, int);
    return otherDegree(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is OtherDegreeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$otherDegreeHash() => r'f89aa82e72f03b7ff61def2ddb556c9528a8a24b';

/// The name of the degree course [course] comes from, when it isn't the
/// student's. Null unless both its code and its page in the year ending
/// [endYear] say so.

final class OtherDegreeFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String?>, (CourseRef, int)> {
  OtherDegreeFamily._()
    : super(
        retry: null,
        name: r'otherDegreeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The name of the degree course [course] comes from, when it isn't the
  /// student's. Null unless both its code and its page in the year ending
  /// [endYear] say so.

  OtherDegreeProvider call(CourseRef course, int endYear) =>
      OtherDegreeProvider._(argument: (course, endYear), from: this);

  @override
  String toString() => r'otherDegreeProvider';
}

/// The most recent academic year, other than the one ending [notIn], whose
/// catalog has [course]. Null if none has. Asks for one year at a time and
/// stops at the first found.

@ProviderFor(latestTeachingYear)
final latestTeachingYearProvider = LatestTeachingYearFamily._();

/// The most recent academic year, other than the one ending [notIn], whose
/// catalog has [course]. Null if none has. Asks for one year at a time and
/// stops at the first found.

final class LatestTeachingYearProvider
    extends $FunctionalProvider<AsyncValue<int?>, int?, FutureOr<int?>>
    with $FutureModifier<int?>, $FutureProvider<int?> {
  /// The most recent academic year, other than the one ending [notIn], whose
  /// catalog has [course]. Null if none has. Asks for one year at a time and
  /// stops at the first found.
  LatestTeachingYearProvider._({
    required LatestTeachingYearFamily super.from,
    required (CourseRef, int) super.argument,
  }) : super(
         retry: null,
         name: r'latestTeachingYearProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$latestTeachingYearHash();

  @override
  String toString() {
    return r'latestTeachingYearProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int?> create(Ref ref) {
    final argument = this.argument as (CourseRef, int);
    return latestTeachingYear(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is LatestTeachingYearProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$latestTeachingYearHash() =>
    r'04f4397eb2d052cf4b6a54358d3dc287261368ed';

/// The most recent academic year, other than the one ending [notIn], whose
/// catalog has [course]. Null if none has. Asks for one year at a time and
/// stops at the first found.

final class LatestTeachingYearFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<int?>, (CourseRef, int)> {
  LatestTeachingYearFamily._()
    : super(
        retry: null,
        name: r'latestTeachingYearProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The most recent academic year, other than the one ending [notIn], whose
  /// catalog has [course]. Null if none has. Asks for one year at a time and
  /// stops at the first found.

  LatestTeachingYearProvider call(CourseRef course, int notIn) =>
      LatestTeachingYearProvider._(argument: (course, notIn), from: this);

  @override
  String toString() => r'latestTeachingYearProvider';
}

/// The exam of [course] in the student's plan with its sessions, null if it
/// isn't there or was already passed.

@ProviderFor(courseExam)
final courseExamProvider = CourseExamFamily._();

/// The exam of [course] in the student's plan with its sessions, null if it
/// isn't there or was already passed.

final class CourseExamProvider
    extends
        $FunctionalProvider<
          AsyncValue<PlanExam?>,
          PlanExam?,
          FutureOr<PlanExam?>
        >
    with $FutureModifier<PlanExam?>, $FutureProvider<PlanExam?> {
  /// The exam of [course] in the student's plan with its sessions, null if it
  /// isn't there or was already passed.
  CourseExamProvider._({
    required CourseExamFamily super.from,
    required CourseRef super.argument,
  }) : super(
         retry: null,
         name: r'courseExamProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$courseExamHash();

  @override
  String toString() {
    return r'courseExamProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<PlanExam?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<PlanExam?> create(Ref ref) {
    final argument = this.argument as CourseRef;
    return courseExam(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CourseExamProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$courseExamHash() => r'95212ce47cecf1aff51b1cb1c89add2b6d1eb1c0';

/// The exam of [course] in the student's plan with its sessions, null if it
/// isn't there or was already passed.

final class CourseExamFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<PlanExam?>, CourseRef> {
  CourseExamFamily._()
    : super(
        retry: null,
        name: r'courseExamProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The exam of [course] in the student's plan with its sessions, null if it
  /// isn't there or was already passed.

  CourseExamProvider call(CourseRef course) =>
      CourseExamProvider._(argument: course, from: this);

  @override
  String toString() => r'courseExamProvider';
}

/// The page on the university site of who holds [course], for a course the
/// catalog of the year ending [notIn] doesn't have. Null if unknown.

@ProviderFor(courseTeacherPage)
final courseTeacherPageProvider = CourseTeacherPageFamily._();

/// The page on the university site of who holds [course], for a course the
/// catalog of the year ending [notIn] doesn't have. Null if unknown.

final class CourseTeacherPageProvider
    extends
        $FunctionalProvider<
          AsyncValue<TeacherPage?>,
          TeacherPage?,
          FutureOr<TeacherPage?>
        >
    with $FutureModifier<TeacherPage?>, $FutureProvider<TeacherPage?> {
  /// The page on the university site of who holds [course], for a course the
  /// catalog of the year ending [notIn] doesn't have. Null if unknown.
  CourseTeacherPageProvider._({
    required CourseTeacherPageFamily super.from,
    required (CourseRef, int) super.argument,
  }) : super(
         retry: null,
         name: r'courseTeacherPageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$courseTeacherPageHash();

  @override
  String toString() {
    return r'courseTeacherPageProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<TeacherPage?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TeacherPage?> create(Ref ref) {
    final argument = this.argument as (CourseRef, int);
    return courseTeacherPage(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is CourseTeacherPageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$courseTeacherPageHash() => r'9ab5eb21eb8304626d3f7129de65b4d114bdb960';

/// The page on the university site of who holds [course], for a course the
/// catalog of the year ending [notIn] doesn't have. Null if unknown.

final class CourseTeacherPageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<TeacherPage?>, (CourseRef, int)> {
  CourseTeacherPageFamily._()
    : super(
        retry: null,
        name: r'courseTeacherPageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The page on the university site of who holds [course], for a course the
  /// catalog of the year ending [notIn] doesn't have. Null if unknown.

  CourseTeacherPageProvider call(CourseRef course, int notIn) =>
      CourseTeacherPageProvider._(argument: (course, notIn), from: this);

  @override
  String toString() => r'courseTeacherPageProvider';
}

/// What [course] may be called in the year ending [endYear], whose catalog
/// doesn't have it: a teaching of the same teacher with almost the same
/// goals as its latest page. Only a hint for the student, never a match.
/// Null if there is none, or no older page to compare.

@ProviderFor(renamedCourse)
final renamedCourseProvider = RenamedCourseFamily._();

/// What [course] may be called in the year ending [endYear], whose catalog
/// doesn't have it: a teaching of the same teacher with almost the same
/// goals as its latest page. Only a hint for the student, never a match.
/// Null if there is none, or no older page to compare.

final class RenamedCourseProvider
    extends
        $FunctionalProvider<
          AsyncValue<CourseLink?>,
          CourseLink?,
          FutureOr<CourseLink?>
        >
    with $FutureModifier<CourseLink?>, $FutureProvider<CourseLink?> {
  /// What [course] may be called in the year ending [endYear], whose catalog
  /// doesn't have it: a teaching of the same teacher with almost the same
  /// goals as its latest page. Only a hint for the student, never a match.
  /// Null if there is none, or no older page to compare.
  RenamedCourseProvider._({
    required RenamedCourseFamily super.from,
    required (CourseRef, int) super.argument,
  }) : super(
         retry: null,
         name: r'renamedCourseProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$renamedCourseHash();

  @override
  String toString() {
    return r'renamedCourseProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<CourseLink?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<CourseLink?> create(Ref ref) {
    final argument = this.argument as (CourseRef, int);
    return renamedCourse(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RenamedCourseProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$renamedCourseHash() => r'a637ebc3acc5d03a09051cbcf7d3f693d2ca6eb7';

/// What [course] may be called in the year ending [endYear], whose catalog
/// doesn't have it: a teaching of the same teacher with almost the same
/// goals as its latest page. Only a hint for the student, never a match.
/// Null if there is none, or no older page to compare.

final class RenamedCourseFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<CourseLink?>, (CourseRef, int)> {
  RenamedCourseFamily._()
    : super(
        retry: null,
        name: r'renamedCourseProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What [course] may be called in the year ending [endYear], whose catalog
  /// doesn't have it: a teaching of the same teacher with almost the same
  /// goals as its latest page. Only a hint for the student, never a match.
  /// Null if there is none, or no older page to compare.

  RenamedCourseProvider call(CourseRef course, int endYear) =>
      RenamedCourseProvider._(argument: (course, endYear), from: this);

  @override
  String toString() => r'renamedCourseProvider';
}

/// The courses of the student's degree course in the StudentiUniMi
/// network. Kept once downloaded.

@ProviderFor(studentsCourses)
final studentsCoursesProvider = StudentsCoursesProvider._();

/// The courses of the student's degree course in the StudentiUniMi
/// network. Kept once downloaded.

final class StudentsCoursesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<StudentsCourse>>,
          List<StudentsCourse>,
          FutureOr<List<StudentsCourse>>
        >
    with
        $FutureModifier<List<StudentsCourse>>,
        $FutureProvider<List<StudentsCourse>> {
  /// The courses of the student's degree course in the StudentiUniMi
  /// network. Kept once downloaded.
  StudentsCoursesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'studentsCoursesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$studentsCoursesHash();

  @$internal
  @override
  $FutureProviderElement<List<StudentsCourse>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<StudentsCourse>> create(Ref ref) {
    return studentsCourses(ref);
  }
}

String _$studentsCoursesHash() => r'bd4f25798451fe09a23c251c478488c848385773';

/// The course of the StudentiUniMi network named like [courseName], null
/// if it has none.

@ProviderFor(studentsCourse)
final studentsCourseProvider = StudentsCourseFamily._();

/// The course of the StudentiUniMi network named like [courseName], null
/// if it has none.

final class StudentsCourseProvider
    extends
        $FunctionalProvider<
          AsyncValue<StudentsCourse?>,
          StudentsCourse?,
          FutureOr<StudentsCourse?>
        >
    with $FutureModifier<StudentsCourse?>, $FutureProvider<StudentsCourse?> {
  /// The course of the StudentiUniMi network named like [courseName], null
  /// if it has none.
  StudentsCourseProvider._({
    required StudentsCourseFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'studentsCourseProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$studentsCourseHash();

  @override
  String toString() {
    return r'studentsCourseProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<StudentsCourse?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<StudentsCourse?> create(Ref ref) {
    final argument = this.argument as String;
    return studentsCourse(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StudentsCourseProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$studentsCourseHash() => r'c6fdfa77f68445fd1da773944c0af2d58515ed95';

/// The course of the StudentiUniMi network named like [courseName], null
/// if it has none.

final class StudentsCourseFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<StudentsCourse?>, String> {
  StudentsCourseFamily._()
    : super(
        retry: null,
        name: r'studentsCourseProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The course of the StudentiUniMi network named like [courseName], null
  /// if it has none.

  StudentsCourseProvider call(String courseName) =>
      StudentsCourseProvider._(argument: courseName, from: this);

  @override
  String toString() => r'studentsCourseProvider';
}
