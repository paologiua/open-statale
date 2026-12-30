/// An exam of the study plan not passed yet, with its sessions, from the
/// exam registration service on studente.unimi.it.
class PlanExam {
  const PlanExam({
    required this.code,
    required this.name,
    this.credits = '',
    this.sessions = const [],
  });

  final String code;
  final String name;
  final String credits;

  /// In date order, as listed by the site.
  final List<ExamSession> sessions;

  /// Whether registration is open for at least one session.
  bool get canRegister => sessions.any((s) => s.canRegister);

  /// Who presides over its sessions: usually who holds the course.
  List<String> get presidents => {
    for (final s in sessions)
      if (s.president.isNotEmpty) s.president,
  }.toList();

  /// The first session from [today] on, null if there is none.
  ExamSession? nextSession({DateTime? today}) {
    final now = today ?? DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    for (final session in sessions) {
      final day = session.day;
      if (day == null || !day.isBefore(start)) return session;
    }
    return null;
  }

  /// The session that matters to who hasn't registered: the first open to
  /// registration, else the next one. Null if there is none.
  ExamSession? sessionToTake({DateTime? today}) =>
      sessions.where((s) => s.canRegister).firstOrNull ??
      nextSession(today: today);

  /// The sessions from [today] on.
  List<ExamSession> upcoming({DateTime? today}) {
    final now = today ?? DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    return [
      for (final s in sessions)
        if (s.day case final day? when !day.isBefore(start)) s,
    ];
  }

  PlanExam withSessions(List<ExamSession> sessions) =>
      PlanExam(code: code, name: name, credits: credits, sessions: sessions);
}

/// An exam session ("appello"). The fields after [canRegister] come from its
/// "Ulteriori informazioni" box and are empty until it is loaded. The list of
/// the plan loads it only for [PlanExam.sessionToTake].
class ExamSession {
  const ExamSession({
    required this.date,
    this.kind = '',
    this.president = '',
    this.canRegister = false,
    this.opensOn = '',
    this.closesOn = '',
    this.time = '',
    this.place = '',
    this.type = '',
    this.closedReason = '',
    this.hasDetail = false,
  });

  /// dd/MM/yyyy.
  final String date;

  /// How it is taken, as the site writes it: "SCRITTO", "Orale"...
  final String kind;
  final String president;

  /// Registration is open right now.
  final bool canRegister;

  /// Registration window, dd/MM/yyyy.
  final String opensOn;
  final String closesOn;

  /// HH:mm.
  final String time;
  final String place;

  /// "Appello", "Prova in itinere"...
  final String type;

  /// Why registration isn't possible, as explained by the site.
  final String closedReason;

  /// Its box has been read, or it has none: there is nothing more to load.
  final bool hasDetail;

  DateTime? get day => parseExamDate(date);
  DateTime? get opensDay => parseExamDate(opensOn);
  DateTime? get closesDay => parseExamDate(closesOn);

  /// Registration isn't open but may still open: neither the session nor its
  /// registration window is over.
  bool mayOpen({DateTime? today}) {
    final now = today ?? DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final day = this.day;
    return !canRegister &&
        day != null &&
        !day.isBefore(start) &&
        !(closesDay?.isBefore(start) ?? false);
  }

  ExamSession withDetail({
    String? kind,
    String? president,
    String? opensOn,
    String? closesOn,
    String? time,
    String? place,
    String? type,
    String? closedReason,
  }) => ExamSession(
    date: date,
    canRegister: canRegister,
    hasDetail: true,
    kind: _or(kind, this.kind),
    president: _or(president, this.president),
    opensOn: _or(opensOn, this.opensOn),
    closesOn: _or(closesOn, this.closesOn),
    time: _or(time, this.time),
    place: _or(place, this.place),
    type: _or(type, this.type),
    closedReason: _or(closedReason, this.closedReason),
  );

  static String _or(String? value, String fallback) =>
      value == null || value.isEmpty ? fallback : value;
}

/// An exam session the student wants to be told about when registration opens:
/// the code of the exam and the date of the session, dd/MM/yyyy.
typedef ExamAlert = ({String code, String date});

/// What is known of the session of an [ExamAlert], to tell about it without
/// loading it: the name of the exam as the site writes it, and when
/// registration opens and closes, dd/MM/yyyy. "" what isn't known yet.
/// The exams outside the study plan aren't loaded with it: what is saved here
/// is all that Home knows of them.
typedef ExamAlertDetail = ({
  String name,
  String opensOn,
  String closesOn,
  bool outsidePlan,
});

typedef ExamAlertDetails = Map<ExamAlert, ExamAlertDetail>;

const unknownAlertDetail = (
  name: '',
  opensOn: '',
  closesOn: '',
  outsidePlan: false,
);

/// The day of a dd/MM/yyyy date, null if it isn't one.
DateTime? parseExamDate(String text) {
  final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(text);
  if (match == null) return null;
  return DateTime(
    int.parse(match.group(3)!),
    int.parse(match.group(2)!),
    int.parse(match.group(1)!),
  );
}
