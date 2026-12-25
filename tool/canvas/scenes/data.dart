import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/models/career_data.dart';
import 'package:open_statale/models/confirmed_registration.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/curriculum_data.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/models/last_exam.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/notice.dart';
import 'package:open_statale/models/profile_data.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/student_status.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/models/transcript.dart';
import 'package:open_statale/models/uni_event.dart';

import '../fakes/fake_unimi_data_source.dart';

const degree = 'INFORMATICA (Classe L-31) (codice F1A)';

RecordedExam _e(String c, String v, String d, double cfu) =>
    RecordedExam(course: c, sector: 'INFO-01/A', vote: v, date: d, cfu: cfu);

final transcript = Transcript(
  exams: [
    _e('PROGRAMMAZIONE', '28', '05-02-2025', 12),
    _e('MATEMATICA DEL CONTINUO', '24', '18-02-2025', 12),
    _e('ARCHITETTURA DEGLI ELABORATORI', '27', '12-06-2025', 6),
    _e('MATEMATICA DISCRETA', '26', '24-06-2025', 12),
    _e('LOGICA MATEMATICA', '29', '08-07-2025', 6),
    _e('FISICA', '23', '10-09-2025', 6),
    _e('LINGUA INGLESE', 'APPR', '19-11-2025', 6),
    _e('LINGUAGGI FORMALI E AUTOMI', '28', '20-01-2026', 6),
    _e('PROGRAMMAZIONE II', '30', '10-02-2026', 6),
    _e('ECONOMIA AZIENDALE', '27', '24-06-2026', 6),
    _e('RETI DI CALCOLATORI', '29', '07-07-2026', 12),
    _e('PROGRAMMAZIONE WEB E MOBILE', '30L', '15-12-2026', 6),
  ],
  weightedAverage: 27.2,
  totalCfu: 96,
);

const _left = [
  ('F1A21', 'BASI DI DATI', '12'),
  ('F1A22', 'SISTEMI OPERATIVI', '12'),
  ('F1A23', 'ALGORITMI E STRUTTURE DATI', '12'),
  ('F1A24', 'INGEGNERIA DEL SOFTWARE', '12'),
  ('F1A25', 'STATISTICA E ANALISI DEI DATI', '6'),
  ('F1A26', 'SICUREZZA E PRIVATEZZA', '6'),
  ('F1A27', 'SISTEMI DISTRIBUITI', '6'),
  ('F1A28', 'INTELLIGENZA ARTIFICIALE', '6'),
  ('F1A29', 'INFORMATICA TEORICA', '6'),
  ('F1A30', 'PROVA FINALE', '6'),
];

const fees = Fees(
  academicYear: '2026/2027',
  items: [
    Fee(
      reason: 'CONTRIBUTO UNICO',
      installment: '2',
      due: 412,
      paid: 0,
      toPay: 412,
    ),
    Fee(
      reason: 'TASSA REGIONALE',
      installment: '1',
      due: 140,
      paid: 140,
      paymentDate: '18-09-2026',
      toPay: 0,
    ),
    Fee(
      reason: 'IMPOSTA DI BOLLO',
      installment: '1',
      due: 16,
      paid: 16,
      paymentDate: '18-09-2026',
      toPay: 0,
    ),
  ],
  messages: ['Puoi pagare la seconda rata entro la scadenza 29/01/2027.'],
);
const feesMany = Fees(
  academicYear: '2026/2027',
  items: [
    Fee(
      reason: 'CONTRIBUTO UNICO',
      installment: '2',
      due: 412,
      paid: 0,
      toPay: 412,
    ),
    Fee(
      reason: 'CONTRIBUTO UNICO',
      installment: '3',
      due: 206,
      paid: 0,
      toPay: 206,
    ),
    Fee(
      reason: 'TASSA REGIONALE',
      installment: '1',
      due: 140,
      paid: 140,
      paymentDate: '18-09-2026',
      toPay: 0,
    ),
    Fee(
      reason: 'IMPOSTA DI BOLLO',
      installment: '1',
      due: 16,
      paid: 16,
      paymentDate: '18-09-2026',
      toPay: 0,
    ),
  ],
  messages: ['Puoi pagare la seconda rata entro la scadenza 29/01/2027.'],
);
const feesPaid = Fees(
  academicYear: '2026/2027',
  items: [
    Fee(
      reason: 'CONTRIBUTO UNICO',
      installment: '1',
      due: 412,
      paid: 412,
      paymentDate: '18-11-2026',
      toPay: 0,
    ),
    Fee(
      reason: 'TASSA REGIONALE',
      installment: '1',
      due: 140,
      paid: 140,
      paymentDate: '18-09-2026',
      toPay: 0,
    ),
    Fee(
      reason: 'IMPOSTA DI BOLLO',
      installment: '1',
      due: 16,
      paid: 16,
      paymentDate: '18-09-2026',
      toPay: 0,
    ),
  ],
);

