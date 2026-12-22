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
