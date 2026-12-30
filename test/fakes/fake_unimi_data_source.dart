import 'dart:convert';
import 'dart:typed_data';

import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/models/career_data.dart';
import 'package:open_statale/models/confirmed_registration.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/curriculum_data.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/last_exam.dart';
import 'package:open_statale/models/notice.dart';
import 'package:open_statale/models/profile_data.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/student_status.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/models/transcript.dart';
import 'package:open_statale/models/uni_event.dart';

/// In-memory [UnimiDataSource] with invented data, for tests.
class FakeUnimiDataSource implements UnimiDataSource {
  FakeUnimiDataSource({this.hasSavedSession = false, StudentData? student})
    : student = student ?? sampleStudent;

  /// What [fetchStudentData] returns.
  StudentData student;

  static const validUsername = 'mario.rossi@studenti.unimi.it';
  static const validPassword = 'password123';

  bool hasSavedSession;
  bool sessionExpired = false;
  int fetchCount = 0;

  @override
  Future<bool> restoreSession() async {
    if (restoreError case final error?) throw error;
    return hasSavedSession;
  }

  /// What [restoreSession] and [login] fail with, if anything.
  Object? restoreError;
  Object? loginError;

  @override
  Future<void> login(
    String username,
    String password, {
    bool renewing = false,
  }) async {
    loginCount++;
    if (loginError case final error?) throw error;
    if (username != validUsername || password != validPassword) {
      throw const InvalidCredentialsException(
        title: 'Credenziali non valide',
        message: 'Controlla email e password',
      );
    }
    hasSavedSession = true;
    sessionExpired = false;
  }

  /// Calls to [login], by hand or to renew the session.
  int loginCount = 0;

  @override
  Future<StudentData> fetchStudentData() async {
    fetchCount++;
    if (studentError case final error?) throw error;
    if (sessionExpired) throw const SessionExpiredException();
    return student;
  }

  /// What [fetchStudentData] fails with, if anything.
  Object? studentError;

  /// URLs passed to [fetchNotice].
  final fetchedNotices = <String>[];

  @override
  Future<NoticeDetail> fetchNotice(String url) async {
    fetchedNotices.add(url);
    return const NoticeDetail(
      title: 'Graduatoria borse di studio',
      date: 'Venerdì, 4 Dicembre, 2026',
      paragraphs: [
        'Sono state pubblicate le graduatorie definitive.',
        "L'esito è disponibile nello Sportello online.",
      ],
    );
  }

  /// What [fetchPlanExams] returns.
  List<PlanExam> planExams = samplePlanExams;

  /// The exams of the degree course outside the plan, for
  /// [fetchDegreeExams].
  List<PlanExam> otherDegreeExams = sampleOtherDegreeExams;

  /// What [fetchDegreeExams] fails with, if anything.
  Object? degreeExamsError;

  @override
  Future<({List<PlanExam> plan, List<PlanExam> others})>
  fetchDegreeExams() async {
    if (degreeExamsError case final error?) throw error;
    if (sessionExpired) throw const SessionExpiredException();
    return (
      plan: [
        for (final e in planExams)
          PlanExam(code: e.code, name: e.name, credits: e.credits),
      ],
      others: otherDegreeExams,
    );
  }

  /// Codes passed to [fetchPlanExam].
  final fetchedPlanExams = <String>[];

  @override
  Future<PlanExam?> fetchPlanExam({
    required String code,
    required String name,
  }) async {
    fetchedPlanExams.add(code);
    return planExams.where((e) => e.code == code).firstOrNull ??
        planExams.where((e) => e.name == name).firstOrNull;
  }

  /// When set, [fetchExamSessions] waits for it.
  Future<void>? sessionsGate;

  /// What [fetchExamSessions] fails with, if anything.
  Object? sessionsError;

  /// Codes passed to [fetchExamSessions].
  final fetchedSessions = <String>[];

  /// When registration opens, for every session.
  String opensOn = '01/12/2026';

  /// When it closes, for every session.
  String closesOn = '01/01/2027';