const notices = [
  Notice(
    title: 'Sessione invernale: aule e turni',
    body: 'Le aule degli appelli di gennaio e febbraio sono nella pagina di ogni esame.',
    url: 'https://www.unimi.it/it/avviso',
    date: '08/01/2027',
  ),
  Notice(
    title: 'Biblioteche: orari di gennaio',
    body: "Da lunedì 11 gennaio le sale tornano all'orario completo.",
    date: '07/01/2027',
  ),
  Notice(
    title: 'Bando per le collaborazioni studentesche',
    body: 'Le domande si presentano online entro il 5 febbraio.',
    date: '04/01/2027',
    links: [
      NoticeLink(
        label: 'Come partecipare',
        url: 'https://www.unimi.it/it/collaborazioni',
      ),
      NoticeLink(label: 'Bando 2027', url: 'https://www.unimi.it/bando.pdf'),
    ],
  ),
];

const bookings = [
  ExamBooking(
    course: 'BASI DI DATI',
    date: '20/01/2027',
    time: '09:30',
    place: 'Aula Alfa',
  ),
  ExamBooking(
    course: 'SISTEMI OPERATIVI',
    date: '04/02/2027',
    time: '14:00',
    place: 'Aula Sigma',
  ),
];

const badge =
    'Il tuo badge Carta La Statale è attivo per i servizi universitari.';
const fullTime = 'Non risultano iscrizioni a tempo parziale.';

StudentData student({
  Fees fee = fees,
  List<String> pending = const ['STATISTICA E ANALISI DEI DATI · 28'],
  List<ExamBooking> booked = bookings,
  List<Notice> news = notices,
  bool fresh = false,
}) => StudentData(
  profile: ProfileData(
    name: 'MARTA RINALDI',
    degreeType: 'Corso di Laurea Triennale',
    degree: degree,
    year: fresh ? 1 : 3,
    entryType: 'Immatricolazione',
    serialNumber: '000123A',
    lastEnrolmentYear: '2026/2027',
    residence: 'Via dei Tigli 12, Lodi (LO)',
    residencePhoneNumber: '',
    domicile: 'Via Pascoli 40, Milano (MI)',
    domicilePhoneNumber: '',
    mobilePhoneNumber: '333 000 0000',
    email: 'marta.rinaldi@studenti.unimi.it',
  ),
  curriculum: [
    if (!fresh)
      for (final (i, e) in transcript.exams.indexed)
        CurriculumData(
          code: 'F1A0${i + 1}',
          course: e.course,
          cfu: '${e.cfu.toInt()}',
        ),
    for (final (code, name, cfu) in _left)
      CurriculumData(code: code, course: name, cfu: cfu),
  ],
  career: CareerData(
    recordedExamsNumber: fresh ? 0 : 12,
    votesAverage: fresh ? 0 : 27.36,
    lastRecordedExam: LastRecordedExam(
      course: fresh ? '' : 'PROGRAMMAZIONE WEB E MOBILE',
      date: fresh ? '' : '15-12-2026',
      vote: fresh ? '' : '30L',
    ),
    totalCfu: fresh ? 0 : 96,
  ),
  transcript: fresh ? Transcript.empty : transcript,
  bookings: booked,
  status: StudentStatus(
    badge: badge,
    partTime: fullTime,
    hasPendingResults: pending.isNotEmpty,
    pendingResults: pending,
  ),
  fees: fee,
  notices: news,
);

ExamSession _s(
  String date,
  String kind,
  String president, {
  bool open = false,
  String from = '',
  String to = '',
  String time = '',
  String place = '',
}) => ExamSession(
  date: date,
  kind: kind,
  president: president,
  canRegister: open,
  opensOn: from,
  closesOn: to,
  time: time,
  place: place,
  type: 'Appello',
  hasDetail: true,
  closedReason: open
      ? ''
      : "L'appello non è aperto alle iscrizioni in questo momento.",
);

