import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/controllers/exam_alerts_controller.dart';
import 'package:open_statale/controllers/exam_sessions_controller.dart';
import 'package:open_statale/controllers/student_controller.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/features/exam_sessions/exam_format.dart';
import 'package:open_statale/features/shared/text_case.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/services/exam_notifier.dart';

/// When they are shown.
const _hour = 9;

/// iOS keeps 64 for each app.
const _max = 60;

/// The notifications for [alerts], in order of time: on the day registration
/// opens, and the day before it closes. Only those still to come, for the
/// sessions not in [bookings] and whose days are known.
List<ExamNotification> examReminders(
  ExamAlertDetails alerts,
  List<ExamBooking> bookings, {
  required DateTime now,
}) {
  final found = <ExamNotification>{};
  for (final MapEntry(key: alert, value: detail) in alerts.entries) {
    final exam = (code: alert.code, name: detail.name);
    if (exam.name.isEmpty ||
        isBookedFor(
          PlanExam(code: exam.code, name: exam.name),
          ExamSession(date: alert.date),
          bookings,
        )) {
      continue;
    }
    final (:opening, :closing) = _times(detail);
    final to = _toCourse(courseTitle(exam.name));
    if (opening != null && opening.isAfter(now)) {
      found.add((
        exam: exam,
        at: opening,
        // The site may have changed the day since.
        text: 'Oggi dovrebbero aprire le iscrizioni $to',
      ));
    }
    if (closing != null && closing.isAfter(now)) {
      found.add((
        exam: exam,
        at: closing,
        text: 'Domani chiudono le iscrizioni $to',
      ));
    }
  }
  return (found.toList()..sort((a, b) => a.at.compareTo(b.at)))
      .take(_max)
      .toList();
}

({DateTime? opening, DateTime? closing}) _times(ExamAlertDetail detail) {
  final opens = parseExamDate(detail.opensOn);
  final closes = parseExamDate(detail.closesOn);
  // The hour of that day, also when the clocks change.
  final opening = opens == null
      ? null
      : DateTime(opens.year, opens.month, opens.day, _hour);
  final closing = closes == null
      ? null
      : DateTime(closes.year, closes.month, closes.day - 1, _hour);
  return (
    opening: opening,
    // Registration open for a day or two: once is enough.
    closing: opening != null && closing != null && !closing.isAfter(opening)
        ? null
        : closing,
  );
}

/// "a Sistemi operativi", "ad Algoritmi".
String _toCourse(String course) =>
    '${course.startsWith(RegExp('[aAàÀ]')) ? 'ad' : 'a'} $course';

/// Said when the bell of a session is lit: what the student will get.
/// [allowed] is whether notifications may be shown.
String alertToast(
  ExamAlertDetail detail, {
  required bool open,
  required bool allowed,
  required DateTime now,
}) {
  if (detail.outsidePlan) return _outsideToast(detail, allowed, now);
  final (:opening, :closing) = _times(detail);
  if (allowed && !open && (opening?.isAfter(now) ?? false)) {
    return 'Ti avviso quando apre';
  }
  if (allowed && open && (closing?.isAfter(now) ?? false)) {
    return 'Ti avviso prima che chiuda';
  }
  return open ? 'Lo trovi in Home' : 'Lo troverai in Home appena apre';
}

/// With the days, as they are only read again when the student asks. Home too
/// goes by them, not by what the site says is open.
String _outsideToast(ExamAlertDetail detail, bool allowed, DateTime now) {
  String on(String article, DateTime day) =>
      withArticle(article, day, now: now).replaceFirst(RegExp(r'\b1 '), '1° ');

  final open = isOpenBySavedDays(detail, now: now);
  final (:opening, :closing) = _times(detail);
  final String what;
  if (allowed && !open && opening != null && opening.isAfter(now)) {
    what = 'Ti avviso ${on('il', opening)}';
  } else if (allowed && open && closing != null && closing.isAfter(now)) {
    what = 'Ti avviso ${on('il', closing)}, prima che chiuda';
  } else {
    final day = parseExamDate(open ? detail.closesOn : detail.opensOn);
    what = switch (day) {
      null => open ? 'Lo trovi in Home' : 'Lo troverai in Home appena apre',
      _ when open => 'Lo trovi in Home fino ${on('al', day)}',
      _ => 'Lo troverai in Home ${on('dal', day)}',
    };
  }
  return '$what. Fuori piano, non seguo i cambi di data.';
}

/// Keeps the notifications of the device as the bells, the days of the
/// sessions and the registrations say. To be listened to for as long as the
/// app runs. Those set stay while the session is expired or nothing loads.
final examRemindersProvider = Provider<void>((ref) {
  final loggedIn = ref.watch(
    authControllerProvider.select((auth) => auth.value == AuthStatus.loggedIn),
  );
  if (!loggedIn) return;
  ref.listen(planExamsProvider, (_, exams) {
    final value = exams.value;
    // Later: a provider can't change another while it is built.
    if (value != null) {
      Future.microtask(() {
        if (ref.mounted) ref.read(examAlertsProvider.notifier).learn(value);
      });
    }
  }, fireImmediately: true);
  final alerts = ref.watch(examAlertsProvider);
  final bookings = ref.watch(
    studentControllerProvider.select((student) => student.value?.bookings),
  );
  // While they load they may still be those of who was here before.
  if (alerts.isLoading || !alerts.hasValue || bookings == null) return;
  setReminders(
    ref.read(examNotifierProvider),
    examReminders(alerts.requireValue, bookings, now: DateTime.now()),
  );
});

/// The bells work without notifications: what goes wrong is only noted.
Future<void> setReminders(
  ExamNotifier notifier,
  List<ExamNotification> reminders,
) async {
  try {
    await notifier.replaceAll(reminders);
  } catch (error, stack) {
    noteNotifierError(error, stack);
  }
}

/// Without the message, which could name an exam.
void noteNotifierError(Object error, StackTrace stack) =>
    DiagnosticsLog.shared.record(
      DiagnosticKind.provider,
      where: 'ExamNotifier ${error.runtimeType}',
      error: StateError('Notifications not set'),
      stack: stack,
    );