  @override
  Future<List<PlanExam>> fetchPlanExams() async {
    if (sessionExpired) throw const SessionExpiredException();
    return [
      for (final exam in planExams)
        exam.withSessions([
          for (final session in exam.sessions)
            identical(session, exam.sessionToTake())
                ? _withDetail(session)
                : session,
        ]),
    ];
  }

  ExamSession _withDetail(ExamSession session) => session.withDetail(
    opensOn: opensOn,
    closesOn: closesOn,
    time: '14:30',
    place: 'Aula Magna',
    type: 'Appello',
    closedReason: session.canRegister
        ? ''
        : "L'appello non è aperto alle iscrizioni in questo momento.",
  );

  @override
  Future<List<ExamSession>> fetchExamSessions(String examCode) async {
    fetchedSessions.add(examCode);
    await sessionsGate;
    if (sessionsError case final error?) throw error;
    final exam = [
      ...planExams,
      ...otherDegreeExams,
    ].where((e) => e.code == examCode).firstOrNull;
    return [
      for (final session in exam?.sessions ?? const <ExamSession>[])
        _withDetail(session),
    ];
  }

  /// What [fetchEvents] returns.
  List<UniEvent> events = sampleEvents;

  @override
  Future<List<UniEvent>> fetchEvents() async {
    if (sessionExpired) throw const SessionExpiredException();
    return events;
  }

  /// What [fetchExamResults] returns.
  ExamResults examResults = sampleExamResults;

  /// When set, [fetchExamResults] fails with it.
  Object? examResultsError;

  @override
  Future<ExamResults> fetchExamResults() async {
    if (sessionExpired) throw const SessionExpiredException();
    if (examResultsError case final error?) throw error;
    return examResults;
  }

  /// What [fetchConfirmedRegistrations] returns.
  List<ConfirmedRegistration> registrations = sampleRegistrations;

  @override
  Future<List<ConfirmedRegistration>> fetchConfirmedRegistrations() async {
    if (sessionExpired) throw const SessionExpiredException();
    return registrations;
  }

  /// (code, date) pairs passed to [fetchRegistrationReceipt].
  final fetchedReceipts = <(String, String)>[];

  @override
  Future<Uint8List> fetchRegistrationReceipt(
    String examCode,
    String date,
  ) async {
    fetchedReceipts.add((examCode, date));
    return Uint8List.fromList(utf8.encode('%PDF-1.4 fake'));
  }

  /// The student's library bookings: [book] and [cancel] change them.
  late final libraryReservations = [...sampleLibraryReservations];

  /// Tokens received with each booking.
  final recaptchaTokens = <String>[];

  /// What the next booking fails with, if anything.
  Object? bookingError;

  /// What [bookLibrarySeat] waits for, to look at a booking under way.
  Future<void>? bookingGate;

  LibraryCatalog libraryCatalog = sampleLibraryCatalog;

  @override
  Future<LibraryCatalog> fetchLibraryCatalog() async => libraryCatalog;

  @override
  Future<List<DateTime>> fetchLibraryDays(
    LibraryRoom room,
    Duration duration,
  ) async => [DateTime(2027, 1, 11), DateTime(2027, 1, 12)];

  @override
  Future<List<LibrarySlot>> fetchLibrarySlots(
    LibraryRoom room,
    DateTime day,
    Duration duration,
  ) async => [
    for (final hour in [9, 10, 11])
      LibrarySlot(
        room: room,
        start: DateTime(day.year, day.month, day.day, hour),
        end: DateTime(day.year, day.month, day.day, hour).add(duration),
        available: hour == 10 ? 0 : 8,
        total: 8,
      ),
  ];

  @override
  Future<LibraryReservation> bookLibrarySeat(
    LibrarySlot slot, {
    required String recaptchaToken,
  }) async {
    await bookingGate;
    if (bookingError case final error?) throw error;
    recaptchaTokens.add(recaptchaToken);
    final booking = LibraryReservation(
      code: 'B00K${libraryReservations.length}',
      start: slot.start,
      end: slot.end,
      roomId: slot.room.id,
      roomName: slot.room.name,
      libraryName: slot.room.libraryName,
      seat: 'Posto 3',
      status: 'CONFERMATA',
      repeatId: 900,
      entryId: 800,
      qrCode: sampleQrPng,
    );
    libraryReservations.add(booking);
    return booking;
  }