final planExams = [
  PlanExam(
    code: 'F1A21',
    name: 'BASI DI DATI',
    credits: '12',
    sessions: [
      _s(
        '20/01/2027',
        'SCRITTO',
        'NERI GIULIA',
        from: '21/12/2026',
        to: '13/01/2027',
        time: '09:30',
        place: 'Aula Alfa',
      ),
    ],
  ),
  PlanExam(
    code: 'F1A22',
    name: 'SISTEMI OPERATIVI',
    credits: '12',
    sessions: [
      _s(
        '04/02/2027',
        'SCRITTO',
        'ROSSI LUCA',
        from: '04/01/2027',
        to: '28/01/2027',
        time: '14:00',
        place: 'Aula Sigma',
      ),
      _s(
        '24/02/2027',
        'SCRITTO',
        'ROSSI LUCA',
        from: '01/02/2027',
        to: '17/02/2027',
        time: '14:00',
        place: 'Aula Sigma',
      ),
    ],
  ),
  PlanExam(
    code: 'F1A23',
    name: 'ALGORITMI E STRUTTURE DATI',
    credits: '12',
    sessions: [
      _s(
        '09/02/2027',
        'SCRITTO',
        'BIANCHI LUCA',
        open: true,
        from: '07/01/2027',
        to: '02/02/2027',
        time: '09:00',
        place: 'Aula Beta',
      ),
      _s(
        '26/02/2027',
        'SCRITTO',
        'BIANCHI LUCA',
        from: '01/02/2027',
        to: '19/02/2027',
        time: '09:00',
        place: 'Aula Beta',
      ),
    ],
  ),
  PlanExam(
    code: 'F1A24',
    name: 'INGEGNERIA DEL SOFTWARE',
    credits: '12',
    sessions: [
      _s(
        '15/02/2027',
        'ORALE',
        'GIALLI ELENA',
        from: '25/01/2027',
        to: '08/02/2027',
        time: '10:00',
        place: 'Aula Gamma',
      ),
      _s(
        '01/03/2027',
        'ORALE',
        'GIALLI ELENA',
        from: '08/02/2027',
        to: '22/02/2027',
        time: '10:00',
        place: 'Aula Gamma',
      ),
    ],
  ),
  PlanExam(
    code: 'F1A26',
    name: 'SICUREZZA E PRIVATEZZA',
    credits: '6',
    sessions: [
      _s(
        '22/02/2027',
        'SCRITTO',
        'NERI DARIO',
        from: '01/02/2027',
        to: '15/02/2027',
        time: '14:30',
        place: 'Aula Alfa',
      ),
    ],
  ),
  const PlanExam(code: 'F1A27', name: 'SISTEMI DISTRIBUITI', credits: '6'),
  const PlanExam(code: 'F1A28', name: 'INTELLIGENZA ARTIFICIALE', credits: '6'),
  const PlanExam(code: 'F1A29', name: 'INFORMATICA TEORICA', credits: '6'),
];

const otherExams = [
  PlanExam(code: 'F1A41', name: 'COMPUTER GRAPHICS', credits: '6'),
  PlanExam(code: 'F1A42', name: 'CRITTOGRAFIA', credits: '6'),
  PlanExam(code: 'F1A43', name: 'PROGETTAZIONE DI VIDEOGIOCHI', credits: '6'),
];

const _web = ExamResult(
  code: 'F1A12',
  course: 'PROGRAMMAZIONE WEB E MOBILE',
  credits: '6',
  date: '10/12/2026',
  grade: '30L',
  president: 'BIANCHI ANNA',
  status: 'Accettato il 15/12/2026 18:30',
  publishedOn: '14/12/2026',
);
const _stat = ExamResult(
  code: 'F1A25',
  course: 'STATISTICA E ANALISI DEI DATI',
  credits: '6',
  date: '07/01/2027',
  grade: '28',
  president: 'NERI GIULIA',
  publishedOn: '08/01/2027',
);
const _soAbsent = ExamResult(
  code: 'F1A22',
  course: 'SISTEMI OPERATIVI',
  credits: '12',
  date: '12/11/2026',
  grade: 'Assente',
  president: 'ROSSI LUCA',
  publishedOn: '13/11/2026',
);
const _partial = ExamResult(
  code: 'F1A23',
  course: 'ALGORITMI E STRUTTURE DATI',
  credits: '12',
  date: '18/11/2026',
  grade: '27',
  president: 'BIANCHI LUCA',
  publishedOn: '24/11/2026',
);
const failed = ExamResult(
  code: 'F1A26',
  course: 'SICUREZZA E PRIVATEZZA',
  credits: '6',
  date: '08/01/2027',
  grade: 'Respinto',
  president: 'NERI DARIO',
  publishedOn: '11/01/2027',
);
const freshPartial = ExamResult(
  code: 'F1A24',
  course: 'INGEGNERIA DEL SOFTWARE',
  credits: '12',
  date: '07/01/2027',
  grade: '26',
  president: 'GIALLI ELENA',
  publishedOn: '11/01/2027',
);

