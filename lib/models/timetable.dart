import 'package:open_statale/models/exam_session.dart';

/// A teaching with a published timetable, from the timetable portal
/// (orari.unimi.it). One exam can have several editions, each a course with
/// its own [id] and teacher.
class TimetableCourse {
  const TimetableCourse({
    required this.id,
    required this.code,
    required this.name,
    this.teacher = '',
    this.period = '',
  });

  /// The portal's id of this edition, e.g. "ECFBA-89_1".
  final String id;

  /// The teaching code shared by its editions, e.g. "FBA-89".
  final String code;
  final String name;
  final String teacher;

  /// "primo semestre", "secondo quadrimestre"...
  final String period;

  factory TimetableCourse.fromJson(Map<String, Object?> json) =>
      TimetableCourse(
        id: '${json['id'] ?? ''}',
        code: '${json['code'] ?? ''}',
        name: '${json['name'] ?? ''}',
        teacher: '${json['teacher'] ?? ''}',
        period: '${json['period'] ?? ''}',
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'code': code,
    'name': name,
    'teacher': teacher,
    'period': period,
  };

  @override
  bool operator ==(Object other) => other is TimetableCourse && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A lesson of a [TimetableCourse], with what the portal tells about it.
class Lesson {
  const Lesson({
    required this.courseId,
    required this.courseName,
    required this.start,
    required this.end,
    this.courseCode = '',
    this.type = '',
    this.teacher = '',
    this.teacherEmails = const [],
    this.room = '',
    this.roomCapacity = 0,
    this.site = '',
    this.siteAddress = '',
    this.path = '',
    this.cancelled = false,
    this.notes = const [],
    this.onlineLinks = const [],
  });

  final String courseId;
  final String courseCode;
  final String courseName;
  final DateTime start;
  final DateTime end;

  /// "Lezione", "Esercitazione", "Laboratorio"...
  final String type;
  final String teacher;
  final List<String> teacherEmails;
  final String room;

  /// Seats of the room, 0 if unknown.
  final int roomCapacity;

  /// The building, e.g. "Biologia".
  final String site;

  /// Its street address, e.g. "Via Celoria, 26, Milano, 20133".
  final String siteAddress;

  /// The degree course and year it belongs to, as the portal writes it.
  final String path;
  final bool cancelled;
  final List<String> notes;
  final List<String> onlineLinks;

  bool isOn(DateTime day) =>
      start.year == day.year &&
      start.month == day.month &&
      start.day == day.day;

  /// Where to look the room up on a map: the address, else the site.
  String get mapQuery => [
    if (site.isNotEmpty) site,
    if (siteAddress.isNotEmpty) siteAddress,
  ].join(', ');

  factory Lesson.fromJson(Map<String, Object?> json) => Lesson(
    courseId: '${json['courseId'] ?? ''}',
    courseCode: '${json['courseCode'] ?? ''}',
    courseName: '${json['courseName'] ?? ''}',
    start: DateTime.fromMillisecondsSinceEpoch(json['start'] as int? ?? 0),
    end: DateTime.fromMillisecondsSinceEpoch(json['end'] as int? ?? 0),
    type: '${json['type'] ?? ''}',
    teacher: '${json['teacher'] ?? ''}',
    teacherEmails: _strings(json['teacherEmails']),
    room: '${json['room'] ?? ''}',
    roomCapacity: json['roomCapacity'] as int? ?? 0,
    site: '${json['site'] ?? ''}',
    siteAddress: '${json['siteAddress'] ?? ''}',
    path: '${json['path'] ?? ''}',
    cancelled: json['cancelled'] == true,
    notes: _strings(json['notes']),
    onlineLinks: _strings(json['onlineLinks']),
  );

  Map<String, Object?> toJson() => {
    'courseId': courseId,
    'courseCode': courseCode,
    'courseName': courseName,
    'start': start.millisecondsSinceEpoch,
    'end': end.millisecondsSinceEpoch,
    'type': type,
    'teacher': teacher,
    'teacherEmails': teacherEmails,
    'room': room,
    'roomCapacity': roomCapacity,
    'site': site,
    'siteAddress': siteAddress,
    'path': path,
    'cancelled': cancelled,
    'notes': notes,
    'onlineLinks': onlineLinks,
  };

  static List<String> _strings(Object? value) => [
    if (value is List)
      for (final item in value)
        if (item is String) item,
  ];
}

/// The exams of the study plan matched to their courses on the timetable
/// portal.
class PlanTimetable {
  const PlanTimetable({this.courses = const [], this.unmatched = const []});

  /// Every edition of every matched exam, in the order of the plan.
  final List<TimetableCourse> courses;

  /// The exams with no course on the portal.
  final List<PlanExam> unmatched;
}

/// The courses the student added or hid in the timetable.
class TimetableSelection {
  const TimetableSelection({this.extra = const [], this.hidden = const {}});

  /// Courses outside the study plan, in the order they were added.
  final List<TimetableCourse> extra;

  /// Ids of the plan courses not to show.
  final Set<String> hidden;

  /// The ids of the courses to show: the plan's not hidden, then the extra.
  List<String> visibleIds(PlanTimetable plan) => {
    for (final c in plan.courses)
      if (!hidden.contains(c.id)) c.id,
    for (final c in extra) c.id,
  }.toList();
}

/// What two names of the same course have in common: [normalizeName]
/// without the edition or shift ("Ediz: Cognomi A-L", "Turno: ...") and
/// with the words in the singular, roughly ("HEURISTICS ALGORITHMS" and
/// "Heuristic algorithms" give "HEURISTIC ALGORITHM").
String nameKey(String name) {
  final base = name.replaceFirst(
    RegExp(r'\s+(ediz|turno)\s*:.*$', caseSensitive: false),
    '',
  );
  return normalizeName(base)
      .split(' ')
      .map(
        (w) =>
            w.length > 3 && w.endsWith('S') ? w.substring(0, w.length - 1) : w,
      )
      .join(' ');
}

/// "fba-89" → "FBA89".
String normalizeCode(String code) =>
    code.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

/// "Algoritmi e complessità " → "ALGORITMI E COMPLESSITA".
String normalizeName(String name) {
  const accents = {
    'À': 'A', 'Á': 'A', 'È': 'E', 'É': 'E', 'Ì': 'I', 'Í': 'I', //
    'Ò': 'O', 'Ó': 'O', 'Ù': 'U', 'Ú': 'U',
  };
  final upper = name.toUpperCase();
  final buffer = StringBuffer();
  for (final char in upper.split('')) {
    buffer.write(accents[char] ?? char);
  }
  return buffer
      .toString()
      .replaceAll(RegExp(r"[^A-Z0-9 ]"), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