  @override
  Future<LibraryReservation> createLibraryAccessPass(
    LibraryRoom pass, {
    required String recaptchaToken,
  }) async {
    recaptchaTokens.add(recaptchaToken);
    final now = DateTime.now();
    final booking = LibraryReservation(
      code: 'QRPASS',
      start: now,
      end: DateTime(now.year, now.month, now.day, 23, 59),
      roomId: pass.id,
      roomName: pass.name,
      libraryName: pass.libraryName,
      status: 'CONFERMATA',
      qrCode: sampleQrPng,
    );
    libraryReservations.add(booking);
    return booking;
  }

  @override
  Future<List<LibraryReservation>> fetchLibraryReservations() async {
    if (sessionExpired) throw const SessionExpiredException();
    return [...libraryReservations]..sort((a, b) => b.start.compareTo(a.start));
  }

  /// Whether the portal knows the QR code of the bookings.
  bool qrKnown = true;

  @override
  Future<LibraryReservation> fetchLibraryReservationDetail(
    LibraryReservation reservation,
  ) async => reservation.withDetail(
    entryId: 800,
    qrCode: qrKnown ? sampleQrPng : null,
  );

  /// Codes of the cancelled bookings.
  final cancelled = <String>[];

  @override
  Future<void> cancelLibraryReservation(LibraryReservation reservation) async {
    cancelled.add(reservation.code);
    libraryReservations.removeWhere((r) => r.code == reservation.code);
  }

  @override
  Future<Uint8List> fetchLibraryReservationPdf(
    LibraryReservation reservation,
  ) async => Uint8List.fromList(utf8.encode('%PDF-1.4 fake'));

  /// What [fetchTimetableCourses] returns.
  List<TimetableCourse> timetableCourses = sampleTimetableCourses;

  /// Every lesson the portal knows; [fetchLessons] returns those of the
  /// courses asked for.
  List<Lesson> allLessons = sampleLessons();

  /// The course ids passed to each [fetchLessons].
  final fetchedLessons = <List<String>>[];
  int catalogFetchCount = 0;
  bool timetableOffline = false;

  @override
  Future<List<TimetableCourse>> fetchTimetableCourses() async {
    catalogFetchCount++;
    if (timetableOffline) throw StateError('offline');
    return timetableCourses;
  }

  @override
  Future<List<Lesson>> fetchLessons(List<String> courseIds) async {
    fetchedLessons.add(courseIds);
    if (timetableOffline) throw StateError('offline');
    return [
      for (final l in allLessons)
        if (courseIds.contains(l.courseId)) l,
    ];
  }

  /// What [fetchTeachingYears] returns.
  List<int> teachingYears = const [2027, 2026, 2025];

  /// The teaching catalog by year: [searchTeachings] returns the rows whose
  /// title contains the query, ignoring case.
  Map<int, List<TeachingHit>> teachingCatalog = sampleTeachingCatalog;

  /// The teaching pages by URL, for [fetchTeaching].
  Map<String, CourseInfo> teachingPages = sampleTeachingPages;

  /// The teaching pages by (year, timetable code), for
  /// [fetchTeachingByCode].
  Map<(int, String), CourseInfo> teachingsByCode = const {};

  /// (year, query) of each [searchTeachings].
  final teachingSearches = <(int, String)>[];

  @override
  Future<List<int>> fetchTeachingYears() async => teachingYears;

  /// What [fetchDegreeCourses] returns, null to fail, and how many times it
  /// was called.
  Map<String, String>? degreeCourses = const {
    'F94': 'Informatica (Classe LM-18)',
  };
  int degreeCoursesFetches = 0;

  @override
  Future<Map<String, String>> fetchDegreeCourses() async {
    degreeCoursesFetches++;
    return degreeCourses ?? (throw StateError('offline'));
  }

  @override
  Future<List<TeachingHit>> searchTeachings(int endYear, String query) async {
    teachingSearches.add((endYear, query));
    return [
      for (final hit in teachingCatalog[endYear] ?? const <TeachingHit>[])
        if (hit.title.toLowerCase().contains(query.toLowerCase())) hit,
    ];
  }