const ExamResults results = (
  exams: [_stat, _web, _soAbsent],
  intermediate: [_partial],
);
const ExamResults resultsFailed = (
  exams: [failed, _web, _soAbsent],
  intermediate: [_partial],
);
const ExamResults resultsNew = (
  exams: [_web, _soAbsent],
  intermediate: [freshPartial, _partial],
);
const ExamResults resultsMany = (
  exams: [_stat, failed, _web, _soAbsent],
  intermediate: [freshPartial, _partial],
);

const registrations = [
  ConfirmedRegistration(
    code: 'F1A21',
    course: 'BASI DI DATI',
    date: '20/01/2027',
    credits: '12',
    time: '09:30',
    kind: 'Scritto',
    type: 'Appello',
    president: 'NERI GIULIA',
    place: 'Aula Alfa',
    position: '3',
    confirmationCode: '1A23BCDEF4-56GH',
  ),
  ConfirmedRegistration(
    code: 'F1A22',
    course: 'SISTEMI OPERATIVI',
    date: '04/02/2027',
    credits: '12',
    time: '14:00',
    kind: 'Scritto',
    type: 'Appello',
    president: 'ROSSI LUCA',
    place: 'Aula Sigma',
    position: '18',
    confirmationCode: '7K90LMNPQ2-13RS',
  ),
];

const events = [
  UniEvent(
    title: 'Laboratorio di robotica educativa',
    date: '21/01/2027 14:30',
    registrationFrom: '04/01/2027',
    registrationTo: '18/01/2027',
  ),
  UniEvent(
    title: 'Seminario: scrivere la tesi in LaTeX',
    date: '10/02/2027 10:30',
    registrationFrom: '25/01/2027',
    registrationTo: '08/02/2027',
  ),
  UniEvent(
    title: 'Laboratorio di elettronica',
    date: '14/01/2027 09:30',
    registrationFrom: '01/12/2026',
    registrationTo: '22/12/2026',
  ),
  UniEvent(
    title: 'Esercitazione di chimica organica',
    date: '15/01/2027 09:30',
    registrationFrom: '01/12/2026',
    registrationTo: '22/12/2026',
    available: false,
  ),
];

const cAlgo = TimetableCourse(
  id: 'ECF1A23_1',
  code: 'F1A23',
  name: 'ALGORITMI E STRUTTURE DATI',
  teacher: 'L. Bianchi',
  period: 'primo semestre',
);
const cIng = TimetableCourse(
  id: 'ECF1A24_1',
  code: 'F1A24',
  name: 'INGEGNERIA DEL SOFTWARE',
  teacher: 'E. Gialli',
  period: 'primo semestre',
);
const cSic = TimetableCourse(
  id: 'ECF1A26_1',
  code: 'F1A26',
  name: 'SICUREZZA E PRIVATEZZA',
  teacher: 'D. Neri',
  period: 'primo semestre',
);
const cSic2 = TimetableCourse(
  id: 'ECF1A26_2',
  code: 'F1A26',
  name: 'SICUREZZA E PRIVATEZZA',
  teacher: 'P. Viola',
  period: 'primo semestre',
);
const cGraf = TimetableCourse(
  id: 'ECF1A41_1',
  code: 'F1A41',
  name: 'COMPUTER GRAPHICS',
  teacher: 'R. Verdi',
  period: 'primo semestre',
);
const cGame = TimetableCourse(
  id: 'ECF1A43_1',
  code: 'F1A43',
  name: 'PROGETTAZIONE DI VIDEOGIOCHI',
  teacher: 'R. Verdi',
  period: 'secondo semestre',
);
const catalog = [cAlgo, cIng, cSic, cSic2, cGraf, cGame];
const selection = TimetableSelection(extra: [cGraf], hidden: {'ECF1A26_2'});

