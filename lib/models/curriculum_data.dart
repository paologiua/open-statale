import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/models/transcript.dart';

class CurriculumData {
  final String code;
  final String course;
  final String cfu;

  CurriculumData({required this.code, required this.course, required this.cfu});

  factory CurriculumData.fromMap(Map<String, String> map) {
    return CurriculumData(
      code: map['code'] ?? '',
      course: map['course'] ?? '',
      cfu: map['cfu'] ?? '',
    );
  }
}

/// How long a name of the study plan must be to be, perhaps, cut: the home
/// page of unimia cuts them at about 60 characters.
const cutNameLength = 50;

/// [plan] with the whole name of the courses whose name unimia cuts
/// ("… SUPPLY CHAIN AND ENVIRONMEN"). The exams still to take ([planExams])
/// have it under the same code; the passed ones only in the transcript
/// ([passed]), which has no codes: there a long name must be the start of one
/// name only. A name that isn't the start of the other is left as it is.
List<CurriculumData> withWholeNames(
  List<CurriculumData> plan, {
  List<PlanExam> planExams = const [],
  List<RecordedExam> passed = const [],
}) {
  final toTake = {
    for (final e in planExams)
      if (normalizeCode(e.code) case final code when code.isNotEmpty)
        code: e.name,
  };

  String wholeName(CurriculumData course) {
    final start = normalizeName(course.course);
    if (start.isEmpty) return course.course;
    final sameCode = toTake[normalizeCode(course.code)];
    if (sameCode == null && course.course.length < cutNameLength) {
      return course.course;
    }
    // By normalized name: the same exam may be there more than once.
    final names = {
      for (final name
          in sameCode != null ? [sameCode] : passed.map((e) => e.course))
        if (normalizeName(name) case final key when key.startsWith(start))
          key: name,
    };
    // The same name is there: it isn't cut.
    if (names.length != 1 || names.containsKey(start)) return course.course;
    return names.values.single;
  }

  return [
    for (final course in plan)
      CurriculumData(
        code: course.code,
        course: wholeName(course),
        cfu: course.cfu,
      ),
  ];
}

/// The courses of [plan] without a recorded exam among [passed]. The
/// transcript has no codes, so they are matched by name, one exam to one
/// course; a name of the plan that may be cut is the start of the whole one.
List<CurriculumData> coursesLeft(
  List<CurriculumData> plan,
  List<RecordedExam> passed,
) {
  final left = [...plan];
  bool take(bool Function(CurriculumData course) isIt) {
    final i = left.indexWhere(isIt);
    if (i >= 0) left.removeAt(i);
    return i >= 0;
  }

  // The names that are the same go first: a cut one could take their place.
  final others = [
    for (final exam in passed)
      if (nameKey(exam.course) case final key
          when !take((c) => nameKey(c.course) == key))
        exam,
  ];
  for (final exam in others) {
    final name = normalizeName(exam.course);
    take(
      (c) =>
          c.course.length >= cutNameLength &&
          name.startsWith(normalizeName(c.course)),
    );
  }
  return left;
}