  @override
  Future<CourseInfo?> fetchTeachingByCode(int endYear, String code) async =>
      teachingsByCode[(endYear, code)];

  @override
  Future<CourseInfo> fetchTeaching(String url) async =>
      teachingPages[url] ?? (throw StateError('No page at $url'));

  /// The teacher pages by name, for [fetchTeacherPage].
  Map<String, TeacherPage> teacherPages = const {};

  @override
  Future<TeacherPage?> fetchTeacherPage(String teacher) async =>
      teacherPages[teacher];

  /// What [fetchStudentsCourses] returns, or fails with.
  List<StudentsCourse> studentsCourses = sampleStudentsCourses;
  Object? studentsCoursesError;

  @override
  Future<List<StudentsCourse>> fetchStudentsCourses({
    required String degree,
    required String degreeType,
  }) async {
    if (studentsCoursesError case final error?) throw error;
    return studentsCourses;
  }

  @override
  Future<List<SessionCookie>> fetchSessionCookies() async {
    if (sessionExpired) throw const SessionExpiredException();
    return const [
      SessionCookie(name: 'CASTGC', value: 'test', domain: 'cas.unimi.it'),
    ];
  }

  @override
  Future<void> logout() async => hasSavedSession = false;
}

const _teachingBase =
    'https://www.unimi.it/it/corsi/insegnamenti-dei-corsi-di-laurea';

final sampleTeachingCatalog = <int, List<TeachingHit>>{
  2027: const [
    TeachingHit(
      title: 'Algoritmi avanzati',
      url: '$_teachingBase/2027/algoritmi-avanzati',
      teachers: ['Bianchi Anna'],
      cfu: '6',
      degreeCourses: [
        "Informatica (Classe LM-18)-immatricolati nell'a.a. 2025/26",
      ],
    ),
    TeachingHit(
      title: 'Algoritmi avanzati',
      url: '$_teachingBase/2027/algoritmi-avanzati-0',
      teachers: ['Bianchi Anna'],
      cfu: '6',
      degreeCourses: [
        "Informatica (Classe LM-18)-immatricolati nell'a.a. 2026/2027",
      ],
    ),
  ],
  2025: const [
    TeachingHit(
      title: 'Algoritmi avanzati',
      url: '$_teachingBase/2025/algoritmi-avanzati',
      teachers: ['Neri Carlo'],
      cfu: '6',
      degreeCourses: [
        "Informatica (Classe LM-18)-immatricolati dall'a.a. 2014/2015 al "
            '2024/2025',
      ],
    ),
  ],
};

final sampleTeachingPages = <String, CourseInfo>{
  '$_teachingBase/2027/algoritmi-avanzati': const CourseInfo(
    title: 'Algoritmi avanzati',
    url: '$_teachingBase/2027/algoritmi-avanzati',
    academicYear: '2026/2027',
    cfu: '6',
    hours: '48',
    ssd: 'INF/01',
    language: 'Italiano',
    objectives: ['Saper progettare algoritmi efficienti.'],
    period: 'Primo semestre',
    assessment: 'Esame',
    grading: 'voto verbalizzato in trentesimi',
    editions: [
      CourseEdition(
        name: 'Edizione unica',
        coordinator: 'Bianchi Anna',
        period: 'Primo semestre',
        sections: [
          CourseSection(
            title: 'Programma',
            paragraphs: ['* Algoritmi di approssimazione', '- Tecniche greedy'],
          ),
          CourseSection(
            title: 'Modalità di verifica dell’apprendimento',
            paragraphs: ['Esame orale.'],
          ),
        ],
      ),
    ],
    teachers: [
      CourseTeacher(
        name: 'Bianchi Anna',
        officeHours: ['Su appuntamento', 'via Celoria 18'],
      ),
    ],
    teachingSites: [
      CourseLink(
        label: 'Algoritmi avanzati (a.a. 2026/27)',
        url: 'https://myariel.unimi.it/course/view.php?id=1',
      ),
    ],
  ),
  '$_teachingBase/2025/algoritmi-avanzati': const CourseInfo(
    title: 'Algoritmi avanzati',
    url: '$_teachingBase/2025/algoritmi-avanzati',
    academicYear: '2024/2025',
    cfu: '6',
    editions: [
      CourseEdition(
        name: 'Edizione unica',
        coordinator: 'Neri Carlo',
        sections: [
          CourseSection(title: 'Programma', paragraphs: ['Grafi e flussi.']),
        ],
      ),
    ],
  ),
};