Lesson _l(
  TimetableCourse c,
  int day,
  int h,
  int m,
  String room,
  String teacher, {
  String type = 'Lezione',
  bool cancelled = false,
  List<String> notes = const [],
  List<String> mail = const [],
  int seats = 120,
}) => Lesson(
  courseId: c.id,
  courseCode: c.code,
  courseName: c.name,
  start: DateTime(2027, 1, day, h, m),
  end: DateTime(2027, 1, day, h + 2, m),
  type: type,
  teacher: teacher,
  teacherEmails: mail,
  room: room,
  roomCapacity: seats,
  site: 'Settore didattico',
  siteAddress: 'Via Celoria, 20, Milano',
  path: 'INFORMATICA [F1A] - 3 anno',
  cancelled: cancelled,
  notes: notes,
);

final lessons = [
  _l(
    cAlgo,
    11,
    10,
    30,
    'Aula Beta',
    'Bianchi Luca',
    notes: ['Portare il portatile'],
    mail: ['bianchi.docente@example.org'],
  ),
  _l(cIng, 11, 14, 30, 'Aula Gamma', 'Gialli Elena'),
  _l(cSic, 12, 8, 30, 'Aula Alfa', 'Neri Dario'),
  _l(cAlgo, 13, 10, 30, 'Aula Beta', 'Bianchi Luca', type: 'Esercitazione'),
  _l(
    cIng,
    13,
    14,
    30,
    'Laboratorio Sigma',
    'Gialli Elena',
    type: 'Laboratorio',
    cancelled: true,
  ),
  _l(cSic, 14, 8, 30, 'Aula Alfa', 'Neri Dario'),
  _l(cIng, 15, 10, 30, 'Aula Gamma', 'Gialli Elena'),
  _l(cAlgo, 18, 10, 30, 'Aula Beta', 'Bianchi Luca'),
];

const _hours = [
  Duration(hours: 1),
  Duration(hours: 2),
  Duration(hours: 3),
  Duration(hours: 4),
  Duration(hours: 5),
];

const roomLaw = LibraryRoom(
  id: 81,
  name: 'BSGU - Diritto del Lavoro',
  seats: 10,
  durations: _hours,
  description:
      'La prenotazione può essere effettuata con tre giorni di anticipo fino al giorno di utilizzo compreso.\n'
      "ATTENZIONE: la prenotazione verrà cancellata se l'utente non si presenta entro 30 minuti dall'inizio della stessa.",
);
const roomFree = LibraryRoom(
  id: 143,
  name: 'BSGU - Sala Centrale',
  seats: 120,
  access: RoomAccess.free,
  description: "L'accesso alla Sala Centrale è libero: se non hai la Carta La Statale, genera il QR Code di accesso.",
);
const roomClosed = LibraryRoom(
  id: 60,
  name: 'Matematica',
  seats: 40,
  access: RoomAccess.closed,
  description: 'La sala è chiusa per lavori fino a nuova comunicazione.',
);
const pass = LibraryRoom(
  id: 176,
  name: 'Accesso tramite QR Code',
  libraryId: 79,
  libraryName: "Biblioteche dell'Ateneo",
);
const _bicf = 'Biblioteca BICF';
const _law = 'Biblioteca di Studi giuridici e umanistici - Diritto del Lavoro';

final libraryCatalog = LibraryCatalog(
  accessPass: pass,
  libraries: [
    for (final (id, name, rooms) in const <(int, String, List<LibraryRoom>)>[
      (
        1,
        _bicf,
        [
          LibraryRoom(
            id: 50,
            name: 'BICF - Piano Terra/Groundfloor',
            access: RoomAccess.free,
            seats: 90,
          ),
          LibraryRoom(
            id: 51,
            name: 'BICF- 1° Piano, Last Minute/1° floor, last minute',
            access: RoomAccess.free,
            seats: 60,
          ),
        ],
      ),
      (
        2,
        'Biblioteca di Egittologia',
        [
          LibraryRoom(
            id: 30,
            name: 'Egittologia - riservata utenti @unimi/@studenti - solo consultazione materiali della biblioteca',
            seats: 8,
            durations: _hours,
          ),
        ],
      ),
      (3, 'Biblioteca di Matematica', [roomClosed]),
      (
        4,
        'Biblioteca di Scienze Politiche',
        [
          LibraryRoom(
            id: 70,
            name: 'Scienze Politiche - infolab',
            seats: 24,
            durations: _hours,
          ),
        ],
      ),
      (5, _law, [roomLaw]),
      (
        6,
        'Biblioteca di Studi giuridici e umanistici - Sala Centrale',
        [roomFree],
      ),
      (
        7,
        'Biblioteca Polo Lingue sala di anglistica',
        [
          LibraryRoom(
            id: 90,
            name: 'Studio in sede Biblioteca di Lingue - Anglistica',
            seats: 16,
            durations: _hours,
          ),
        ],
      ),
    ])
      () {
        final l = Library(id: id, name: name);
        return l.withRooms([for (final r in rooms) r.inLibrary(l)]);
      }(),
  ],
);

