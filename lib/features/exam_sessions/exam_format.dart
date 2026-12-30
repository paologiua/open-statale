import 'package:open_statale/features/library/library_format.dart';
import 'package:open_statale/features/shared/formatters.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/timetable.dart';

/// Whether the day of [booking] is before today. Not when it isn't known.
bool _isOver(ExamBooking booking, DateTime now) =>
    booking.day?.isBefore(DateTime(now.year, now.month, now.day)) ?? false;

/// The registration of the student for [exam], unless it is over.
ExamBooking? bookingOf(
  PlanExam exam,
  List<ExamBooking> bookings, {
  required DateTime now,
}) {
  final name = normalizeName(exam.name);
  return bookings
      .where((b) => normalizeName(b.course) == name && !_isOver(b, now))
      .firstOrNull;
}

/// Whether the student has registered for this [session] of [exam].
bool isBookedFor(
  PlanExam exam,
  ExamSession session,
  List<ExamBooking> bookings,
) {
  final name = normalizeName(exam.name);
  return bookings.any(
    (b) => b.date == session.date && normalizeName(b.course) == name,
  );
}

/// Whether registration is open at [now] by the days saved in [detail], both
/// included. Not if one isn't known.
bool isOpenBySavedDays(ExamAlertDetail detail, {required DateTime now}) {
  final opens = parseExamDate(detail.opensOn);
  final closes = parseExamDate(detail.closesOn);
  final today = DateTime(now.year, now.month, now.day);
  return opens != null &&
      closes != null &&
      !opens.isAfter(today) &&
      !closes.isBefore(today);
}

/// What the bell of a session says to a screen reader.
String alertLabel(ExamSession session) => session.canRegister
    ? 'Avvisami prima che chiudano le iscrizioni per il ${session.date}'
    : 'Avvisami quando aprono le iscrizioni per il ${session.date}';