const sampleStudentsCourses = [
  StudentsCourse(
    name: 'Algoritmi avanzati',
    groupTitle: 'Algoritmi avanzati - Informatica magistrale',
    telegramUrl: 'https://t.me/+algoritmi',
    links: [
      CourseLink(label: 'Ariel', url: 'https://abianchi.ariel.ctu.unimi.it/'),
    ],
  ),
];

const sampleAlgorithms = TimetableCourse(
  id: 'ECF1X-01_1',
  code: 'F1X-01',
  name: 'ALGORITMI AVANZATI',
  teacher: 'A. Bianchi',
  period: 'primo semestre',
);

const sampleAlgorithmsSecondEdition = TimetableCourse(
  id: 'ECF1X-01_2',
  code: 'F1X-01',
  name: 'ALGORITMI AVANZATI Ediz: Cognomi M-Z',
  teacher: 'C. Verdi',
  period: 'primo semestre',
);

/// Matched by name: its code differs from the plan's.
const sampleDistributed = TimetableCourse(
  id: 'ECZZ9-07_1',
  code: 'ZZ9-07',
  name: "SISTEMI DISTRIBUITI'",
  teacher: 'D. Neri',
  period: 'secondo semestre',
);

/// Not in the study plan.
const sampleVision = TimetableCourse(
  id: 'ECF1X-09_1',
  code: 'F1X-09',
  name: 'COMPUTER VISION',
  teacher: 'E. Gialli',
  period: 'primo semestre',
);

/// The plan's CRITTOGRAFIA has no course here.
const sampleTimetableCourses = [
  sampleAlgorithms,
  sampleAlgorithmsSecondEdition,
  sampleVision,
  sampleDistributed,
];

/// Lessons around [now] (default today): two today for ALGORITMI AVANZATI
/// (one of them cancelled), one tomorrow for SISTEMI DISTRIBUITI, one today
/// for COMPUTER VISION and one for the second edition of ALGORITMI.
List<Lesson> sampleLessons([DateTime? now]) {
  final t = now ?? DateTime.now();
  DateTime at(int dayOffset, int hour, [int minute = 0]) =>
      DateTime(t.year, t.month, t.day + dayOffset, hour, minute);
  return [
    Lesson(
      courseId: sampleAlgorithms.id,
      courseCode: 'F1X-01',
      courseName: 'ALGORITMI AVANZATI',
      start: at(0, 10, 30),
      end: at(0, 12, 30),
      type: 'Lezione',
      teacher: 'Bianchi Anna',
      teacherEmails: const ['anna.bianchi@unimi.it'],
      room: 'Aula Magna',
      roomCapacity: 300,
      site: 'Settore didattico',
      siteAddress: 'Via Celoria, 20, Milano',
      path: 'INFORMATICA [F1X] - 1 anno',
      notes: const ['Portare il portatile'],
    ),
    Lesson(
      courseId: sampleAlgorithms.id,
      courseCode: 'F1X-01',
      courseName: 'ALGORITMI AVANZATI',
      start: at(0, 14, 30),
      end: at(0, 16, 30),
      type: 'Esercitazione',
      teacher: 'Bianchi Anna',
      room: 'Aula 201',
      site: 'Settore didattico',
      cancelled: true,
    ),
    Lesson(
      courseId: sampleAlgorithmsSecondEdition.id,
      courseCode: 'F1X-01',
      courseName: 'ALGORITMI AVANZATI Ediz: Cognomi M-Z',
      start: at(0, 8, 30),
      end: at(0, 10, 30),
      type: 'Lezione',
      teacher: 'Verdi Carlo',
      room: 'Aula 301',
    ),
    Lesson(
      courseId: sampleDistributed.id,
      courseCode: 'ZZ9-07',
      courseName: 'SISTEMI DISTRIBUITI',
      start: at(1, 9),
      end: at(1, 11),
      type: 'Lezione',
      teacher: 'Neri Dario',
      room: 'Aula Beta',
    ),
    Lesson(
      courseId: sampleVision.id,
      courseCode: 'F1X-09',
      courseName: 'COMPUTER VISION',
      start: at(0, 16, 30),
      end: at(0, 18, 30),
      type: 'Laboratorio',
      teacher: 'Gialli Elena',
      room: 'Laboratorio Sigma',
    ),
  ];
}