final reservations = [
  LibraryReservation(
    code: '7F3A21',
    start: DateTime(2027, 1, 12, 10),
    end: DateTime(2027, 1, 12, 11),
    roomId: 81,
    roomName: 'BSGU - Diritto del Lavoro',
    libraryName: _law,
    seat: 'Posto 05',
    status: 'CONFERMATA',
    repeatId: 1,
  ),
  LibraryReservation(
    code: '2B8E40',
    start: DateTime(2027, 1, 14, 15),
    end: DateTime(2027, 1, 14, 17),
    roomId: 82,
    roomName: 'BSGU - Sala Senato',
    libraryName: 'Biblioteca di Studi giuridici e umanistici - Sala Senato',
    seat: 'Posto 18',
    status: 'CONFERMATA',
    repeatId: 2,
  ),
];
final pastReservations = [
  LibraryReservation(
    code: '9C1D2E',
    start: DateTime(2026, 12, 22, 10),
    end: DateTime(2026, 12, 22, 11),
    roomId: 30,
    roomName: 'Egittologia',
    libraryName: 'Biblioteca di Egittologia',
    status: 'CONFERMATA',
    repeatId: 3,
  ),
  LibraryReservation(
    code: '60EA7B',
    start: DateTime(2026, 7, 2, 11),
    end: DateTime(2026, 7, 2, 11, 30),
    roomId: 51,
    roomName: 'BICF - 1° Piano',
    libraryName: _bicf,
    seat: 'Posto P1 LM 148',
    status: 'CONFERMATA',
    repeatId: 4,
  ),
];
final passReservation = LibraryReservation(
  code: 'QRPASS',
  start: DateTime(2027, 1, 11, 8),
  end: DateTime(2027, 1, 11, 23, 59),
  roomId: 176,
  roomName: pass.name,
  libraryName: pass.libraryName,
  status: 'CONFERMATA',
  qrCode: sampleQrPng,
);

const _url = 'https://www.unimi.it/it/corsi/insegnamenti-dei-corsi-di-laurea';
const _deg =
    "Informatica (Classe L-31)-immatricolati dall'a.a. 2024/2025 al 2026/2027";
const softwareInfo = CourseInfo(
  title: 'Ingegneria del software',
  url: '$_url/2027/ingegneria-del-software',
  academicYear: '2026/2027',
  cfu: '12',
  hours: '96',
  ssd: 'INFO-01/A',
  language: 'Italiano',
  degreeCourses: [_deg],
  objectives: [
    'Conoscere le fasi di sviluppo di un sistema software e saperlo progettare in gruppo.',
  ],
  outcomes: [
    'Lo studente saprà raccogliere i requisiti, scegliere un’architettura e verificare il codice con i test.',
  ],
  period: 'Primo semestre',
  assessment: 'Esame',
  grading: 'voto verbalizzato in trentesimi',
  editions: [
    CourseEdition(
      name: 'Edizione unica',
      coordinator: 'Gialli Elena',
      period: 'Primo semestre',
      sections: [
        CourseSection(
          title: 'Programma',
          paragraphs: [
            '* Processi di sviluppo e metodi agili',
            '* Raccolta e analisi dei requisiti',
            '* Progettazione con UML',
            '* Design pattern',
            '* Verifica e testing',
          ],
        ),
        CourseSection(
          title: 'Prerequisiti',
          paragraphs: ['Programmazione a oggetti.'],
        ),
        CourseSection(
          title: 'Metodi didattici',
          paragraphs: ['Lezioni e laboratorio.'],
        ),
        CourseSection(
          title: 'Materiale di riferimento',
          paragraphs: ['Dispense del corso.'],
        ),
        CourseSection(
          title: 'Modalità di verifica dell’apprendimento e criteri di valutazione',
          paragraphs: ['Progetto di gruppo e prova orale.'],
        ),
      ],
    ),
  ],
  teachers: [
    CourseTeacher(
      name: 'Gialli Elena',
      website: 'https://gialli.example.org',
      officeHours: ['Su appuntamento'],
    ),
  ],
  teachingSites: [
    CourseLink(
      label: 'Ingegneria del software (a.a. 2026/27)',
      url: 'https://myariel.unimi.it/course/view.php?id=1',
    ),
  ],
);
TeachingHit _hit(int y) => TeachingHit(
  title: 'Ingegneria del software',
  url: '$_url/$y/ingegneria-del-software',
  teachers: const ['Gialli Elena'],
  cfu: '12',
  degreeCourses: const [_deg],
);