/// How long is left to register: "Ancora 17 giorni", "Fino a domani".
String closingIn(DateTime closes, {required DateTime now}) {
  // In UTC every day is 24 hours long.
  final days = DateTime.utc(
    closes.year,
    closes.month,
    closes.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  return switch (days) {
    <= 0 => 'Ultimo giorno',
    1 => 'Fino a domani',
    _ => 'Ancora $days giorni',
  };
}

/// "Iscrizioni dal 7 gennaio", "" if the day isn't known or isn't to come.
String openingLine(DateTime? day, {required DateTime now}) =>
    day == null || !day.isAfter(now)
    ? ''
    : 'Iscrizioni ${withArticle('dal', day, now: now)}';

/// "al 18 gennaio", "all'11 gennaio", "l'8 gennaio".
String withArticle(String article, DateTime day, {required DateTime now}) {
  final date = formatMonthDay(day, now: now);
  if (day.day != 8 && day.day != 11) return '$article $date';
  return article == 'il' ? "l'$date" : "${article}l'$date";
}

String lowerFirst(String text) =>
    text.isEmpty ? text : text[0].toLowerCase() + text.substring(1);

String upperFirst(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

String _joined(List<String> parts) =>
    upperFirst(parts.where((p) => p.isNotEmpty).join(', '));

/// An exam to come: one the student has registered for, or the session to
/// take of one of the plan.
typedef ExamToCome = ({
  String name,

  /// Null when it can't be read.
  DateTime? day,

  /// Null when the student hasn't registered.
  ExamBooking? booking,

  /// Null for a booking of an exam that isn't in the plan.
  PlanExam? exam,

  /// Null when it isn't known which one the [booking] is for.
  ExamSession? session,
});

/// Every registration that isn't over and, for the other exams of the plan,
/// the session to take. The farthest first, after those without a day.
List<ExamToCome> examsToCome(
  List<PlanExam> exams,
  List<ExamBooking> bookings, {
  required DateTime now,
}) {
  final byName = {for (final exam in exams) normalizeName(exam.name): exam};
  final steps = <ExamToCome>[
    for (final booking in bookings)
      if (!_isOver(booking, now))
        if (byName[normalizeName(booking.course)] case final exam)
          (
            name: booking.course,
            day: booking.day,
            booking: booking,
            exam: exam,
            session: exam?.sessions
                .where((s) => s.date == booking.date)
                .firstOrNull,
          ),
    for (final exam in exams)
      if (bookingOf(exam, bookings, now: now) == null)
        if (exam.sessionToTake(today: now) case final session?)
          (
            name: exam.name,
            day: session.day,
            booking: null,
            exam: exam,
            session: session,
          ),
  ];
  return _latestFirst(steps, (s) => s.day, undatedFirst: true);
}

/// The exams of the plan that [examsToCome] leaves out: without sessions, or
/// with only past ones.
List<PlanExam> examsWithoutSessions(
  List<PlanExam> exams,
  List<ExamBooking> bookings, {
  required DateTime now,
}) {
  final toCome = {
    for (final step in examsToCome(exams, bookings, now: now)) step.exam,
  };
  return exams.where((e) => !toCome.contains(e)).toList();
}

/// Also keeps the order of those of the same day.
List<T> _latestFirst<T>(
  List<T> items,
  DateTime? Function(T) dayOf, {
  required bool undatedFirst,
}) {
  final dated = items.indexed.where((e) => dayOf(e.$2) != null).toList()
    ..sort((a, b) {
      final byDay = dayOf(b.$2)!.compareTo(dayOf(a.$2)!);
      return byDay != 0 ? byDay : a.$1.compareTo(b.$1);
    });
  final undated = items.where((i) => dayOf(i) == null);
  return [
    if (undatedFirst) ...undated,
    for (final (_, item) in dated) item,
    if (!undatedFirst) ...undated,
  ];
}

/// Under the name of an exam to come: when it is, how it is taken and how many
/// sessions there are, then where the student stands: "Iscritto, Aula Alfa",
/// "Iscriviti entro il 2 febbraio", "Iscrizioni dal 7 gennaio". Without the
/// last one when nothing is known of the registrations.
List<String> toComeLines(ExamToCome step, {required DateTime now}) {
  final (:name, :day, :booking, :exam, :session) = step;
  final date = day != null
      ? formatMonthDay(day, now: now)
      : booking?.date ?? session?.date ?? '';
  final when = date.isEmpty ? 'Data non disponibile' : date;
  final kind = lowerFirst(sentenceCase(session?.kind ?? ''));
  final count = exam?.sessions.length ?? 0;
  final sessions = count > 1 ? '$count appelli' : '';
  if (booking != null) {
    return [
      _joined([when, if (booking.time.isNotEmpty) 'ore ${booking.time}', kind]),
      _joined(['Iscritto', placeName(booking.place), sessions]),
    ];
  }
  if (session?.canRegister ?? false) {
    final last = session?.closesDay;
    return [
      _joined([when, kind, sessions]),
      last == null
          ? 'Iscriviti'
          : 'Iscriviti entro ${withArticle('il', last, now: now)}',
    ];
  }
  return [
    _joined([when, kind, sessions]),
    if (session != null) _notOpen(session, now: now),
  ].where((l) => l.isNotEmpty).toList();
}

/// Whether the student can neither register for [step] nor has: its row can be
/// folded into a stroke across the line.
bool isNotOpen(ExamToCome step) =>
    step.booking == null && !(step.session?.canRegister ?? false);

/// Above the exams to come, when [notOpen] of them can be folded: "2 appelli
/// aprono più avanti". The same whether they are folded or not.
String notOpenToggleLine(int notOpen) => notOpen == 1
    ? '1 appello apre più avanti'
    : '$notOpen appelli aprono più avanti';

/// By [notOpenToggleLine]: "Mostra" while they are folded, "Nascondi" while
/// they are [shown].
String notOpenToggleAction({required bool shown}) =>
    shown ? 'Nascondi' : 'Mostra';

/// The exams to come in the order given, with those not yet open one after
/// the other in one group, which folds into one stroke. The others alone.
List<List<ExamToCome>> notOpenGroups(List<ExamToCome> steps) {
  final groups = <List<ExamToCome>>[];
  for (final step in steps) {
    final last = groups.lastOrNull;
    if (isNotOpen(step) && last != null && isNotOpen(last.first)) {
      last.add(step);
    } else {
      groups.add([step]);
    }
  }
  return groups;
}

/// What the stroke of a folded group says to a screen reader: "Sicurezza e
/// privatezza, 22 febbraio, non ancora aperto; Reti, 6 febbraio, …".
String notOpenLabel(List<ExamToCome> steps, {required DateTime now}) => [
  for (final step in steps)
    [
      courseTitle(step.name),
      if (step.day != null) formatMonthDay(step.day!, now: now),
      step.session != null &&
              _notOpen(step.session!, now: now) == 'Iscrizioni chiuse'
          ? 'iscrizioni chiuse'
          : 'non ancora aperto',
    ].join(', '),
].join('; ');

String _notOpen(ExamSession session, {required DateTime now}) {
  final from = openingLine(session.opensDay, now: now);
  if (from.isNotEmpty) return from;
  final today = DateTime(now.year, now.month, now.day);
  return session.closesDay?.isBefore(today) ?? false ? 'Iscrizioni chiuse' : '';
}

/// Not passed, or not taken.
bool isFailed(String grade) => RegExp(
  r'^(respint|insufficient|ritirat|assent|non )',
  caseSensitive: false,
).hasMatch(grade.trim());

/// A result on the line of the exams.
typedef ExamTaken = ({
  ExamResult result,

  /// It waits to be accepted or rejected.
  bool pending,
  bool intermediate,
});

/// The results, the last exam taken first. Those in [pending], as unimia lists
/// them, wait for an answer; the ones not [published] yet come before all.
List<ExamTaken> examsTaken(
  ExamResults? published,
  List<({String course, String grade})> pending, {
  required DateTime now,
}) {
  final waiting = [...pending];
  // The latest published first: an older result of the same exam isn't it.
  bool isWaiting(ExamResult result) {
    final i = waiting.indexWhere(
      (p) =>
          normalizeName(p.course) ==
              normalizeName(courseTitle(result.course)) &&
          (p.grade.isEmpty ||
              p.grade.replaceAll(' ', '').toUpperCase() ==
                  result.grade.replaceAll(' ', '').toUpperCase()),
    );
    if (i < 0) return false;
    waiting.removeAt(i);
    return true;
  }

  final taken = <ExamTaken>[
    for (final r in published?.exams ?? const <ExamResult>[])
      (result: r, pending: isWaiting(r), intermediate: false),
    for (final r in published?.intermediate ?? const <ExamResult>[])
      (result: r, pending: false, intermediate: true),
  ];
  return [
    for (final p in waiting)
      (
        result: ExamResult(code: '', course: p.course, grade: p.grade),
        pending: true,
        intermediate: false,
      ),
    ..._latestFirst(taken, (t) => t.result.day, undatedFirst: false),
  ];
}

/// Days to accept or reject a result once it is published.
const _daysToAccept = 10;

/// The last day to accept or reject a result, null if the publication isn't
/// known. The portal says only "entro 10 giorni": whether the day of the
/// publication counts isn't known, so it is the day before, which is safe, and
/// the tenth only once it has come. In the past, it is too late.
DateTime? lastDayToAccept(DateTime? published, {required DateTime now}) {
  if (published == null) return null;
  final tenth = DateTime(
    published.year,
    published.month,
    published.day + _daysToAccept,
  );
  return tenth == DateTime(now.year, now.month, now.day)
      ? tenth
      : DateTime(tenth.year, tenth.month, tenth.day - 1);
}

/// "Entro il 18 gennaio", "Entro oggi".
String byDayLine(DateTime day, {required DateTime now}) =>
    switch (daysUntil(day, today: now)) {
      'Oggi' => 'Entro oggi',
      'Domani' => 'Entro domani',
      _ => 'Entro ${withArticle('il', day, now: now)}',
    };

/// Under the name of an exam taken: when, and what became of the result.
String takenLine(ExamTaken taken, {required DateTime now}) {
  final (result: r, :pending, :intermediate) = taken;
  final day = r.day;
  return _joined([
    day == null ? r.date : formatMonthDay(day, now: now),
    if (intermediate) 'prova in itinere',
    if (!r.hasMark) lowerFirst(sentenceCase(r.grade)),
    pending
        ? _toAccept(r.publishedDay, now: now)
        : lowerFirst(_outcome(r.status, now: now)),
  ]);
}

String _toAccept(DateTime? published, {required DateTime now}) {
  final last = lastDayToAccept(published, now: now);
  if (last == null) {
    return "accetta o rifiuta entro 10 giorni dall'uscita";
  }
  return last.isBefore(DateTime(now.year, now.month, now.day))
      // Without an answer it is accepted.
      ? 'in registrazione'
      : 'accetta o rifiuta ${lowerFirst(byDayLine(last, now: now))}';
}

/// "Accettato il 13/02/2026 18:30" → "Accettato il 13 febbraio alle 18:30".
String _outcome(String status, {required DateTime now}) => sentenceCase(status)
    .replaceFirstMapped(
      RegExp(r'\bil (\d{2})/(\d{2})/(\d{4})(?: (\d{1,2}:\d{2}))?'),
      (m) {
        final day = DateTime(
          int.parse(m[3]!),
          int.parse(m[2]!),
          int.parse(m[1]!),
        );
        final time = m[4] == null ? '' : ' alle ${m[4]}';
        return '${withArticle('il', day, now: now)}$time';
      },
    );

/// The rest of what the portal says of a result: "6 CFU, presidente Neri
/// Giulia, pubblicato il 12 febbraio".
String takenDetails(ExamResult result, {required DateTime now}) {
  final published = result.publishedDay;
  return _joined([
    if (result.credits.isNotEmpty) '${result.credits} CFU',
    if (result.president.isNotEmpty)
      'presidente ${personName(result.president)}',
    if (published != null)
      'pubblicato ${withArticle('il', published, now: now)}'
    else if (result.publishedOn.isNotEmpty)
      'pubblicato il ${result.publishedOn}',
  ]);
}

/// "3 senza appelli, 12 fuori dal tuo piano": what the search has more than
/// the line. [outside] is null while it isn't known.
String otherExamsLine({required int withoutSessions, required int? outside}) {
  final line = _joined([
    if (withoutSessions > 0) '$withoutSessions senza appelli',
    if ((outside ?? 0) > 0) '$outside fuori dal tuo piano',
  ]);
  return line.isEmpty ? 'Anche fuori dal tuo piano di studi' : line;
}