/// A 1x1 PNG, standing in for a QR code.
final sampleQrPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

const sampleBookableRoom = LibraryRoom(
  id: 30,
  name: 'Egittologia - consultazione materiali della biblioteca',
  libraryId: 34,
  libraryName: 'Biblioteca di Egittologia',
  description: 'Consultazione in sede, riservata agli utenti @unimi.it.',
  durations: [Duration(hours: 1), Duration(minutes: 90), Duration(hours: 2)],
  seats: 8,
);

const sampleFreeRoom = LibraryRoom(
  id: 143,
  name: 'BSGU - Sala Centrale',
  libraryId: 68,
  libraryName: 'Biblioteca di Studi giuridici e umanistici - Sala Centrale',
  description:
      "Da giovedì 10/12 l'accesso alla Sala Centrale è libero: se non hai la "
      'Carta La Statale, genera il QR Code di accesso.',
  durations: [Duration(hours: 1)],
  seats: 120,
  access: RoomAccess.free,
);

const sampleAccessPass = LibraryRoom(
  id: 176,
  name: 'Accesso tramite QR Code',
  libraryId: 79,
  libraryName: "Biblioteche dell'Ateneo",
);

const sampleLibraryCatalog = LibraryCatalog(
  libraries: [
    Library(
      id: 34,
      name: 'Biblioteca di Egittologia',
      rooms: [sampleBookableRoom],
    ),
    Library(
      id: 68,
      name: 'Biblioteca di Studi giuridici e umanistici - Sala Centrale',
      rooms: [sampleFreeRoom],
    ),
  ],
  accessPass: sampleAccessPass,
);

final sampleLibraryReservations = [
  LibraryReservation(
    code: 'OLD001',
    start: DateTime(2025, 6, 6, 16, 30),
    end: DateTime(2025, 6, 6, 17, 30),
    roomId: 50,
    roomName: 'BICF - 1° Piano',
    libraryName: 'Biblioteca BICF',
    seat: 'Posto P1 13',
    status: 'CONFERMATA',
    repeatId: 100,
  ),
];

const ExamResults sampleExamResults = (
  exams: [
    ExamResult(
      code: 'F1X01',
      course: 'ALGORITMI AVANZATI',
      credits: '6',
      date: '10/02/2026',
      grade: '28',
      president: 'NERI GIULIA',
      status: 'Accettato il 13/02/2026 18:30',
      publishedOn: '12/02/2026',
    ),
  ],
  intermediate: [
    ExamResult(
      code: 'F1X02',
      course: 'CRITTOGRAFIA',
      date: '05/05/2026',
      grade: 'Respinto',
      publishedOn: '08/05/2026',
    ),
  ],
);

const sampleRegistrations = [
  ConfirmedRegistration(
    code: 'F1X04',
    course: 'BASI DI DATI',
    date: '20/01/2099',
    credits: '6',
    time: '09:30',
    kind: 'Scritto',
    type: 'Appello',
    president: 'NERI GIULIA',
    place: 'Aula Omega',
    position: '3',
    confirmationCode: '1A23BCDEF4-56GH',
  ),
];

const sampleOtherDegreeExams = [
  PlanExam(code: 'F1X09', name: 'COMPUTER VISION', credits: '6'),
  PlanExam(code: 'F1X10', name: 'INFORMATICA TEORICA', credits: '6'),
];

const samplePlanExams = [
  PlanExam(
    code: 'F1X01',
    name: 'ALGORITMI AVANZATI',
    credits: '6',
    sessions: [
      ExamSession(
        date: '08/01/2099',
        kind: 'ORALE',
        president: 'BIANCHI LUCA',
        canRegister: true,
      ),
      ExamSession(date: '29/03/2099', kind: 'ORALE', president: 'BIANCHI LUCA'),
    ],
  ),
  PlanExam(
    code: 'F1X02',
    name: 'SISTEMI DISTRIBUITI',
    credits: '6',
    sessions: [
      ExamSession(date: '30/03/2099', kind: 'SCRITTO', president: 'VERDI ANNA'),
    ],
  ),
  PlanExam(code: 'F1X03', name: 'CRITTOGRAFIA', credits: '3'),
];