/// Everything the student of the canvas has.
class CanvasSource extends FakeUnimiDataSource {
  CanvasSource({
    StudentData? who,
    ExamResults res = results,
    bool signedIn = true,
    List<LibraryReservation>? seats,
  }) : super(hasSavedSession: signedIn, student: who ?? student()) {
    this.planExams = _plan;
    otherDegreeExams = otherExams;
    examResults = res;
    this.registrations = _regs;
    this.events = _events;
    this.libraryCatalog = _library;
    libraryReservations
      ..clear()
      ..addAll(seats ?? [..._next, ...pastReservations]);
    timetableCourses = catalog;
    allLessons = lessons;
    degreeCourses = const {'F1A': 'Informatica (Classe L-31)'};
    teachingYears = const [2027, 2026, 2025];
    teachingCatalog = {
      2027: [_hit(2027)],
      2026: [_hit(2026)],
    };
    teachingPages = {
      '$_url/2027/ingegneria-del-software': softwareInfo,
      '$_url/2026/ingegneria-del-software': softwareInfo,
    };
    teacherPages = {
      'Gialli Elena': const TeacherPage(
        name: 'Gialli Elena',
        url: 'https://www.unimi.it/it/ugov/person/elena-gialli',
      ),
    };
    studentsCourses = const [
      StudentsCourse(
        name: 'Ingegneria del software',
        groupTitle: 'Ingegneria del software',
        telegramUrl: 'https://t.me/+esempio',
      ),
    ];
  }

  static final _plan = planExamsData;
  static const _regs = registrationsData;
  static const _events = eventsData;
  static final _library = libraryCatalogData;
  static final _next = reservations;

  @override
  Future<NoticeDetail> fetchNotice(String url) async => const NoticeDetail(
    title: 'Sessione invernale: aule e turni',
    date: 'Venerdì, 8 Gennaio, 2027',
    paragraphs: [
      'Le aule degli appelli di gennaio e febbraio sono nella pagina di ogni esame.',
      'Presentati almeno 15 minuti prima, con la Carta La Statale o un documento.',
    ],
    links: [
      NoticeLink(
        label: 'Calendario della sessione',
        url: 'https://www.unimi.it/calendario.pdf',
      ),
      NoticeLink(label: 'Sedi e aule', url: 'https://www.unimi.it/it/sedi'),
    ],
  );

  @override
  Future<List<PlanExam>> fetchPlanExams() async => this.planExams;

  @override
  Future<List<ExamSession>> fetchExamSessions(String examCode) async =>
      planExams.where((e) => e.code == examCode).firstOrNull?.sessions ??
      const [];

  @override
  Future<List<DateTime>> fetchLibraryDays(
    LibraryRoom room,
    Duration duration,
  ) async => [
    for (final d in [12, 13, 14]) DateTime(2027, 1, d),
  ];

  @override
  Future<List<LibrarySlot>> fetchLibrarySlots(
    LibraryRoom room,
    DateTime day,
    Duration duration,
  ) async => [
    for (final (h, m, free) in const [
      (9, 0, 10),
      (10, 30, 7),
      (11, 0, 4),
      (14, 0, 1),
      (15, 30, 6),
      (16, 0, 3),
    ])
      LibrarySlot(
        room: room,
        start: DateTime(day.year, day.month, day.day, h, m),
        end: DateTime(day.year, day.month, day.day, h, m).add(duration),
        available: free,
        total: 10,
      ),
  ];
}

final planExamsData = planExams;
const registrationsData = registrations;
const eventsData = events;
final libraryCatalogData = libraryCatalog;
