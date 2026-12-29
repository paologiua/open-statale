import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/services/exam_alerts_store.dart';

/// The exam sessions the student wants to be told about when registration
/// opens. They are gone after a logout.
class ExamAlerts extends AsyncNotifier<ExamAlertDetails> {
  @override
  Future<ExamAlertDetails> build() async {
    // Again at every login: it may be another student.
    await ref.watch(authControllerProvider.future);
    return ref.read(examAlertsStoreProvider).load();
  }

  Future<void> add(
    ExamAlert alert,
    ExamAlertDetail detail, {
    DateTime? today,
  }) async {
    final current = state.value ?? await future;
    await _save({
      ..._withoutPast(current, today),
      alert: _merged(current[alert] ?? unknownAlertDetail, detail),
    });
  }

  Future<void> remove(ExamAlert alert, {DateTime? today}) async {
    final current = state.value ?? await future;
    await _save(_withoutPast(current, today)..remove(alert));
  }

  /// Notes the days of the sessions in [exams] for those with an alert. A day
  /// that isn't known there stays as it was.
  Future<void> learn(List<PlanExam> exams) async {
    final current = await future;
    if (!ref.mounted) return;
    final next = {...current};
    for (final exam in exams) {
      for (final session in exam.sessions) {
        final alert = (code: exam.code, date: session.date);
        final known = next[alert];
        if (known != null) {
          next[alert] = _merged(known, alertDetailOf(exam, session));
        }
      }
    }
    if (next.entries.every((e) => current[e.key] == e.value)) return;
    await _save(next);
  }

  Future<void> _save(ExamAlertDetails next) async {
    state = AsyncData(next);
    await ref.read(examAlertsStoreProvider).save(next);
  }

  /// Those of past sessions have nothing more to say.
  static ExamAlertDetails _withoutPast(ExamAlertDetails all, DateTime? today) {
    final now = today ?? DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    return {
      for (final MapEntry(:key, :value) in all.entries)
        if (!(parseExamDate(key.date)?.isBefore(start) ?? false)) key: value,
    };
  }

  static ExamAlertDetail _merged(ExamAlertDetail old, ExamAlertDetail now) => (
    name: now.name.isEmpty ? old.name : now.name,
    opensOn: now.opensOn.isEmpty ? old.opensOn : now.opensOn,
    closesOn: now.closesOn.isEmpty ? old.closesOn : now.closesOn,
  );
}

ExamAlertDetail alertDetailOf(PlanExam exam, ExamSession session) =>
    (name: exam.name, opensOn: session.opensOn, closesOn: session.closesOn);

final examAlertsProvider = AsyncNotifierProvider<ExamAlerts, ExamAlertDetails>(
  ExamAlerts.new,
);