final sampleStudent = StudentData(
  profile: ProfileData(
    name: 'Mario Rossi',
    degreeType: 'Laurea Magistrale',
    degree: 'Informatica',
    year: 2,
    entryType: 'Tempo pieno',
    serialNumber: '123456',
    lastEnrolmentYear: '2026/2027',
    residence: 'Milano',
    residencePhoneNumber: '',
    domicile: 'Milano',
    domicilePhoneNumber: '',
    mobilePhoneNumber: '',
    email: 'mario.rossi@studenti.unimi.it',
  ),
  curriculum: [
    CurriculumData(code: 'X0001', course: 'ALGORITMI AVANZATI', cfu: '6'),
    CurriculumData(code: 'X0002', course: 'PROVA FINALE', cfu: '39'),
  ],
  career: CareerData(
    recordedExamsNumber: 5,
    votesAverage: 28.5,
    lastRecordedExam: LastRecordedExam(
      course: 'ALGORITMI AVANZATI',
      date: '15-02-2026',
      vote: '30',
    ),
    totalCfu: 42,
  ),
  transcript: const Transcript(
    exams: [
      RecordedExam(
        course: 'BASI DI DATI',
        sector: 'INF/01',
        vote: '27',
        date: '20-01-2026',
        cfu: 9,
      ),
      RecordedExam(
        course: 'ALGORITMI AVANZATI',
        sector: 'INF/01',
        vote: '30L',
        date: '15-02-2026',
        cfu: 6,
      ),
    ],
    weightedAverage: 28.2,
    totalCfu: 15,
  ),
  bookings: const [
    ExamBooking(
      course: 'RETI DI CALCOLATORI',
      date: '20/01/2027',
      time: '09:30',
      place: 'Aula 201',
    ),
  ],
  status: const StudentStatus(
    badge: 'Il tuo badge Carta La Statale è attivo per i servizi universitari.',
    partTime: 'Non risultano iscrizioni a tempo parziale.',
  ),
  fees: const Fees(
    academicYear: '2026 - 2027',
    items: [
      Fee(
        reason: 'CONTRIB. REGIONE LOMBARDIA',
        installment: '1',
        due: 140,
        paid: 140,
        paymentDate: '01-10-2026',
        toPay: 0,
      ),
      Fee(
        reason: 'CONTR.2 RATA',
        installment: '2',
        due: 200,
        paid: 0,
        toPay: 200,
      ),
    ],
    messages: ['Puoi pagare la seconda rata entro la scadenza 02/02/2027.'],
  ),
  notices: const [
    Notice(
      title: 'Chiusura biblioteche',
      body: 'Le biblioteche resteranno chiuse il 24 dicembre.',
    ),
    Notice(
      title: 'Graduatoria borse',
      body: 'Sono state pubblicate le graduatorie.',
      url: 'https://www.unimi.it/it/archivio-avvisi/graduatoria',
    ),
    Notice(
      title: 'Proroga immatricolazioni',
      body: 'Le immatricolazioni sono prorogate.',
      date: '15/09/2026',
      links: [
        NoticeLink(
          label: 'Scopri di più',
          url: 'https://www.unimi.it/it/corsi',
        ),
        NoticeLink(
          label: 'Avviso proroga',
          url: 'https://www.unimi.it/files/avviso-proroga.pdf',
        ),
      ],
    ),
  ],
);

/// One event the student can register for, one of another degree course.
const sampleEvents = [
  UniEvent(
    title: 'Laboratorio di Robotica',
    date: '07/01/2027 14:30',
    registrationFrom: '12/10/2026',
    registrationTo: '09/11/2026',
  ),
  UniEvent(
    title: 'Esercitazione di Chimica',
    date: '08/01/2027 09:30',
    registrationFrom: '12/10/2026',
    registrationTo: '09/11/2026',
    available: false,
  ),
];
